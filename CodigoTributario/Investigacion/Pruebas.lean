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

example : (buscarRetencion false).isSome = true := by native_decide
example : (buscarRetencion true).isNone = true := by native_decide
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

example : ((cierreCertificado clasificacion entrada).val.reverse.map
    fun r => (r.hecho, r.origen)) = traza := by native_decide

example : (buscarParSimbolico cadena [1] [] 4 5).map Prod.fst = some [1] := by native_decide

/-- Sin una base observable, ni siquiera un ciclo permite inventar los objetivos. -/
private def ciclo : List (Implicacion Nat) := [
  ⟨⟨⟨0, "prueba"⟩, 1⟩, [2], 3⟩, ⟨⟨⟨0, "prueba"⟩, 2⟩, [3], 2⟩]
example : (buscarParSimbolico ciclo [1] [] 2 3).isNone := by native_decide

private def repetidas : List (Implicacion Nat) := [
  ⟨⟨⟨0, "prueba"⟩, 3⟩, [2, 2], 3⟩, ⟨⟨⟨0, "prueba"⟩, 4⟩, [], 2⟩]
example : (deducirIndexado repetidas []).map Resultado.hecho = [3, 2] := by native_decide
example : (buscarParSimbolico repetidas [] [[]] 2 3).isNone := by native_decide
example : (buscarParSimbolico cadena [1, 6, 7] [[1, 6], [1, 7]] 4 5).map Prod.fst =
    some [1] := by native_decide

/-- Contraste con las 32 entradas del piloto histórico y sus dos políticas. -/
example : (escenarios observablesRetencion).all (fun d =>
    admisibleRetencion d == !incompatiblesRetencion.any (fun g => g.all d.contains)) := by decide
example : [false, true].all (fun politica =>
    (buscarRetencion politica).isSome ==
    (buscarPar (retencion politica) (escenarios observablesRetencion)
      admisibleRetencion exigirRetencion excluirRetencion).isSome) := by native_decide

/-- 64 observaciones ajenas a la cadena; una sola hoja simbólica, frente a 2^65 casos. -/
example : (buscarParSimbolico cadena (1 :: (List.range 64).map (· + 10)) [] 4 5).isSome := by
  native_decide

end CodigoTributario.Investigacion
