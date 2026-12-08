import CodigoTributario.Renta.Auditoria

open CodigoTributario CodigoTributario.Auditoria

private def nombreDecreto (decreto : Nat) : String :=
  match decreto with
  | 230 => "CT"
  | 134 => "LISR"
  | otro => s!"D.L. {otro}"

private def describirArticulo (id : ArticuloId) : String :=
  s!"{nombreDecreto id.decreto} art. {id.numero}"

private def describirUbicacion (id : ClausulaId) : String :=
  let identificador := s!"{describirArticulo id.articulo}, bloque {id.ordinal}"
  match buscarClausula id with
  | some clausula => s!"{identificador}, PDF p. {clausula.tramo.primeraPagina}, línea {clausula.tramo.primeraLinea}"
  | none => identificador

private def describirRemision (hallazgo : HallazgoRemision) : String :=
  let origen := describirUbicacion hallazgo.remision.origen
  let destino := describirArticulo hallazgo.remision.destino
  match hallazgo.problema with
  | .articuloAusente => s!"{origen}. La remisión a {destino} no se localizó en la edición."
  | .articuloDerogado => s!"{origen}. La remisión apunta a {destino}, marcado como derogado en la edición."
  | .literalesAusentes letras =>
    s!"{origen}. La remisión apunta a {destino}, donde faltan los literales {String.intercalate ", " letras}."

private def magnitud (concepto : MagnitudRenta) : String :=
  match concepto with
  | .impuestoSucesion => "impuesto de la sucesión"
  | .impuestoEvento => "carga definitiva de un evento de conjunto no domiciliado"
  | .creditoExtranjero => "imputación del impuesto pagado en el exterior por un depósito"
  | .cargaFinalDeposito => "carga definitiva sobre el interés de un depósito"
  | otro => reprStr otro

private def mostrarHechos (hechos : Asignacion) (relevantes : List String) : IO Unit := do
  for (hecho, valor) in hechos do
    if relevantes.contains hecho then
      let estado := if valor then "sí" else "no"
      IO.println s!"    {estado} · {hecho}"

private def informeRenta : IO Nat := do
  IO.println "Ley de Impuesto sobre la Renta y cruces con el Código Tributario"
  IO.println s!"Remisiones adicionales verificadas ({remisionesRenta.length})"
  for hallazgo in hallazgosRemisionesRenta do
    IO.println (describirRemision hallazgo)
  for (primera, segunda) in numeracionesRepetidasRenta do
    IO.println s!"Numeración repetida en la edición. {describirUbicacion ⟨primera, 1⟩} y {describirUbicacion ⟨segunda, 1⟩}."
  for articulo in derogatoriasConTextoPosterior do
    IO.println s!"Revisar secuencia de reformas de {describirArticulo articulo}. Figura en la derogación del CT art. 281(a) y la compilación posterior contiene texto."
  let conductas := choquesRenta
  IO.println s!"Pares de mandatos contrapuestos para revisar ({conductas.length})"
  for hallazgo in conductas do
    IO.println s!"  {describirUbicacion hallazgo.obligacion} y {describirUbicacion hallazgo.prohibicion}"
    let normas := normasConductaRenta.filter (fun norma =>
      norma.fuente == hallazgo.obligacion || norma.fuente == hallazgo.prohibicion)
    mostrarHechos hallazgo.hechos (normas.flatMap (·.supuesto.atomos))
  let cuantias := diferenciasRenta
  let mut pares : List (ClausulaId × ClausulaId) := []
  IO.println s!"Intersecciones de tramos con cuantías distintas ({cuantias.length})"
  for hallazgo in cuantias do
    let par := (hallazgo.primera, hallazgo.segunda)
    if !pares.contains par then
      pares := par :: pares
      let entrada := Rat.normalize (Int.ofNat hallazgo.entrada) 100
      IO.println s!"  {magnitud hallazgo.magnitud} con base de ¢{entrada}"
      IO.println s!"    {describirUbicacion hallazgo.primera} arroja ¢{hallazgo.importePrimera}."
      IO.println s!"    {describirUbicacion hallazgo.segunda} arroja ¢{hallazgo.importeSegunda}."
      if hallazgo.primera == ⟨lisr "35", 1⟩ && hallazgo.segunda == ⟨lisr "35", 2⟩ then
        IO.println "    El D.L. 957 de 2011 derogó el segundo inciso a partir del ejercicio 2012 y sustituyó la tabla del art. 37 por una en dólares."
      let normas := normasCuantiaRenta.filter fun norma => norma.magnitud == hallazgo.magnitud &&
        (norma.fuente == hallazgo.primera || norma.fuente == hallazgo.segunda)
      mostrarHechos hallazgo.hechos (normas.flatMap (·.supuesto.atomos))
  for salto in saltosTabla37 do
    let anterior := Rat.normalize (Int.ofNat salto.baseAnterior) 100
    let siguiente := Rat.normalize (Int.ofNat salto.baseSiguiente) 100
    IO.println s!"Salto en la tabla del art. 37 LISR. Al pasar de base ¢{anterior} a ¢{siguiente}, el impuesto pasa de ¢{salto.impuestoAnterior} a ¢{salto.impuestoSiguiente}."
  let multas ← match compararOmisionAnticipo 0 (some true) with
    | some (.discrepancia hallazgo) => do
      IO.println "Multas por omitir la declaración del anticipo con ¢0 por enterar, si ambas normas fueran aplicables y fijaran una sola multa."
      IO.println s!"  {describirUbicacion hallazgo.primera} arroja ¢{hallazgo.importePrimera.minimo}."
      IO.println s!"  {describirUbicacion hallazgo.segunda} arroja ¢{hallazgo.importeSegunda.minimo}."
      pure 1
    | _ => pure 0
  return hallazgosRemisionesRenta.length + numeracionesRepetidasRenta.length + conductas.length + pares.length + multas

