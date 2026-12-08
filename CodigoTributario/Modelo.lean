import Std

/-! # Reglas proposicionales del Código

Cada hecho se interpreta para un caso concreto. El modelo usa la misma descripción para un
hecho cuando una prueba necesita relacionar reglas. Una omisión en los datos produce `none`.
-/

namespace CodigoTributario

/-- El decreto distingue, por ejemplo, el art. 83 del Código del art. 83 del D.L. 497. -/
structure ArticuloId where
  decreto : Nat
  numero : String
  deriving DecidableEq, BEq, Repr, Hashable

def ct (numero : String) : ArticuloId := ⟨230, numero⟩

def lisr (numero : String) : ArticuloId := ⟨134, numero⟩

def iva (numero : String) : ArticuloId := ⟨296, numero⟩

/-- Proposiciones sobre los hechos de un caso. -/
inductive Condicion where
  | siempre
  | hecho (descripcion : String)
  | no (condicion : Condicion)
  | y (izq der : Condicion)
  | o (izq der : Condicion)
  deriving Repr

namespace Condicion

def todas (hechos : List String) : Condicion :=
  hechos.foldr (fun hecho resto => .y (.hecho hecho) resto) .siempre

def alguna (hechos : List String) : Condicion :=
  hechos.foldr (fun hecho resto => .o (.hecho hecho) resto) (.no .siempre)

/-- Una excepción solo queda descartada cuando su ausencia se conoce. -/
def salvo (requisitos excepciones : List String) : Condicion :=
  .y (todas requisitos) (.no (alguna excepciones))

private def conj : Option Bool → Option Bool → Option Bool
  | some false, _ | _, some false => some false
  | some true, some true => some true
  | _, _ => none

private def disy : Option Bool → Option Bool → Option Bool
  | some true, _ | _, some true => some true
  | some false, some false => some false
  | _, _ => none

private def conserva (anterior posterior : Option Bool) : Prop :=
  ∀ valor, anterior = some valor → posterior = some valor

private theorem conj_conserva {a b c d : Option Bool} (izquierda : conserva a c) (derecha : conserva b d) :
    conserva (conj a b) (conj c d) := by
  rcases a with _ | (a | a) <;> rcases b with _ | (b | b) <;>
    rcases c with _ | (c | c) <;> rcases d with _ | (d | d) <;>
    simp_all [conserva, conj]

private theorem disy_conserva {a b c d : Option Bool} (izquierda : conserva a c) (derecha : conserva b d) :
    conserva (disy a b) (disy c d) := by
  rcases a with _ | (a | a) <;> rcases b with _ | (b | b) <;>
    rcases c with _ | (c | c) <;> rcases d with _ | (d | d) <;>
    simp_all [conserva, disy]

/-- `some true` confirma el supuesto, `some false` lo descarta y `none` deja su aplicación abierta. -/
def evaluar (hechos : String → Option Bool) : Condicion → Option Bool
  | .siempre => some true
  | .hecho descripcion => hechos descripcion
  | .no condicion => (evaluar hechos condicion).map Bool.not
  | .y izq der => conj (evaluar hechos izq) (evaluar hechos der)
  | .o izq der => disy (evaluar hechos izq) (evaluar hechos der)

/-- Si los hechos conocidos se conservan, también se conserva toda evaluación ya determinada. -/
theorem evaluar_conserva {parcial extension : String → Option Bool}
    (conocidos : ∀ hecho valor, parcial hecho = some valor → extension hecho = some valor)
    (condicion : Condicion) {valor : Bool} (decidido : evaluar parcial condicion = some valor) :
    evaluar extension condicion = some valor := by
  have conservaCondicion : conserva (evaluar parcial condicion) (evaluar extension condicion) := by
    clear decidido
    induction condicion with
    | siempre => simp [conserva, evaluar]
    | hecho descripcion => exact conocidos descripcion
    | no condicion ih =>
      intro valor evaluado
      cases previo : evaluar parcial condicion with
      | none => simp [evaluar, previo] at evaluado
      | some conocido =>
        change (evaluar parcial condicion).map Bool.not = some valor at evaluado
        rw [previo] at evaluado
        simpa [evaluar, ih conocido previo] using evaluado
    | y izq der ihIzq ihDer => exact conj_conserva ihIzq ihDer
    | o izq der ihIzq ihDer => exact disy_conserva ihIzq ihDer
  exact conservaCondicion valor decidido

