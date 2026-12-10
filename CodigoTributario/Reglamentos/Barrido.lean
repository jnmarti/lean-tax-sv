import CodigoTributario.Reglamentos.RentaIva

namespace CodigoTributario.Reglamentos.Barrido
open Lean RentaIva

/-- RIR 12 vs LISR 24: ventas ordinarias de una sociedad que usa acumulación.
El importe pendiente representa la parte proporcional de la utilidad,
no del precio bruto. No se presume otra autorización legal de diferimiento. -/
def utilidadLey (devengada : Nat) : Nat := devengada

def utilidadReg (devengada pendiente meses : Nat) : Nat :=
  if meses > 24 then devengada - pendiente else devengada

theorem diferencia_diferimiento : utilidadLey 900 = 900 ∧ utilidadReg 900 600 36 = 300 := by decide
example : utilidadLey 900 = utilidadReg 900 600 24 := by decide
example : utilidadLey 900 = utilidadReg 900 0 36 := by decide

/-- RIVA 9 establece dos condiciones necesarias, no suficientes. LIVA 28
agrega excepciones. Comprende sujetos ya operando, un único local, cifras
en colones y los doce meses anteriores. -/
def umbrales (ventas activo : Nat) : Bool := decide (ventas < 50000 ∧ activo < 20000)

def excluidoLey (ventas activo : Nat) (sociedad importador : Bool) : Bool :=
  umbrales ventas activo && !sociedad && !importador

theorem excluido_implica_umbrales (ventas activo : Nat) (s i : Bool) :
    excluidoLey ventas activo s i = true → umbrales ventas activo = true := by
  unfold excluidoLey
  cases h : umbrales ventas activo <;> simp [h]

example : excluidoLey 49999 19999 false false = true := by decide
example : excluidoLey 50000 19999 false false = false := by decide
example : excluidoLey 49000 19000 true false = false := by decide
example : excluidoLey 49000 19000 false true = false := by decide

def hallazgos : List Json :=
  if estadoLista .renta "12" == .noEnumerado && utilidadLey 900 != utilidadReg 900 600 36 then [
    fila "RIR12" "Diferimiento de utilidades por ventas a plazos"
    "Reglamento de Renta, art. 12 · Ley de Renta, art. 24"
    "En una sociedad que usa acumulación, una venta ordinaria a crédito de 36 meses genera utilidad devengada de 900, de la cual 600 corresponde proporcionalmente a cuotas pendientes. La regla general legal reconoce 900 en el ejercicio; la opción reglamentaria permite diferir 600 y reconocer 300. La comparación supone que no hay otra autorización legal especial para diferir: debe verificarse si existe antes de concluir una incompatibilidad. No se trata de una ganancia de capital."
    "Posible contradicción" [fuenteRenta,fuenteRepo ++ "ley-impuesto-renta-oea.txt#L747-L751"]
  ] else []

example : hallazgos.length = 1 := by native_decide

end CodigoTributario.Reglamentos.Barrido
