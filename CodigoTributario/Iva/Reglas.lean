import CodigoTributario.Auditoria.Logica
import CodigoTributario.Auditoria.Tramos

namespace CodigoTributario

open Auditoria

/-- El débito, la retención y los anticipos son efectos distintos sobre la operación. -/
inductive ConceptoIva where
  | debito | retencionCompra | retencionJudicial | percepcionVenta | percepcionTarjeta
  deriving DecidableEq, Repr

structure TasaIva where
  fuente : ClausulaId
  concepto : ConceptoIva
  supuesto : Condicion
  puntosBase : Nat
  minimoCentavos : Nat := 0
  deriving Repr

def TasaIva.tramo (tasa : TasaIva) : TramoAfin :=
  ⟨tasa.minimoCentavos, none, ⟨tasa.puntosBase, 0⟩⟩

/-- Base neta expresada en centavos de dólar. La cuota se devuelve en dólares exactos. -/
def TasaIva.cuota (tasa : TasaIva) (hechos : String → Option Bool) (base : Nat) : Option Rat :=
  if tasa.supuesto.evaluar hechos == some true && decide (tasa.tramo.admite base) then
    some (Rat.normalize (tasa.tramo.formula.evaluar base) 1000000)
  else none

private def exportacion : Condicion := .hecho "exportación calificada conforme al art. 74 IVA"
private def proveedorInscrito : Condicion := .hecho "proveedor inscrito en IVA"

private def exencionesIva : List (ClausulaId × Condicion) := [
  (⟨iva "45", 9⟩, Condicion.salvo
    ["importación de maquinaria inscrita y destinada al activo fijo elegible"]
    ["cesó la exención de maquinaria conforme al art. 167-A IVA"]),
  (⟨iva "46", 2⟩, .hecho "servicio de salud de institución exenta"),
  (⟨iva "46", 3⟩, .hecho "arrendamiento de inmueble destinado a vivienda"),
  (⟨iva "46", 4⟩, .hecho "servicio en relación de dependencia o empleo público"),
  (⟨iva "46", 6⟩, .hecho "enseñanza prestada por institución autorizada"),
  (⟨iva "46", 8⟩, .hecho "interés de operación financiera exenta del art. 46(f) IVA")
]

private def deudaJudicial : Condicion := .hecho "interés liquidado en juicio ejecutivo comprendido en CT 162-B"

/-- Los agentes de los supuestos ordinarios de los arts. 162 y 163 usan base sin IVA.
El supuesto especial del art. 162(7) se modela a partir de US$100, donde el alcance
del umbral del inciso segundo sobre la regla especial no cambia el cálculo. -/
def tasasIva : List TasaIva := [
  ⟨⟨iva "54", 1⟩, .debito,
    .y (.hecho "operación en principio sujeta a IVA")
      (.no (.o exportacion (Condicion.algunaCondicion (exencionesIva.map Prod.snd)))), 1300, 0⟩,
  ⟨⟨iva "75", 1⟩, .debito, exportacion, 0, 0⟩,
  ⟨⟨ct "162", 1⟩, .retencionCompra, .y proveedorInscrito
    (Condicion.todas ["adquirente gran contribuyente", "proveedor contribuyente de categoría distinta a grande",
      "adquisición gravada comprendida en CT 162 inciso primero"]), 100, 10000⟩,
  ⟨⟨ct "162", 7⟩, .retencionCompra, .y (.no proveedorInscrito)
    (Condicion.todas ["adquirente gran o mediano contribuyente", "proveedor persona natural",
      "adquisición comprendida en la lista de CT 162 inciso séptimo"]), 1300, 10000⟩,
  ⟨⟨ct "162-A", 1⟩, .percepcionTarjeta, .hecho "pago por tarjeta de operación gravada de afiliado", 200, 0⟩,
  ⟨⟨ct "162-B", 1⟩, .retencionJudicial,
    .y deudaJudicial (.hecho "acreedor persona natural"), 1300, 0⟩,
  ⟨⟨ct "162-B", 2⟩, .retencionJudicial, .y deudaJudicial
    (.y (.no (.hecho "acreedor persona natural"))
      (Condicion.salvo ["acreedor persona jurídica"] ["intereses exentos de IVA"])), 1300, 0⟩,
  ⟨⟨ct "163", 1⟩, .percepcionVenta, Condicion.todas ["tradente gran contribuyente",
    "transferencia de bien gravada para el activo realizable de contribuyente de categoría distinta a grande"], 100, 10000⟩
] ++ exencionesIva.map fun (fuente, exencion) => ⟨fuente, .debito, .y (.no exportacion) exencion, 0, 0⟩

