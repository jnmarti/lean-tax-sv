import CodigoTributario.Renta.Vigencia
import CodigoTributario.ReformasPosteriores
import Lean

namespace CodigoTributario.RevisionHallazgos
open Lean Std.Time

/-- Clasificación documental, no sentencia ni certificación de vigencia. -/
inductive Estado where
  | remision | reutilizada | diferenciaDocumental | transitoria | editorial | condicional | reforma
  deriving DecidableEq, Repr

def Estado.nombre : Estado → String
  | .remision => "remision_persistente"
  | .reutilizada => "remision_reutilizada"
  | .diferenciaDocumental => "diferencia_documental"
  | .transitoria => "transitoria"
  | .editorial => "error_edicion"
  | .condicional => "conflicto_condicional"
  | .reforma => "resuelto_por_reforma"

structure Revision where
  id : Nat
  estado : Estado
  articulos : String
  corte : String
  explicacion : String
  fuentes : List String
  deriving Repr

/-- ID = posición (desde 1) en findings de informes/historico-2009.json.
No renumerar ni eliminar entradas; revisar cada nueva edición por separado. -/
def revisiones : List Revision := [
  ⟨1, .remision, "CT 249-A(a) → 149-B", "CT 2024; D.L. 233 de 2009, art. 75", "El decreto original y el texto de 2024 citan 149-B, pero los literales están en 149-C. No se sustituye la referencia por interpretación.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=173", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=89", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/894CF.HTML"]⟩,
  ⟨2, .reutilizada, "Renta 105-A → 72", "Renta 2025; D.L. 957 art. 7", "El art. 72 volvió a tener texto relativo a utilidades distribuidas, no a la declaración del anticipo. Que exista el número no repara la remisión al antiguo numeral 6. Revisar CT 151–153 y 247.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=45", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=54", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9371A.HTML?embedded=true"]⟩,
  ⟨3, .remision, "Renta 105-A → 107", "Renta 2025", "El 107 continúa marcado como derogado; revisar el régimen sancionador y de reincidencia del Código.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=54", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf"]⟩,
  ⟨4, .remision, "IVA 18(a) → 97", "IVA compilación posterior a D.L. 498 (2013)", "La referencia y la derogación del 97 subsisten en la edición cotejada. Revisar CT 107 y el régimen DTE; no equivale a una corrección expresa.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=10", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=40", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf"]⟩,
  ⟨5, .remision, "IVA 18(a) → 100", "IVA compilación posterior a D.L. 498 (2013)", "El 100 sigue derogado en la edición cotejada; CT 110 regula ajustes documentales.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=10", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=41", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf"]⟩,
  ⟨6, .remision, "IVA 18, bloque 7 → 97", "IVA compilación posterior a D.L. 498 (2013)", "Sigue la referencia al artículo derogado en la edición cotejada; contrastar CT 107 y 119-B/G.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=11", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=40", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf"]⟩,
  ⟨7, .diferenciaDocumental, "IVA 45(h) → 44", "IVA compilación posterior a D.L. 498 (2013)", "La otra compilación describe agua y alcantarillado en 45(h), sin la referencia histórica al 44. La redacción resulta extraña bajo importaciones; falta cotejar los decretos originales y la edición de 2019. No se declara corregido por reforma.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=18"]⟩,
  ⟨8, .remision, "IVA 49 → 97", "IVA compilación posterior a D.L. 498 (2013)", "Sigue la cita al 97 derogado; revisar CT 107 para documentación.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=22", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=40", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf"]⟩,
  ⟨9, .remision, "IVA 57 → 97", "IVA compilación posterior a D.L. 498 (2013)", "Sigue la cita al 97 derogado; revisar CT 107 y DTE.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=24", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=40", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf"]⟩,
  ⟨10, .remision, "IVA 62 → 100", "IVA compilación posterior a D.L. 498 (2013)", "Sigue la cita al 100 derogado; revisar CT 110.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=26", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=41", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf"]⟩,
  ⟨11, .transitoria, "IVA 171 → 73", "IVA compilación posterior a D.L. 498 (2013)", "La cita subsiste, pero el plazo del 171 se cuenta desde la vigencia inicial de la ley de 1992; no es un deber periódico nuevo. Revisar efectos históricos antes de descartarlo en expedientes antiguos.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=48", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=34"]⟩,
  ⟨12, .editorial, "Renta 130-A / 132-A", "D.L. 250 de 1992, arts. 15 y 17; Renta 2025", "El decreto creó dos artículos distintos: 130-A (derogatoria) y 132-A (utilidades 1990–1991). La segunda etiqueta de la edición OEA es errónea.", ["https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/1062D2.HTML", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf"]⟩,
  ⟨13, .condicional, "Renta 29(7) vs 38", "Renta 2025; D.L. 957 arts. 1 y 4", "El umbral cambió a US$9 100. En una lectura literal, remuneración exclusivamente laboral de US$5 000 de persona natural domiciliada sin retención correspondiente activa ambas reglas; falta resolver especialidad.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=20", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=39", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9371A.HTML?embedded=true"]⟩,
  ⟨14, .condicional, "Renta 29(7) vs 53", "Renta 2025; D.L. 957", "El mismo umbral permite un ejemplo con beneficiario no domiciliado y renta salvadoreña sin retención; no se concluye que la exclusión general prevalezca.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=20", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=42", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9371A.HTML?embedded=true"]⟩,
  ⟨15, .condicional, "Renta 29(7) vs CT 158", "Renta 2025; CT 2024", "Ejemplo de US$5 000 de renta local gravable exclusivamente laboral de no domiciliado sin retención. Hay que establecer la relación entre la exclusión general y el deber especial.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=20", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=98"]⟩,
  ⟨16, .reforma, "Renta 35 incisos 1 y 2", "D.L. 957, ejercicio 2012; modelo fase I", "El segundo inciso se derogó a partir del ejercicio 2012 y cambió la tabla del 37. El comparador temporal ya no encuentra el par; no se elimina el hallazgo de 2009.", ["https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9371A.HTML?embedded=true", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf"]⟩,
  ⟨17, .condicional, "Renta 40 vs CT 158", "Renta 2025; CT 2024", "5% frente a 20% si coinciden la renta bruta de un evento y el pago gravado a conjunto no domiciliado y no hay exclusión ni tasa especial. No se presume doble cobro ni prevalencia.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=39", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=96"]⟩,
  ⟨18, .reforma, "CT 68 vs Renta 27(a)", "D.L. 969, arts. 1–3; ventana 23–31 marzo 2024", "Se excluyen valores de fuente exterior acreditada y se derogan los incisos 2 a 4 del 27. El par antiguo de crédito por depósito extranjero no se aplica bajo dichos presupuestos; no basta que el banco esté fuera del país.", ["https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/100667.HTML", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf"]⟩,
  ⟨19, .condicional, "Renta 4(5) vs CT 159", "Renta 2025; CT 2024", "Exención de intereses de depósito de persona natural domiciliada bajo las condiciones del 4(5) frente a carácter definitivo de retención del 10% ya practicada. Antes de alegar choque, determinar si procedía retener; cotejar la guía DG-002/2011.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=99", "https://transparencia.mh.gob.sv/laip/es/Temas/Ley_de_Acceso_a_Informacion_Publica/Marco_Normativo/Administracion_Tributaria.html"]⟩,
  ⟨20, .condicional, "IVA 17(p) vs CT 162", "IVA compilación posterior a D.L. 498; CT 2024", "La exclusión de servicios laborales y la retención por dietas subsisten en los textos cotejados. Debe acreditarse si la dieta es remuneración laboral o servicio gravable y si se aplica el régimen de retención.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/DC5100_LEY_DE_IMPUESTO_A_LA_TRANSFERENCIA_DE_BIENES_MUEBLES_Y_A_LA_PRESTACION_DE_SERVICIOS_-IVA.pdf#page=10", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=101"]⟩,
  ⟨21, .editorial, "CT 235(d) vs 238(d)", "D.L. 233 de 2009, arts. 66–67; CT 2024", "El decreto ya reformó 235(d) para sancionar falta de aviso societario con ocho salarios; 238(d) regula el error aritmético con 10% y mínimo dos salarios. No son la misma conducta. La compilación histórica no incorporó correctamente ambas reformas.", ["https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/894CF.HTML", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=153", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=155"]⟩,
  ⟨22, .condicional, "Renta 105-A vs CT 247(d)", "Renta 2025; CT 2024", "Los mínimos literales de ¢1000 y ¢980 subsisten, pero 105-A depende de la antigua declaración del 72(6), hoy reutilizado. No se presume aplicabilidad concurrente ni acumulación de sanciones.", ["https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/LEY-DE-IMPUESTO-SOBRE-LA-RENTA-ACTUALIZADA-CON-EL-D.-O.-N%C2%B0-79-T.-447-30-DE-ABRIL-DE-2025.pdf#page=54", "https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf#page=171", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9371A.HTML?embedded=true"]⟩
]

/-- Literal de art. 29(7) tras D.L. 957; importes en centavos de dólar.
No impone precedencia frente a las obligaciones especiales. -/
def exclusion29 (remuneracion : Nat) (soloLaboral personaNatural : Bool) : Bool :=
  remuneracion ≤ 910000 && soloLaboral && personaNatural

/-- Testigo de los pares 13–15. Los hechos de renta local y gravable son
adicionales donde corresponde. No decide si jurídicamente procede declarar. -/
def choqueDeclaracion (remuneracion : Nat) (soloLaboral personaNatural
    sinRetencion deberEspecial : Bool) : Bool :=
  exclusion29 remuneracion soloLaboral personaNatural && sinRetencion && deberEspecial

/-- Una sola consecuencia monetaria, bajo hipótesis de concurrencia.
Se comparan los numeradores exactos de los porcentajes (misma base). -/
def diferenciaTasas (base tasaA tasaB : Nat) (concurren : Bool) : Bool :=
  concurren && base * tasaA != base * tasaB

/-- Distinción formal entre la remisión inexistente y el número reutilizado
para una materia diferente. El último caso no repara la remisión. -/
inductive Destino where
  | ausente | materiaDistinta | pertinente
  deriving DecidableEq, Repr

def remisionReparada (d : Destino) : Bool := d == .pertinente

/-- El art. 235(d) del D.L. 233 regula un hecho distinto del art. 238(d).
El filtro no compara importes de sanciones por conductas diferentes. -/
inductive Conducta where
  | avisoSocietario | errorAritmetico
  deriving DecidableEq, Repr

def compararConducta (a b : Conducta) : Bool := a == b

/-- Consulta localizada de la exclusión por fuente exterior. No extiende
la ventana documental ni deduce la fuente a partir del domicilio del banco. -/
def depositoExterior18 (fecha : PlainDate) (fuente : Reformas.FuenteValor) : Option Bool :=
  (Reformas.efectosRenta969 fecha fuente true).map (fun e => e.excluidoPorNumeral4)

def Revision.json (r : Revision) : Json :=
  Json.mkObj [("id", toJson r.id), ("estado", toJson r.estado.nombre),
    ("articulos", toJson r.articulos), ("corte", toJson r.corte),
    ("explicacion", toJson r.explicacion), ("fuentes", toJson r.fuentes)]

def informe : Json :=
  Json.mkObj [("version", toJson ("revision-fase-ii-2026-12-10" : String)),
    ("alcance", toJson ("Cotejos documentales de fechas distintas; no auditoría integral vigente." : String)),
    ("hallazgos", Json.arr (revisiones.map Revision.json).toArray)]

example : revisiones.map Revision.id = (List.range 22).map (· + 1) := by decide
example : revisiones.all (fun r => !r.fuentes.isEmpty) = true := by decide
example : remisionReparada .materiaDistinta = false := by decide
example : remisionReparada .ausente = false := by decide
example : remisionReparada .pertinente = true := by decide
example : choqueDeclaracion 500000 true true true true = true := by decide
example : choqueDeclaracion 910000 true true true true = true := by decide
example : choqueDeclaracion 910001 true true true true = false := by decide
example : choqueDeclaracion 500000 true true false true = false := by decide
example : compararConducta .avisoSocietario .errorAritmetico = false := by decide
example : diferenciaTasas 100000 5 20 true = true := by decide
example : diferenciaTasas 100000 0 10 true = true := by decide
example : diferenciaTasas 100000 0 10 false = false := by decide
example : RentaTemporal.conflictoHistorico35 = true := by native_decide
example : RentaTemporal.conflicto35 2012 20120401 = .unica false := by native_decide
example : RentaTemporal.conflicto35 2011 20120401 = .sinCobertura := by native_decide
example : depositoExterior18 date("2024-03-25") .exterior = some true := by native_decide
example : depositoExterior18 date("2024-03-25") .sinDeterminar = none := by native_decide
example : depositoExterior18 date("2024-03-22") .exterior = none := by native_decide

end CodigoTributario.RevisionHallazgos
