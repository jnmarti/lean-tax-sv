import CodigoTributario.Renta.Auditoria
import CodigoTributario.Iva.Auditoria
import Lean.Data.Json

open CodigoTributario CodigoTributario.Auditoria
open Lean (Json toJson)

private def nombreDecreto (decreto : Nat) : String :=
  match decreto with
  | 230 => "CT"
  | 134 => "LISR"
  | 296 => "IVA"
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

private def describirHechos (hechos : Asignacion) (relevantes : List String) : String :=
  let seleccion := hechos.filterMap fun (hecho, valor) =>
    if relevantes.contains hecho then some s!"{hecho} ({if valor then "sí" else "no"})" else none
  if seleccion.isEmpty then "" else s!" Supuesto del testigo — {String.intercalate "; " seleccion}."

private def describirConducta (normas : NormaConducta × NormaConducta) (hallazgo : ChoqueConducta) : String :=
  let hechos := describirHechos hallazgo.hechos (normas.1.supuesto.atomos ++ normas.2.supuesto.atomos)
  s!"Mandatos contrapuestos sobre {hallazgo.conducta.acto}. Lo exige {describirUbicacion hallazgo.obligacion} y lo excluye {describirUbicacion hallazgo.prohibicion}.{hechos}"

private def describirCuantia (hallazgo : ChoqueCuantiaRenta) : String :=
  let entrada := Rat.normalize (Int.ofNat hallazgo.entrada) 100
  let normas := normasCuantiaRenta.filter fun norma => norma.magnitud == hallazgo.magnitud &&
    (norma.fuente == hallazgo.primera || norma.fuente == hallazgo.segunda)
  let hechos := describirHechos hallazgo.hechos (normas.flatMap (·.supuesto.atomos))
  let vigencia := if hallazgo.primera == ⟨lisr "35", 1⟩ && hallazgo.segunda == ⟨lisr "35", 2⟩ then
      " El D.L. 957 de 2011 derogó el segundo inciso a partir del ejercicio 2012 y sustituyó la tabla del art. 37 por una en dólares."
    else ""
  s!"Cuantías distintas para {magnitud hallazgo.magnitud} sobre ¢{entrada}. {describirUbicacion hallazgo.primera} arroja ¢{hallazgo.importePrimera} y {describirUbicacion hallazgo.segunda} arroja ¢{hallazgo.importeSegunda}.{hechos}{vigencia}"

private def comprobarMulta (caso : String) (resultado : Option ResultadoComparacion) :
    Except String (Option String) :=
  match resultado with
  | some .bandasConInterseccion => .ok none
  | some (.discrepancia hallazgo) =>
    .ok (some s!"{caso} {describirUbicacion hallazgo.primera} arroja ¢{hallazgo.importePrimera.minimo} y {describirUbicacion hallazgo.segunda} arroja ¢{hallazgo.importeSegunda.minimo}.")
  | otro => .error s!"No se pudo evaluar la comparación de multas. {caso} {repr otro}"

private def describirTasaIva (choque : ChoqueTasaIva) : String :=
  let base := Rat.normalize (Int.ofNat choque.base) 100
  let hechos := describirHechos choque.hechos (choque.primera.supuesto.atomos ++ choque.segunda.supuesto.atomos)
  let tasa (regla : TasaIva) := Rat.normalize (Int.ofNat regla.puntosBase) 100
  s!"Tasas de IVA distintas para un mismo efecto sobre una base de US${base}. {describirUbicacion choque.primera.fuente} fija {tasa choque.primera}% y {describirUbicacion choque.segunda.fuente} fija {tasa choque.segunda}%.{hechos}"

private def observaciones : List String :=
  let sanciones := supuestosSancionRepetidos.map fun coincidencia =>
    let fuentes := String.intercalate " y " (coincidencia.fuentes.map describirUbicacion)
    s!"Supuesto de sanción con redacción repetida. «{coincidencia.supuesto}», en {fuentes}."
  let derogatorias := derogatoriasConTextoPosterior.map fun articulo =>
    s!"Revisar secuencia de reformas de {describirArticulo articulo}. Figura en la derogación del CT art. 281(a) y la compilación posterior contiene texto."
  let saltos := saltosTabla37.map fun salto =>
    let anterior := Rat.normalize (Int.ofNat salto.baseAnterior) 100
    let siguiente := Rat.normalize (Int.ofNat salto.baseSiguiente) 100
    s!"Salto en la tabla del art. 37 LISR. Al pasar de base ¢{anterior} a ¢{siguiente}, el impuesto pasa de ¢{salto.impuestoAnterior} a ¢{salto.impuestoSiguiente}."
  let reformasIva := derogatoriasConTextoPosteriorIva.map fun articulo =>
    s!"Revisar secuencia de reformas de {describirArticulo articulo}. Figura en la derogación del CT art. 281(b) y el D.L. 224 de 2009 le dio texto posterior."
  sanciones ++ derogatorias ++ saltos ++ reformasIva

