import CodigoTributario.Auditoria.CrucesIvaDatos
import CodigoTributario.Iva.Reglas
import CodigoTributario.PlazosPorClausula

namespace CodigoTributario

open Auditoria

def derogatoriasConTextoPosteriorIva : List ArticuloId :=
  derogatoriasCompletasIva.filterMap fun numero => do
    let articulo := iva numero
    let registro ← buscarArticulo articulo
    if registro.derogado then none else some articulo

def paresPlazoIva : List (ClausulaId × ClausulaId) := [
  (⟨ct "74", 2⟩, ⟨iva "81", 1⟩),
  (⟨ct "162", 1⟩, ⟨iva "94", 1⟩),
  (⟨ct "162-A", 6⟩, ⟨iva "94", 1⟩),
  (⟨ct "163", 1⟩, ⟨iva "94", 1⟩)
]

/-- Se comparan las reglas de conteo cuando parten del mismo hito pertinente al caso. -/
def plazosIvaConcordantes (primera segunda : ClausulaId) : Option Bool := do
  let primera ← (plazosDe primera.articulo).find? (·.fuente == primera)
  let segunda ← (plazosDe segunda.articulo).find? (·.fuente == segunda)
  some (decide (primera.forma = segunda.forma))

structure ChoqueTasaIva where
  primera : TasaIva
  segunda : TasaIva
  base : Nat
  hechos : Asignacion
  deriving Repr

private def compararTasas (primera segunda : TasaIva) : Option ChoqueTasaIva := do
  let hechos ← buscarAsignacion (.y primera.supuesto segunda.supuesto)
  let base ← primera.tramo.testigo segunda.tramo
  some ⟨primera, segunda, base, hechos⟩

/-- Un resultado por par con el mismo efecto y base. Los anticipos de distinta
naturaleza conservan sus propias cuantías, aunque incidan sobre una misma operación. -/
def compararParesTasaIva : List TasaIva → List (Option ChoqueTasaIva)
  | [] => []
  | primera :: resto =>
    let comparables := resto.filter (fun segunda => decide (primera.concepto = segunda.concepto))
    comparables.map (compararTasas primera) ++ compararParesTasaIva resto

end CodigoTributario
