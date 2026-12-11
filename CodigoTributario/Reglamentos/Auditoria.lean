import CodigoTributario.Reglamentos.Documentacion
import CodigoTributario.Reglamentos.VigenciaReglamentaria
import CodigoTributario.Reglamentos.ClausulasIntegradas
import CodigoTributario.Reglamentos.ClausulasCalculos
import CodigoTributario.Reglamentos.Responsabilidad
import CodigoTributario.Reglamentos.Cobertura
import CodigoTributario.Reglamentos.Barrido
import CodigoTributario.Reglamentos.Cuantias
import CodigoTributario.Reglamentos.Comparaciones
import CodigoTributario.Reglamentos.RentaIva
import CodigoTributario.Reglamentos.Codigo
import CodigoTributario.Investigacion.Simbolico
import Lean

namespace CodigoTributario.Reglamentos.Auditoria
open Lean Investigacion

/-- El deber y su referencia no son lo mismo. Se compara el contenido de la
cláusula citada, no solo si el literal existe. -/
inductive Deber where
  | informarPerdida | reconstruirContabilidad
  deriving DecidableEq, Repr, Hashable

inductive Literal149 where
  | a | b
  deriving DecidableEq, Repr, Hashable

def Literal149.texto : Literal149 → String
  | .a => "a"
  | .b => "b"

def Deber.texto : Deber → String
  | .informarPerdida => "informar la pérdida de registros"
  | .reconstruirContabilidad => "reconstruir la contabilidad"

def deberLegal : Literal149 → Deber
  | .a => .informarPerdida
  | .b => .reconstruirContabilidad

structure Remision where
  inciso : Nat
  literal : Literal149
  deberDescrito : Deber
  deriving DecidableEq, Repr

def referencias90 : List Remision := [
  ⟨1, .a, .reconstruirContabilidad⟩,
  ⟨2, .b, .informarPerdida⟩]

def compatible (r : Remision) : Bool := decide (deberLegal r.literal = r.deberDescrito)
def errores (rs : List Remision) : List Remision := rs.filter (fun r => !compatible r)

theorem referencia_correcta_iff (r : Remision) :
    compatible r = true ↔ deberLegal r.literal = r.deberDescrito := by
  simp [compatible]

def corregir (r : Remision) : Remision :=
  { r with literal := if r.deberDescrito = .informarPerdida then .a else .b }

theorem correccion_coherente (r : Remision) : compatible (corregir r) = true := by
  cases r with
  | mk i l d => cases d <;> rfl

example : (errores referencias90).length = 2 := by decide
example : errores (referencias90.map corregir) = [] := by decide

/-- Las cláusulas de la ley conservan las coordenadas de la edición histórica;
los ordinales de D.E. 117 se documentan separadamente en el cotejo. -/
inductive Atomo where
  | perdida | solicitudReconstruccion | avisoPerdida
  | deberInformar | deberReconstruir | presentarEvaluacion | acreditarPerdida
  | plazoInferiorDiez | plazoIncumpleMinimo
  deriving DecidableEq, Repr, Hashable

open Atomo

def reglasPerdida : List (Implicacion Atomo) := [
  ⟨⟨ct "149", 2⟩, [perdida], deberInformar⟩,
  ⟨⟨ct "149", 3⟩, [perdida], deberReconstruir⟩,
  ⟨⟨⟨117, "90"⟩, 1⟩, [deberReconstruir, solicitudReconstruccion], presentarEvaluacion⟩,
  ⟨⟨⟨117, "90"⟩, 2⟩, [deberInformar, avisoPerdida], acreditarPerdida⟩,
  ⟨⟨ct "149", 3⟩, [deberReconstruir, plazoInferiorDiez], plazoIncumpleMinimo⟩]

/-- Un escenario hipotético permite comprobar el umbral legal sin atribuir
al reglamento una duración que no establece. -/
def buscarPlazo := buscarParSimbolico reglasPerdida
  [perdida, solicitudReconstruccion, plazoInferiorDiez] [] presentarEvaluacion plazoIncumpleMinimo

example : buscarPlazo.isSome = true := by native_decide
example : (buscarParSimbolico reglasPerdida
    [perdida, solicitudReconstruccion] [] presentarEvaluacion plazoIncumpleMinimo).isNone = true := by
  native_decide
example : (buscarParSimbolico reglasPerdida [perdida, solicitudReconstruccion, avisoPerdida]
    [] presentarEvaluacion acreditarPerdida).isSome = true := by native_decide
example : (buscarParSimbolico reglasPerdida [perdida] [] presentarEvaluacion acreditarPerdida).isNone = true := by
  native_decide

