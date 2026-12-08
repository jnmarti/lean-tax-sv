import CodigoTributario.TextoEstructura

namespace CodigoTributario

namespace Condicion

def atomos : Condicion → List String
  | .siempre => []
  | .hecho descripcion => [descripcion]
  | .no condicion => condicion.atomos
  | .y izq der | .o izq der => izq.atomos ++ der.atomos

/-- Disyunción de condiciones, incluida la disyunción vacía. -/
def algunaCondicion (condiciones : List Condicion) : Condicion :=
  condiciones.foldr .o (.no .siempre)

theorem evaluar_congrAtomos (condicion : Condicion) (primera segunda : String → Option Bool)
    (iguales : ∀ hecho ∈ condicion.atomos, primera hecho = segunda hecho) :
    condicion.evaluar primera = condicion.evaluar segunda := by
  induction condicion with
  | siempre => rfl
  | hecho descripcion => exact iguales descripcion (by simp [atomos])
  | no condicion ih => simp [evaluar, ih iguales]
  | y izq der ihIzq ihDer =>
    simp [evaluar, ihIzq (fun hecho h => iguales hecho (List.mem_append_left der.atomos h)),
      ihDer (fun hecho h => iguales hecho (List.mem_append_right izq.atomos h))]
  | o izq der ihIzq ihDer =>
    simp [evaluar, ihIzq (fun hecho h => iguales hecho (List.mem_append_left der.atomos h)),
      ihDer (fun hecho h => iguales hecho (List.mem_append_right izq.atomos h))]

end Condicion

namespace Auditoria

abbrev Asignacion := List (String × Bool)

private def Asignacion.parcial (asignacion : Asignacion) (hecho : String) : Option Bool :=
  (asignacion.find? fun entrada => entrada.1 == hecho).map Prod.snd

def Asignacion.valor (asignacion : Asignacion) (hecho : String) : Bool :=
  (asignacion.parcial hecho).getD false

def confirma (condicion : Condicion) (asignacion : Asignacion) : Bool :=
  condicion.evaluar (fun hecho => some (asignacion.valor hecho)) == some true

private def explorar (condicion : Condicion) (asignacion : Asignacion) :
    List String → Option Asignacion
  | [] => if confirma condicion asignacion then some asignacion else none
  | hecho :: restantes =>
    if condicion.evaluar asignacion.parcial == some false then
      none
    else
      (explorar condicion ((hecho, false) :: asignacion) restantes).orElse fun () =>
        explorar condicion ((hecho, true) :: asignacion) restantes

/-- Enumera las asignaciones de los átomos de una condición hasta hallar un testigo.
Las restricciones sustantivas entre hechos deben incluirse en la condición. -/
def buscarAsignacion (condicion : Condicion) : Option Asignacion :=
  explorar condicion [] condicion.atomos.eraseDups

private theorem explorar_confirma (condicion : Condicion) (atomos : List String)
    (asignacion resultado : Asignacion)
    (hallado : explorar condicion asignacion atomos = some resultado) :
    confirma condicion resultado = true := by
  induction atomos generalizing asignacion with
  | nil =>
    simp only [explorar] at hallado
    split at hallado
    · cases hallado
      assumption
    · contradiction
  | cons hecho restantes ih =>
    simp only [explorar] at hallado
    split at hallado
    · contradiction
    cases previo : explorar condicion ((hecho, false) :: asignacion) restantes with
    | none =>
      simp only [previo, Option.orElse] at hallado
      exact ih ((hecho, true) :: asignacion) hallado
    | some anterior =>
      simp only [previo, Option.orElse, Option.some.injEq] at hallado
      exact ih ((hecho, false) :: asignacion) (previo.trans (congrArg some hallado))

