import Std.Time

/-! Efectos de tres decretos concretos. El catálogo no consolida leyes completas.
Véase fuentes/reformas-2011-2013.md para los incisos, el cómputo y los límites. -/
namespace CodigoTributario.Reformas

open Std.Time

structure Publicacion where
  decreto : Nat
  diario : Nat
  tomo : Nat
  fecha : PlainDate
  url : String

def renta957 : Publicacion := ⟨957, 235, 393, date("2011-12-15"),
  "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9371A.HTML?embedded=true"⟩
def codigo958 : Publicacion := ⟨958, 235, 393, date("2011-12-15"),
  "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/93722.HTML?embedded=true"⟩
def iva498 : Publicacion := ⟨498, 195, 401, date("2013-10-21"),
  "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1992/07/A2EFA.HTML"⟩

def corte := date("2013-10-31")

/-- Estado del efecto del decreto seleccionado, nunca de toda la ley.
Se distingue la vacancia del decreto de la ausencia de cobertura posterior. -/
inductive Estado where
  | anterior | aplicable | incierto
  deriving DecidableEq, Repr

private def alDia (hecho inicio : PlainDate) : Estado :=
  if hecho.toEpochDay.toInt > corte.toEpochDay.toInt then .incierto
  else if hecho.toEpochDay.toInt < inicio.toEpochDay.toInt then .anterior
  else .aplicable

/-- D.L. 957, arts. 10(a), 11(a) y 12. Se consulta el ejercicio y la fecha de análisis
por separado: una liquidación tardía de 2011 no traslada ese ejercicio a 2012. -/
def derogacionIncisoSegundo35 (ejercicio : Nat) (al : PlainDate) : Estado :=
  match alDia al date("2012-01-01") with
  | .aplicable => if ejercicio > al.year.toInt.toNat then .incierto
                  else if ejercicio < 2012 then .anterior else .aplicable
  | otro => otro

/-- D.L. 958, art. 1, CT 151 inc. 3. Solo para ingresos sujetos a la tasa general.
La fecha pertenece al período de devengo, no al día de presentar el formulario.
El importe exacto conserva la unidad de la base antes de cualquier redondeo. -/
def anticipoGeneral958 (periodo : PlainDate) (ingresoBruto : Nat) : Option Rat :=
  if alDia periodo date("2012-01-01") == .aplicable then
    some (Rat.normalize (Int.ofNat (175 * ingresoBruto)) 10000)
  else none

/-- D.L. 498, art. 2: ocho días después de la publicación. El día limítrofe se
reserva como incierto hasta documentar el criterio de cómputo salvadoreño. -/
def estado498 (transferencia : PlainDate) : Estado :=
  if transferencia == date("2013-10-29") then .incierto
  else alDia transferencia date("2013-10-30")

/-- Solo la primera transferencia del importador al transportista prevista en el
art. 45(i). Los hechos se aportan ya comprobados. La reventa es otro hecho. -/
def exencionTransferencia498 (fecha : PlainDate) (vendeImportador
    adquirenteTransportista vehiculoComprendido destinoPublico cumpleReglamento : Bool) :
    Option Bool :=
  if estado498 fecha == .aplicable then
    some (vendeImportador && adquirenteTransportista && vehiculoComprendido &&
      destinoPublico && cumpleReglamento)
  else none

/-- Si se reconoce el beneficio, la transferencia ocurrió en el intervalo revisado
y reunió todos los requisitos formalizados de la primera venta. -/
theorem requisitosTransferencia498 {fecha : PlainDate} {i t v d r : Bool}
    (h : exencionTransferencia498 fecha i t v d r = some true) :
    estado498 fecha = .aplicable ∧ i = true ∧ t = true ∧ v = true ∧
      d = true ∧ r = true := by
  unfold exencionTransferencia498 at h
  split at h
  · rename_i estado
    simp_all [Bool.and_eq_true, and_assoc]
  · contradiction

end CodigoTributario.Reformas
