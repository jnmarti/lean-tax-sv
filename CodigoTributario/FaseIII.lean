import CodigoTributario.ReformasPosteriores
import CodigoTributario.Vigencia
import Lean

namespace CodigoTributario.FaseIII
open Lean Vigencia

/-- Cotejo documental: modelo parcial, descripción o efecto judicial.
No representa una certificación de vigencia integral. -/
structure Entrada where
  ley : String
  decreto : Nat
  publicacion : Nat
  clausulas : String
  cobertura : String
  resumen : String
  fuente : String
  deriving Repr

def entradas : List Entrada := [
  ⟨"CT", 258, 20100212, "151 inc. final", "modelo", "Anticipo mensual 0,75% para sociedad titular que vende gasolina y diésel.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/894D2.HTML"⟩,
  ⟨"CT", 336, 20100429, "91", "documentado", "Prórroga de declaración patrimonial por 60 días desde 1 mayo de 2010.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/D/2/2000-2009/2000/12/886E5.PDF#page=152"⟩,
  ⟨"CT", 398, 20100625, "91", "documentado", "Prórroga de 45 días desde 29 julio 2010, citada en D.L. 440; no se calcula vencimiento acumulado.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/894D5.HTML"⟩,
  ⟨"CT", 440, 20100813, "91", "documentado", "Nueva prórroga de 60 días desde 14 agosto 2010.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/894D5.HTML"⟩,
  ⟨"CT", 568, 20101217, "158(3)(c)", "modelo", "Financiamiento exterior calificado: 10%; entre relacionados: 20%.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/8B09A.HTML?embedded=true"⟩,
  ⟨"CT", 659, 20110502, "91", "documentado", "Declaración de inmuebles, umbrales y deudas; redacción de las exclusiones requiere interpretación.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/8F4BA.HTML?embedded=true"⟩,
  ⟨"CT", 694, 20110520, "91", "modelo", "Ejercicio 2010: plazo hasta 31 mayo 2011; efecto retrotraído a 30 abril.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/D/2/2000-2009/2000/12/886E5.PDF#page=157"⟩,
  ⟨"CT", 958, 20111215, "151", "modelo", "Anticipo general de 1,75%, consulta fase I.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/93722.HTML?embedded=true"⟩,
  ⟨"CT", 763, 20140731, "varios; incluido 277-A", "judicial", "Inconstitucionalidad 96-2014, efectos diferidos al cierre de 2018. No se reconstruyen todos los artículos afectados.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/D/1/2020-2029/2020/08/E3D2A.PDF#page=19"⟩,
  ⟨"CT", 179, 20151124, "158(4)", "modelo", "Retención bursátil del 3% bajo los requisitos del decreto.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/B42F2.HTML"⟩,
  ⟨"CT", 627, 20170322, "162-A(5)", "modelo", "Arrastre de excedente de anticipo de tarjetas y solicitud de devolución después de doce meses consecutivos.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/C09A9.HTML?embedded=true"⟩,
  ⟨"CT", 191, 20181212, "119", "modelo", "Factura de sujeto excluido emitida por adquirente contribuyente IVA; deducibilidad condicionada.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/D2090.HTML?embedded=true"⟩,
  ⟨"CT", 297, 20190514, "131(b)", "modelo", "Ingresos previos superiores a 4817 salarios mínimos del sector comercio y servicios.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/D4C2C.HTML?embedded=true"⟩,
  ⟨"CT", 459, 20191114, "155(2)", "documentado", "Exclusión de retención de aguinaldo de diciembre, remisión al umbral de Renta.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/D9551.HTML?embedded=true"⟩,
  ⟨"CT", 487, 20220920, "119-B a 119-H y otros", "modelo", "DTE, sello y transición; otras cláusulas pendientes.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/F301E.HTML?embedded=true"⟩,
  ⟨"CT", 960, 20240229, "114(a)(2), 114(b)(7), 119-G(b)(VII)", "modelo", "Identificación armonizada; umbral inclusivo y operaciones múltiples.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/FFF56.HTML?embedded=true"⟩,
  ⟨"CT", 94, 20240919, "114(b)(7),119-G(b)(VII),239(j),239-A(k)", "modelo", "Nombre, identificación y sanción; lecturas literales contrapuestas.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/104934.HTML?embedded=true"⟩,
  ⟨"CT", 544, 20260413, "158(4)", "modelo", "Exclusión bursátil, consulta fase II.", "https://www.asamblea.gob.sv/sites/default/files/documents/decretos/D1BD5C47-1053-4259-B779-B34352F3C58C.pdf"⟩,
  ⟨"Renta", 568, 20101217, "D.L. 236/2009 art. 14 transitorio", "documentado", "Derogación de la disposición transitoria, no del artículo 14 de Renta.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/2000-2009/2000/12/8B09A.HTML?embedded=true"⟩,
  ⟨"Renta", 957, 20111215, "29,35,37,72 y otros", "modelo", "Derogación, tabla y umbral; parte de la reforma modelada.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9371A.HTML?embedded=true"⟩,
  ⟨"Renta", 154, 20121029, "78(j)", "documentado", "Exención histórica del pago mínimo para venta minorista de combustible sin participación accionaria.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9B043.HTML"⟩,
  ⟨"Renta", 233, 20121219, "77(3–4)", "documentado", "Pago mínimo histórico: 0,6% combustible mayorista y minorista vinculado; 1% otras fuentes.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9C872.HTML"⟩,
  ⟨"Renta", 762, 20140731, "varios", "judicial", "Inconstitucionalidad 96-2014, efectos diferidos; no se presume reviviscencia de textos anteriores.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/D/1/2020-2029/2020/08/E3D2A.PDF#page=19"⟩,
  ⟨"Renta", 192, 20181212, "30(3)(1)", "modelo", "Depreciación anual completa en actividades estacionales bajo requisitos.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/D2091.HTML"⟩,
  ⟨"Renta", 345, 20190531, "28", "documentado", "Interpretación de mermas y pérdidas, derogada por 568 de 2026.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/1136EC.HTML?embedded=true"⟩,
  ⟨"Renta", 458, 20191114, "4(16)", "documentado", "Aguinaldo no gravable hasta dos salarios; confirmado en D.L. 673.", "https://transparencia.mh.gob.sv/downloads/pdf/700-DGII-LY-2026-002.pdf"⟩,
  ⟨"Renta", 969, 20240314, "3(4),14-A,16,27,28", "modelo", "Fuente exterior y prorrata; parte modelada.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/100667.HTML"⟩,
  ⟨"Renta", 293, 20250430, "37(1)", "modelo", "Tabla en dólares, fase I.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/10A04F.HTML?embedded=true"⟩,
  ⟨"Renta", 568, 20260511, "28", "modelo", "Interpretación auténtica de costos y gastos; no exige impuesto computado.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/1136EC.HTML?embedded=true"⟩,
  ⟨"Renta", 673, 20260924, "4(16); CT 155(2)", "modelo", "Régimen transitorio aguinaldo 2026: hasta US$1500 pagado 1 octubre–20 diciembre.", "https://transparencia.mh.gob.sv/downloads/pdf/700-DGII-LY-2026-002.pdf"⟩,
  ⟨"IVA", 498, 20131021, "45(i)", "modelo", "Transferencia del importador a transportista.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1992/07/A2EFA.HTML"⟩,
  ⟨"IVA", 832, 20141103, "65(2),66(6)", "modelo", "Exclusión de operaciones diplomáticas, donaciones y no habituales del denominador, bajo requisitos.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1992/07/AA79C.HTML"⟩,
  ⟨"IVA", 71, 20150814, "76(2)", "modelo", "Destino del remanente de crédito.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1992/07/B1A5B.HTML"⟩,
  ⟨"IVA", 418, 20191002, "46(m)", "modelo", "Agua rural doméstica sin lucro con declaratoria de interés social.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1992/07/D7E5F.HTML"⟩,
  ⟨"IVA", 395, 20191015, "45(j)", "modelo", "Medicamentos VIH/SIDA importados por institución pública de salud competente.", "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1992/07/D8340.HTML"⟩
]

