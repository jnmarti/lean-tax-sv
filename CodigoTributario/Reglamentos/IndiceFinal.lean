import CodigoTributario.Renta.Datos
import CodigoTributario.Iva.Datos
import Lean

namespace CodigoTributario.Reglamentos.IndiceFinal
open Lean

/-- Localización y objetivos temáticos de cotejo; no afirma equivalencia
semántica, vigencia ni que cada objetivo sea una remisión literal. -/
structure Entrada where
  norma : String
  articulo : String
  lineaWeb : Nat
  pagina : Nat
  tema : String
  objetivos : List ArticuloId
  deriving Repr

def entradas : List Entrada := [
  ⟨"RIR", "1", 25, 0, "Objeto reglamentario", [⟨134, "1"⟩]⟩,
  ⟨"RIR", "13", 120, 0, "Recuperación de bienes vendidos a plazos", [⟨134, "2"⟩, ⟨134, "24"⟩]⟩,
  ⟨"RIR", "14", 123, 0, "Arrendamiento pagado en especie", [⟨134, "2"⟩]⟩,
  ⟨"RIR", "15", 126, 0, "Habitualidad", [⟨134, "14"⟩]⟩,
  ⟨"RIR", "16", 130, 0, "Costo histórico de adquisición", [⟨134, "14"⟩]⟩,
  ⟨"RIR", "18", 160, 0, "Utilidades de entidad exenta", [⟨134, "4"⟩, ⟨134, "25"⟩]⟩,
  ⟨"RIR", "19", 165, 0, "Reservas y distribución", [⟨134, "31"⟩, ⟨134, "25"⟩]⟩,
  ⟨"RIR", "20", 168, 0, "Consolidación de sucursales", [⟨134, "16"⟩, ⟨134, "17"⟩]⟩,
  ⟨"RIR", "22", 175, 0, "Derechos reales", [⟨134, "2"⟩]⟩,
  ⟨"RIR", "23", 178, 0, "Interés y presunción", [⟨134, "2"⟩, ⟨134, "16"⟩]⟩,
  ⟨"RIR", "24", 179, 0, "Contraprestación por no hacer", [⟨134, "2"⟩]⟩,
  ⟨"RIR", "25", 182, 0, "Renta vitalicia", [⟨134, "2"⟩]⟩,
  ⟨"RIR", "26", 195, 0, "Ingresos del seguro", [⟨134, "2"⟩, ⟨134, "24"⟩]⟩,
  ⟨"RIR", "27", 199, 0, "Obras plurianuales", [⟨134, "24"⟩]⟩,
  ⟨"RIR", "28", 202, 0, "Ingresos excluidos", [⟨134, "3"⟩]⟩,
  ⟨"RIR", "30", 208, 0, "Casa de habitación", [⟨134, "4"⟩]⟩,
  ⟨"RIR", "31", 218, 0, "Costos necesarios", [⟨134, "28"⟩]⟩,
  ⟨"RIR", "33", 226, 0, "Reservas del seguro", [⟨134, "28"⟩, ⟨134, "31"⟩]⟩,
  ⟨"RIR", "34", 252, 0, "Renta neta de exportación", [⟨134, "16"⟩, ⟨134, "28"⟩]⟩,
  ⟨"RIR", "35", 253, 0, "Maquinaria", [⟨134, "30"⟩]⟩,
  ⟨"RIR", "37", 260, 0, "Datos de deuda incobrable", [⟨134, "31"⟩]⟩,
  ⟨"RIR", "141", 562, 0, "Aportes patronales", [⟨134, "32"⟩]⟩,
  ⟨"RIR", "144", 574, 0, "Entrada en vigor", []⟩,
  ⟨"RIVA", "1", 13, 0, "Objeto reglamentario", [⟨296, "1"⟩]⟩,
  ⟨"RIVA", "2", 15, 0, "Definiciones", [⟨296, "4"⟩, ⟨296, "5"⟩, ⟨296, "16"⟩, ⟨296, "17"⟩]⟩,
  ⟨"RIVA", "3", 60, 0, "Sigla del impuesto", [⟨296, "1"⟩]⟩,
  ⟨"RIVA", "6", 84, 0, "Definiciones de servicios", [⟨296, "17"⟩]⟩,
  ⟨"RIVA", "7", 100, 0, "Definiciones de prestaciones", [⟨296, "18"⟩]⟩,
  ⟨"RIVA", "8", 108, 0, "Venta de residuos", [⟨296, "22"⟩]⟩,
  ⟨"RIVA", "10", 115, 0, "Opción de inscripción", [⟨296, "28"⟩, ⟨296, "30"⟩]⟩,
  ⟨"RIVA", "16", 134, 0, "Calificación técnica de exenciones", [⟨296, "45"⟩, ⟨296, "46"⟩]⟩,
  ⟨"RIVA", "18", 144, 0, "Conversión en importación", [⟨296, "48"⟩]⟩,
  ⟨"RIVA", "19", 149, 0, "Crédito en importación", [⟨296, "57"⟩]⟩,
  ⟨"RIVA", "21", 155, 0, "Gastos generales necesarios", [⟨296, "65"⟩]⟩,
  ⟨"RIVA", "25", 161, 0, "Crédito excluido del costo", [⟨296, "65"⟩, ⟨296, "70"⟩]⟩,
  ⟨"RIVA", "26", 169, 0, "Transferencia de activo fijo", [⟨296, "71"⟩, ⟨230, "107"⟩]⟩,
  ⟨"RIVA", "29", 177, 0, "Exportación y documentos aduaneros", [⟨296, "74"⟩, ⟨296, "75"⟩]⟩,
  ⟨"RIVA", "50", 263, 0, "Crédito transitorio de inventarios", [⟨296, "168"⟩]⟩,
  ⟨"RIVA", "51", 265, 0, "Contratos anteriores", [⟨296, "170"⟩]⟩,
  ⟨"RIVA", "52", 273, 0, "Entrada en vigor", []⟩,
  ⟨"RAC", "24", 397, 12, "Inscripción", [⟨230, "86"⟩]⟩,
  ⟨"RAC", "25", 405, 12, "Tarjeta de contribuyente", [⟨230, "86"⟩, ⟨296, "65"⟩]⟩,
  ⟨"RAC", "26", 414, 12, "Avisos societarios", [⟨230, "86"⟩]⟩,
  ⟨"RAC", "27", 421, 12, "Cambio de datos", [⟨230, "86"⟩, ⟨230, "87"⟩]⟩,
  ⟨"RAC", "28", 426, 13, "Cambio efectivo de domicilio", [⟨230, "90"⟩]⟩,
  ⟨"RAC", "29", 433, 13, "Requerimiento de dirección", [⟨230, "90"⟩, ⟨230, "173"⟩, ⟨230, "54"⟩, ⟨230, "55"⟩]⟩,
  ⟨"RAC", "30", 443, 13, "Representación", [⟨230, "32"⟩, ⟨230, "90"⟩]⟩,
  ⟨"RAC", "31", 456, 13, "Formularios", [⟨230, "91"⟩, ⟨230, "92"⟩, ⟨230, "94"⟩]⟩,
  ⟨"RAC", "32", 463, 14, "Recepción de declaraciones", [⟨230, "91"⟩]⟩,
  ⟨"RAC", "33", 474, 14, "Rectificación", [⟨230, "101"⟩, ⟨230, "102"⟩, ⟨230, "104"⟩]⟩,
  ⟨"RAC", "34", 479, 14, "Firma omitida", [⟨230, "103"⟩, ⟨230, "105"⟩]⟩,
  ⟨"RAC", "35", 485, 14, "Exactitud de declaración", [⟨230, "92"⟩]⟩,
  ⟨"RAC", "36", 497, 14, "Documentos de venta", [⟨230, "107"⟩]⟩,
  ⟨"RAC", "37", 504, 15, "Expedición de documentos", [⟨230, "114"⟩, ⟨230, "173"⟩]⟩,
  ⟨"RAC", "38", 510, 15, "Datos de documentos", [⟨230, "114"⟩]⟩,
  ⟨"RAC", "39", 523, 15, "Impresión autorizada", [⟨230, "116"⟩, ⟨230, "115-A"⟩]⟩,
  ⟨"RAC", "40", 539, 15, "Control documental", [⟨230, "118"⟩]⟩,
  ⟨"RAC", "41", 552, 16, "Comisionistas", [⟨230, "108"⟩, ⟨230, "111"⟩, ⟨230, "114"⟩, ⟨230, "147"⟩]⟩,
  ⟨"RAC", "42", 580, 16, "Facturas de exportación", [⟨230, "114"⟩, ⟨230, "141"⟩]⟩,
  ⟨"RAC", "43", 590, 17, "Percepción", [⟨230, "163"⟩]⟩,
  ⟨"RAC", "44", 603, 17, "Tiquetes autorizados", [⟨230, "115"⟩]⟩,
  ⟨"RAC", "45", 623, 18, "Identidad del comprador en tiquetes", [⟨230, "114"⟩, ⟨230, "115"⟩]⟩,
  ⟨"RAC", "46", 647, 18, "Ajuste de tiquetes", [⟨230, "111"⟩]⟩,
  ⟨"RAC", "47", 662, 19, "Reporte de ventas", [⟨230, "115"⟩]⟩,
  ⟨"RAC", "48", 683, 19, "Control de máquinas", [⟨230, "115"⟩]⟩,
  ⟨"RAC", "49", 700, 19, "Rollos de auditoría", [⟨230, "115"⟩]⟩,
  ⟨"RAC", "50", 715, 20, "Solicitud para máquinas", [⟨230, "115"⟩, ⟨230, "119"⟩, ⟨296, "28"⟩]⟩,
  ⟨"RAC", "51", 768, 21, "Autorización de uso", [⟨230, "107"⟩, ⟨230, "115"⟩]⟩,
  ⟨"RAC", "52", 788, 22, "Traslado de máquinas", [⟨230, "115"⟩]⟩,
  ⟨"RAC", "53", 818, 22, "Retiro de máquinas", [⟨230, "115"⟩]⟩,
  ⟨"RAC", "54", 842, 23, "Formulario único", [⟨230, "113"⟩, ⟨230, "115"⟩]⟩,
  ⟨"RAC", "55", 859, 23, "Solicitud de formulario único", [⟨230, "113"⟩, ⟨230, "115"⟩]⟩,
  ⟨"RAC", "56", 894, 24, "Información en declaración", [⟨230, "95"⟩]⟩,
  ⟨"RAC", "57", 899, 25, "Información de retenciones", [⟨230, "123"⟩]⟩,
  ⟨"RAC", "58", 909, 25, "Auditoría fiscal", [⟨230, "129"⟩]⟩,
  ⟨"RAC", "59", 932, 26, "Períodos dictaminados", [⟨230, "130"⟩, ⟨230, "131"⟩]⟩,
  ⟨"RAC", "60", 952, 26, "Sujetos obligados a nombrar auditor", [⟨230, "131"⟩]⟩,
  ⟨"RAC", "61", 959, 26, "Nombramiento", [⟨230, "131"⟩]⟩,
  ⟨"RAC", "62", 1008, 27, "Emisión del dictamen", [⟨230, "131"⟩, ⟨230, "135"⟩]⟩,
  ⟨"RAC", "63", 1014, 28, "Renuncia del auditor", [⟨230, "131"⟩]⟩,
  ⟨"RAC", "64", 1022, 28, "Documentos del auditor", [⟨230, "134"⟩]⟩,
  ⟨"RAC", "65", 1028, 28, "Dictamen", [⟨230, "132"⟩, ⟨230, "135"⟩]⟩,
  ⟨"RAC", "66", 1054, 29, "Estados financieros", [⟨230, "132"⟩, ⟨230, "139"⟩]⟩,
  ⟨"RAC", "67", 1071, 29, "Anexos", [⟨230, "132"⟩, ⟨230, "134"⟩]⟩,
  ⟨"RAC", "68", 1222, 32, "Informe fiscal", [⟨230, "132"⟩, ⟨230, "134"⟩]⟩,
  ⟨"RAC", "69", 1299, 34, "Información para dictamen", [⟨230, "133"⟩]⟩,
  ⟨"RAC", "70", 1306, 34, "Plazo del dictamen", [⟨230, "134"⟩]⟩,
  ⟨"RAC", "71", 1319, 35, "Revisión de dictámenes", [⟨230, "135"⟩, ⟨230, "173"⟩]⟩,
  ⟨"RAC", "72", 1331, 35, "Requerimiento al auditor", [⟨230, "135"⟩, ⟨230, "173"⟩]⟩,
  ⟨"RAC", "73", 1347, 36, "Registros de operaciones", [⟨230, "139"⟩, ⟨230, "140"⟩]⟩,
  ⟨"RAC", "74", 1353, 36, "Anotaciones", [⟨230, "139"⟩, ⟨230, "141"⟩]⟩,
  ⟨"RAC", "75", 1369, 36, "Cierre contable", [⟨230, "139"⟩]⟩,
  ⟨"RAC", "76", 1385, 37, "Registro separado", [⟨230, "139"⟩, ⟨230, "141"⟩]⟩,
  ⟨"RAC", "77", 1391, 37, "Registros computarizados", [⟨230, "147"⟩]⟩,
  ⟨"RAC", "78", 1402, 37, "Nomenclatura de cuentas", [⟨230, "139"⟩]⟩,
  ⟨"RAC", "79", 1428, 38, "Estados financieros", [⟨230, "139"⟩, ⟨230, "140"⟩]⟩,
  ⟨"RAC", "80", 1446, 38, "Acreditación contable", [⟨230, "139"⟩, ⟨230, "209"⟩]⟩,
  ⟨"RAC", "81", 1464, 39, "Inventarios", [⟨230, "142"⟩, ⟨230, "142-A"⟩]⟩,
  ⟨"RAC", "82", 1509, 40, "Libros de IVA", [⟨230, "141"⟩]⟩,
  ⟨"RAC", "83", 1521, 40, "Ventas a consumidores", [⟨230, "141"⟩]⟩,
  ⟨"RAC", "84", 1547, 41, "Registro de exportaciones", [⟨230, "141"⟩]⟩,
  ⟨"RAC", "85", 1560, 41, "Ventas a contribuyentes", [⟨230, "141"⟩]⟩,
  ⟨"RAC", "86", 1589, 42, "Compras", [⟨230, "141"⟩]⟩,
  ⟨"RAC", "87", 1614, 43, "Anulación documental", [⟨230, "111"⟩, ⟨230, "141"⟩]⟩,
  ⟨"RAC", "88", 1624, 43, "Resumen de IVA", [⟨230, "141"⟩]⟩,
  ⟨"RAC", "89", 1641, 43, "Conservación de pruebas", [⟨230, "147"⟩]⟩,
  ⟨"RAC", "91", 1658, 44, "Anticipo voluntario", [⟨230, "151"⟩]⟩,
  ⟨"RAC", "93", 1677, 44, "Retención de renta", [⟨230, "47"⟩, ⟨230, "48"⟩, ⟨230, "154"⟩]⟩,
  ⟨"RAC", "94", 1682, 45, "Momento de retener", [⟨230, "154"⟩, ⟨230, "155"⟩]⟩,
  ⟨"RAC", "95", 1687, 45, "Servicio permanente", [⟨230, "155"⟩]⟩,
  ⟨"RAC", "96", 1700, 45, "Remuneración sujeta a retención", [⟨230, "155"⟩, ⟨230, "156"⟩]⟩,
  ⟨"RAC", "97", 1719, 45, "Exclusiones de retención", [⟨230, "155"⟩, ⟨134, "3"⟩, ⟨134, "4"⟩]⟩,
  ⟨"RAC", "98", 1723, 46, "Designación de agente", [⟨230, "154"⟩]⟩,
  ⟨"RAC", "99", 1731, 46, "Período de pago", [⟨230, "155"⟩]⟩,
  ⟨"RAC", "100", 1735, 46, "Entero de retenciones", [⟨230, "154"⟩]⟩,
  ⟨"RAC", "101", 1750, 46, "Constancia", [⟨230, "145"⟩]⟩,
  ⟨"RAC", "102", 1757, 46, "Premios", [⟨230, "160"⟩]⟩,
  ⟨"RAC", "104", 1774, 47, "Retención de IVA a no domiciliados", [⟨230, "161"⟩, ⟨296, "94"⟩]⟩,
  ⟨"RAC", "105", 1789, 47, "Arrendamiento importado", [⟨230, "161"⟩]⟩,
  ⟨"RAC", "106", 1795, 47, "Designación de agente de IVA", [⟨230, "162"⟩]⟩,
  ⟨"RAC", "107", 1806, 48, "Información de precios", [⟨230, "163"⟩, ⟨230, "34"⟩]⟩,
  ⟨"RAC", "108", 1826, 48, "Procedimiento tributario", [⟨230, "4"⟩, ⟨230, "186"⟩]⟩,
  ⟨"RAC", "109", 1832, 49, "Notificación de actuaciones", [⟨230, "165"⟩, ⟨230, "172"⟩, ⟨230, "181"⟩]⟩,
  ⟨"RAC", "110", 1856, 49, "Notificación al sujeto", [⟨230, "165"⟩]⟩,
  ⟨"RAC", "111", 1869, 49, "Notificación por esquela", [⟨230, "165"⟩]⟩,
  ⟨"RAC", "112", 1887, 50, "Notificación de liquidaciones", [⟨230, "165"⟩, ⟨230, "186"⟩]⟩,
  ⟨"RAC", "113", 1901, 50, "Acta de esquela", [⟨230, "165"⟩]⟩,
  ⟨"RAC", "114", 1912, 50, "Plazo de recurso; requiere ley del tribunal", [⟨230, "165"⟩, ⟨230, "189"⟩]⟩,
  ⟨"RAC", "115", 1923, 51, "Contenido de esquela", [⟨230, "165"⟩]⟩,
  ⟨"RAC", "116", 1938, 51, "Notificación por fedatario", [⟨230, "165"⟩, ⟨230, "180"⟩]⟩,
  ⟨"RAC", "117", 1946, 51, "Nombramiento de auditores", [⟨230, "173"⟩, ⟨230, "174"⟩]⟩,
  ⟨"RAC", "118", 1961, 52, "Requerimiento de información", [⟨230, "120"⟩, ⟨230, "125"⟩, ⟨230, "126"⟩, ⟨230, "173"⟩]⟩,
  ⟨"RAC", "119", 1970, 52, "Renta de predios", [⟨230, "173"⟩, ⟨134, "16"⟩]⟩,
  ⟨"RAC", "120", 1984, 52, "Exhibición contable", [⟨230, "126"⟩]⟩,
  ⟨"RAC", "121", 2010, 53, "Análisis del balance", [⟨230, "174"⟩, ⟨230, "184"⟩]⟩,
  ⟨"RAC", "122", 2066, 54, "Estado de resultados", [⟨230, "174"⟩, ⟨230, "184"⟩]⟩,
  ⟨"RAC", "123", 2095, 55, "Auditoría sin contabilidad", [⟨230, "174"⟩, ⟨230, "184"⟩]⟩,
  ⟨"RAC", "124", 2108, 56, "Informe de auditoría", [⟨230, "174"⟩, ⟨230, "186"⟩]⟩,
  ⟨"RAC", "125", 2148, 57, "Transferencia inmobiliaria; ley fuera del corpus", []⟩,
  ⟨"RAC", "126", 2170, 57, "Audiencia y prueba", [⟨230, "186"⟩]⟩,
  ⟨"RAC", "127", 2183, 58, "Pruebas bajo custodia judicial", [⟨230, "176"⟩]⟩,
  ⟨"RAC", "128", 2190, 58, "Auxilio policial", [⟨230, "180"⟩, ⟨230, "181"⟩]⟩,
  ⟨"RAC", "129", 2195, 58, "Resoluciones definitivas; requiere ley del tribunal", [⟨230, "188"⟩, ⟨230, "189"⟩]⟩,
  ⟨"RAC", "130", 2204, 59, "Idoneidad probatoria", [⟨230, "201"⟩]⟩,
  ⟨"RAC", "131", 2210, 59, "Devolución a asalariados", [⟨230, "212"⟩, ⟨134, "38"⟩]⟩,
  ⟨"RAC", "132", 2218, 59, "Pago en exceso", [⟨230, "212"⟩]⟩,
  ⟨"RAC", "133", 2232, 59, "Caducidad de devolución", [⟨230, "212"⟩, ⟨230, "213"⟩]⟩,
  ⟨"RAC", "134", 2238, 60, "Funcionario público", [⟨230, "218"⟩]⟩,
  ⟨"RAC", "135", 2244, 60, "Fianzas", [⟨230, "222"⟩, ⟨230, "225"⟩]⟩,
  ⟨"RAC", "136", 2255, 60, "Declaración extemporánea", [⟨230, "238"⟩]⟩,
  ⟨"RAC", "137", 2260, 60, "Reincidencia", [⟨230, "262"⟩]⟩,
  ⟨"RAC", "138", 2277, 61, "Composición de deuda", [⟨230, "264"⟩, ⟨230, "265"⟩]⟩,
  ⟨"RAC", "139", 2286, 61, "Existencia de deuda", [⟨230, "264"⟩]⟩,
  ⟨"RAC", "140", 2292, 61, "Exigibilidad", [⟨230, "265"⟩, ⟨230, "267"⟩]⟩,
  ⟨"RAC", "141", 2296, 61, "Indivisibilidad", [⟨230, "264"⟩, ⟨230, "265"⟩]⟩,
  ⟨"RAC", "142", 2299, 61, "Deuda por sanciones", [⟨230, "265"⟩]⟩,
  ⟨"RAC", "143", 2301, 61, "Extinción", [⟨230, "68"⟩]⟩,
  ⟨"RAC", "144", 2314, 62, "Libros en transición", [⟨230, "141"⟩]⟩,
  ⟨"RAC", "146", 2332, 62, "Normas administrativas", [⟨230, "6"⟩, ⟨230, "23"⟩]⟩,
  ⟨"RAC", "148", 2354, 63, "Entrada en vigor", []⟩
]

