import CodigoTributario.Reglamentos.ClausulasRAC

namespace CodigoTributario.Reglamentos.ClausulasRentaIva
open Lean Investigacion RentaIva

def regla (d : Nat) (a : String) (i : Nat) (p : List String) (c : String) : Implicacion String :=
  ⟨⟨⟨d,a⟩,i⟩,p,c⟩
def rir := regla 101
def riva := regla 83
def renta := regla 134
def iva := regla 296

/-! Regímenes históricos; la lista de derogaciones se comprueba por separado.
Los casos que requieren normativa ajena al corpus se identifican como tales,
y una premisa acerca de una excepción requiere evidencia afirmativa. -/
def reglasRenta : List (Implicacion String) := [
  rir "1" 1 ["aplicacion ley renta"] "reglamento desarrolla procedimientos renta",
  rir "2" 1 ["hecho generador renta realizado por sujeto o por su cuenta"] "sujeto pasivo renta",
  rir "2" 2 ["agrupacion hecho obtiene ingresos"] "puede ser sujeto fiscal sin personalidad",
  rir "2" 4 ["sujeto pasivo sustantivo"] "deberes formales legales aplicables",
  rir "6" 1 ["estado municipio o entidad derecho publico"] "excluido pago renta",
  rir "6" 2 ["excluido pago renta"] "no exime deberes formales",
  rir "7" 1 ["entidad utilidad publica"] "requiere calificacion previa",
  rir "7" 1 ["solicitud calificacion utilidad publica"] "presentar publicacion constitucion estatutos personeria miembros directorio y permitir verificacion",
  rir "7" 2 ["entidad calificada deja satisfacer requisitos"] "puede revocar calificacion y exigir desde causacion",
  rir "7" 3 ["calificacion vigente sin revocacion notificada"] "renovacion automatica anual",
  renta "6" 3 ["entidad utilidad publica"] "requiere calificacion previa",
  rir "9" 1 ["ingreso percibido o devengado periodo"] "computar ingreso bruto incluso especie",
  rir "9" 2 ["ingreso no gravado o inferior base"] "puede ser renta obtenida sin impuesto",
  rir "10" 1 ["metodo efectivo","ingreso disponible o dispuesto a beneficio"] "computar ingreso percibido",
  rir "10" 1 ["metodo efectivo","egreso pagado"] "egreso computable ejercicio",
  rir "10" 2 ["metodo acumulacion","ingreso devengado"] "computar ingreso ejercicio",
  rir "10" 2 ["metodo acumulacion","gasto incurrido"] "egreso computable ejercicio",
  rir "11" 1 ["bien situado registrado o matriculado en pais"] "renta fuente salvadorena",
  rir "11" 1 ["actividad realizada en pais"] "renta fuente salvadorena",
  rir "11" 1 ["funcionario salvadoreno exterior remunerado por entidad publica"] "renta fuente salvadorena",
  rir "12" 1 ["venta ordinaria credito mayor veinticuatro meses","contrato legal","cuotas pendientes"] "puede diferir utilidad proporcional",
  rir "12" 1 ["utilidad diferida"] "incorporar proporcionalmente cuotas ejercicios siguientes",
  rir "12" 1 ["saldo credito produce intereses"] "computar intereses segun metodo contable",
  rir "12" 2 ["arrendamiento promesa venta"] "computar canones ejercicios que se realicen",
  rir "12" 3 ["ganancia capital"] "excluida opcion diferimiento RIR12",
  rir "13" 1 ["recobro bien de venta RIR12"] "computar diferencia valor real menos cuotas insolutas y rescates",
  rir "14" 1 ["arrendamiento compensado frutos productos mejoras"] "valorar mercado al cierre",
  rir "15" 1 ["negociacion objeto giro con intencion habitual"] "habitualidad",
  rir "15" 2 ["venta ocasional activo fijo o uso propio","adquirido sin fin reventa","sin prueba contraria"] "presuncion no habitualidad",
  rir "15" 2 ["bien dificil vender entero fraccionado","adquirido sin fin reventa","sin prueba contraria"] "presuncion no habitualidad",
  rir "16" 1 ["bien adquirido antes enero 1992"] "costo basico patrimonio 1990",
  rir "16" 1 ["bien adquirido donacion o herencia"] "costo basico previo donante causante segun regla",
  rir "16" 2 ["bien previo 1992 sin declaracion patrimonio 1990"] "usar ultimo valuo anterior sin revaluar",
  rir "16" 3 ["adquisicion primer semestre"] "contar ano completo",
  rir "16" 3 ["transferencia segundo semestre"] "contar ano completo",
  rir "16" 3 ["transferencia dentro seis meses adquisicion"] "contar ano completo en ejercicio enajenacion",
  rir "16" 4 ["arrendamiento promesa venta"] "valor transaccion arriendo total mas venta si no incluida",
  rir "17" 1 ["ganancia capital bienes igual anos"] "calcular renta periodo tasa media y remanente segun RIR17",
  rir "17" 2 ["renta ordinaria mas renta periodo inferior base"] "aplicar uno por ciento a renta ordinaria mas ganancia",
  rir "18" 1 ["sociedad exenta distribuye utilidad de ingreso no gravable","sin exencion expresa socio"] "utilidad gravable socio",
  rir "18" 2 ["sociedad exenta distribuye utilidad de actividad favorecida","exencion expresa socio"] "no aplica regla gravamen socio RIR18",
  rir "19" 1 ["sociedad determina renta"] "determinar antes distribucion excluir reserva minima legal y rentas excluidas",
  rir "20" 1 ["persona natural domiciliada con sucursales"] "consolidar rentas matriz y sucursales",
  rir "20" 2 ["persona juridica domiciliada sucursales en pais"] "consolidar rentas matriz y sucursales",
  rir "22" 1 ["contraprestacion por derecho real garantia o cesion uso"] "ingreso computable",
  rir "23" 1 ["devolucion prestamo superior a principal"] "diferencia es interes",
  rir "23" 1 ["credito","sin prueba contraria"] "presume interes legal",
  rir "24" 1 ["contraprestacion obligacion no hacer o abandonar actividad"] "ingreso gravable",
  rir "25" 1 ["renta vitalicia onerosa precio sin recuperar"] "interes legal sobre saldo es ingreso resto reintegro",
  rir "25" 3 ["renta vitalicia precio totalmente recuperado"] "ingreso posterior integra renta",
  rir "25" 4 ["acreedor renta vitalicia fallece antes plazo"] "saldo sin reintegrar ganancia deudor ejercicio",
  rir "26" 1 ["empresa seguros fianzas capitalizacion ahorro"] "ingresos primas inversiones reaseguros y otras utilidades negocio",
  rir "27" 1 ["contrato hacer dura mas un ano"] "proporcion obra ejecutada determina ingreso costo y deducciones",
  rir "28" 1 ["bien entregado trabajador para labor","sin beneficio personal ni incremento patrimonio"] "no renta obtenida",
  rir "28" 2 ["patrono entrega bien para labor"] "patrono prueba uso laboral con documentos y registros",
  rir "29" 1 ["interes premio utilidad deposito directo","titular persona natural"] "renta no gravable segun RIR29",
  rir "30" 1 ["casa propia habitada solo o familiares indicados"] "casa habitacion",
  rir "30" 2 ["casa habitada por derecho real cedido gratuitamente"] "casa habitacion y computar alquiler imputado",
  rir "30" 3 ["casa habitada por temporadas recreo"] "casa recreo",
  rir "30" 4 ["deduccion casas"] "maximo una habitacion y una recreo",
  rir "31" 1 ["renta obtenida"] "deducir costes y gastos necesarios conforme ley",
  rir "31" 2 ["gasto mantener fuente sin incrementar valor"] "gasto conservacion fuente",
  rir "31" 2 ["gasto indispensable produccion antes ganancia"] "gasto produccion renta",
  rir "32" 1 ["contabilidad formal determina renta neta"] "ajustar utilidad por no deducibles e ingresos gravables omitidos",
  rir "32" 2 ["actividad gravada y no gravada"] "separar ingresos erogaciones y resultados",
  rir "32" 3 ["gasto comun no identificable"] "reparto mitad por rama",
  rir "33" 1 ["empresa seguros determina renta neta"] "sumar ingresos y reservas iniciales deducir reservas finales y pagos admitidos",
  rir "34" 1 ["exportacion bienes producidos o adquiridos en pais"] "deducir de precio mayorista destino costos transporte seguros comisiones venta necesarios",
  rir "35" 1 ["aparato produce bienes o efectos"] "maquinaria RIR35",
  rir "37" 1 ["deduccion deuda incobrable solicitada"] "informar deudor monto origen fechas garantias cobro registros y datos requeridos",
  rir "38" 1 ["deuda incobrable produce intereses"] "limite porcentual deduccion interes pactado",
  rir "39" 1 ["deduccion hijo estudiante","menor veinticinco al fin del ejercicio"] "cumple edad reglamentaria",
  rir "39" 2 ["deduccion hijo estudiante"] "adjuntar prueba edad solteria matricula asistencia",
  rir "59" 1 ["servicio permanente con jornada parcial"] "remuneracion permanente",
  rir "84" 1 ["depreciacion bien productor ingreso computable"] "registrar bien valor inicio vida mejoras cuota saldo retiro enajenacion",
  rir "141" 1 ["aportacion patronal LISR32 numeral3"] "crear partida contable",
  rir "141" 2 ["aportacion patronal LISR32 numeral3"] "transferir realmente asociacion cooperativa autorizada",
  rir "141" 4 ["fondo patronal fuera pais o incorporacion no probada"] "no deducible segun reglamento",
  rir "144" 1 ["decreto reglamento renta publicado"] "entrada ocho dias despues publicacion"
]

