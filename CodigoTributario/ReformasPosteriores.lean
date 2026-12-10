import CodigoTributario.Reformas

/-! Ventanas documentales próximas a la publicación de cada decreto.
Las consultas evalúan únicamente la consecuencia indicada, bajo hechos acreditados. -/
namespace CodigoTributario.Reformas

open Std.Time

def iva71 : Publicacion := ⟨71, 146, 408, date("2015-08-14"),
  "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1992/07/B1A5B.HTML"⟩
def codigo487 : Publicacion := ⟨487, 175, 436, date("2022-09-20"),
  "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/F301E.HTML?embedded=true"⟩
def renta969 : Publicacion := ⟨969, 52, 442, date("2024-03-14"),
  "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/100667.HTML"⟩
def codigo94 : Publicacion := ⟨94, 178, 444, date("2024-09-19"),
  "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/104934.HTML?embedded=true"⟩

/-- Las cláusulas de vigencia disponen ocho días después de publicar.
El octavo día se reserva hasta verificar el criterio de cómputo. El corte
es documental y no es una fecha de derogación. -/
private def dentroDeVentana (ley : Publicacion) (corte hecho : PlainDate) : Bool :=
  let dia := hecho.toEpochDay.toInt
  ley.fecha.toEpochDay.toInt + 8 < dia && dia ≤ corte.toEpochDay.toInt

inductive DestinoCredito where
  | periodoSiguiente | ivaRetenido | ivaPercibido | ivaImportacionBienes
  | otroImpuestoDirecto | obligacionFiscal
  deriving DecidableEq, Repr

/-- IVA 76 inc. 2: importe disponible por la vía elegida, antes de imputación.
Se presuponen crédito elegible de exportación y débito del mismo período.
La acreditación requiere solicitud; el arrastre puede elegirse sin ella. -/
def creditoDisponible71 (fecha : PlainDate) (credito debito : Nat)
    (destino : DestinoCredito) (solicitud : Bool) : Option Nat :=
  if dentroDeVentana iva71 date("2015-08-31") fecha then
    some (if destino == .periodoSiguiente || solicitud then credito - debito else 0)
  else none

/-- CT 119-B y 119-D: carácter de DTE. El sello acredita recepción del documento.
La validez sustantiva de la operación y la entrega son cuestiones distintas. -/
def documentoTributario487 (fecha : PlainDate) (generado firmado transmitido sellado : Bool) :
    Option Bool :=
  if dentroDeVentana codigo487 date("2022-10-31") fecha then
    some (generado && firmado && transmitido && sellado)
  else none

/-- D.L. 487 art. 13: uso del inventario de documentos físicos existente a la
entrada en vigor. La resolución que informa la obligación y el agotamiento
son causas independientes de terminación del permiso transitorio. -/
def usoExistencias487 (fecha : PlainDate) (quedanDocumentos resolucionEmitida : Bool) :
    Option Bool :=
  if dentroDeVentana codigo487 date("2022-10-31") fecha then
    some (quedanDocumentos && !resolucionEmitida)
  else none

inductive FuenteValor where
  | exterior | nacional | sinDeterminar
  deriving DecidableEq, Repr

structure Efectos969 where
  excluidoPorNumeral4 : Bool
  exceptuadoDeProrrata28 : Bool
  deriving DecidableEq, Repr

/-- LISR 3 núm. 4, ambos incisos: valor nominalmente obtenido o percibido
por un sujeto comprendido. La fuente se califica antes de la consulta.
El segundo resultado presupone que el único concepto candidato a la excepción
es el valor consultado y que las rentas gravadas corresponden al mismo sujeto. -/
def efectosRenta969 (fecha : PlainDate) (fuente : FuenteValor) (otrasRentasGravadas : Bool) :
    Option Efectos969 :=
  if dentroDeVentana renta969 date("2024-03-31") fecha then
    match fuente with
    | .exterior => some ⟨true, otrasRentasGravadas⟩
    | .nacional => some ⟨false, false⟩
    | .sinDeterminar => none
  else none

inductive ExigenciaNombre where
  | exigir | noExigir | incierta
  deriving DecidableEq, Repr

/-- CT 114(b)(7) y 119-G(b)(VII): nombre del comprador persona natural
nacional. Se consultan sólo los supuestos inequívocos del texto dispositivo.
El caso exactamente igual al umbral se deja abierto, incluso para deducción. -/
def nombreComprador94 (fecha : PlainDate) (centavos : Nat) (paraDeduccion : Bool) :
    ExigenciaNombre :=
  if !dentroDeVentana codigo94 date("2024-09-30") fecha || centavos == 2500000 then .incierta
  else if centavos > 2500000 || paraDeduccion then .exigir else .noExigir

/-- CT 239(j) y 239-A(k). Importe por documento una vez acreditada la
infracción; el salario mensual del comercio se aporta en la misma unidad.
Se conserva la fracción exacta antes de cualquier redondeo. -/
def multaIdentificacion94 (fecha : PlainDate) (operacion salarioComercio : Nat) : Option Rat :=
  if dentroDeVentana codigo94 date("2024-09-30") fecha then
    some (max (Rat.normalize (Int.ofNat (3 * operacion)) 10) (2 * (salarioComercio : Rat)))
  else none

def codigo544 : Publicacion := ⟨544, 66, 451, date("2026-04-13"),
  "https://www.asamblea.gob.sv/sites/default/files/documents/decretos/D1BD5C47-1053-4259-B779-B34352F3C58C.pdf"⟩

/-- CT 158 inc. 4, primera oración. El pago o abono se presupone realizado
a una de las clases de sujetos enumeradas. Un resultado negativo sólo excluye
este supuesto especial; no determina por sí mismo la retención aplicable. -/
def exclusionBursatil544 (fecha : PlainDate) (noDomiciliado rendimientoOTransaccionComprendida
    mercadoSalvadoreno viaBolsa : Bool) : Option Bool :=
  if dentroDeVentana codigo544 date("2026-04-30") fecha then
    some (noDomiciliado && rendimientoOTransaccionComprendida && mercadoSalvadoreno && viaBolsa)
  else none

theorem selloNecesario487 {fecha : PlainDate} {g f t s : Bool}
    (h : documentoTributario487 fecha g f t s = some true) : s = true := by
  unfold documentoTributario487 at h
  split at h <;> simp_all

end CodigoTributario.Reformas