/-- Interpretación lógica con hechos determinados. -/
def seCumple (hechos : String → Prop) : Condicion → Prop
  | .siempre => True
  | .hecho descripcion => hechos descripcion
  | .no condicion => ¬ seCumple hechos condicion
  | .y izq der => seCumple hechos izq ∧ seCumple hechos der
  | .o izq der => seCumple hechos izq ∨ seCumple hechos der

theorem evaluarConHechosDeterminados (hechos : String → Bool) (condicion : Condicion) :
    ∃ resultado : Bool,
      evaluar (fun descripcion => some (hechos descripcion)) condicion = some resultado ∧
      (seCumple (fun descripcion => hechos descripcion = true) condicion ↔ resultado = true) := by
  induction condicion with
  | siempre => exact ⟨true, rfl, by simp [seCumple]⟩
  | hecho descripcion => exact ⟨hechos descripcion, rfl, Iff.rfl⟩
  | no condicion ih =>
    obtain ⟨resultado, evaluado, cumple⟩ := ih
    cases resultado <;> simp [evaluar, evaluado, seCumple, cumple]
  | y izq der ihIzq ihDer =>
    obtain ⟨resultadoIzq, evaluadoIzq, cumpleIzq⟩ := ihIzq
    obtain ⟨resultadoDer, evaluadoDer, cumpleDer⟩ := ihDer
    cases resultadoIzq <;> cases resultadoDer <;>
      simp [evaluar, evaluadoIzq, evaluadoDer, conj, seCumple, cumpleIzq, cumpleDer]
  | o izq der ihIzq ihDer =>
    obtain ⟨resultadoIzq, evaluadoIzq, cumpleIzq⟩ := ihIzq
    obtain ⟨resultadoDer, evaluadoDer, cumpleDer⟩ := ihDer
    cases resultadoIzq <;> cases resultadoDer <;>
      simp [evaluar, evaluadoIzq, evaluadoDer, disy, seCumple, cumpleIzq, cumpleDer]

end Condicion

/-- Las modalidades distinguen calificar un hecho, habilitar una potestad y exigir una conducta. -/
inductive Modalidad where
  | determina | obliga | prohibe | permite | sanciona | deroga
  deriving DecidableEq, BEq, Repr

structure Efecto where
  modalidad : Modalidad
  sujeto : String
  contenido : String
  deriving DecidableEq, BEq, Repr

structure Regla where
  articulo : ArticuloId
  supuesto : Condicion
  efecto : Efecto
  deriving Repr

/-- Satisfacción de la regla como implicación en un modelo de hechos y efectos jurídicos. -/
def Regla.seCumple (regla : Regla) (hechos : String → Prop) (efectos : Efecto → Prop) : Prop :=
  regla.supuesto.seCumple hechos → efectos regla.efecto

/-- Construye una regla del Código con su supuesto general. -/
def regla (numero : String) (modalidad : Modalidad) (sujeto : String)
    (supuesto : Condicion) (efecto : String) : Regla :=
  ⟨ct numero, supuesto, ⟨modalidad, sujeto, efecto⟩⟩

/-- Construye una regla del Código con requisitos acumulativos expresados como hechos. -/
def reglaSi (numero : String) (modalidad : Modalidad) (sujeto : String)
    (requisitos : List String) (efecto : String) : Regla :=
  regla numero modalidad sujeto (Condicion.todas requisitos) efecto

end CodigoTributario
