import CodigoTributario.Catalogo
import CodigoTributario.ClausulasDatos

namespace CodigoTributario

/-- Separa el articulado, sus rúbricas y el resto del texto de la edición. -/
inductive ClaseParteFuente where
  | clausula (id : ClausulaId)
  | rubrica (articulo : ArticuloId)
  | contextoEditorial
  deriving DecidableEq, BEq, Repr

structure ParteFuente where
  clase : ClaseParteFuente
  primeraLinea : Nat
  ultimaLinea : Nat
  deriving DecidableEq, BEq, Repr

def buscarArticuloFuente (articulo : ArticuloId) : Option ArticuloFuente :=
  (articulado ++ articuladoRenta ++ articuladoIva).find? (·.articulo == articulo)

def buscarClausula (id : ClausulaId) : Option ClausulaFuente := do
  let entrada ← buscarArticuloFuente id.articulo
  entrada.clausulas.find? fun clausula => clausula.ordinal == id.ordinal

def textoDelTramo (tramo : TramoFuente) : Option String :=
  leerFuente tramo.primeraLinea (tramo.ultimaLinea + 1 - tramo.primeraLinea)

def textoDelTramoDe (articulo : ArticuloId) (tramo : TramoFuente) : Option String :=
  if indiceRenta.any (·.articulo == articulo) then
    leerFuenteRenta tramo.primeraLinea (tramo.ultimaLinea + 1 - tramo.primeraLinea)
  else if indiceIva.any (·.articulo == articulo) then
    leerFuenteIva tramo.primeraLinea (tramo.ultimaLinea + 1 - tramo.primeraLinea)
  else textoDelTramo tramo

def textoDeClausula (id : ClausulaId) : Option String := do
  let clausula ← buscarClausula id
  textoDelTramoDe id.articulo clausula.tramo

/-- Reúne la rúbrica y los bloques del artículo. Las notas de otros decretos tienen
su propio identificador y permanecen accesibles en orden físico mediante `partesDocumento`. -/
def textoDeArticulo (articulo : ArticuloId) : Option String := do
  let entrada ← buscarArticuloFuente articulo
  let tramos := entrada.rubrica.toList ++ entrada.clausulas.toList.map ClausulaFuente.tramo
  let textos ← tramos.mapM (textoDelTramoDe articulo)
  some (String.intercalate "\n\n" textos)

private def partesDeArticulo (entrada : ArticuloFuente) : List ParteFuente :=
  let rubrica := entrada.rubrica.toList.map fun tramo =>
    ⟨.rubrica entrada.articulo, tramo.primeraLinea, tramo.ultimaLinea⟩
  let clausulas := entrada.clausulas.toList.map fun clausula =>
    ⟨.clausula ⟨entrada.articulo, clausula.ordinal⟩, clausula.tramo.primeraLinea,
      clausula.tramo.ultimaLinea⟩
  rubrica ++ clausulas

private def incorporarContexto (siguiente ultima : Nat) : List ParteFuente → List ParteFuente
  | [] => if siguiente ≤ ultima then [⟨.contextoEditorial, siguiente, ultima⟩] else []
  | parte :: resto =>
    let posterior := parte :: incorporarContexto (parte.ultimaLinea + 1) ultima resto
    if siguiente < parte.primeraLinea then
      ⟨.contextoEditorial, siguiente, parte.primeraLinea - 1⟩ :: posterior
    else
      posterior

private def particion (articulado : Array ArticuloFuente) (cantidad : Nat) : List ParteFuente :=
  let articulos := articulado.toList.flatMap partesDeArticulo
  let ordenados := articulos.mergeSort (fun primera segunda => primera.primeraLinea ≤ segunda.primeraLinea)
  incorporarContexto 1 cantidad ordenados

/-- Partición de la transcripción sin pérdida de líneas, incluidos preámbulo, divisiones,
firmas, tabla de reformas y notas. El orden corresponde al PDF. -/
def partesDocumento : List ParteFuente := particion articulado cantidadLineasFuente

def partesDocumentoRenta : List ParteFuente := particion articuladoRenta cantidadLineasRenta

def partesDocumentoIva : List ParteFuente := particion articuladoIva cantidadLineasIva

def ParteFuente.texto (parte : ParteFuente) : Option String :=
  leerFuente parte.primeraLinea (parte.ultimaLinea + 1 - parte.primeraLinea)

def ParteFuente.textoRenta (parte : ParteFuente) : Option String :=
  leerFuenteRenta parte.primeraLinea (parte.ultimaLinea + 1 - parte.primeraLinea)

def ParteFuente.textoIva (parte : ParteFuente) : Option String :=
  leerFuenteIva parte.primeraLinea (parte.ultimaLinea + 1 - parte.primeraLinea)

end CodigoTributario
