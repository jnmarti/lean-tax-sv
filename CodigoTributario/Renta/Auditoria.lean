import CodigoTributario.Auditoria.CrucesRentaDatos
import CodigoTributario.Renta.Conductas

namespace CodigoTributario

open Auditoria

def remisionesRenta : List Remision := crucesRentaExpresos

def hallazgosRemisionesRenta : List HallazgoRemision := remisionesRenta.filterMap Remision.verificar

/-- Derogaciones completas de artículos de renta enumeradas por el art. 281(a) CT.
Las derogaciones parciales de los arts. 4, 6, 48 y 62 se mantienen fuera de esta lista. -/
def derogatoriasCompletas281 : List String := [
  "7", "8", "9", "10", "11", "43", "44", "45", "46", "47", "50", "52", "54", "61", "63", "66-A",
  "71", "72", "73", "74", "76", "77", "78", "79", "80", "82", "83", "84", "85", "86", "87",
  "90", "91", "93", "94", "95", "96", "97", "98", "99", "102", "103", "104", "105", "106",
  "107", "108", "109", "110", "110-A", "111", "112", "113", "114", "115", "116", "117", "118",
  "118-A", "119", "119-A", "120", "121", "122", "123", "124", "125", "126", "129", "130"
]

/-- Un artículo listado como derogado que vuelve a tener texto exige verificar el
historial de reformas. La diferencia de versiones no establece un choque de normas. -/
def derogatoriasConTextoPosterior : List ArticuloId :=
  derogatoriasCompletas281.filterMap fun numero => do
    let articulo := lisr numero
    let registro ← buscarArticulo articulo
    if registro.derogado then none else some articulo

private def numeroNormalizado (id : ArticuloId) : String := id.numero.replace ".-" "-"

def gruposNumeracionRenta : List (List ArticuloId) :=
  let articulos := (indiceRenta.toList.map Localizador.articulo).filter (·.decreto == 134)
  (articulos.map numeroNormalizado).eraseDups.map fun numero =>
    articulos.filter (fun articulo => numeroNormalizado articulo == numero)

/-- Localiza números de artículo repetidos bajo diferencias de puntuación. -/
def numeracionesRepetidasRenta : List (ArticuloId × ArticuloId) :=
  let rec duplicados : List ArticuloId → List (ArticuloId × ArticuloId)
    | [] => []
    | primero :: resto =>
      (resto.map fun segundo => (primero, segundo)) ++ duplicados resto
  gruposNumeracionRenta.flatMap duplicados

/-- Saltos de cuota en límites adyacentes. La diferencia se mide de un céntimo al siguiente. -/
structure SaltoTablaRenta where
  baseAnterior : Nat
  baseSiguiente : Nat
  impuestoAnterior : Rat
  impuestoSiguiente : Rat
  deriving Repr

def saltosTabla37 : List SaltoTablaRenta :=
  (tablaArt37.zip tablaArt37.tail).filterMap fun (primero, segundo) => do
    let anterior ← primero.hasta
    let siguiente := segundo.desde
    if anterior + 1 != siguiente then none else
      let antes := primero.formula.evaluar anterior
      let despues := segundo.formula.evaluar siguiente
      if despues - antes > 10000 || antes - despues > 10000 then
        some ⟨anterior, siguiente, primero.formula.enColones anterior, segundo.formula.enColones siguiente⟩
      else none

def choquesRenta : List ChoqueConducta :=
  buscarChoquesConducta normasConductaRenta coherenciaCasoRenta preferenciasConductaRenta

def diferenciasRenta : List ChoqueCuantiaRenta := buscarDiferenciasRenta normasCuantiaRenta coherenciaCasoRenta

/-- Compara la multa del mismo caso bajo la hipótesis de que ambas normas siguen
siendo aplicables y fijan una sola sanción, pese a la remisión derogada. -/
def compararOmisionAnticipo (importeOmitido : Rat) (aplicabilidadComun : Option Bool) :
    Option ResultadoComparacion := do
  let ley ← (multasDe (lisr "105-A")).find? (·.fuente.ordinal == 1)
  let codigo ← (multasDe (ct "247")).find? (·.fuente.ordinal == 5)
  let hipotesis := "las dos disposiciones se aplican y fijan una sola multa para la misma omisión"
  let comparacion : ComparacionMulta := ⟨ley, codigo, .hecho hipotesis⟩
  return comparacion.verificar (fun hecho =>
    if hecho == hipotesis then aplicabilidadComun
    else if hecho == "omisión de declaración del anticipo" then some true else none)
    (fun concepto => if concepto == .anticipoOmitido then .conocido importeOmitido else .desconocido)

end CodigoTributario
