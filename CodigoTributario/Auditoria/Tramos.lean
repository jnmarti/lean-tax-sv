import Std

namespace CodigoTributario.Auditoria

/-- La base se expresa en céntimos y el resultado en diezmilésimas de céntimo.
La pendiente se expresa en puntos básicos. -/
structure FormulaAfin where
  pendiente : Int
  constante : Int := 0
  deriving DecidableEq, Repr

def FormulaAfin.evaluar (formula : FormulaAfin) (base : Nat) : Int :=
  formula.pendiente * Int.ofNat base + formula.constante

/-- La cuantía es exacta, antes de redondeo. -/
def FormulaAfin.enColones (formula : FormulaAfin) (base : Nat) : Rat :=
  Rat.normalize (formula.evaluar base) 1000000

structure TramoAfin where
  desde : Nat
  hasta : Option Nat
  formula : FormulaAfin
  deriving DecidableEq, Repr

namespace TramoAfin

abbrev admite (tramo : TramoAfin) (base : Nat) : Prop :=
  tramo.desde ≤ base ∧ base ≤ tramo.hasta.getD base

abbrev difiere (primero segundo : TramoAfin) (base : Nat) : Prop :=
  primero.admite base ∧ segundo.admite base ∧ primero.formula.evaluar base ≠ segundo.formula.evaluar base

/-- Busca una diferencia en el primer punto común y su sucesor entero. Dos fórmulas
afines que coinciden en ambos puntos coinciden en todo el tramo. -/
def testigo (primero segundo : TramoAfin) : Option Nat :=
  let inicio := max primero.desde segundo.desde
  if primero.difiere segundo inicio then some inicio
  else if primero.difiere segundo (inicio + 1) then some (inicio + 1)
  else none

private theorem igualesEnSucesivos (primera segunda : FormulaAfin) (base : Nat)
    (inicio : primera.evaluar base = segunda.evaluar base)
    (siguiente : primera.evaluar (base + 1) = segunda.evaluar (base + 1)) :
    primera = segunda := by
  simp only [FormulaAfin.evaluar] at inicio siguiente
  have sucesor : Int.ofNat (base + 1) = Int.ofNat base + 1 := Int.natCast_add_one base
  rw [sucesor, Int.mul_add, Int.mul_add, Int.mul_one, Int.mul_one] at siguiente
  have pendiente : primera.pendiente = segunda.pendiente := by omega
  rw [pendiente] at inicio
  have constante := Int.add_left_cancel inicio
  cases primera
  cases segunda
  simp_all

private theorem admiteEntre {tramo : TramoAfin} {intermedio superior : Nat}
    (inferior : tramo.desde ≤ intermedio) (orden : intermedio ≤ superior)
    (admitido : tramo.admite superior) : tramo.admite intermedio := by
  refine ⟨inferior, ?_⟩
  cases h : tramo.hasta with
  | none => simp
  | some limite =>
    have limiteSuperior := admitido.2
    simp [h] at limiteSuperior ⊢
    omega

theorem testigo_valido {primero segundo : TramoAfin} {base : Nat}
    (encontrado : testigo primero segundo = some base) : primero.difiere segundo base := by
  simp only [testigo] at encontrado
  split at encontrado
  · cases encontrado
    assumption
  · split at encontrado
    · cases encontrado
      assumption
    · contradiction

/-- La búsqueda cubre todos los céntimos de la intersección, incluso sin tope superior. -/
theorem testigo_completo {primero segundo : TramoAfin} {base : Nat}
    (diferencia : primero.difiere segundo base) : (testigo primero segundo).isSome = true := by
  let inicio := max primero.desde segundo.desde
  have primeroInicio : primero.desde ≤ inicio := Nat.le_max_left _ _
  have segundoInicio : segundo.desde ≤ inicio := Nat.le_max_right _ _
  have inicioBase : inicio ≤ base := Nat.max_le.mpr ⟨diferencia.1.1, diferencia.2.1.1⟩
  change (if primero.difiere segundo inicio then some inicio
    else if primero.difiere segundo (inicio + 1) then some (inicio + 1) else none).isSome = true
  by_cases enInicio : primero.difiere segundo inicio
  · rw [ite_eq_left enInicio]
    rfl
  have inicioAdmitido := admiteEntre primeroInicio inicioBase diferencia.1
  have inicioAdmitidoSegundo := admiteEntre segundoInicio inicioBase diferencia.2.1
  have igualInicio : primero.formula.evaluar inicio = segundo.formula.evaluar inicio := by
    by_cases h : primero.formula.evaluar inicio = segundo.formula.evaluar inicio
    · exact h
    · exact (enInicio ⟨inicioAdmitido, inicioAdmitidoSegundo, h⟩).elim
  have siguienteBase : inicio + 1 ≤ base := by
    by_cases h : inicio + 1 ≤ base
    · exact h
    · have igual : base = inicio := by omega
      exact (diferencia.2.2 (igual ▸ igualInicio)).elim
  by_cases enSiguiente : primero.difiere segundo (inicio + 1)
  · rw [ite_eq_right enInicio, ite_eq_left enSiguiente]
    rfl
  have igualSiguiente : primero.formula.evaluar (inicio + 1) = segundo.formula.evaluar (inicio + 1) := by
    by_cases h : primero.formula.evaluar (inicio + 1) = segundo.formula.evaluar (inicio + 1)
    · exact h
    · exact (enSiguiente ⟨admiteEntre (by omega) siguienteBase diferencia.1,
        admiteEntre (by omega) siguienteBase diferencia.2.1, h⟩).elim
  exact (diferencia.2.2 (congrArg (·.evaluar base) (igualesEnSucesivos _ _ _ igualInicio igualSiguiente))).elim

end TramoAfin
end CodigoTributario.Auditoria