private def reconocerCredito : Conducta := ⟨"Administración Tributaria", "reconocer el crédito fiscal de IVA de la adquisición"⟩
private def reconocerRetencion : Conducta := ⟨"Administración Tributaria", "reconocer el IVA retenido como crédito del agente en el período de emisión"⟩
private def emitirComprobante : Conducta := ⟨"proveedor contribuyente", "emitir comprobante de crédito fiscal para esta adquisición"⟩
private def retenerDieta : Conducta := ⟨"adquirente gran o mediano contribuyente", "retener IVA sobre esta dieta"⟩

private def documentosValidos : Condicion := Condicion.todas ["documento fiscal original válido",
  "operación existente y crédito registrado", "documento a nombre del adquirente que soportó el impuesto"]
private def creditableActividad : Condicion := Condicion.todas ["adquisición del tipo admitido en el art. 65 IVA",
  "adquisición indispensable para operaciones gravadas o de tasa cero"]
private def numeracionAutorizada : Condicion := .hecho "numeración autorizada de documento fiscal"
private def dietaLaboral : Condicion := .hecho "la dieta se paga por servicios regidos por la legislación laboral"

def normasConductaIva : List NormaConducta := [
  ⟨⟨iva "65", 8⟩, reconocerCredito, .obligatoria,
    .y documentosValidos (.y creditableActividad numeracionAutorizada)⟩,
  ⟨⟨iva "65", 6⟩, reconocerCredito, .prohibida, .no creditableActividad⟩,
  ⟨⟨iva "65-A", 1⟩, reconocerCredito, .prohibida, .no creditableActividad⟩,
  ⟨⟨iva "65-A", 19⟩, reconocerCredito, .prohibida, .no numeracionAutorizada⟩,
  ⟨⟨iva "65", 10⟩, reconocerRetencion, .obligatoria,
    Condicion.todas ["retención del CT 161 o 162 con su comprobante o mandamiento",
      "retención declarada y enterada íntegramente en el período de emisión", "retención registrada por separado"]⟩,
  ⟨⟨iva "65", 10⟩, reconocerRetencion, .prohibida,
    Condicion.salvo ["retención del CT 161 o 162 con su comprobante o mandamiento"]
      ["retención declarada y enterada íntegramente en el período de emisión"]⟩,
  ⟨⟨ct "107", 1⟩, emitirComprobante, .obligatoria,
    .y (.hecho "operación entre contribuyentes de IVA") creditableActividad⟩,
  ⟨⟨iva "65", 7⟩, emitirComprobante, .prohibida,
    .y (.hecho "operación entre contribuyentes de IVA") (.no creditableActividad)⟩,
  ⟨⟨ct "162", 7⟩, retenerDieta, .obligatoria,
    .y (.no proveedorInscrito) (Condicion.todas ["adquirente gran o mediano contribuyente",
      "beneficiario persona natural", "la lectura literal de CT 162 incluye esta dieta laboral"])⟩,
  ⟨⟨iva "17", 17⟩, retenerDieta, .prohibida,
    .y dietaLaboral (.hecho "la exclusión del hecho generador se aplica a la retención de esa dieta")⟩
]

/-- Art. 66. La base no sujeta se aporta tras excluir las partidas que la norma
ordena omitir. Todos los importes de entrada usan la misma unidad monetaria. -/
def creditoProporcionalIva (credito gravadas exentas noSujetasComputables : Nat) : Option Rat :=
  let total := gravadas + exentas + noSujetasComputables
  if positivo : total ≠ 0 then some (Rat.normalize (Int.ofNat (credito * gravadas)) total positivo)
  else none

/-- Art. 77(c). Cuantía máxima por proporcionalidad y tope del 13% para un exportador
mixto. Los datos presuponen un remanente y exportaciones elegibles en el período. -/
def reintegroExportadorMixtoIva (remanente exportaciones ventasGravadas : Nat) : Option Rat :=
  if positivo : ventasGravadas ≠ 0 then
    if exportaciones ≤ ventasGravadas then
      let proporcion := Rat.normalize (Int.ofNat (remanente * exportaciones)) ventasGravadas positivo
      let tope := Rat.normalize (Int.ofNat (13 * exportaciones)) 100
      some (min proporcion tope)
    else none
  else none

end CodigoTributario