def reglasIVA : List (Implicacion String) := [
  riva "1" 1 ["aplicacion ley IVA"] "reglamento desarrolla ley IVA",
  riva "2" 4 ["transferencia onerosa bienes dentro giro o habitual"] "vendedor IVA",
  riva "2" 5 ["servicio habitual oneroso"] "prestador servicios IVA",
  riva "2" 6 ["contribuyente o responsable IVA"] "sujeto pasivo IVA",
  riva "2" 7 ["hecho generador IVA"] "contribuyente IVA",
  riva "2" 8 ["responsable expresamente por ley"] "cumple obligaciones contribuyente IVA",
  riva "2" 9 ["causacion IVA"] "periodo es mes calendario",
  riva "2" 10 ["mercancia libre circulacion enviada uso definitivo exterior"] "exportacion IVA",
  riva "2" 10 ["servicio local a usuario no domiciliado ni residente","uso exclusivamente exterior"] "exportacion IVA",
  riva "2" 11 ["mercancia exterior introducida legalmente consumo nacional"] "importacion definitiva",
  riva "2" 12 ["mercancia centroamericana introducida legalmente consumo nacional"] "internacion definitiva",
  riva "3" 1 ["documento impuesto transferencia bienes servicios"] "puede utilizar sigla IVA",
  riva "4" 1 ["retiro bienes para familia o terceros"] "retiro uso consumo del contribuyente",
  riva "4" 2 ["retiro activo realizable necesario giro o traslado activo fijo"] "no afecto IVA",
  riva "4" 3 ["perdida por caso fortuito o fuerza mayor"] "acreditar hecho con evidencia",
  riva "4" 4 ["perdida por caso fortuito o fuerza mayor"] "contabilizar cantidades y valores fecha perdida",
  riva "5" 1 ["servicio propio destinado familia o tercero"] "autoconsumo servicio",
  riva "6" 1 ["contrato suministro"] "servicio continuo o periodico",
  riva "6" 1 ["obra mediante trabajo sin otros aportes"] "obra por administracion o mandato",
  riva "6" 1 ["obra precio incluye materiales servicios y equipo"] "precio alzado o unitario",
  riva "6" 1 ["obra inmueble nueva al menos dos especialidades"] "contrato general construccion",
  riva "6" 1 ["elemento adherido permanente necesario inmueble"] "instalacion especialidad",
  riva "6" 1 ["actua nombre propio cuenta ajena intermediario"] "comision",
  riva "6" 1 ["actua nombre y cuenta mandante"] "mandato",
  riva "6" 1 ["bienes entregados para venta y pago o devolucion"] "consignacion",
  riva "7" 1 ["importe trasladado a cuenta prestador o reconocimiento escrito disponible"] "remuneracion acreditada o disponible",
  riva "7" 1 ["arrendamiento facultad comprar devolver renovar"] "arrendamiento opcion compra",
  riva "7" 1 ["arrendamiento obliga transferencia final"] "arrendamiento promesa venta",
  riva "8" 1 ["transferencia residuos"] "contribuyente IVA segun RIVA8",
  riva "9" 1 ["exclusion contribuyente IVA"] "requiere ambos umbrales IVA28",
  riva "10" 1 ["opcion asumir contribuyente IVA"] "acreditar ventas libro autorizado y activo inventario u otro medio",
  riva "16" 1 ["exencion requiere conocimiento tecnico","duda autoridad fiscal"] "solicitar informe autoridad competente",
  riva "17" 1 ["arrendamiento opcion compra"] "residual ultima cuota o adicional pactada",
  riva "17" 2 ["arrendamiento gravado"] "causa por cuotas y residual",
  riva "18" 1 ["valor aduanero moneda extranjera"] "convertir tipo cambio aceptacion documento aduanero",
  riva "19" 1 ["importador contribuyente paga IVA"] "credito fiscal acreditado documento aduanero y recibo",
  riva "20" 1 ["retiro bien o autoconsumo servicio"] "no derecho credito fiscal segun RIVA20",
  riva "20" 1 ["retiro bien o autoconsumo servicio"] "emitir factura consumidor final",
  riva "21" 1 ["gasto indispensable negocio relacionado directamente con giro"] "gasto general necesario",
  riva "22" 1 ["operacion anotada oportunamente libro compras"] "registro credito fiscal segun RIVA22",
  riva "23" 1 ["agente retencion compra","comprobante retencion","entero integro"] "credito fiscal mismo periodo",
  riva "23" 2 ["retencion IVA34 historica","mandamiento y recibo"] "credito fiscal segun RIVA23",
  riva "24" 1 ["credito excede debito periodo"] "trasladar remanente periodos siguientes hasta deduccion",
  iva "67" 1 ["credito excede debito periodo"] "trasladar remanente periodos siguientes hasta deduccion",
  riva "25" 1 ["IVA constituye credito fiscal","destino gravado"] "no incluir en costo",
  riva "25" 1 ["IVA destinado operaciones exentas o no gravadas"] "excepcion exclusion costo",
  riva "25" 2 ["IVA no utilizable por proporcionalidad o cese"] "constituye gasto general",
  riva "26" 1 ["transferencia activo fijo gravada"] "emitir factura o CCF segun adquirente",
  riva "26" 1 ["transferencia activo fijo no genera impuesto"] "emitir otro tipo documento segun RIVA26",
  iva "71" 1 ["transferencia activo fijo fuera giro no habitual","afectacion al menos cuatro anos"] "transferencia activo fijo no genera impuesto",
  ClausulasRAC.ley "107" 1 ["transferencia bien mueble entre contribuyentes","sin excepcion IVA65"] "emitir CCF",
  riva "29" 1 ["transferencia definitiva o servicio uso empresa zona franca o recinto fiscal"] "exportacion segun RIVA29",
  riva "29" 2 ["exportacion segun RIVA29"] "documentar con declaracion aduanera y documentos acompanantes",
  riva "30" 1 ["exportador solicita reintegro"] "presentar declaracion previa y solicitud con requisitos",
  riva "30" 3 ["exportacion y venta local"] "separar creditos identificables y distribuir comunes segun ventas",
  riva "30" 3 ["exportacion y ventas exentas"] "adecuar registros IVA66",
  riva "30" 4 ["reintegro exportador"] "solo periodo exportacion",
  riva "30" 5 ["reintegro exportador","requerimiento administracion"] "demostrar veracidad solicitud",
  riva "50" 1 ["credito inventario transicion 1992"] "deducir por duodecimos primeros doce periodos y extinguir excedente",
  iva "168" 3 ["credito inventario transicion 1992"] "deducir por duodecimos primeros doce periodos y extinguir excedente",
  riva "50" 2 ["credito inventario transicion 1992 exportador","duodecimo no utilizado"] "puede agregar remanente a credito fiscal del periodo",
  riva "51" 1 ["contrato anterior septiembre 1992 parte no perfeccionada"] "aplicar IVA parte no perfeccionada",
  riva "51" 2 ["ajuste timbres contrato anterior"] "considerar timbres incorporados en transferencia y costo produccion",
  riva "51" 3 ["contrato anterior septiembre 1992"] "partes libres ajustar",
  riva "52" 1 ["decreto reglamento IVA publicado"] "entrada ocho dias despues publicacion"
]