def Entrada.json (e : Entrada) : Json := Json.mkObj [
  ("ley", toJson e.ley), ("decreto", toJson e.decreto),
  ("publicacion", toJson e.publicacion), ("clausulas", toJson e.clausulas),
  ("cobertura", toJson e.cobertura), ("resumen", toJson e.resumen),
  ("fuente", toJson e.fuente)]

/-- Ventana de evidencia; fin exclusivo, no fecha de derogación.
Los días de vacancia dudosa quedan explícitamente fuera. -/
def ventana (f inicio fin : Fecha) : Bool :=
  fechaValida f && f ≥ inicio && f < fin

def anticipo258 (f : Fecha) (sociedadVentaCombustible : Bool) (bruto : Nat) : Option Rat :=
  if ventana f 20100221 20100301 && sociedadVentaCombustible then
    some (Rat.normalize (Int.ofNat (75 * bruto)) 10000) else none

def tasaFinanciamiento568 (f : Fecha) (relacionados calificado supervisadoOAutorizado : Bool) :
    Option Nat :=
  if ventana f 20101226 20110101 && calificado && supervisadoOAutorizado then
    some (if relacionados then 2000 else 1000) else none

def plazo694 (ejercicio : Nat) (f : Fecha) : Option Fecha :=
  if ejercicio == 2010 && ventana f 20110520 20110601 then some 20110531 else none

