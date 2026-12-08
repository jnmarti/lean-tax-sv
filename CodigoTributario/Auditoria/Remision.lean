import CodigoTributario.Clausulas

namespace CodigoTributario.Auditoria

/-- Remisión expresa al Código en el texto de una cláusula. La cita normaliza los espacios del PDF. -/
structure Remision where
  origen : ClausulaId
  destino : ArticuloId
  literales : List String
  cita : String
  deriving DecidableEq, Repr

inductive ProblemaRemision where
  | articuloAusente
  | articuloDerogado
  | literalesAusentes (letras : List String)
  deriving DecidableEq, Repr

structure HallazgoRemision where
  remision : Remision
  problema : ProblemaRemision
  deriving DecidableEq, Repr

/-- Verifica el destino e indica si la edición lo marca derogado o si faltan literales. -/
def Remision.verificar (remision : Remision) : Option HallazgoRemision :=
  if (buscarArticulo remision.destino).any Localizador.derogado then
    some ⟨remision, .articuloDerogado⟩
  else
    match buscarArticuloFuente remision.destino with
    | none => some ⟨remision, .articuloAusente⟩
    | some destino =>
      let ausentes := remision.literales.filter fun letra =>
        !destino.clausulas.any (·.forma == .literal letra)
      if ausentes.isEmpty then none else some ⟨remision, .literalesAusentes ausentes⟩

end CodigoTributario.Auditoria
