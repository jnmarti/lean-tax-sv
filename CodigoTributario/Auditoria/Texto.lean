import CodigoTributario.Clausulas

namespace CodigoTributario.Auditoria

/-- Una coincidencia de redacción es una pista para contrastar ámbitos y efectos. -/
structure CoincidenciaSancion where
  supuesto : String
  fuentes : List ClausulaId
  deriving Repr

private def supuestoAntesDeSancion (clausula : ClausulaFuente) : Option String := do
  let .literal letra := clausula.forma | none
  let texto ← textoDelTramo clausula.tramo
  let renglones := (texto.splitOn "\n").filter fun linea => !linea.startsWith "—— Página "
  let normalizado := String.intercalate " "
    (((String.intercalate " " renglones).splitToList Char.isWhitespace).filter (!·.isEmpty))
  let marca := letra ++ ") "
  if !normalizado.startsWith marca then none else
    let supuesto :: _ :: _ := ((normalizado.drop marca.length).toString.toLower.splitOn "sanción:") | none
    let sinPuntuacion := supuesto.trimAscii.dropEndWhile (fun caracter => caracter == '.' || caracter == ';')
    let descripcion := sinPuntuacion.trimAscii.toString
    if descripcion.isEmpty then none else some descripcion

/-- Busca en todo el articulado literales de artículos distintos que describen con la
misma redacción una conducta antes de `Sanción:`. Normaliza el enumerador, espacios,
mayúsculas y puntuación final. Las coincidencias requieren revisión jurídica. -/
def supuestosSancionRepetidos : List CoincidenciaSancion := Id.run do
  let mut clausulas : List (String × ClausulaId) := []
  let mut porSupuesto : Std.HashMap String (List ClausulaId) := {}
  for articulo in articulado do
    for clausula in articulo.clausulas do
      if let some supuesto := supuestoAntesDeSancion clausula then
        let fuente : ClausulaId := ⟨articulo.articulo, clausula.ordinal⟩
        clausulas := (supuesto, fuente) :: clausulas
        porSupuesto := porSupuesto.alter supuesto fun anteriores => some (fuente :: anteriores.getD [])
  return clausulas.reverse.filterMap fun (supuesto, fuente) => do
    let fuentes ← porSupuesto[supuesto]?
    let fuentes := fuentes.reverse
    if fuentes.head? == some fuente && fuentes.any (·.articulo != fuente.articulo) then
      some ⟨supuesto, fuentes⟩
    else none

end CodigoTributario.Auditoria