/-- Todo testigo que devuelve la búsqueda satisface la interpretación proposicional. -/
theorem buscarAsignacion_satisface {condicion : Condicion} {asignacion : Asignacion}
    (hallado : buscarAsignacion condicion = some asignacion) :
    condicion.seCumple (fun hecho => asignacion.valor hecho = true) := by
  have confirmado := explorar_confirma condicion _ [] asignacion hallado
  obtain ⟨resultado, evaluado, satisface⟩ :=
    condicion.evaluarConHechosDeterminados asignacion.valor
  simp [confirma, evaluado] at confirmado
  exact satisface.mpr confirmado

private theorem parcial_cons (hecho consultado : String) (valor : Bool) (asignacion : Asignacion) :
    Asignacion.parcial ((hecho, valor) :: asignacion) consultado =
      if hecho = consultado then some valor else asignacion.parcial consultado := by
  by_cases iguales : hecho = consultado <;> simp [Asignacion.parcial, iguales]

private theorem explorar_completo (condicion : Condicion) (total : String → Bool)
    (restantes : List String) (asignacion : Asignacion)
    (conocidos : ∀ hecho valor, asignacion.parcial hecho = some valor → some (total hecho) = some valor)
    (cobertura : ∀ hecho ∈ condicion.atomos, hecho ∈ restantes ∨ asignacion.parcial hecho = some (total hecho))
    (verdadero : condicion.evaluar (fun hecho => some (total hecho)) = some true) :
    (explorar condicion asignacion restantes).isSome = true := by
  induction restantes generalizing asignacion with
  | nil =>
    have coincide : ∀ hecho ∈ condicion.atomos, some (asignacion.valor hecho) = some (total hecho) := by
      intro hecho pertenece
      have cubierto := cobertura hecho pertenece
      simp only [List.not_mem_nil, false_or] at cubierto
      simp [Asignacion.valor, cubierto]
    simp only [explorar, confirma, condicion.evaluar_congrAtomos _ _ coincide, verdadero, beq_self_eq_true]
    rfl
  | cons hecho restantes ih =>
    have noFalso : condicion.evaluar asignacion.parcial ≠ some false := by
      intro falso
      have conflicto := Condicion.evaluar_conserva conocidos condicion falso
      rw [verdadero] at conflicto
      contradiction
    let nueva : Asignacion := (hecho, total hecho) :: asignacion
    have nuevos : ∀ clave valor, nueva.parcial clave = some valor → some (total clave) = some valor := by
      intro clave valor h
      by_cases iguales : hecho = clave
      · subst clave
        simpa [nueva, parcial_cons] using h
      · exact conocidos clave valor (by simpa [nueva, parcial_cons, iguales] using h)
    have nuevaCobertura : ∀ clave ∈ condicion.atomos, clave ∈ restantes ∨ nueva.parcial clave = some (total clave) := by
      intro clave pertenece
      by_cases iguales : hecho = clave
      · subst clave
        exact Or.inr (by simp [nueva, parcial_cons])
      · rcases cobertura clave pertenece with enLista | conocido
        · rcases List.mem_cons.mp enLista with igual | pendiente
          · exact (iguales igual.symm).elim
          · exact Or.inl pendiente
        · exact Or.inr (by simpa [nueva, parcial_cons, iguales] using conocido)
    have existe := ih nueva nuevos nuevaCobertura
    cases valor : total hecho with
    | false =>
      simp only [nueva, valor] at existe
      cases h : explorar condicion ((hecho, false) :: asignacion) restantes with
      | none => simp [h] at existe
      | some a => simp [explorar, noFalso, h, Option.orElse]
    | true =>
      simp only [nueva, valor] at existe
      cases h : explorar condicion ((hecho, false) :: asignacion) restantes with
      | none => simpa [explorar, noFalso, h, Option.orElse] using existe
      | some a => simp [explorar, noFalso, h, Option.orElse]

/-- Toda valoración booleana que satisface la condición implica que la búsqueda
devuelve algún testigo, aun cuando elimine ramas decididas como falsas. -/
theorem buscarAsignacion_completa {condicion : Condicion} {total : String → Bool}
    (satisface : condicion.seCumple (fun hecho => total hecho = true)) :
    (buscarAsignacion condicion).isSome = true := by
  obtain ⟨resultado, evaluado, cumple⟩ := condicion.evaluarConHechosDeterminados total
  rw [cumple.mp satisface] at evaluado
  apply explorar_completo condicion total condicion.atomos.eraseDups [] _ _ evaluado
  · simp [Asignacion.parcial]
  · exact fun hecho pertenece => Or.inl (List.mem_eraseDups.mpr pertenece)

