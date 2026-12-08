import CodigoTributario.Multas

namespace CodigoTributario.Auditoria

/-- Identifica dos cálculos de una misma consecuencia bajo un supuesto de comparación.
La identidad de esa consecuencia es una hipótesis jurídica explícita. -/
structure ComparacionMulta where
  primera : ReglaMulta
  segunda : ReglaMulta
  supuestoComun : Condicion
  deriving Repr

structure DiscrepanciaMulta where
  primera : ClausulaId
  segunda : ClausulaId
  importePrimera : ImporteMulta
  importeSegunda : ImporteMulta
  deriving Repr

inductive ResultadoComparacion where
  | inaplicable
  | supuestoPendiente
  | cuantiaPendiente
  | bandasNoComparables
  | bandasConInterseccion
  | discrepancia (hallazgo : DiscrepanciaMulta)
  deriving Repr

/-- Un importe admisible pertenece al intervalo cerrado de la cuantía. -/
def admite (multa : ImporteMulta) (importe : Rat) : Prop :=
  multa.minimo ≤ importe ∧ importe ≤ multa.maximo

def bandasDisjuntas (primera segunda : ImporteMulta) : Bool :=
  decide (primera.maximo < segunda.minimo ∨ segunda.maximo < primera.minimo)

/-- Las bandas que la comprobación declara disjuntas carecen de un importe común. -/
theorem bandasDisjuntas_sinImporteComun {primera segunda : ImporteMulta}
    (disjuntas : bandasDisjuntas primera segunda = true) :
    ¬ ∃ importe, admite primera importe ∧ admite segunda importe := by
  have separadas := of_decide_eq_true disjuntas
  rintro ⟨importe, admitePrimera, admiteSegunda⟩
  rcases separadas with anterior | posterior
  · exact (Rat.not_le.mpr anterior) (Rat.le_trans admiteSegunda.1 admitePrimera.2)
  · exact (Rat.not_le.mpr posterior) (Rat.le_trans admitePrimera.1 admiteSegunda.2)

/-- Compara resultados en la misma unidad y distingue los datos pendientes de dos
cuantías compatibles. Solo reporta como discrepancia bandas válidas y disjuntas. -/
def ComparacionMulta.verificar (comparacion : ComparacionMulta)
    (hechos : String → Option Bool) (datos : ConceptoMulta → DatoMulta) : ResultadoComparacion :=
  match comparacion.supuestoComun.evaluar hechos with
  | none => .supuestoPendiente
  | some false => .inaplicable
  | some true =>
    match comparacion.primera.evaluar hechos datos, comparacion.segunda.evaluar hechos datos with
    | .inaplicable, _ | _, .inaplicable => .inaplicable
    | .supuestoPendiente, _ | _, .supuestoPendiente => .supuestoPendiente
    | .cuantiaPendiente, _ | _, .cuantiaPendiente => .cuantiaPendiente
    | .calculada primera, .calculada segunda =>
      if primera.unidad != segunda.unidad || primera.maximo < primera.minimo ||
          segunda.maximo < segunda.minimo then .bandasNoComparables
      else if bandasDisjuntas primera segunda then
        .discrepancia ⟨comparacion.primera.fuente, comparacion.segunda.fuente, primera, segunda⟩
      else .bandasConInterseccion

end CodigoTributario.Auditoria
