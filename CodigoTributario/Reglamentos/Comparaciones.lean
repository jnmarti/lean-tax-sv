import CodigoTributario.Reglamentos.RentaIva
import CodigoTributario.Iva.Reglas

namespace CodigoTributario.Reglamentos.Comparaciones
open Lean Investigacion RentaIva

inductive Hecho where
  | escolaridadElegible | sinAnexos | conservadosSeisAnios | estudianteProfesional
  | cumpleLeyRenta | incumpleRegRenta
  | autoconsumo | equivalenteAutorizado | sinFactura | cumpleLeyIva | incumpleRegIva
  | profesionalLiberal | rentaRetenida | excluidoLeyAnticipo | excluidoRegAnticipo
  deriving DecidableEq, Hashable, Repr

open Hecho

/-- Los hechos de elegibilidad incluyen todos los demás requisitos legales.
El documento equivalente no es una factura ni un CCF ni una nota de débito.
Las dos conclusiones se refieren a la misma operación. -/
def reglas : List (Implicacion Hecho) := [
  ⟨⟨lisr "33", 10⟩, [escolaridadElegible, sinAnexos, conservadosSeisAnios], cumpleLeyRenta⟩,
  ⟨⟨⟨101,"39"⟩,2⟩, [escolaridadElegible, estudianteProfesional, sinAnexos], incumpleRegRenta⟩,
  ⟨⟨iva "58", 2⟩, [autoconsumo, equivalenteAutorizado, sinFactura], cumpleLeyIva⟩,
  ⟨⟨⟨83,"20"⟩,1⟩, [autoconsumo, sinFactura], incumpleRegIva⟩,
  ⟨⟨ct "151", 10⟩, [profesionalLiberal, rentaRetenida], excluidoLeyAnticipo⟩,
  ⟨⟨⟨117,"92"⟩,1⟩, [profesionalLiberal, rentaRetenida], excluidoRegAnticipo⟩
]

def buscarRenta := buscarParSimbolico reglas
  [escolaridadElegible, sinAnexos, conservadosSeisAnios, estudianteProfesional] [] cumpleLeyRenta incumpleRegRenta

def buscarIva := buscarParSimbolico reglas
  [autoconsumo, equivalenteAutorizado, sinFactura] [] cumpleLeyIva incumpleRegIva

def buscarConcordancia := buscarParSimbolico reglas
  [profesionalLiberal, rentaRetenida] [] excluidoLeyAnticipo excluidoRegAnticipo

theorem testigo_anexos_escolares : buscarRenta.isSome = true := by native_decide
theorem testigo_documento_equivalente : buscarIva.isSome = true := by native_decide
theorem concordancia_retencion_anticipo : buscarConcordancia.isSome = true := by native_decide

example : (buscarParSimbolico reglas
  [escolaridadElegible, sinAnexos, estudianteProfesional] [] cumpleLeyRenta incumpleRegRenta).isNone = true := by native_decide
example : (buscarParSimbolico reglas
  [autoconsumo, sinFactura] [] cumpleLeyIva incumpleRegIva).isNone = true := by native_decide
example : (buscarParSimbolico reglas
  [profesionalLiberal] [] excluidoLeyAnticipo excluidoRegAnticipo).isNone = true := by native_decide

/-- La asignación reglamentaria de créditos comunes no elimina por sí sola el
tope legal del reintegro. Se conserva el cálculo legal existente. -/
example : reintegroExportadorMixtoIva 400 1000 2000 = some 130 := by decide
example : reintegroExportadorMixtoIva 100 1000 2000 = some 50 := by decide

def hallazgos : List Json :=
  (if estadoLista .renta "39" == .noEnumerado && buscarRenta.isSome then [
    fila "RIR39" "Documentos escolares: adjuntar o conservar"
    "Reglamento de Renta, art. 39 · Ley de Renta, art. 33"
    "Una persona que cumple todos los requisitos de la deducción por estudios de un hijo, guarda los documentos durante seis años y presenta su declaración sin anexarlos cumple la regla legal de 2009. El reglamento exige adjuntar pruebas de edad, estado civil y asistencia a la declaración. La ley dispensa expresamente de anexar documentos; conservarlos sigue siendo obligatorio."
    "Posible contradicción" [fuenteRenta,fuenteRepo ++ "ley-impuesto-renta-oea.txt#L1759-L1773"]] else []) ++
  (if estadoLista .iva "20" == .noEnumerado && buscarIva.isSome then [
    fila "RIVA20" "Factura o documento equivalente para el autoconsumo"
    "Reglamento de IVA, art. 20 · Ley de IVA, art. 58"
    "Si una empresa documenta un retiro de bienes o autoconsumo con un documento equivalente expresamente autorizado por la Administración, distinto de la factura y de los documentos prohibidos, cumple la ley de 2009. La lectura literal del reglamento exige factura de consumidor final en cada caso. Ambos coinciden en que el autoconsumo no genera crédito fiscal. La autorización es una condición del ejemplo, no una afirmación de que exista en un caso real."
    "Posible contradicción" [fuenteIva,fuenteRepo ++ "ley-iva-oea.txt#L1301-L1306"]] else [])

example : hallazgos.length = 2 := by native_decide

end CodigoTributario.Reglamentos.Comparaciones
