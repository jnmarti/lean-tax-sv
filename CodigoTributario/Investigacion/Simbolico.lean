import CodigoTributario.Investigacion.Deduccion
import Std.Data.HashSet.Lemmas
import Std.Data.DHashMap

namespace CodigoTributario.Investigacion

variable {α : Type} [DecidableEq α] [Hashable α]
private abbrev Valido (rs : List (Implicacion α)) (ds : List α) (a : α) :=
  PLift (∀ v, ModeloDe rs ds v → v a)

private structure Agenda (rs : List (Implicacion α)) (ds : List α) where
  conocidos : Std.DHashMap α (Valido rs ds) := ∅
  traza : Estado rs ds := []
  cola : List α := []
  restantes : Array Nat := #[]

variable {rs : List (Implicacion α)} {ds : List α}

private def registrar (s : Agenda rs ds) (r : Resultado rs ds) : Agenda rs ds :=
  if s.conocidos.contains r.hecho then s else
  { s with conocidos := s.conocidos.insert r.hecho ⟨r.valido⟩,
           traza := r :: s.traza, cola := r.hecho :: s.cola }

private def disparar (s : Agenda rs ds) (r : {r // r ∈ rs}) : Agenda rs ds :=
  if h : ∀ a ∈ r.val.premisas, (s.conocidos.get? a).isSome then
    registrar s ⟨r.val.conclusion, .clausula r.val.fuente r.val.premisas, by
      intro v modelo
      apply modelo.2 r.val r.property
      intro a ha
      exact ((s.conocidos.get? a).get (h a ha)).down v modelo⟩
  else s

/-- Índice inverso por ocurrencia. Una premisa repetida cuenta dos veces y
recibe dos avisos cuando se procesa el único evento correspondiente. -/
def deducirIndexado (rs : List (Implicacion α)) (ds : List α) : Estado rs ds := Id.run do
  let reglas := rs.attach.toArray
  let mut indice : Std.HashMap α (List Nat) := ∅
  let mut s : Agenda rs ds := {}
  for a in ds.attach.reverse do
    s := registrar s ⟨a.val, .dato, fun _ m => m.1 a.val a.property⟩
  for hi : i in [:reglas.size] do
    let r := reglas[i]
    s := {s with restantes := s.restantes.push r.val.premisas.length}
    if r.val.premisas.isEmpty then s := disparar s r
    for a in r.val.premisas do
      indice := indice.insert a (i :: indice.getD a [])
  for _ in [:ds.length + rs.length] do
    let a :: cola := s.cola | break
    s := {s with cola}
    for i in indice.getD a [] do
      let n := s.restantes[i]! - 1
      s := {s with restantes := s.restantes.set! i n}
      if n == 0 then
        if let some r := reglas[i]? then s := disparar s r
  return s.traza

private abbrev hechos (s : Estado rs ds) := s.map Resultado.hecho
private abbrev Cerrado (s : Estado rs ds) :=
  ModeloDe rs ds (· ∈ hechos s)

private def completar (s : Estado rs ds) (pend : List {r // r ∈ rs})
    (datos : ds ⊆ hechos s)
    (cubiertas : ∀ r : {r // r ∈ rs}, r ∈ pend ∨ r.val.conclusion ∈ hechos s) :
    {t : Estado rs ds // Cerrado t} :=
  match h : pend.find? (fun r => decide (r.val.premisas ⊆ hechos s)) with
  | none => ⟨s, datos, by
      intro r hr hp
      rcases cubiertas ⟨r, hr⟩ with hpend | hc
      · exact False.elim ((List.find?_eq_none.mp h ⟨r, hr⟩ hpend) (decide_eq_true hp))
      · exact hc⟩
  | some r =>
    let hp : r.val.premisas ⊆ hechos s := of_decide_eq_true (List.find?_some (p := fun q : {r // r ∈ rs} => decide (q.val.premisas ⊆ hechos s)) h)
    let fila : Resultado rs ds := ⟨r.val.conclusion, .clausula r.val.fuente r.val.premisas, by
      intro v mod
      apply mod.2 r.val r.property
      intro a ha
      obtain ⟨f, _, rfl⟩ := List.mem_map.mp (hp ha)
      exact f.valido v mod⟩
    completar (fila :: s) (pend.erase r) (fun _ ha => List.mem_cons_of_mem _ (datos ha)) (by
      intro z
      by_cases hz : z = r
      · subst z
        exact Or.inr (.head _)
      · rcases cubiertas z with hmem | hc
        · exact Or.inl ((List.mem_erase_of_ne hz).mpr hmem)
        · exact Or.inr (.tail _ hc))
termination_by pend.length
decreasing_by
  have hm := List.mem_of_find?_eq_some h
  rw [List.length_erase_of_mem hm]
  have := List.length_pos_of_mem hm
  omega

/-- Verificación independiente del punto fijo. El camino de reserva también termina
y construye un modelo cerrado, incluso si cambia la implementación de la agenda. -/
def cierreCertificado (rs : List (Implicacion α)) (ds : List α) :
    {s : Estado rs ds // ModeloDe rs ds (· ∈ s.map Resultado.hecho)} :=
  let s := deducirIndexado rs ds
  let indice := Std.HashSet.ofList (hechos s)
  if h : (∀ a ∈ ds, a ∈ indice) ∧
      ∀ r ∈ rs, (∀ a ∈ r.premisas, a ∈ indice) → r.conclusion ∈ indice then
    ⟨s, by simpa [ModeloDe, indice] using h⟩
  else
    let inicial : Estado rs ds := ds.attach.map fun a =>
      ⟨a.val, .dato, fun _ m => m.1 a.val a.property⟩
    completar inicial rs.attach (by simp [inicial, hechos, List.map_map, Function.comp_def])
      (fun r => Or.inl (List.mem_attach ..))

def Consecuencia (rs : List (Implicacion α)) (ds : List α) (a : α) :=
  ∀ v, ModeloDe rs ds v → v a

theorem cierre_exacto (a : α) :
    a ∈ (cierreCertificado rs ds).val.map Resultado.hecho ↔ Consecuencia rs ds a := by
  constructor
  · intro h
    obtain ⟨f, _, rfl⟩ := List.mem_map.mp h
    exact f.valido
  · intro h
    exact h _ (cierreCertificado rs ds).property

/-- Un grupo prohibido no puede observarse íntegro en el mismo caso. -/
def Admisible (grupos : List (List α)) (d : List α) := ∀ g ∈ grupos, ¬ g ⊆ d

inductive Busqueda (P : β → Prop) where
  | testigo (valor : β) (valido : P valor)
  | imposible (prueba : ∀ x, ¬ P x)

private def alternativas {P : α → β → Prop} (f : (a : α) → Busqueda (P a)) :
    (xs : List α) → Busqueda (fun b => ∃ a ∈ xs, P a b)
  | [] => .imposible (by simp)
  | a :: as =>
    match f a with
    | .testigo b h => .testigo b ⟨a, .head _, h⟩
    | .imposible ha =>
      match alternativas f as with
      | .testigo b hb => .testigo b (by obtain ⟨z, hz, h⟩ := hb; exact ⟨z, .tail _ hz, h⟩)
      | .imposible hs => .imposible (by
        rintro b ⟨z, hz, h⟩
        rcases List.mem_cons.mp hz with rfl | hz
        · exact ha b h
        · exact hs b ⟨z, hz, h⟩)

private def transformar {P Q : β → Prop} (equiv : ∀ x, P x ↔ Q x) :
    Busqueda P → Busqueda Q
  | .testigo x h => .testigo x ((equiv x).mp h)
  | .imposible h => .imposible fun x hx => h x ((equiv x).mpr hx)

omit [DecidableEq α] [Hashable α] in
private theorem admisible_cons (g : List α) (gs : List (List α)) (d : List α) :
    Admisible (g :: gs) d ↔ ¬ g ⊆ d ∧ Admisible gs d := by simp [Admisible]

/-- Solo se ramifica cuando un grupo prohibido aún cabe entero. Cada rama
excluye una observación de ese grupo, cubriendo todos los casos compatibles.
En las hojas la monotonía permite consultar solo el caso máximo. -/
def resolverMonotono (P : List α → Prop) (mono : ∀ {d e}, d ⊆ e → P d → P e)
    (probar : (d : List α) → Decidable (P d)) :
    (gs : List (List α)) → (maximo : List α) →
    Busqueda (fun d => d ⊆ maximo ∧ Admisible gs d ∧ P d)
  | [], m =>
    match probar m with
    | .isTrue h => .testigo m ⟨fun _ ha => ha, by simp [Admisible], h⟩
    | .isFalse h => .imposible fun _ ⟨hs, _, hp⟩ => h (mono hs hp)
  | g :: gs, m =>
    if hm : g ⊆ m then
      let omitir (a : α) := m.filter (· != a)
      transformar (P := fun d => ∃ a ∈ g, d ⊆ omitir a ∧ Admisible gs d ∧ P d) (by
        intro d
        rw [admisible_cons]
        constructor
        · rintro ⟨a, ha, hs, hg, hp⟩
          have info : ∀ x ∈ d, x ∈ m ∧ x ≠ a := by
            intro x hx
            simpa [omitir] using hs hx
          exact ⟨fun x hx => (info x hx).1, ⟨fun sub => (info a (sub ha)).2 rfl, hg⟩, hp⟩
        · rintro ⟨hs, ⟨hbad, hg⟩, hp⟩
          obtain ⟨a, ha, hd⟩ : ∃ a ∈ g, a ∉ d := by
            apply Classical.byContradiction
            intro hn
            simp only [not_exists, not_and] at hn
            exact hbad (fun _ hx => Classical.byContradiction (hn _ hx))
          refine ⟨a, ha, ?_, hg, hp⟩
          intro x hx
          have hne : x ≠ a := fun eq => hd (eq ▸ hx)
          simp [omitir, hs hx, hne]) (alternativas (fun a =>
            resolverMonotono P mono probar gs (omitir a)) g)
    else
      transformar (by
        intro d
        rw [admisible_cons]
        exact ⟨fun ⟨hs, hg, hp⟩ => ⟨hs, ⟨fun h => hm (List.Subset.trans h hs), hg⟩, hp⟩,
               fun ⟨hs, ⟨_, hg⟩, hp⟩ => ⟨hs, hg, hp⟩⟩)
        (resolverMonotono P mono probar gs m)

def buscarCertificado (rs : List (Implicacion α)) (observables : List α)
    (grupos : List (List α)) (izq der : α) :=
  resolverMonotono (fun d => Consecuencia rs d izq ∧ Consecuencia rs d der)
    (by
      intro d e hs par
      have reducir : ∀ v, ModeloDe rs e v → ModeloDe rs d v :=
        fun _ m => ⟨fun _ ha => m.1 _ (hs ha), m.2⟩
      exact ⟨fun v m => par.1 v (reducir v m), fun v m => par.2 v (reducir v m)⟩)
    (fun d =>
      let estado := (cierreCertificado rs d).val
      if h : izq ∈ hechos estado ∧ der ∈ hechos estado then
        .isTrue ⟨(cierre_exacto _).mp h.1, (cierre_exacto _).mp h.2⟩
      else .isFalse fun par => h ⟨(cierre_exacto _).mpr par.1, (cierre_exacto _).mpr par.2⟩)
    grupos observables

def buscarParSimbolico (rs : List (Implicacion α)) (observables : List α)
    (grupos : List (List α)) (izq der : α) : Option (List α × List (α × Origen α)) :=
  match buscarCertificado rs observables grupos izq der with
  | .imposible _ => none
  | .testigo d _ => some (d, (cierreCertificado rs d).val.reverse.map fun r => (r.hecho, r.origen))

end CodigoTributario.Investigacion
