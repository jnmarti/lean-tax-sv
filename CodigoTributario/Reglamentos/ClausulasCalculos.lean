import CodigoTributario.Reglamentos.ClausulasRentaIva
import CodigoTributario.Reglamentos.Cuantias

namespace CodigoTributario.Reglamentos.ClausulasCalculos
open Lean

/-! Fórmulas históricas restringidas a los supuestos explícitos de cada
disposición. Valores exactos; no se presupone redondeo monetario. -/

-- RIR 13: valor del bien recobrado menos cuotas insolutas y rescates pagados.
def recobro (valor cuotas rescates : Int) : Int := valor - (cuotas + rescates)
theorem recobro_equilibrio (cuotas rescates : Int) :
    recobro (cuotas + rescates) cuotas rescates = 0 := by simp [recobro]
example : recobro 800 600 300 = -100 := by native_decide
example : recobro 1000 600 300 = 100 := by native_decide

-- RIR 25: caso anual con pago al menos igual al interés y reintegro no
-- mayor al saldo. Fuera de dicho dominio no se inventa una regla.
structure Vitalicia where
  ingreso : Rat
  reintegro : Rat
  saldo : Rat
  deriving DecidableEq, Repr

def vitalicia (saldo tasa pago : Rat) : Option Vitalicia :=
  if saldo < 0 || tasa < 0 || pago < 0 then none
  else if saldo == 0 then some ⟨pago,0,0⟩
  else
    let interes := saldo * tasa
    let reintegro := pago - interes
    if reintegro < 0 || reintegro > saldo then none
    else some ⟨interes,reintegro,saldo - reintegro⟩

example : vitalicia 1000 (1/10) 300 = some ⟨100,200,800⟩ := by native_decide
example : vitalicia 800 (1/10) 300 = some ⟨80,220,580⟩ := by native_decide
example : vitalicia 0 (1/10) 300 = some ⟨300,0,0⟩ := by native_decide
example : vitalicia 1000 (1/10) 50 = none := by native_decide

-- RIR 27: proporción de obra ejecutada, con dominio [0,1].
def parteObra (total proporcion : Rat) : Option Rat :=
  if proporcion < 0 || proporcion > 1 then none else some (total * proporcion)
example : parteObra 1200 (1/4) = some 300 := by native_decide
example : parteObra 800 (1/4) = some 200 := by native_decide
example : parteObra 1200 0 = some 0 := by native_decide
example : parteObra 1200 (5/4) = none := by native_decide

-- RIR 33 y 34. Las partidas admisibles deben identificarse antes de
-- entrar a estas funciones; no se deduce todo gasto de una aseguradora.
def rentaSeguros (ingresos reservaInicial reservaFinal : Int) (pagosAdmitidos : List Int) : Int :=
  ingresos + reservaInicial - reservaFinal - pagosAdmitidos.sum
def rentaExportacion (precioMayorista : Int) (costosNecesarios : List Int) : Int :=
  precioMayorista - costosNecesarios.sum
example : rentaSeguros 1500 300 400 [200,100,150] = 950 := by native_decide
example : rentaExportacion 1000 [400,100,50,30] = 420 := by native_decide

-- RIVA 18: tipo de cambio de aceptación del documento (moneda nacional
-- por unidad de moneda extranjera). La fecha y la tasa son datos.
def convertirImportacion (valor tipoCambio : Rat) : Option Rat :=
  if valor < 0 || tipoCambio ≤ 0 then none else some (valor * tipoCambio)
example : convertirImportacion 100 (35/4) = some 875 := by native_decide
example : convertirImportacion 100 0 = none := by native_decide

-- RIVA 24/LIVA 67: excedente no consumido por débito del período.
def remanente (credito debito : Nat) : Nat := credito - debito
theorem remanente_nulo_si_debito_cubre (credito debito : Nat)
    (h : credito ≤ debito) : remanente credito debito = 0 := Nat.sub_eq_zero_of_le h
example : remanente 150 100 = 50 := by native_decide
example : remanente 100 150 = 0 := by native_decide

-- RIVA 50: transición de 1992 (no se extiende a ejercicios posteriores).
def cuotaInventario (credito : Rat) : Rat := credito / 12
def noUsadoInventario (credito debitoDisponible : Rat) : Rat :=
  max 0 (cuotaInventario credito - debitoDisponible)
example : cuotaInventario 120 = 10 := by native_decide
example : noUsadoInventario 120 6 = 4 := by native_decide
example : noUsadoInventario 120 10 = 0 := by native_decide

-- RAC 136/CT 238(b): solo impuesto pendiente después de retenciones y
-- anticipos efectivamente enterados; la sanción sin impuesto a pagar
-- permanece separada. Meses se clasifican antes del cálculo.
def baseExtemporanea (impuesto retencionEnterada anticipoIngresado : Nat) : Nat :=
  impuesto - retencionEnterada - anticipoIngresado
def tasaExtemporanea (mesesRedondeadosArriba : Nat) : Nat :=
  if mesesRedondeadosArriba == 0 then 0 else min 20 (5 * mesesRedondeadosArriba)
def multaExtemporanea (base meses : Nat) (salarioMinimo : Rat) : Rat :=
  if meses == 0 then 0 else if base == 0 then salarioMinimo
  else Rat.normalize (Int.ofNat (base * tasaExtemporanea meses)) 100 (by decide)
example : baseExtemporanea 1000 200 300 = 500 := by native_decide
example : multaExtemporanea (baseExtemporanea 1000 200 300) 1 200 = 25 := by native_decide
example : multaExtemporanea 0 1 200 = 200 := by native_decide
example : multaExtemporanea 500 5 200 = 100 := by native_decide

end CodigoTributario.Reglamentos.ClausulasCalculos
