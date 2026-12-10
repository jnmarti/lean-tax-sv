import CodigoTributario.Reglamentos.RentaIva

namespace CodigoTributario.Reglamentos.Cuantias
open Lean Investigacion RentaIva

/-- Art. 31.2: saldo de ingreso previamente gravado, deuda incobrable,
todos los requisitos satisfechos y sin exclusiones. La interpretación
del art. 38 como límite porcentual sobre dicho saldo es explícita. -/
def deudaLey (saldo : Nat) : Rat := Rat.normalize (Int.ofNat saldo) 1 (by decide)

def deudaRegLectura (saldo tasa : Nat) : Rat :=
  Rat.normalize (Int.ofNat (saldo * tasa)) 100 (by decide)

theorem diferencia_deuda_incobrable :
    deudaLey 100 = 100 ∧ deudaRegLectura 100 10 = 10 := by decide
example : deudaLey 100 = deudaRegLectura 100 100 := by decide

/-- Art. 48(b): solo se incorpora el residual si la venta se realiza.
Art. 17: lectura autónoma de causación por el residual pactado.
Las rentas ya devengadas se mantienen iguales en ambas lecturas. -/
def baseLey (rentas residual : Nat) (venta : Bool) : Nat :=
  rentas + if venta then residual else 0

def baseRegLectura (rentas residual : Nat) : Nat := rentas + residual

def ivaBase (base : Nat) : Rat := Rat.normalize (Int.ofNat (13 * base)) 100 (by decide)

theorem base_coincide_si_venta (rentas residual : Nat) :
    baseLey rentas residual true = baseRegLectura rentas residual := rfl

theorem diferencia_residual :
    ivaBase (baseLey 1000 500 false) = 130 ∧
    ivaBase (baseRegLectura 1000 500) = 195 := by decide

inductive Hecho where
  | noDomiciliado | retencionDefinitiva20 | sinRepresentante | conRepresentante
  | sinDeclarar | dispensadoLey | incumpleReg | puedeDeclararLey
  deriving DecidableEq, Hashable, Repr

open Hecho

/-- La retención del 20% cubre toda la renta pertinente y no hay otros
supuestos que obliguen a declarar. CT 158 permite declarar voluntariamente
si existe representante; esto no convierte la opción en obligación. -/
def reglas : List (Implicacion Hecho) := [
  ⟨⟨lisr "53", 1⟩, [noDomiciliado, retencionDefinitiva20, sinRepresentante, sinDeclarar], dispensadoLey⟩,
  ⟨⟨⟨117,"103"⟩,1⟩, [noDomiciliado, retencionDefinitiva20, sinDeclarar], incumpleReg⟩,
  ⟨⟨ct "158", 13⟩, [noDomiciliado, retencionDefinitiva20, conRepresentante], puedeDeclararLey⟩
]

def buscarRetencion := buscarParSimbolico reglas
  [noDomiciliado, retencionDefinitiva20, sinRepresentante, sinDeclarar]
  [[sinRepresentante, conRepresentante]] dispensadoLey incumpleReg

theorem testigo_retencion_definitiva : buscarRetencion.isSome = true := by native_decide
example : (buscarParSimbolico reglas
  [noDomiciliado, sinRepresentante, sinDeclarar] [] dispensadoLey incumpleReg).isNone = true := by native_decide
example : (buscarParSimbolico reglas
  [noDomiciliado, retencionDefinitiva20, conRepresentante, sinDeclarar]
  [[sinRepresentante, conRepresentante]] puedeDeclararLey incumpleReg).isSome = true := by native_decide

def hallazgos : List Json :=
  (if estadoLista .renta "38" == .noEnumerado && deudaLey 100 != deudaRegLectura 100 10 then [
    fila "RIR38" "Límite reglamentario de la deducción de deuda incobrable"
    "Reglamento de Renta, art. 38 · Ley de Renta, art. 31 numeral 2"
    "Si quedan 100 de intereses por cobrar ya computados como renta gravada, con tasa pactada del 10%, y se satisfacen todos los requisitos de incobrabilidad, la ley permite deducir el saldo elegible. Si el límite porcentual del reglamento se interpreta sobre ese mismo saldo, solo permite 10. El reglamento no precisa la base de su porcentaje; el resultado es condicional a esa interpretación, no una liquidación definitiva."
    "Posible contradicción" [fuenteRenta,fuenteRepo ++ "ley-impuesto-renta-oea.txt#L1549-L1574"]] else []) ++
  (if estadoLista .iva "17" == .noEnumerado && ivaBase (baseLey 1000 500 false) != ivaBase (baseRegLectura 1000 500) then [
    fila "RIVA17" "IVA del valor residual cuando no se ejerce la opción de compra"
    "Reglamento de IVA, art. 17 · Ley de IVA, arts. 48 b y 54"
    "En un arrendamiento con opción de compra, rentas devengadas de 1000 y residual pactado de 500, sin compra ni pago del residual, la ley calcula 130 de IVA. Una lectura autónoma del reglamento que causa IVA por el residual pactado incluso sin venta calcula 195. Si la compra se ejerce, las dos bases coinciden. El reglamento puede interpretarse subordinado a la condición legal de venta efectiva."
    "Posible contradicción" [fuenteIva,fuenteRepo ++ "ley-iva-oea.txt#L1122-L1124",fuenteRepo ++ "ley-iva-oea.txt#L1253"]] else []) ++
  (if buscarRetencion.isSome then [
    fila "RAC103" "Retención definitiva frente a liquidación anual del no domiciliado"
    "Reglamento del Código Tributario, art. 103 · Código Tributario, art. 158 · Ley de Renta, art. 53"
    "Un no domiciliado sin representante local cuyas rentas están íntegramente sujetas a retención definitiva del 20% no está obligado por la ley de 2009 a declarar esas rentas. El reglamento describe la liquidación anual con costos, gastos y acreditamiento de la retención. Si se interpreta como obligación general, ambas reglas difieren. El art. 158 permite presentar declaración voluntaria a quienes tengan agente o representante en el país y establece otros supuestos de declaración cuando no se retuvo."
    "Posible contradicción" ["https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf#page=47",fuenteRepo ++ "codigo-tributario-oea.txt#L4469-L4474",fuenteRepo ++ "codigo-tributario-oea.txt#L4555-L4567",fuenteRepo ++ "ley-impuesto-renta-oea.txt#L1993-L2002"]] else [])

example : hallazgos.length = 3 := by native_decide

end CodigoTributario.Reglamentos.Cuantias