def main (args : List String) : IO UInt32 := do
  if !args.isEmpty && args != ["--estricto"] then
    IO.eprintln "Uso de lake exe auditar [--estricto]"
    return 2
  IO.println "Auditoría de las compilaciones históricas remitidas a la OEA"
  IO.println "Corte de publicación del 21 de diciembre de 2009 (Código hasta D.L. 233 y Ley de Renta hasta D.L. 236)."
  IO.println "Las cuantías conservan las unidades del texto fuente. El tipo legal es de ¢8.75 por US$1 (D.L. 201, art. 1)."
  IO.println s!"Remisiones expresas verificadas ({remisionesExpresas.length})"
  for hallazgo in hallazgosRemisiones do
    IO.println (describirRemision hallazgo)
    IO.println s!"  «{hallazgo.remision.cita}»"
  let repeticiones := supuestosSancionRepetidos
  IO.println s!"Supuestos de sanción con redacción repetida ({repeticiones.length})"
  for coincidencia in repeticiones do
    IO.println s!"  «{coincidencia.supuesto}»"
    for fuente in coincidencia.fuentes do
      IO.println s!"  {describirUbicacion fuente}"
  let choquesRetencion := buscarChoquesConducta retencionArt155 .siempre preferenciaArt155
  IO.println s!"Choques sin resolver en el modelo del art. 155 ({choquesRetencion.length})"
  for choque in choquesRetencion do
    IO.println s!"{describirUbicacion choque.obligacion} y {describirUbicacion choque.prohibicion}"
    IO.println s!"  Hechos del testigo {repr choque.hechos}"
  let diferencia : Rat := 1000
  let salario : Rat := 500
  let some comparacion := compararErrorAritmetico diferencia salario (some true)
    | IO.eprintln "Falta una regla de multa por error aritmético en el catálogo."
      return 2
  let mut discrepancias := hallazgosRemisiones.length + choquesRetencion.length
  match comparacion with
  | .discrepancia hallazgo =>
    discrepancias := discrepancias + 1
    IO.println "Discrepancia bajo la hipótesis de una sola multa por el mismo error aritmético"
    IO.println s!"  Caso hipotético con una diferencia de {diferencia} colones y salario mínimo de {salario} colones."
    IO.println s!"  {describirUbicacion hallazgo.primera} arroja {hallazgo.importePrimera.minimo} colones."
    IO.println s!"  {describirUbicacion hallazgo.segunda} arroja {hallazgo.importeSegunda.minimo} colones."
    IO.println "  La diferencia requiere revisar el alcance y la relación jurídica entre ambas disposiciones."
  | .bandasConInterseccion => IO.println "Cuantías compatibles en el ejemplo de error aritmético."
  | resultado =>
    IO.eprintln s!"El ejemplo de error aritmético quedó sin comparación ({repr resultado})."
    return 2
  let renta ← informeRenta
  return if args == ["--estricto"] && discrepancias + renta > 0 then 1 else 0