/-- Identidad de una conducta dentro del mismo caso. Las reglas comparables deben usar
el mismo rol y acto normalizados. -/
structure Conducta where
  rol : String
  acto : String
  deriving DecidableEq, BEq, Repr

inductive Mandato where
  | obligatoria | prohibida
  deriving DecidableEq, BEq, Repr

def Mandato.admite (mandato : Mandato) (ocurre : Bool) : Prop :=
  match mandato with
  | .obligatoria => ocurre = true
  | .prohibida => ocurre = false

theorem mandatosContrarios (ocurre : Bool) :
    ¬ (Mandato.obligatoria.admite ocurre ∧ Mandato.prohibida.admite ocurre) := by
  cases ocurre <;> simp [Mandato.admite]

structure NormaConducta where
  fuente : ClausulaId
  conducta : Conducta
  mandato : Mandato
  supuesto : Condicion
  deriving Repr

/-- Criterio explícito y condicionado que hace prevalecer una cláusula sobre otra. -/
structure Preferencia where
  superior : ClausulaId
  subordinada : ClausulaId
  fundamento : ClausulaId
  supuesto : Condicion
  deriving Repr

structure ChoqueConducta where
  conducta : Conducta
  obligacion : ClausulaId
  prohibicion : ClausulaId
  hechos : Asignacion
  deriving Repr

private def preferenciaEn (preferencias : List Preferencia) (superior subordinada : ClausulaId) : Condicion :=
  Condicion.algunaCondicion (preferencias.filterMap fun preferencia =>
    if preferencia.superior == superior && preferencia.subordinada == subordinada then
      some preferencia.supuesto
    else none)

def sinPreferenciaDecisiva (preferencias : List Preferencia) (primera segunda : ClausulaId) : Condicion :=
  let favorecePrimera := preferenciaEn preferencias primera segunda
  let favoreceSegunda := preferenciaEn preferencias segunda primera
  .o (.y (.no favorecePrimera) (.no favoreceSegunda)) (.y favorecePrimera favoreceSegunda)

/-- Busca una obligación y una prohibición simultáneas para la misma conducta. Una
preferencia directa y aplicable en un solo sentido resuelve el par en el modelo. -/
def buscarChoqueConducta (obligar prohibir : NormaConducta)
    (restricciones : Condicion := .siempre) (preferencias : List Preferencia := []) : Option ChoqueConducta := do
  if obligar.conducta != prohibir.conducta || obligar.mandato != .obligatoria ||
      prohibir.mandato != .prohibida then
    none
  else
    let simultaneas := Condicion.y restricciones
      (.y obligar.supuesto (.y prohibir.supuesto (sinPreferenciaDecisiva preferencias obligar.fuente prohibir.fuente)))
    let hechos ← buscarAsignacion simultaneas
    return ⟨obligar.conducta, obligar.fuente, prohibir.fuente, hechos⟩

def paresConductaComparables (normas : List NormaConducta) : List (NormaConducta × NormaConducta) :=
  let obligaciones := normas.filter (·.mandato == .obligatoria)
  let prohibiciones := normas.filter (·.mandato == .prohibida)
  obligaciones.flatMap fun obligar =>
    prohibiciones.filterMap fun prohibir =>
      if obligar.conducta == prohibir.conducta then some (obligar, prohibir) else none

def buscarChoquesConducta (normas : List NormaConducta) (restricciones : Condicion := .siempre)
    (preferencias : List Preferencia := []) : List ChoqueConducta :=
  (paresConductaComparables normas).filterMap fun (obligar, prohibir) =>
    buscarChoqueConducta obligar prohibir restricciones preferencias

end Auditoria
end CodigoTributario