/-- Cese de aplicación prospectiva de ambos decretos, según fallo 96-2014.
No determina el régimen anterior que pueda corresponder ni efectos en litigios. -/
def excluidoPorSentencia (decreto : Nat) (f : Fecha) : Bool :=
  fechaValida f && [762, 763].contains decreto && f ≥ 20190101

def tasaBolsa179 (f : Fecha) (cumpleSupuesto : Bool) : Option Nat :=
  if ventana f 20151203 20160101 && cumpleSupuesto then some 300 else none

/-- Art. 162-A: elegibilidad de solicitud, no autorización automática. -/
def solicitarDevolucion627 (f : Fecha) (mesesConsecutivos : Nat) (saldo : Nat) : Option Bool :=
  if ventana f 20170331 20170415 then some (mesesConsecutivos ≥ 12 && saldo > 0) else none

def emiteAdquirente191 (f : Fecha) (contribuyenteIVA proveedorExcluido : Bool) : Option Bool :=
  if ventana f 20181221 20190101 then some (contribuyenteIVA && proveedorExcluido) else none

def auditor131 (f : Fecha) (ingresos salario : Nat) : Option Bool :=
  if ventana f 20190523 20190601 && salario > 0 then some (ingresos > 4817 * salario) else none

def depreciacion192 (f : Fecha) (cuota : Nat) (estacional requisitos : Bool) : Option Nat :=
  if ventana f 20181221 20190101 && estacional && requisitos then some cuota else none

/-- Las cantidades son disjuntas, no se resta dos veces una operación.
El crédito se presupone admisible conforme al art. 65. -/
def proporcion832 (f : Fecha) (credito gravadas otrasIncluidas _excluidas : Nat) : Option Rat :=
  if h : gravadas + otrasIncluidas ≠ 0 then
    if ventana f 20141112 20141201 then
      some (Rat.normalize (Int.ofNat (credito * gravadas)) (gravadas + otrasIncluidas) (den_nz := h))
    else none
  else none

def exencionAgua418 (f : Fecha) (rural domestica sinLucro entidadLegal interesSocial : Bool) :
    Option Bool :=
  if ventana f 20191011 20191101 then
    some (rural && domestica && sinLucro && entidadLegal && interesSocial) else none

def exencionMedicamentos395 (f : Fecha) (medicamentoComprendido institucionPublicaCompetente : Bool) :
    Option Bool :=
  if ventana f 20191024 20191101 then
    some (medicamentoComprendido && institucionPublicaCompetente) else none

def deducible568 (f : Fecha) (necesario exclusivo medible razonable documentado registrado : Bool)
    (_impuestoComputado : Bool) : Option Bool :=
  if ventana f 20260520 20260601 then
    some (necesario && exclusivo && medible && razonable && documentado && registrado) else none

/-- D.L. 673, solo aguinaldo comprendido pagado dentro de la ventana.
Monto en centavos USD. Devuelve base excedente, no impuesto ni retención. -/
def baseAguinaldo673 (f : Fecha) (comprendido : Bool) (monto : Nat) : Option Nat :=
  if ventana f 20261001 20261221 && comprendido then some (monto - 150000) else none

/-- D.L. 960: identifica incluso a exactamente US$25 000. El acumulado
requiere que el operador haya verificado mismo sujeto y plazo. -/
def identificacion960 (f : Fecha) (monto acumulado : Nat) (deducir : Bool) : Option Bool :=
  if ventana f 20240309 20240927 then
    some (monto ≥ 2500000 || acumulado ≥ 2500000 || deducir) else none

/-- D.L. 94: lectura literal alternativa. Solo persona natural nacional,
operación individual sin otras circunstancias, factura solicitada para
deducir exactamente cuando el parámetro deducir es verdadero.
El disyuntivo de 239(j)/239-A(k) no se convierte silenciosamente en conjunción. -/
structure Caso94 where
  centavos : Nat
  deducir : Bool
  deriving DecidableEq, Repr

def exige94 (c : Caso94) : Bool :=
  c.centavos > 2500000 || (c.centavos < 2500000 && c.deducir)

def prohibeLiteral94 (c : Caso94) : Bool :=
  c.centavos < 2500000 || !c.deducir