def reglas := reglasRenta ++ reglasIVA
def hechos (datos : List String) : List String := (deducir reglas datos).map Resultado.hecho
def deduce (datos : List String) (objetivo : String) : Bool := (hechos datos).contains objetivo

theorem deduccion_valida (datos : List String) (objetivo : String)
    (v : String → Prop) (modelo : ModeloDe reglas datos v)
    (h : objetivo ∈ hechos datos) : v objetivo :=
  deducir_correcto h modelo

example : deduce ["entidad utilidad publica"] "requiere calificacion previa" = true := by native_decide
example : deduce ["excluido pago renta"] "no exime deberes formales" = true := by native_decide
example : deduce ["venta ordinaria credito mayor veinticuatro meses","contrato legal"] "puede diferir utilidad proporcional" = false := by native_decide
example : deduce ["venta ordinaria credito mayor veinticuatro meses","contrato legal","cuotas pendientes"] "puede diferir utilidad proporcional" = true := by native_decide
example : deduce ["venta ocasional activo fijo o uso propio","adquirido sin fin reventa"] "presuncion no habitualidad" = false := by native_decide
example : deduce ["renta vitalicia precio totalmente recuperado"] "ingreso posterior integra renta" = true := by native_decide
example : deduce ["perdida por caso fortuito o fuerza mayor"] "contabilizar cantidades y valores fecha perdida" = true := by native_decide
example : deduce ["agente retencion compra","comprobante retencion"] "credito fiscal mismo periodo" = false := by native_decide
example : deduce ["agente retencion compra","comprobante retencion","entero integro"] "credito fiscal mismo periodo" = true := by native_decide

