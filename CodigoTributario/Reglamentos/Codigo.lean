import CodigoTributario.Reglamentos.Jerarquia

namespace CodigoTributario.Reglamentos

def rac (art : String) (inciso : Nat) : FuenteNorma :=
  ⟨.reglamento, ⟨117, art⟩, inciso⟩

/-- D.E. 117 art. 1, inciso segundo, y CT art. 21:
    ambos identifican al Ministerio de Hacienda por sus direcciones respectivas.
    La comparación se limita al referente institucional. -/
inductive Autoridad where
  | ministerioHaciendaDirecciones | otra
  deriving DecidableEq, Repr

def autoridadCT21 : Autoridad := .ministerioHaciendaDirecciones
def autoridadRAC1 : Autoridad := .ministerioHaciendaDirecciones

theorem concordancia_autoridad : autoridadCT21 = autoridadRAC1 := rfl

/-- Comparación documental, sin afirmar vigencia integral en 2026. -/
def concordanciaDocumental : Bool := decide (autoridadCT21 = autoridadRAC1)

def controlArt1 (vigencia : Option Bool) : ResultadoJerarquia :=
  controlar (rac "1" 2) .ejecucionAdministrativa .desarrolla vigencia

/-- Art. 2 numeral 1: la referencia a otros gravámenes exige competencia
    atribuida por ley; no se interpreta aquí como creación de un tributo. -/
def controlArt2 (vigencia : Option Bool) : ResultadoJerarquia :=
  controlar (rac "2" 1) .elementosTributo .desarrolla vigencia

example : concordanciaDocumental = true := by decide
example : controlArt1 none = .requiereRevision := by decide
example : controlArt1 (some true) = .sinAlertaEnEsteControl := by decide
example : controlArt2 (some true) = .sinAlertaEnEsteControl := by decide
-- Caso hipotético de regresión, NO hallazgo atribuido a D.E. 117.
example : controlar (rac "hipotetico" 1) .beneficios .innova (some true) =
    .alertaReserva := by decide
example : controlar (rac "hipotetico" 1) .beneficios .desconocido (some true) =
    .requiereRevision := by decide

end CodigoTributario.Reglamentos
