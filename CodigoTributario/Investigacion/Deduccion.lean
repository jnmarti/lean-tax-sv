import CodigoTributario.TextoEstructura

/-! Deducción de Horn sobre un solo caso. El tipo de átomo lo elige cada teoría.
Las fuentes identifican las cláusulas de las compilaciones históricas que se comparan. -/
namespace CodigoTributario.Investigacion

structure Implicacion (α : Type) where
  fuente : ClausulaId
  premisas : List α
  conclusion : α
  deriving Repr, DecidableEq

/-- Un modelo acepta las observaciones y es cerrado bajo las reglas seleccionadas. -/
def ModeloDe (reglas : List (Implicacion α)) (datos : List α) (v : α → Prop) : Prop :=
  (∀ a ∈ datos, v a) ∧
  ∀ r ∈ reglas, (∀ a ∈ r.premisas, v a) → v r.conclusion

inductive Origen (α : Type) where
  | dato
  | clausula (fuente : ClausulaId) (premisas : List α)
  deriving Repr, DecidableEq

/-- Las aristas de procedencia apuntan a hechos ya establecidos en el mismo caso. -/
structure Resultado (reglas : List (Implicacion α)) (datos : List α) where
  hecho : α
  origen : Origen α
  valido : ∀ v, ModeloDe reglas datos v → v hecho

variable [DecidableEq α] {reglas : List (Implicacion α)} {datos : List α}
abbrev Estado (reglas : List (Implicacion α)) (datos : List α) := List (Resultado reglas datos)

private def aplicar (estado : Estado reglas datos) (r : {r // r ∈ reglas}) :
    Estado reglas datos :=
  let hechos := estado.map Resultado.hecho
  if r.val.conclusion ∈ hechos then estado
  else if h : ∀ a ∈ r.val.premisas, a ∈ hechos then
    let nuevo : Resultado reglas datos :=
      ⟨r.val.conclusion, .clausula r.val.fuente r.val.premisas, by
        intro v modelo
        apply modelo.2 r.val r.property
        intro a ha
        obtain ⟨previo, _, rfl⟩ := List.mem_map.mp (h a ha)
        exact previo.valido v modelo⟩
    nuevo :: estado
  else estado

/-- Una ronda sin altas es un punto fijo. Cada alta consume una conclusión distinta;
la cota de rondas evita depender de una prueba de terminación por punto fijo. -/
def deducir (reglas : List (Implicacion α)) (datos : List α) : Estado reglas datos :=
  let inicial : Estado reglas datos := datos.attach.map fun a =>
    ⟨a.val, .dato, fun _ modelo => modelo.1 a.val a.property⟩
  let rec rondas : Nat → Estado reglas datos → Estado reglas datos
    | 0, estado => estado
    | n+1, estado =>
      let siguiente := reglas.attach.foldl aplicar estado
      if siguiente.length == estado.length then estado else rondas n siguiente
  rondas reglas.length inicial

theorem deducir_correcto {a : α} (hallado : a ∈ (deducir reglas datos).map Resultado.hecho)
    (modelo : ModeloDe reglas datos v) : v a := by
  obtain ⟨fila, _, rfl⟩ := List.mem_map.mp hallado
  exact fila.valido v modelo

/-- Busca entre escenarios explícitos. Devuelve los datos y el grafo de derivación
del primer caso admisible en el que ambos objetivos son demostrables. -/
def buscarPar (reglas : List (Implicacion α)) (escenarios : List (List α))
    (admisible : List α → Bool) (izq der : α) :
    Option (List α × List (α × Origen α)) := Id.run do
  for datos in escenarios do
    if admisible datos then
      let estado := deducir reglas datos
      let hechos := estado.map Resultado.hecho
      if izq ∈ hechos ∧ der ∈ hechos then
        return some (datos, estado.reverse.map fun r => (r.hecho, r.origen))
  return none

end CodigoTributario.Investigacion