def casoActivoFijo := ["transferencia activo fijo fuera giro no habitual","afectacion al menos cuatro anos","transferencia bien mueble entre contribuyentes","sin excepcion IVA65"]
theorem diferencia_documental_activo_fijo :
  deduce casoActivoFijo "emitir otro tipo documento segun RIVA26" = true ∧
  deduce casoActivoFijo "emitir CCF" = true := by native_decide
example : deduce ["transferencia activo fijo fuera giro no habitual"] "emitir otro tipo documento segun RIVA26" = false := by native_decide

def casoInventario := ["credito inventario transicion 1992","credito inventario transicion 1992 exportador","duodecimo no utilizado"]
example : deduce casoInventario "deducir por duodecimos primeros doce periodos y extinguir excedente" = true ∧
    deduce casoInventario "puede agregar remanente a credito fiscal del periodo" = true := by native_decide

def hallazgos : List Json :=
  if deduce casoActivoFijo "emitir otro tipo documento segun RIVA26" &&
     deduce casoActivoFijo "emitir CCF" then [
    fila "RIVA26" "Documento exigido para la transferencia no gravada de un bien del activo fijo"
      "Reglamento de IVA, art. 26 · Ley de IVA, art. 71 · Código Tributario, art. 107"
      "Un contribuyente vende ocasionalmente un bien mueble de su activo fijo a otro contribuyente, fuera de su giro, después de cuatro años de afectación, sin que se dé una excepción de los artículos 65 o 65-A. Según el artículo 71 no hay hecho generador. El reglamento indica emitir otro tipo de documento, mientras el Código exige comprobante de crédito fiscal incluso por operaciones no sujetas. La divergencia presupone que ambos preceptos cubren esa misma transferencia y que no existe otra excepción aplicable."
      "Posible contradicción" ["https://asp.salud.gob.sv/regulacion/pdf/docexternos/83%20Reglamento%20de%20la%20Ley%20de%20IVA.pdf",fuenteRepo ++ "ley-iva-oea.txt#L1770-L1774",fuenteRepo ++ "codigo-tributario-oea.txt#L2130-L2137"]
  ] else []

example : hallazgos.length = 1 := by native_decide

def articulosModelados (decreto : Nat) : List String :=
  ((reglas.filter fun r => r.fuente.articulo.decreto == decreto).map fun r => r.fuente.articulo.numero).eraseDups

def informe : Json := toJson (reglas.map fun r =>
  Json.mkObj [("decreto",toJson r.fuente.articulo.decreto),
    ("articulo",toJson r.fuente.articulo.numero),("ordinal",toJson r.fuente.ordinal),
    ("premisas",toJson r.premisas),("conclusion",toJson r.conclusion)])

end CodigoTributario.Reglamentos.ClausulasRentaIva
