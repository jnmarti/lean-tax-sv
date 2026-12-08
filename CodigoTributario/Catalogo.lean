import CodigoTributario.Indice
import CodigoTributario.Renta.Datos
import CodigoTributario.Iva.Datos
import CodigoTributario.Reglas.TituloI
import CodigoTributario.Reglas.TituloII
import CodigoTributario.Reglas.TituloIII
import CodigoTributario.Reglas.Procedimientos
import CodigoTributario.Reglas.Sanciones
import CodigoTributario.Reglas.TituloV
import CodigoTributario.Reglas.Transitorias

namespace CodigoTributario

/-- La transcripción completa, con sus marcas de página, está disponible desde Lean. -/
def textoFuente : String := include_str "../fuentes/codigo-tributario-oea.txt"

private def lineasFuente : Array String := (textoFuente.splitOn "\n").toArray

def textoFuenteRenta : String := include_str "../fuentes/ley-impuesto-renta-oea.txt"

private def lineasRenta : Array String := (textoFuenteRenta.splitOn "\n").toArray

def textoFuenteIva : String := include_str "../fuentes/ley-iva-oea.txt"

private def lineasIva : Array String := (textoFuenteIva.splitOn "\n").toArray

/-- El último segmento incluye el renglón vacío si la transcripción termina en salto de línea. -/
def cantidadLineasFuente : Nat := lineasFuente.size

def cantidadLineasRenta : Nat := lineasRenta.size

def cantidadLineasIva : Nat := lineasIva.size

private def leerRenglones (lineas : Array String) (linea cantidad : Nat) : Option String := do
  if linea == 0 || linea > lineas.size then none else
    let inicio := linea - 1
    let fin := inicio + cantidad
    some (String.intercalate "\n" (lineas.extract inicio fin).toList)

/-- Devuelve líneas consecutivas de la transcripción, numeradas desde 1. -/
def leerFuente : Nat → Nat → Option String := leerRenglones lineasFuente

def leerFuenteRenta : Nat → Nat → Option String := leerRenglones lineasRenta

def leerFuenteIva : Nat → Nat → Option String := leerRenglones lineasIva

def reglas : List Regla :=
  reglasTituloI ++ reglasTituloII ++ reglasTituloIII ++ reglasProcedimientos ++ reglasSanciones ++
    reglasTituloV ++ reglasTituloVI ++ reglasOtrosDecretos

def buscarArticulo (articulo : ArticuloId) : Option Localizador :=
  (indice ++ indiceRenta ++ indiceIva).find? (·.articulo == articulo)

def reglasDe (articulo : ArticuloId) : List Regla :=
  reglas.filter fun regla => regla.articulo == articulo

/-- Evalúa cada supuesto del artículo y conserva su procedencia y efecto. El llamante
aporta los hechos, incluidos los presupuestos que dependen de otras normas. -/
def evaluarArticulo (articulo : ArticuloId) (hechos : String → Option Bool) :
    List (Regla × Option Bool) :=
  (reglasDe articulo).map fun regla => (regla, regla.supuesto.evaluar hechos)

end CodigoTributario
