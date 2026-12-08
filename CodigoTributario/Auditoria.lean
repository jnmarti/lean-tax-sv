import CodigoTributario.Auditoria.Logica
import CodigoTributario.Auditoria.Multa
import CodigoTributario.Auditoria.RemisionesDatos
import CodigoTributario.Auditoria.Texto

namespace CodigoTributario.Auditoria

def hallazgosRemisiones : List HallazgoRemision :=
  remisionesExpresas.filterMap Remision.verificar

private def retenerRenta : Conducta :=
  ⟨"agente de retención de renta", "retener anticipo sobre la porción de remuneración del caso"⟩

/-- El inciso segundo excluye de la retención la porción de aguinaldo que cumple sus
condiciones. En este modelo, ello impide retener sobre esa porción. -/
def retencionArt155 : List NormaConducta := [
  ⟨⟨ct "155", 1⟩, retenerRenta, .obligatoria,
    .hecho "remuneración por servicios permanentes pagada o acreditada a persona natural domiciliada"⟩,
  ⟨⟨ct "155", 2⟩, retenerRenta, .prohibida,
    Condicion.todas ["aguinaldo en efectivo pagado en diciembre", "beneficiario comprendido en el inciso segundo",
      "porción del aguinaldo dentro del mínimo legal aplicable"]⟩
]

/-- El inciso segundo establece la excepción expresa al supuesto general del primero. -/
def preferenciaArt155 : List Preferencia := [
  ⟨⟨ct "155", 2⟩, ⟨ct "155", 1⟩, ⟨ct "155", 2⟩, .siempre⟩
]

private def errorAritmetico : String := "presentación de la misma declaración con error aritmético"

private def hipotesisMultaUnica : String :=
  "los dos literales fijan la cuantía de una única multa en el mismo caso"

/-- El texto de ambos literales describe la misma presentación. Decidir si coinciden
sus ámbitos jurídicos y si establecen una única multa requiere interpretar la edición. -/
def comparacionErrorAritmetico : Option ComparacionMulta := do
  let primera ← multas.find? (·.fuente == ⟨ct "235", 6⟩)
  let segunda ← multas.find? (·.fuente == ⟨ct "238", 10⟩)
  let supuesto := Condicion.hecho errorAritmetico
  return ⟨{primera with supuesto}, {segunda with supuesto}, .hecho hipotesisMultaUnica⟩

/-- Compara las multas aritméticas con importes expresados en colones. Si la hipótesis
de multa única está pendiente se devuelve `supuestoPendiente`. La hipótesis es externa a
los cálculos. El caso exige una diferencia no negativa y un salario mínimo positivo. -/
def compararErrorAritmetico (diferencia salarioMinimo : Rat) (multaUnica : Option Bool) :
    Option ResultadoComparacion := do
  let comparacion ← comparacionErrorAritmetico
  let hechos hecho :=
    if hecho == errorAritmetico then some true
    else if hecho == hipotesisMultaUnica then multaUnica
    else none
  let datos
    | ConceptoMulta.diferenciaDeclaracion => DatoMulta.conocido diferencia
    | .salarioMinimoMensual => .conocido salarioMinimo
    | _ => .desconocido
  return if diferencia < 0 || salarioMinimo ≤ 0 then .inaplicable
    else comparacion.verificar hechos datos

end CodigoTributario.Auditoria
