import CodigoTributario.Reglamentos.RentaIva
import CodigoTributario.Reglamentos.IndiceFinal

namespace CodigoTributario.Reglamentos.Documentacion
open Lean RentaIva

inductive Materia where
  | firma | cambioEfectivo
  deriving DecidableEq, BEq, Repr

/-- Contenido de los incisos del art. 90 en el corte de diciembre de 2009.
La comparación es textual, no una declaración de vigencia. -/
def materia90 : Nat → Option Materia
  | 4 => some .firma
  | 6 | 7 => some .cambioEfectivo
  | _ => none

def remision28Incorrecta := materia90 4 != some Materia.cambioEfectivo
example : remision28Incorrecta = true := by decide
example : materia90 6 = some .cambioEfectivo := by decide
example : materia90 7 = some .cambioEfectivo := by decide

/-- Magnitudes expresadas en centavos de colón, para no redondear USD.
D.L. 201, art. 1: 875 centavos de colón por dólar. -/
def umbralLegal : Nat := 200 * 875
def umbralReglamentario : Nat := 4970 * 100

def exigeLey (importe : Nat) : Bool := importe >= umbralLegal
def exigeReglaUmbral (importe : Nat) : Bool := importe >= umbralReglamentario

/-- La diferencia es de umbrales, condicionada a interpretar el segundo
párrafo como suficiente para omitir los datos. El primer párrafo remite
a los requisitos del Código; una lectura conforme puede resolverla. -/
def testigoUmbral (importe : Nat) : Bool :=
  exigeLey importe && !exigeReglaUmbral importe

theorem diferencia_umbral : testigoUmbral (300 * 875) = true := by decide
example : testigoUmbral (200 * 875) = true := by decide
example : testigoUmbral (200 * 875 - 1) = false := by decide
example : testigoUmbral umbralReglamentario = false := by decide
def fuenteRAC := "https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf"

def referencia225Derogada : Bool :=
  (IndiceFinal.localizar (ct "225")).any (fun x => x.derogado)

example : referencia225Derogada = true := by native_decide
example : (IndiceFinal.localizar (ct "222")).any (fun x => x.derogado) = false := by native_decide

def hallazgos : List Json :=
  (if remision28Incorrecta then [
    fila "RAC28" "Referencia incorrecta al cambio de domicilio"
    "Reglamento del Código Tributario, art. 28 · Código Tributario, art. 90"
    "El reglamento define el cambio efectivo de domicilio citando el inciso cuarto del Código. En la edición legal de diciembre de 2009, ese inciso regula quién firma el formulario; los incisos sexto y séptimo regulan el cambio efectivo y su comunicación. La referencia no corresponde al asunto que describe. No se cuestiona por ello la totalidad de la definición reglamentaria."
    "Referencia defectuosa" [fuenteRAC ++ "#page=13", fuenteRepo ++ "codigo-tributario-oea.txt#L1721-L1763"]] else []) ++
  (if testigoUmbral (300 * 875) then [
    fila "RAC45" "Umbrales distintos para identificar al comprador en tiquetes"
    "Reglamento del Código Tributario, art. 45 · Código Tributario, arts. 114(b)(7) y 115 · Ley de Integración Monetaria, art. 1"
    "En una venta de 300 dólares, la ley exige identificar al comprador porque el monto supera 200 dólares. El umbral reglamentario de 4,970 colones equivale a 568 dólares. Si se interpreta ese umbral como autorización suficiente para emitir un tiquete sin esos datos, el comprador quedaría sin identificar. Sin embargo, el propio reglamento remite a los requisitos legales; esa remisión permite una lectura conforme. Se comprueba la diferencia de umbrales, no una autorización jurídica de omitir datos."
    "Posible contradicción" [fuenteRAC ++ "#page=18", fuenteRepo ++ "codigo-tributario-oea.txt#L2462-L2469", fuenteRepo ++ "codigo-tributario-oea.txt#L2537-L2555", "https://www.asamblea.gob.sv/leyes-y-decretos/view/343"]] else [])

  ++ (if referencia225Derogada then [
    fila "RAC135" "Referencia derogada en los requisitos de las fianzas"
    "Reglamento del Código Tributario, art. 135 · Código Tributario, arts. 222 y 225"
    "El reglamento especifica cláusulas para garantías otorgadas bajo los artículos 222 y 225. En el Código de diciembre de 2009, el artículo 225 sobre la garantía vinculada a la rebaja de retención figura derogado. El artículo 222 sigue regulando otra garantía y remite al reglamento. Por eso la derogación de la primera referencia no permite afirmar que todas las exigencias reglamentarias de las fianzas carezcan de fundamento."
    "Referencia defectuosa" [fuenteRAC ++ "#page=60", fuenteRepo ++ "codigo-tributario-oea.txt#L7141-L7167", fuenteRepo ++ "codigo-tributario-oea.txt#L7183-L7188"]] else [])

example : hallazgos.length = 3 := by native_decide

end CodigoTributario.Reglamentos.Documentacion
