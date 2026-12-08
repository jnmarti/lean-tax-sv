import CodigoTributario.Auditoria

open CodigoTributario CodigoTributario.Auditoria

private def describirUbicacion (id : ClausulaId) : String :=
  let identificador := s!"art. {id.articulo.numero}, bloque {id.ordinal}"
  match buscarClausula id with
  | some clausula => s!"{identificador}, PDF p. {clausula.tramo.primeraPagina}, línea {clausula.tramo.primeraLinea}"
  | none => identificador

private def describirRemision (hallazgo : HallazgoRemision) : String :=
  let origen := describirUbicacion hallazgo.remision.origen
  let destino := s!"art. {hallazgo.remision.destino.numero}"
  match hallazgo.problema with
  | .articuloAusente => s!"{origen}. La remisión a {destino} no se localizó en la edición."
  | .articuloDerogado => s!"{origen}. La remisión apunta a {destino}, marcado como derogado en la edición."
  | .literalesAusentes letras =>
    s!"{origen}. La remisión apunta a {destino}, donde faltan los literales {String.intercalate ", " letras}."

def main (args : List String) : IO UInt32 := do
  if !args.isEmpty && args != ["--estricto"] then
    IO.eprintln "Uso de lake exe auditar [--estricto]"
    return 2
  IO.println "Auditoría de la compilación histórica del Código Tributario remitida a la OEA"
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
  return if args == ["--estricto"] && discrepancias > 0 then 1 else 0
