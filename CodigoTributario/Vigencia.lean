import Std

namespace CodigoTributario.Vigencia

/-- Fecha civil en formato numérico AAAAMMDD. Se valida antes de seleccionar. -/
abbrev Fecha := Nat

def fechaValida (f : Fecha) : Bool :=
  let a := f / 10000
  let m := f / 100 % 100
  let d := f % 100
  let bisiesto := a % 4 == 0 && (a % 100 != 0 || a % 400 == 0)
  let dias := if m == 2 then (if bisiesto then 29 else 28)
    else if [4, 6, 9, 11].contains m then 30 else 31
  decide (0 < a ∧ a ≤ 9999 ∧ 1 ≤ m ∧ m ≤ 12 ∧ 1 ≤ d ∧ d ≤ dias)

/-- El extremo final es exclusivo. Un intervalo documental no certifica
la vigencia de todo el ordenamiento. -/
structure Intervalo where
  desde : Fecha
  hasta : Fecha
  deriving DecidableEq, Repr

def Intervalo.contiene (i : Intervalo) (f : Fecha) : Bool :=
  decide (i.desde ≤ f ∧ f < i.hasta)

structure Version (α : Type) where
  intervalo : Intervalo
  fuente : String
  valor : α

inductive Seleccion (α : Type) where
  | sinCobertura
  | unica (valor : α)
  | ambigua
  deriving DecidableEq, Repr

/-- Una laguna o dos versiones simultáneas nunca se resuelven por orden de lista. -/
def seleccionar (versiones : List (Version α)) (f : Fecha) : Seleccion α :=
  if !fechaValida f then .sinCobertura
  else match versiones.filter (fun v => v.intervalo.contiene f) with
    | [] => .sinCobertura
    | [v] => .unica v.valor
    | _ => .ambigua

def leerFecha (s : String) : Option Fecha := do
  match s.splitOn "-" with
  | [a, m, d] =>
    if a.length != 4 || m.length != 2 || d.length != 2 then none else do
      let anio ← a.toNat?
      let mes ← m.toNat?
      let dia ← d.toNat?
      let f := anio * 10000 + mes * 100 + dia
      if fechaValida f then some f else none
  | _ => none

end CodigoTributario.Vigencia
