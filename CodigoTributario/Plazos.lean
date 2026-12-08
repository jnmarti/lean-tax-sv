import Std.Time

/-! # Cómputo de plazos

Texto de referencia: Decreto Legislativo n.º 230, Código Tributario de El Salvador,
compilación histórica remitida a la OEA con reformas recogidas hasta diciembre de 2009.
Véanse los artículos 10 y 106 en `fuentes/codigo-tributario-oea.txt`, páginas 6 y 36 del PDF.
-/

namespace CodigoTributario

open Std.Time

/-- Cobertura inclusiva de las fechas cuya condición hábil está determinada.
`esHabil` incorpora los días inhábiles y de asueto aplicables al procedimiento. -/
structure Calendario where
  desde : PlainDate
  hasta : PlainDate
  esHabil : PlainDate → Bool

private def buscarHabil (calendario : Calendario) (dia : Day.Offset)
    (habilesPrevios : Nat) : Nat → Option PlainDate
  | 0 => none
  | porRevisar + 1 =>
    let fecha := PlainDate.ofEpochDay dia
    if calendario.esHabil fecha then
      match habilesPrevios with
      | 0 => some fecha
      | n + 1 => buscarHabil calendario (dia + 1) n porRevisar
    else
      buscarHabil calendario (dia + 1) habilesPrevios porRevisar

private def buscarDesde (calendario : Calendario) (inicio : Day.Offset)
    (habilesPrevios : Nat) : Option PlainDate :=
  if inicio.toInt < calendario.desde.toEpochDay.toInt then
    none
  else
    let porRevisar := (calendario.hasta.toEpochDay.toInt - inicio.toInt + 1).toNat
    buscarHabil calendario inicio habilesPrevios porRevisar

private def contarHabiles (calendario : Calendario) (inicio : Day.Offset) :
    Nat → Option PlainDate
  | 0 => none
  | diasPrevios + 1 => buscarDesde calendario inicio diasPrevios

/-- Cuenta días hábiles con inclusión de la fecha indicada si ella es hábil. -/
def vencimientoDiasHabilesDesde (calendario : Calendario) (inicio : PlainDate) (dias : Nat) :
    Option PlainDate :=
  contarHabiles calendario inicio.toEpochDay dias

/-- Art. 10(a). Cuenta desde el día siguiente a la notificación del acto administrativo.
`none` indica un plazo de cero días o cobertura insuficiente del calendario. -/
def vencimientoDiasHabiles (calendario : Calendario) (notificacion : PlainDate) (dias : Nat) :
    Option PlainDate :=
  contarHabiles calendario (notificacion.toEpochDay + 1) dias

/-- Art. 10(b). Fecha equivalente en el mes de vencimiento, con ajuste al último día
si ese mes carece del día equivalente. El mes de destino se calcula desde la fecha inicial. -/
def vencimientoMeses (inicio : PlainDate) (meses : Nat) : PlainDate :=
  inicio.addMonthsClip (Month.Offset.ofNat meses)

/-- Art. 10(b). Fecha equivalente en el año de vencimiento, con el mismo ajuste. -/
def vencimientoAnios (inicio : PlainDate) (anios : Nat) : PlainDate :=
  inicio.addYearsClip (Year.Offset.ofNat anios)

/-- Art. 10(b). Criterio de fracción de mes tras `mesesCompletos` meses transcurridos.
Se usa el aniversario mensual ajustado para definir cada límite. -/
abbrev esFraccionDeMes (inicio fin : PlainDate) (mesesCompletos : Nat) : Prop :=
  (vencimientoMeses inicio mesesCompletos).toEpochDay.toInt < fin.toEpochDay.toInt ∧
    fin.toEpochDay.toInt < (vencimientoMeses inicio (mesesCompletos + 1)).toEpochDay.toInt

/-- Art. 10, inciso primero. Para un plazo de procedimiento al que corresponda la
prórroga, devuelve el vencimiento nominal si es hábil, o el primer día hábil siguiente.
`none` indica cobertura insuficiente del calendario. -/
def vencimientoProcedimental (calendario : Calendario) (nominal : PlainDate) :
    Option PlainDate :=
  buscarDesde calendario nominal.toEpochDay 0

/-- Art. 106, inciso primero. Plazo de diez días hábiles ante un emplazamiento válido
por declaraciones omitidas, a partir del día siguiente a la notificación. -/
def vencimientoEmplazamiento106 (calendario : Calendario) (notificacion : PlainDate) :
    Option PlainDate :=
  vencimientoDiasHabiles calendario notificacion 10

/-- Art. 84. Vencimiento nominal de diez años para la obligación sustantiva o multa
aislada, a partir del día siguiente al vencimiento aplicable del pago. El cálculo
presupone que el art. 84 aplica y que el cómputo no ha sido alterado por otros hechos. -/
def vencimientoPrescripcion84 (vencimientoPago : PlainDate) : PlainDate :=
  vencimientoAnios (vencimientoPago.addDays 1) 10

/-- Art. 134, inciso primero. Fecha nominal de presentación del dictamen ordinario. -/
def vencimientoOrdinarioDictamen134 (anioDictaminado : Year.Offset) : PlainDate :=
  PlainDate.ofYearMonthDayClip (anioDictaminado + 1) 5 31

/-- Art. 152. Décimo día hábil posterior al mes liquidado. Cualquier fecha civil
del mes identifica el mismo período. -/
def vencimientoPagoACuenta152 (calendario : Calendario) (mesLiquidado : PlainDate) :
    Option PlainDate :=
  let finDeMes := mesLiquidado.withDaysClip 31
  vencimientoDiasHabiles calendario finDeMes 10

/-- Art. 270, inciso primero. Plazo de Tesorería para iniciar el cobro de deuda firme. -/
def vencimientoInicioCobro270 (calendario : Calendario) (recepcion : PlainDate) :
    Option PlainDate :=
  vencimientoDiasHabiles calendario recepcion 30

/-- La presentación cumple el límite superior del plazo si ocurre a más tardar el día
calculado de vencimiento. La validez del emplazamiento, el pago y los demás requisitos
quedan fuera de esta verificación de fecha. -/
abbrev presentacionAMasTardar (presentacion vencimiento : PlainDate) : Prop :=
  presentacion.toEpochDay.toInt ≤ vencimiento.toEpochDay.toInt

/-- `some true` indica que la presentación cumple el límite de fecha del art. 106.
`none` indica que falta cobertura del calendario para determinar el vencimiento. -/
def evaluarPresentacion106 (calendario : Calendario) (notificacion presentacion : PlainDate) :
    Option Bool :=
  (vencimientoEmplazamiento106 calendario notificacion).map fun vencimiento =>
    decide (presentacionAMasTardar presentacion vencimiento)

theorem evaluarPresentacion106_correcta
    {calendario : Calendario} {notificacion presentacion vencimiento : PlainDate}
    (calculado : vencimientoEmplazamiento106 calendario notificacion = some vencimiento) :
    evaluarPresentacion106 calendario notificacion presentacion = some true ↔
      presentacionAMasTardar presentacion vencimiento := by
  simp [evaluarPresentacion106, calculado]

theorem presentacionEnVencimiento (vencimiento : PlainDate) :
    presentacionAMasTardar vencimiento vencimiento :=
  Int.le_refl _

theorem presentacionPosterior {presentacion vencimiento : PlainDate}
    (posterior : vencimiento.toEpochDay.toInt < presentacion.toEpochDay.toInt) :
    ¬ presentacionAMasTardar presentacion vencimiento :=
  Int.not_le.mpr posterior

end CodigoTributario
