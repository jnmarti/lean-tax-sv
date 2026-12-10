import CodigoTributario.Modelo
import CodigoTributario.Vigencia

namespace CodigoTributario.Reglamentos

inductive Rango where
  | constitucion | ley | reglamento
  deriving DecidableEq, Repr

def Rango.nivel : Rango → Nat
  | .constitucion => 2
  | .ley => 1
  | .reglamento => 0

def prevalece (a b : Rango) : Prop := b.nivel < a.nivel

theorem precedencia_transitiva {a b c : Rango}
    (hab : prevalece a b) (hbc : prevalece b c) : prevalece a c :=
  Nat.lt_trans hbc hab

theorem ley_prevalece_reglamento : prevalece .ley .reglamento := by simp [prevalece, Rango.nivel]

/-- Identifica también el tipo de decreto: D.E. 117 no es D.L. 117. -/
structure FuenteNorma where
  rango : Rango
  articulo : ArticuloId
  inciso : Nat
  deriving DecidableEq, Repr

/-- Materias reservadas por CT art. 6, agrupadas por literal. -/
inductive Materia where
  | elementosTributo | beneficios | sancionesProcedimientos
  | extincion | caducidadPrescripcion | preferenciasGarantias
  | ejecucionAdministrativa
  deriving DecidableEq, Repr

def reservada : Materia → Bool
  | .ejecucionAdministrativa => false
  | _ => true

/-- No confundir desarrollar una norma con introducir un requisito nuevo.
    Desconocido incluye la falta de evidencia sobre legislación aplicable. -/
inductive EfectoReglamentario where
  | desarrolla | innova | desconocido
  deriving DecidableEq, Repr

inductive ResultadoJerarquia where
  | alertaReserva | sinAlertaEnEsteControl | requiereRevision
  deriving DecidableEq, Repr

/-- Control acotado de reserva de ley y vigencia simultánea. Los tres estados
    de vigencia se suministran a partir de fuentes, nunca por defecto. -/
def controlar (fuente : FuenteNorma) (materia : Materia)
    (efecto : EfectoReglamentario) (vigenciaSimultanea : Option Bool) : ResultadoJerarquia :=
  match vigenciaSimultanea with
  | some true =>
    match fuente.rango, efecto with
    | .reglamento, .innova =>
      if reservada materia then .alertaReserva else .requiereRevision
    | .reglamento, .desarrolla => .sinAlertaEnEsteControl
    | _, _ => .requiereRevision
  | _ => .requiereRevision

theorem sin_vigencia_confirmada (f : FuenteNorma) (m : Materia)
    (e : EfectoReglamentario) (v : Option Bool) (h : v ≠ some true) :
    controlar f m e v = .requiereRevision := by
  cases v with
  | none => rfl
  | some b => cases b <;> simp_all [controlar]

theorem alerta_innovacion_reservada (f : FuenteNorma) (m : Materia)
    (hr : f.rango = .reglamento) (hm : reservada m = true) :
    controlar f m .innova (some true) = .alertaReserva := by
  simp [controlar, hr, hm]

end CodigoTributario.Reglamentos