private def alcance := "Compilaciones históricas de la OEA con corte de publicación en diciembre de 2009 (CT hasta D.L. 233, LISR hasta D.L. 236 e IVA hasta D.L. 224). Las cuantías conservan su unidad de origen. El tipo legal es de ¢8.75 por US$1 (D.L. 201, art. 1)."

private structure Informe where
  total : Nat
  hallazgos : List String

private def auditar : Except String Informe := do
  let remisiones := (remisionesExpresas ++ remisionesRenta ++ remisionesIva).map fun remision =>
    remision.verificar.map describirRemision
  let numeros := gruposNumeracionRenta.map fun grupo =>
    if grupo.length ≤ 1 then none else
      some s!"Numeración repetida en la edición. {String.intercalate " y " (grupo.map fun articulo => describirUbicacion ⟨articulo, 1⟩)}."
  let mandatos := (paresConductaComparables normasConductaRenta).map fun par =>
    (buscarChoqueConducta par.1 par.2 coherenciaCasoRenta preferenciasConductaRenta).map (describirConducta par)
  let cuantias := (compararParesCuantiaRenta normasCuantiaRenta coherenciaCasoRenta).map fun diferencias =>
    diferencias.head?.map describirCuantia
  let plazos ← paresPlazoIva.mapM fun (primero, segundo) => do
    let ambos := s!"{describirUbicacion primero} y {describirUbicacion segundo}"
    match plazosIvaConcordantes primero segundo with
    | some true => pure none
    | some false => pure (some s!"El cómputo de los plazos de IVA difiere entre {ambos}.")
    | none => throw s!"Falta un plazo de IVA para comparar {ambos}."
  let mandatosIva := (paresConductaComparables normasConductaIva).map fun par =>
    (buscarChoqueConducta par.1 par.2).map (describirConducta par)
  let cuantiasIva := (compararParesTasaIva tasasIva).map (Option.map describirTasaIva)
  let errorAritmetico ← comprobarMulta
    "Discrepancia si ambos artículos fijan una sola multa por la misma declaración con error aritmético. El testigo usa ¢1000 de diferencia y ¢500 de salario mínimo."
    (compararErrorAritmetico 1000 500 (some true))
  let omisionAnticipo ← comprobarMulta
    "Multas distintas por omitir la declaración del anticipo con ¢0 por enterar, si ambas normas fueran aplicables y fijaran una sola multa."
    (compararOmisionAnticipo 0 (some true))
  let comprobaciones := remisiones ++ numeros ++ mandatos ++ cuantias ++ plazos ++ mandatosIva ++ cuantiasIva ++
    [errorAritmetico, omisionAnticipo]
  return ⟨comprobaciones.length, comprobaciones.filterMap id⟩

private def Informe.json (informe : Informe) : Json :=
  Json.mkObj [("scope", toJson alcance), ("total", toJson informe.total),
    ("failed", toJson informe.hallazgos.length), ("findings", toJson informe.hallazgos),
    ("observations", toJson observaciones)]

def main (args : List String) : IO UInt32 := do
  if args.any (fun arg => arg != "--estricto" && arg != "--json") || args.eraseDups.length != args.length then
    IO.eprintln "Uso de lake exe auditar [--estricto] [--json]"
    return 2
  match auditar with
  | .error mensaje =>
    IO.eprintln mensaje
    return 2
  | .ok informe =>
    if args.contains "--json" then
      IO.println informe.json.compress
    else
      IO.println "Auditoría tributaria en Lean"
      IO.println alcance
      IO.println s!"Aserciones evaluadas {informe.total}. Fallidas {informe.hallazgos.length}."
      for hallazgo in informe.hallazgos do
        IO.println s!"- {hallazgo}"
      unless observaciones.isEmpty do
        IO.println "Observaciones para revisión"
        for observacion in observaciones do
          IO.println s!"- {observacion}"
    return if args.contains "--estricto" && !informe.hallazgos.isEmpty then 1 else 0