/-- Art. 147(a): cotejo de las dos lecturas en el punto discutido, no inventario
exhaustivo de derogaciones. No se convierte una lectura en vigencia legal. -/
def rentaHacienda : List Nat := [118, 119, 120]
def rentaEregulations : List Nat := [118, 199, 120]
def soloEn (a b : List Nat) : List Nat := a.filter (fun n => !b.contains n)

example : soloEn rentaHacienda rentaEregulations = [119] := by decide
example : soloEn rentaEregulations rentaHacienda = [199] := by decide

def fuenteHacienda := "https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5854_Reglamento%20aplicacion%20Codigo%20Tributario.pdf"
def fuenteEregulations := "https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf"
def fuenteIndes := "https://sgas.indes.gob.sv/secure_docs/leyesvinculadas/Reglamento%20aplicacion%20Codigo%20Tributario.pdf"

def Remision.descripcion (r : Remision) : String :=
  s!"El inciso {r.inciso} del reglamento cita el literal {r.literal.texto}) para {r.deberDescrito.texto}, pero ese literal trata de {(deberLegal r.literal).texto}. El contenido corresponde al literal {(corregir r).literal.texto})."

def hallazgo (id titulo articulos descripcion clase : String) (fuentes : List String) : Json :=
  Json.mkObj [
    ("id", toJson id), ("titulo", toJson titulo), ("articulos", toJson articulos),
    ("descripcion", toJson descripcion), ("clase", toJson clase),
    ("corte", toJson ("D.E. 117 (2001) y edición del Código de diciembre de 2009; vigencia actual no certificada" : String)),
    ("fuentes", toJson fuentes)]

def hallazgos : List Json :=
  (if (errores referencias90).isEmpty then [] else [
    hallazgo "RAC90" "Dos referencias invertidas al perder registros contables"
      "Reglamento del Código Tributario, art. 90 · Código Tributario, art. 149"
      (String.intercalate " " ((errores referencias90).map Remision.descripcion) ++
        " La obligación legal de reconstruir conserva su plazo mínimo de diez días. Es un problema de remisión, no una prueba de que el reglamento haya reducido el plazo.")
      "Referencia defectuosa"
      [fuenteHacienda ++ "#page=57", fuenteIndes ++ "#page=58",
       "https://github.com/jnmarti/lean-tax-sv/blob/main/fuentes/codigo-tributario-oea.txt#L4122-L4129"]]) ++
  (if (soloEn rentaHacienda rentaEregulations).isEmpty && (soloEn rentaEregulations rentaHacienda).isEmpty then [] else [
    hallazgo "RAC147" "Dos ediciones discrepan sobre cuál artículo del reglamento de Renta fue derogado"
      "Reglamento del Código Tributario, art. 147(a) · Reglamento de Renta, D.E. 101"
      (s!"En la secuencia examinada, la copia de Hacienda contiene {(soloEn rentaHacienda rentaEregulations)} y la de eRegulations contiene {(soloEn rentaEregulations rentaHacienda)}. Además, la copia de eRegulations incluye el artículo 84 y la de Hacienda no. La copia judicial incluye tanto 84 como 119. Debe cotejarse el Diario Oficial antes de afirmar cuáles disposiciones quedaron derogadas.")
      "Diferencia documental" [fuenteHacienda ++ "#page=85", fuenteEregulations ++ "#page=63", VigenciaReglamentaria.judicialFuente]])

def informe : Json := Json.mkObj [
  ("alcance", toJson ("Cotejo parcial de remisiones, obligaciones y derogaciones; no certifica vigencia integral." : String)),
  ("hallazgos", Json.arr (hallazgos ++ RentaIva.hallazgos ++ Comparaciones.hallazgos ++ Cuantias.hallazgos ++ Barrido.hallazgos ++ Responsabilidad.hallazgos ++ Documentacion.hallazgos ++ ClausulasRAC.hallazgos ++ ClausulasRAC.hallazgosRemisiones ++ ClausulasRentaIva.hallazgos).toArray),
  ("cobertura", Cobertura.informe),
  ("indiceReferencial", IndiceFinal.informe),
  ("reglasClausulasRAC", ClausulasRAC.informe),
  ("reglasClausulasRentaIva", ClausulasRentaIva.informe),
  ("enlacesClausulas", ClausulasIntegradas.informe),
  ("detalleRAC", DetalleRAC.informe),
  ("detalleRentaIva", DetalleRentaIva.informe),
  ("vigenciaReglamentaria", VigenciaReglamentaria.informe),
  ("remisionesComprobadas", toJson (referencias90.length + RentaIva.referenciasIVA.length + 2))]

example : hallazgos.length = 2 := by native_decide

end CodigoTributario.Reglamentos.Auditoria