def sancionLiteral94 (c : Caso94) : Bool :=
  !c.deducir || c.centavos ≤ 2500000

def casos94 : List Caso94 :=
  [2499999, 2500000, 2500001].flatMap (fun m => [⟨m, false⟩, ⟨m, true⟩])

def choques94 : List Caso94 := casos94.filter (fun c => exige94 c && sancionLiteral94 c)
def choquesMandato94 : List Caso94 := casos94.filter (fun c => exige94 c && prohibeLiteral94 c)
def lagunas94 : List Caso94 := casos94.filter (fun c => !exige94 c && !prohibeLiteral94 c)

/-- Las tres clases de monto son suficientes para estos predicados:
todos dependen exclusivamente de comparación con el mismo umbral y deducir. -/
def representante94 (c : Caso94) : Caso94 :=
  ⟨if c.centavos < 2500000 then 2499999 else if c.centavos == 2500000 then 2500000 else 2500001, c.deducir⟩

def Caso94.json (c : Caso94) : Json :=
  Json.mkObj [("centavos", toJson c.centavos), ("deducir", toJson c.deducir)]

def alerta (id titulo descripcion : String) (casos : List Caso94) : Json :=
  Json.mkObj [("id", toJson id), ("titulo", toJson titulo), ("descripcion", toJson descripcion),
    ("fuente", toJson Reformas.codigo94.url), ("corte", toJson ("28–30 septiembre 2024" : String)),
    ("casos", Json.arr (casos.map Caso94.json).toArray)]

def alertas : List Json :=
  [alerta "P94-M" "Identificación exigida y prohibida" "Lectura disyuntiva del y/o: la misma factura puede quedar bajo obligación y prohibición. Revisar arts. 114(b)(7) y 119-G(b)(VII)." choquesMandato94,
   alerta "P94-S" "Identificación exigida y sancionada" "Los arts. 239(j) y 239-A(k) usan una disyunción que también abarca casos en los que 114 o 119-G exigen identificar. No se concluye que sea sancionable jurídicamente." choques94,
   alerta "P94-U" "Umbral exacto sin mandato explícito" "El monto exactamente US$25 000 con deducción no encaja en inferior ni superior; el considerando y el decreto anterior sí incluyen igualdad. No decidir precedencia automáticamente." lagunas94]

def informe : Json := Json.mkObj [
  ("version", toJson ("fase-iii-2026-12-10" : String)),
  ("alcance", toJson ("Inventario ampliado y auditoría parcial de reformas; no consolidación jurídica integral." : String)),
  ("entradas", Json.arr (entradas.map Entrada.json).toArray),
  ("comprobaciones", toJson (3 * casos94.length)),
  ("alertas", Json.arr alertas.toArray)]

example : entradas.length = 35 := by decide
example : anticipo258 20100225 true 10000 = some 75 := by native_decide
example : tasaFinanciamiento568 20101228 true true true = some 2000 := by decide
example : tasaFinanciamiento568 20101228 false true true = some 1000 := by decide
example : plazo694 2010 20110530 = some 20110531 := by decide
example : excluidoPorSentencia 763 20181231 = false := by decide
example : excluidoPorSentencia 763 20190101 = true := by decide
example : tasaBolsa179 20151210 true = some 300 := by decide
example : solicitarDevolucion627 20170401 11 100 = some false := by decide
example : solicitarDevolucion627 20170401 12 100 = some true := by decide
example : emiteAdquirente191 20181225 true true = some true := by decide
example : auditor131 20190525 481700 100 = some false := by decide
example : auditor131 20190525 481701 100 = some true := by decide
example : depreciacion192 20181224 100 true true = some 100 := by decide
example : proporcion832 20141115 130 100 100 50 = some 65 := by native_decide
example : exencionAgua418 20191015 true true true true false = some false := by decide
example : exencionMedicamentos395 20191025 true true = some true := by decide
example : deducible568 20260525 true true true true true true false = some true := by decide
example : baseAguinaldo673 20261001 true 170000 = some 20000 := by decide
example : baseAguinaldo673 20261220 true 150000 = some 0 := by decide
example : baseAguinaldo673 20261221 true 150000 = none := by decide
example : identificacion960 20240315 2500000 0 false = some true := by decide
example : identificacion960 20240315 100000 2500000 false = some true := by decide
example : choques94 = [⟨2499999, true⟩, ⟨2500001, false⟩] := by decide
example : choquesMandato94 = choques94 := by decide
example : lagunas94 = [⟨2500000, true⟩] := by decide

end CodigoTributario.FaseIII