def indiceLegal := indice ++ indiceRenta ++ indiceIva

def localizar (a : ArticuloId) : Option Localizador :=
  indiceLegal.find? (fun x => x.articulo == a)

def existe (n a : String) : Bool :=
  entradas.any (fun e => e.norma == n && e.articulo == a)

def fuente (n : String) : String :=
  if n == "RIR" then "https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5857_Reglamento_de_la_ley_de_Impuesto_sobre_la_renta.pdf"
  else if n == "RIVA" then "https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5855_Reglamento_de_la_Ley_de_Impuesto_a_la_transferencia.pdf"
  else "https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf"

def entradaJson (e : Entrada) : Json := Json.mkObj [
  ("norma", toJson e.norma), ("articulo", toJson e.articulo),
  ("tema", toJson e.tema), ("fuente", toJson (fuente e.norma)),
  ("lineaWeb", toJson e.lineaWeb), ("pagina", toJson e.pagina),
  ("objetivos", toJson (e.objetivos.map fun a =>
    Json.mkObj [("decreto", toJson a.decreto), ("articulo", toJson a.numero),
      ("linea", toJson ((localizar a).map (fun l => l.linea))),
      ("derogado", toJson ((localizar a).map (fun l => l.derogado)))]))]

def informe : Json := toJson (entradas.map entradaJson)

example : entradas.length = 160 := by native_decide
example : entradas.all (fun e => decide (e.lineaWeb > 0)) = true := by native_decide
example : entradas.all (fun e => e.objetivos.all (fun a => (localizar a).isSome)) = true := by native_decide

end CodigoTributario.Reglamentos.IndiceFinal

