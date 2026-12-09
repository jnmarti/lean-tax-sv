import CodigoTributario.Investigacion.Simbolico

namespace CodigoTributario.Investigacion

/-- Cada evaluación se refiere a una prestación, persona, período y edición fijos. -/
inductive AtomoFiscal where
  | servicioPublicoIndividualizado | servicioInherenteAlEstado
  | tasa | tributo | prestacionPecuniariaExigible
  | remuneracionComprendida | aguinaldoDiciembre | beneficiarioComprendido
  | porcionDentroDelMinimo | excepcionDescartada
  | exigirRetencion | excluirRetencion
  deriving Repr, DecidableEq, Hashable

open AtomoFiscal

/-- Art. 14.1: la primera premisa afirma que el hecho generador es la prestación
efectiva o potencial del servicio público individualizado al contribuyente.
La segunda restringe la búsqueda a servicios inherentes al Estado (art. 14.2). -/
def clasificacion : List (Implicacion AtomoFiscal) := [
  ⟨⟨ct "11", 1⟩, [tributo], prestacionPecuniariaExigible⟩,
  ⟨⟨ct "12", 1⟩, [tasa], tributo⟩,
  ⟨⟨ct "14", 1⟩, [servicioPublicoIndividualizado, servicioInherenteAlEstado], tasa⟩
]

/-- La remuneración comprende todos los requisitos del primer inciso del art. 155.
Las dos consecuencias se refieren a la misma porción y al mismo agente. -/
def retencion (aplicarExcepcion : Bool) : List (Implicacion AtomoFiscal) := [
  ⟨⟨ct "155", 1⟩, if aplicarExcepcion then [remuneracionComprendida, excepcionDescartada]
                  else [remuneracionComprendida], exigirRetencion⟩,
  ⟨⟨ct "155", 2⟩, [aguinaldoDiciembre, beneficiarioComprendido, porcionDentroDelMinimo],
    excluirRetencion⟩
]

/-- Enumera subconjuntos de las observaciones permitidas. Solo se presupone aquello
que aparece en el subconjunto. Conviene acotar el vocabulario por el coste exponencial. -/
def escenarios : List α → List (List α)
  | [] => [[]]
  | a :: as =>
    let resto := escenarios as
    resto ++ resto.map (a :: ·)

def admisibleRetencion (datos : List AtomoFiscal) : Bool :=
  !(decide (excepcionDescartada ∈ datos) &&
    [aguinaldoDiciembre, beneficiarioComprendido, porcionDentroDelMinimo].all datos.contains)

def observablesRetencion := [remuneracionComprendida, aguinaldoDiciembre,
  beneficiarioComprendido, porcionDentroDelMinimo, excepcionDescartada]

def incompatiblesRetencion := [[excepcionDescartada, aguinaldoDiciembre,
  beneficiarioComprendido, porcionDentroDelMinimo]]

def buscarRetencion (aplicarExcepcion : Bool) :=
  buscarParSimbolico (retencion aplicarExcepcion) observablesRetencion
    incompatiblesRetencion exigirRetencion excluirRetencion

end CodigoTributario.Investigacion
