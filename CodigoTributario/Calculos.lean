import CodigoTributario.Plazos

/-! # Cuantías de multas

Los argumentos monetarios de una función usan la misma unidad y moneda. El resultado es
racional exacto en esa unidad, previo a cualquier redondeo, atenuación o agravación posterior.
Las funciones presuponen que se ha determinado el supuesto y el artículo aplicables.
-/

namespace CodigoTributario

open Std.Time

private def porcentaje (monto tasa : Nat) : Rat :=
  Rat.normalize (Int.ofNat (monto * tasa)) 100

private def porcentajeConMinimo (monto tasa minimo : Nat) : Rat :=
  Rat.normalize (Int.ofNat (max (monto * tasa) (minimo * 100))) 100

/-- Art. 238(a). Multa base por omitir la declaración. -/
def multaOmitirDeclaracion238 (impuestoDeterminado salarioMinimo : Nat) : Rat :=
  porcentajeConMinimo impuestoDeterminado 40 salarioMinimo

/-- Art. 238(b). Multa base por declaración extemporánea. El vencimiento suministrado
es el aplicable al caso. Los tramos usan meses de calendario según el art. 10(b). -/
def multaDeclaracionTardia238 (vencimiento presentacion : PlainDate)
    (impuestoAPagar salarioMinimo : Nat) : Option Rat :=
  let fecha := presentacion.toEpochDay.toInt
  if fecha ≤ vencimiento.toEpochDay.toInt then none
  else if impuestoAPagar == 0 then some (salarioMinimo : Rat)
  else
    let hastaMes (meses : Nat) := fecha ≤ (vencimientoMeses vencimiento meses).toEpochDay.toInt
    let tasa := if hastaMes 1 then 5 else if hastaMes 2 then 10 else if hastaMes 3 then 15 else 20
    some (porcentaje impuestoAPagar tasa)

/-- Art. 238(c). Multa base por declarar incorrectamente. -/
def multaDeclaracionIncorrecta238 (impuestoImpago salarioMinimo : Nat) : Rat :=
  porcentajeConMinimo impuestoImpago 20 salarioMinimo

inductive IncumplimientoRetencion246 where
  | sinEntero | sinRetencionOPercepcion | enteroTardio | enteroInsuficiente
  deriving DecidableEq, Repr

/-- Art. 246(a–d). `monto` es la base del literal, en céntimos de colón. -/
def multaRetencion246 (incumplimiento : IncumplimientoRetencion246) (monto : Nat) : Rat :=
  let tasa := match incumplimiento with
    | .sinEntero => 100
    | .sinRetencionOPercepcion => 75
    | .enteroTardio => 50
    | .enteroInsuficiente => 30
  porcentajeConMinimo monto tasa 98000

inductive IncumplimientoAnticipo247 where
  | sinEntero | enteroTardio | enteroInsuficiente | sinDeclaracion
  deriving DecidableEq, Repr

/-- Art. 247(a–d). `monto` es la base del literal, en céntimos de colón. -/
def multaAnticipo247 (incumplimiento : IncumplimientoAnticipo247) (monto : Nat) : Rat :=
  let tasa := match incumplimiento with
    | .sinEntero => 75
    | .enteroTardio => 50
    | .enteroInsuficiente => 30
    | .sinDeclaracion => 50
  porcentajeConMinimo monto tasa 98000

/-- Art. 262-A. Ajuste por cumplimiento tardío cubierto por el artículo. El llamante
aporta los días de retardo contados según el plazo legal. `none` indica que no hay retardo. -/
def multaCumplimientoTardio262A (dias multaBase salarioMinimo : Nat) : Option Rat :=
  if dias == 0 then none
  else
    let tasa := if dias ≤ 10 then 35 else if dias ≤ 20 then 50 else if dias ≤ 30 then 75 else 100
    some (porcentajeConMinimo multaBase tasa (3 * salarioMinimo))

end CodigoTributario
