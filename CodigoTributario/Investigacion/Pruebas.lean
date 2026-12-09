import CodigoTributario.Investigacion.Piloto

namespace CodigoTributario.Investigacion
open AtomoFiscal

private def entrada := [servicioPublicoIndividualizado, servicioInherenteAlEstado]
private def traza := (deducir clasificacion entrada).reverse.map fun r => (r.hecho, r.origen)

example : traza = [
    (servicioInherenteAlEstado, .dato), (servicioPublicoIndividualizado, .dato),
    (tasa, .clausula ⟨ct "14", 1⟩ entrada),
    (tributo, .clausula ⟨ct "12", 1⟩ [tasa]),
    (prestacionPecuniariaExigible, .clausula ⟨ct "11", 1⟩ [tributo])] := by decide

example : prestacionPecuniariaExigible ∉
    (deducir clasificacion [servicioPublicoIndividualizado]).map Resultado.hecho := by decide

example : (buscarRetencion false).isSome = true := by decide
example : (buscarRetencion true).isNone = true := by decide
example : admisibleRetencion [aguinaldoDiciembre, beneficiarioComprendido,
    porcionDentroDelMinimo, excepcionDescartada] = false := by decide

/-- Teoría sintética: el choque no se alcanza con un único paso de inferencia.
Los identificadores del decreto 0 son exclusivos de esta prueba. -/
private def cadena : List (Implicacion Nat) := [
  ⟨⟨⟨0, "prueba"⟩, 1⟩, [2, 3], 4⟩,
  ⟨⟨⟨0, "prueba"⟩, 2⟩, [1], 2⟩,
  ⟨⟨⟨0, "prueba"⟩, 3⟩, [1], 3⟩,
  ⟨⟨⟨0, "prueba"⟩, 4⟩, [3], 5⟩]
example : (buscarPar cadena [[], [1]] (fun _ => true) 4 5).map Prod.fst = some [1] := by decide
example : (buscarPar cadena [[], [1]] (fun d => d.isEmpty) 4 5).isNone = true := by decide

end CodigoTributario.Investigacion
