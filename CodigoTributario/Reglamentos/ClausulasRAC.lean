import CodigoTributario.Reglamentos.RentaIva

namespace CodigoTributario.Reglamentos.ClausulasRAC
open Lean Investigacion RentaIva

/-! Reglas positivas sobre un caso y un período común hipotético. Las
premisas negativas son hechos explícitos, nunca ausencia de información.
Los ordinales RAC identifican incisos (o numerales cuando se indican en
la documentación). Ninguna regla certifica vigencia. -/
def rac (a : String) (i : Nat) (p : List String) (c : String) : Implicacion String :=
  ⟨⟨⟨117,a⟩,i⟩,p,c⟩

def ley (a : String) (i : Nat) (p : List String) (c : String) : Implicacion String :=
  ⟨⟨ct a,i⟩,p,c⟩

def reglas : List (Implicacion String) := [
  rac "3" 1 ["administracion"] "debe orientar",
  rac "3" 1 ["administracion"] "debe verificar cumplimiento",
  rac "3" 2 ["guia emitida"] "debe divulgar guia",
  ley "27" 1 ["guia emitida"] "debe divulgar guia",
  rac "4" 1 ["consulta presentada"] "debe aportar antecedentes objeto y elementos",
  rac "4" 2 ["consulta incompleta"] "puede requerir subsanacion",
  rac "4" 3 ["subsanacion no cumplida"] "debe responder con elementos aportados",
  rac "4" 4 ["respuesta consulta"] "efecto limitado al consultante",
  rac "4" 5 ["consulta presentada"] "no suspende plazos",
  ley "26" 3 ["consulta presentada"] "no suspende plazos",
  rac "4" 6 ["respuesta consulta"] "no recurso contra respuesta",
  rac "4" 6 ["acto basado en consulta"] "recurso contra acto no excluido",
  rac "4" 7 ["consulta requiere especialidad"] "puede solicitar opinion tecnica",
  rac "4" 8 ["opinion escrita"] "puede divulgar opinion",
  ley "27" 1 ["opinion escrita"] "debe divulgar opinion",
  rac "5" 1 ["informacion representacion aportada"] "debe actualizar registro representacion",
  rac "6" 1 ["legalizacion firma"] "aplica competencia ley notariado",
  rac "6" 2 ["legalizacion firma","convenio ratificado regula firma"] "aplica convenio",
  rac "7" 1 ["escrito voluntario"] "debe cumplir requisitos CT34",
  rac "7" 1 ["escrito requerido"] "debe cumplir requisitos CT34",
  ley "34" 1 ["escrito voluntario"] "debe cumplir requisitos CT34",
  ley "34" 1 ["escrito requerido"] "debe cumplir requisitos CT34",
  rac "8" 1 ["solicita acceso expediente"] "debe escrito duplicado causa e impuesto",
  rac "8" 1 ["solicita acceso expediente","actua apoderado"] "debe acreditar poder",
  rac "8" 1 ["solicita acceso expediente","persona juridica"] "debe acreditar constitucion y representacion",
  rac "8" 2 ["solicitud acceso presentada"] "debe examinar solicitud y comunicar consulta",
  rac "8" 3 ["consulta expediente realizada"] "debe agregar acta al expediente",
  rac "8" 4 ["consulta expediente realizada"] "consulta solo en oficinas",
  rac "8" 5 ["expediente en otra instancia"] "debe informar autoridad custodiante",
  rac "8" 6 ["certificacion solicitada por legitimado"] "puede emitir certificacion",
  ley "35" 1 ["solicita acceso expediente"] "debe cumplir formalidades CT34 y reglamento",
  rac "9" 1 ["denuncia presentada"] "debe identificar denunciado e infraccion",
  rac "9" 2 ["denuncia presentada","denunciante posee pruebas"] "puede aportar pruebas",
  rac "9" 3 ["denuncia fundada"] "debe tramitar denuncia",
  rac "9" 4 ["denuncia presentada"] "debe proteger identidad denunciante",
  ley "36" 3 ["denuncia presentada"] "debe proteger identidad denunciante",
  ley "36" 4 ["denuncia presentada"] "denunciante no es parte por denunciar",
  rac "10" 1 ["contrato por cuenta terceros"] "pactos no oponibles al fisco",
  ley "17" 1 ["contrato por cuenta terceros"] "pactos no oponibles al fisco",
  rac "11" 1 ["responsable designado sin hecho generador propio"] "debe cumplir obligaciones contribuyente",
  rac "11" 2 ["responsable designado sin hecho generador propio"] "solidaridad general",
  rac "11" 3 ["agente retencion designado"] "debe retener y enterar",
  rac "11" 3 ["agente percepcion designado"] "debe percibir y enterar",
  rac "12" 1 ["representante CT43 cesa cargo"] "cese funciones",
  rac "12" 1 ["representante CT43 fin gestion"] "cese funciones",
  rac "12" 1 ["representante CT43 liquidacion remuneracion no domiciliado"] "cese funciones",
  rac "12" 1 ["representante CT43 otorgante cesa"] "cese funciones",
  rac "12" 1 ["representante CT43 imposibilidad mandato"] "cese funciones",
  rac "12" 2 ["cese funciones","incumplimiento durante gestion","plazos no vencidos","sin revocacion"] "subsiste responsabilidad anterior",
  rac "12" 2 ["revocacion invocada"] "poderdante debe acreditar revocacion",
  rac "13" 1 ["pago efectivo total"] "extincion sustantiva",
  rac "13" 1 ["compensacion total"] "extincion sustantiva",
  rac "13" 1 ["confusion total"] "extincion sustantiva",
  rac "13" 1 ["prescripcion declarada total"] "extincion sustantiva",
  ley "68" 1 ["pago efectivo total"] "extincion sustantiva",
  ley "68" 1 ["compensacion total"] "extincion sustantiva",
  ley "68" 1 ["confusion total"] "extincion sustantiva",
  ley "68" 1 ["prescripcion declarada total"] "extincion sustantiva",
  rac "14" 1 ["pago efectivo total"] "extincion sustantiva",
  rac "14" 2 ["tercero paga","tributo exigible"] "pago tercero permitido",
  ley "72" 1 ["tercero paga","tributo exigible"] "pago tercero permitido",
  ley "72" 2 ["tercero paga","tributo exigible"] "subrogacion limitada",
  ley "72" 4 ["tercero paga","tributo exigible"] "recibo identifica tercero",
  rac "15" 1 ["liquidacion propia"] "pagar en plazo legal y lugar autorizado",
  rac "15" 1 ["liquidacion oficio firme"] "plazo dos meses desde firmeza",
  ley "74" 2 ["liquidacion oficio firme"] "plazo dos meses desde firmeza",
  ley "74" 2 ["liquidacion oficio firme","mora anterior"] "mora conserva inicio legal",
  rac "15" 2 ["renta autoliquidada"] "contribuyente completa mandamiento antes pago",
  rac "15" 2 ["transferencia inmueble autoliquidada"] "contribuyente completa mandamiento antes pago",
  rac "15" 2 ["retencion IVA no domiciliado"] "contribuyente completa mandamiento antes pago",
  rac "15" 3 ["mandamiento presentado a pago"] "verificar copias identicas y completas",
  rac "15" 4 ["liquidacion oficio firme"] "administracion emite mandamiento",
  rac "15" 4 ["mandamiento oficio validado"] "recibo de pago",
  rac "16" 1 ["multa resolucion firme"] "pagar multa en treinta dias",
  rac "16" 2 ["multa autoliquidada voluntaria","atenuante procede"] "aplicar atenuante",
  rac "16" 3 ["declaracion sin multa autoliquidada"] "no rechazar por falta de multa",
  rac "16" 4 ["multa no autoliquidada"] "imponer por resolucion previo procedimiento",
  rac "17" 1 ["anticipo exigido"] "requiere autorizacion CT",
  ley "73" 1 ["anticipo exigido"] "requiere autorizacion ley tributaria respectiva",
  rac "18" 1 ["mora tributaria"] "intereses segun decreto aplicable",
  ley "75" 1 ["mora tributaria"] "intereses segun decreto aplicable",
  rac "19" 1 ["creditos y deudas firmes liquidos exigibles","tributos internos","pago efectivo"] "compensar segun orden imputacion",
  ley "77" 1 ["creditos y deudas firmes liquidos exigibles","tributos misma administracion"] "compensar",
  rac "20" 1 ["confusion total"] "extincion sustantiva",
  ley "81" 2 ["confusion parcial"] "extincion solo parte",
  rac "21" 1 ["autoliquidado vencido"] "inicio prescripcion dia siguiente vencimiento o prorroga",
  rac "21" 1 ["oficio o multa aislada vencido"] "inicio prescripcion dia siguiente vencimiento",
  ley "84" 3 ["autoliquidado vencido"] "inicio prescripcion dia siguiente vencimiento o prorroga",
  ley "84" 3 ["oficio o multa aislada vencido"] "inicio prescripcion dia siguiente vencimiento",
  rac "21" 1 ["plazo prescripcion ordinario"] "duracion diez anos",
  ley "84" 1 ["plazo prescripcion ordinario"] "duracion diez anos",
  ley "82" 3 ["requerimiento cobro notificado"] "interrumpe prescripcion",
  rac "22" 1 ["principal y accesorio satisfacen requisitos"] "prescripcion principal y accesorio",
  ley "83" 1 ["prescripcion invocada"] "requiere declaracion administrativa",
  ley "83" 2 ["prescripcion invocada"] "requiere certificaciones y verificacion",
  ley "83" 3 ["principal y accesorio satisfacen requisitos"] "prescripcion principal y accesorio",
  rac "23" 1 ["retencion no enterada"] "cobro sin prescripcion",
  rac "23" 1 ["retencion no enterada"] "sancion correspondiente",
  ley "82" 2 ["retencion no enterada"] "cobro sin prescripcion",
  ley "82" 2 ["percepcion no enterada"] "cobro sin prescripcion",
  rac "24" 1 ["obligado a inscribirse"] "debe inscribirse en plazo legal",
  rac "24" 1 ["obligado a inscribirse"] "debe aportar informacion y documentos",
  ley "86" 2 ["obligado a inscribirse"] "debe inscribirse en plazo legal",
  rac "24" 2 ["administracion"] "debe llevar registro contribuyentes y agentes designados",
  rac "25" 1 ["inscripcion solicitada"] "administracion proporciona formularios",
  rac "25" 1 ["inscripcion realizada"] "administracion entrega tarjeta",
  rac "25" 1 ["tarjeta original"] "acredita contribuyente",
  rac "25" 1 ["contribuyente IVA compra para giro"] "presentar tarjeta para exigir CCF",
  rac "26" 1 ["modificacion societaria"] "adjuntar acta y escritura inscrita certificada u original",
  ley "86" 6 ["modificacion societaria"] "avisar en quince dias con documentos",
  rac "27" 1 ["cambio dato basico"] "informar en formulario dentro plazo",
  ley "86" 5 ["cambio dato basico"] "informar en cinco dias habiles",
  rac "28" 1 ["cierre definitivo","desvinculacion total","abandono","traslado fisico"] "cambio efectivo domicilio",
  ley "90" 7 ["cambio efectivo domicilio"] "informar en cinco dias habiles con razones y pruebas",
  rac "29" 1 ["requiere direccion"] "puede notificar lugares CT54 CT55 indicados",
  rac "29" 1 ["requiere direccion","no cumple senalamiento"] "considera lugar CT54 CT55 indicado",
  ley "90" 5 ["direccion informada forma inadecuada"] "puede prevenir subsanacion",
  ley "90" 5 ["direccion informada forma inadecuada","prevencion incumplida"] "subsiste direccion anterior",
  rac "30" 1 ["representante legal actua"] "debe personarse y acreditar constitucion acta credencial",
  rac "30" 2 ["apoderado actua"] "debe designacion previa escrita",
  rac "30" 2 ["apoderado actua"] "debe personarse con poder especifico",
  rac "30" 2 ["apoderado actua","persona juridica"] "designa representante legal",
  ley "32" 5 ["apoderado actua"] "debe personarse con poder especifico",
  rac "31" 1 ["obligado a declarar"] "debe usar formulario administracion",
  ley "92" 1 ["obligado a declarar"] "debe usar formulario administracion",
  rac "31" 1 ["obligado a declarar","faltan formularios"] "no exime declarar y pagar en plazo",
  rac "31" 1 ["obligado a declarar","faltan formularios"] "administracion facilita cumplimiento",
  rac "31" 1 ["obligado a declarar"] "adjuntar documentos requeridos",
  rac "32" 1 ["declaracion presentada"] "receptor revisa requisitos",
  rac "32" 2 ["receptor detecta error"] "receptor advierte error",
  rac "32" 2 ["receptor detecta error"] "receptor no modifica declaracion",
  rac "32" 3 ["receptor detecta error","contribuyente no corrige","error no reduce impuesto ni aumenta saldo"] "receptor recibe declaracion",
  rac "33" 1 ["modificacion permitida por CT"] "modificacion dentro plazo CT",
  ley "102" 1 ["error formal","dentro dos anos","sin notificacion fiscalizacion ni sancion"] "modificacion permitida por CT",
  ley "104" 1 ["reduce pago o aumenta saldo","dentro dos anos","sin notificacion fiscalizacion"] "modificacion permitida por CT",
  ley "104" 2 ["reduce pago o aumenta saldo","sin pronunciamiento favorable"] "modificacion no sustituye original",
  ley "105" 1 ["sin cambio pago ni saldo","dentro dos anos","sin notificacion fiscalizacion"] "correccion sin sancion",
  rac "34" 1 ["modificacion solo formal"] "no declaracion incorrecta por modificacion",
  rac "34" 1 ["modificacion causa pago original o adicional"] "declaracion original incorrecta",
  ley "103" 1 ["modificacion causa pago original o adicional"] "declaracion original incorrecta",
  rac "35" 1 ["declaracion electronica"] "considerar cifrado firma clave y recibo",
  ley "92" 2 ["declaracion electronica"] "requiere autorizacion y requisitos de formulario",
  rac "36" 1 ["operacion IVA documentada"] "solo documentos previstos en CT",
  rac "36" 2 ["operacion IVA documentada","documento exigido otra ley"] "no sustituye documento CT",
  ley "107" 1 ["operacion IVA entre contribuyentes","sin excepcion IVA65"] "emitir CCF",
  ley "107" 2 ["operacion IVA consumidor final"] "emitir factura o equivalente autorizado",
  ley "107" 3 ["exportacion"] "emitir factura sin sustitucion",
  rac "37" 1 ["traslado mercancias contribuyente IVA"] "portar documento correspondiente",
  rac "37" 1 ["traslado mercancias contribuyente IVA","auditor solicita"] "exhibir documento correspondiente",
  rac "38" 1 ["CCF emitido","tiene sucursales"] "incluir todas direcciones sucursales",
  ley "114" 3 ["CCF emitido","tiene sucursales"] "incluir todas direcciones sucursales",
  rac "38" 1 ["documento legal","alternativa garantiza interes fiscal"] "puede autorizar alternativa direccion",
  rac "38" 2 ["CCF emitido","tiene sucursales","volumen impractico","informe oportuno"] "reglamento considera cumplida direccion",
  rac "38" 3 ["cambio nombre o giro","cambio probado"] "puede autorizar alternativa direccion",
  rac "39" 1 ["documento impreso"] "incluir numero autorizacion",
  rac "39" 2 ["pedido impresion"] "exigir tarjeta IVA original y solicitud escrita",
  rac "39" 2 ["pedido impresion","reposicion extraviados"] "abstenerse imprimir",
  rac "39" 2 ["pedido impresion","numeracion repetida"] "abstenerse imprimir",
  rac "39" 3 ["listado clientes imprenta"] "informar nombre NIT NRC tipo y rango mediante formulario",
  rac "39" 4 ["documento impreso"] "solo imprenta autorizada",
  ley "116" 1 ["pedido impresion"] "exigir autorizacion previa de numeracion",
  ley "116" 1 ["pedido impresion","numeracion no autorizada"] "abstenerse imprimir",
  ley "116" 6 ["listado clientes imprenta"] "informar primeros quince dias habiles",
  rac "40" 1 ["concurso fiscal establecido"] "administracion define mecanismos periodicidad y difusion",
  rac "40" 2 ["concurso fiscal establecido","participante vinculado a proceso"] "participacion prohibida",
  rac "40" 2 ["concurso fiscal establecido","participante empleado administracion"] "participacion prohibida",
  rac "40" 2 ["concurso fiscal establecido","participante familiar en grado excluido"] "participacion prohibida",
  rac "41" 1 ["operacion por terceros"] "conservar documentos y anexar copias a liquidacion",
  rac "41" 2 ["comprobante liquidacion"] "incluir rangos montos ajustes y debito separado",
  rac "41" 2 ["comprobante liquidacion"] "cumplir CT114a salvo numeral siete",
  rac "41" 3 ["mandante recibe liquidacion mensual"] "registrar en libro ventas contribuyentes del periodo",
  rac "41" 3 ["mandante recibe liquidacion mensual"] "conservar documentos plazo CT147",
  rac "42" 1 ["exportacion"] "factura exportacion con correlativo independiente",
  rac "42" 1 ["exportacion"] "factura preimpresa imprenta autorizada",
  rac "42" 2 ["exportacion"] "registrar factura en libro ventas consumidores",
  rac "43" 1 ["agente percepcion IVA realiza operacion"] "CCF distingue debito e impuesto percibido",
  rac "43" 2 ["impuesto IVA percibido"] "enterar en plazo y formulario IVA",
  rac "44" 1 ["equipo emite tiquetes"] "identificacion visible numero marca modelo serie",
  rac "44" 1 ["equipo emite tiquetes","equipo en red"] "identificar terminales y servidor",
  rac "44" 1 ["equipo emite tiquetes","equipo armado"] "generar y fijar serie por equipo",
  rac "44" 2 ["numero equipo ya autorizado"] "no reasignar numero",
  rac "44" 3 ["equipo emite tiquetes"] "minimo cuatro digitos correlativo y valor unitario mas dos decimales",
  rac "44" 3 ["equipo emite tiquetes"] "contador inviolable conserva acumulado",
  rac "45" 1 ["tiquete emitido"] "identificar contribuyente transaccion equipo bienes impuesto y total",
  rac "45" 1 ["tiquete emitido","giro requiere subtotales"] "subtotalizar ventas exentas y gravadas",
  rac "45" 2 ["tiquete emitido","monto al menos 4970 colones","equipo no consigna adquirente"] "emitir factura preimpresa",
  rac "46" 1 ["devolucion operacion con tiquete"] "sellar devolucion identificar cliente y registrar negativo",
  rac "46" 1 ["devolucion operacion con tiquete","requiere nuevo tiquete"] "emitir nuevo tiquete",
  rac "46" 2 ["ajuste tiquete disminuye debito"] "cumplir plazo CT111 y archivar separado",
  rac "47" 1 ["reporte X o Z"] "identificar reporte equipo y totales por clase",
  rac "47" 1 ["reporte X o Z","equipo controla otros documentos"] "separar ventas por tipo documental",
  rac "47" 2 ["reporte diario Z"] "debe coincidir libro consumidor final",
  rac "47" 2 ["reporte diario Z"] "conservar y exhibir cinta plazo CT147",
  rac "48" 1 ["equipo autorizado"] "contador inviolable conserva secuencia al cierre",
  rac "48" 2 ["equipo autorizado"] "prohibido retroceder numeracion",
  rac "48" 3 ["equipo autorizado"] "emitir reporte mensual Z con reglas RAC47",
  rac "49" 1 ["equipo emite tiquetes"] "cinta auditoria copia fiel y registra ajustes negativos",
  rac "49" 1 ["equipo emite tiquetes"] "identificar contribuyente al inicio y final cinta",
  rac "49" 2 ["cinta electronica","interes fiscal garantizado","imprimible a requerimiento"] "puede autorizar cinta electronica",
  rac "50" 1 ["solicitud uso equipo"] "firma CT34 y datos equipo lugar modelos y cinta",
  rac "50" 1 ["solicitud uso equipo","equipo importado"] "adjuntar prueba aduanera certificada",
  rac "50" 1 ["solicitud uso equipo","compra local a contribuyente"] "adjuntar copia CCF",
  rac "50" 2 ["solicitud uso equipo","compra a excluido IVA"] "documento requisitos CT119",
  rac "50" 3 ["solicitud uso equipo","vendedor ni contribuyente ni excluido"] "adjuntar escritura compraventa certificada",
  rac "50" 4 ["solicitud uso equipo","equipo donado"] "adjuntar instrumento donacion",
  rac "50" 5 ["solicitud uso equipo","no propietario"] "acreditar derecho de uso",
  rac "50" 6 ["solicitud uso equipo","sistema computarizado"] "adjuntar licencia o desarrollo propio y descripcion tecnica",
  rac "51" 1 ["autorizacion equipo notificada"] "puede usar equipo autorizado",
  rac "51" 2 ["solicitud uso equipo"] "administracion verifica e inspecciona antes resolver",
  rac "51" 3 ["equipo autorizado"] "mantener facturas disponibles para imprevistos",
  rac "52" 1 ["solicitud traslado equipo"] "firma CT34 y copias autorizacion ultimo Z y cinta",
  rac "52" 2 ["solicitud traslado equipo","documentos imposibles por fuerza mayor"] "adjuntar pruebas para evaluacion",
  rac "52" 3 ["traslado autorizado"] "entregar cartel original o remitir dentro plazo",
  rac "52" 4 ["traslado temporal feria","retorna lugar autorizado"] "informar antes evento lugar y plazo",
  rac "52" 4 ["traslado temporal feria","no retorna lugar autorizado"] "requiere autorizacion traslado",
  rac "52" 5 ["traslado reparacion","retorna lugar autorizado"] "informar envio y reinstalacion",
  rac "52" 5 ["traslado reparacion","no retorna lugar autorizado"] "requiere autorizacion traslado",
  rac "53" 1 ["solicitud retiro equipo"] "firma CT34 y motivos pruebas copias autorizacion Z cinta folio y cartel",
  rac "53" 2 ["solicitud retiro equipo","documentos imposibles por fuerza mayor"] "adjuntar pruebas para evaluacion",
  rac "54" 1 ["formulario unico"] "numeracion correlativa preimpresa imprenta autorizada y tiraje",
  rac "54" 1 ["formulario unico"] "cumplir requisitos legales por tipo documento",
  rac "54" 2 ["solicitud formulario unico"] "proponer sistema control correlativo por tipo e impuesto separado",
  rac "54" 3 ["formulario unico autorizado"] "informar existencias para anulacion presenciada",
  rac "55" 1 ["solicitud formulario unico"] "firma CT34 tipos modelos libros y prueba adquisicion o uso",
  rac "55" 1 ["solicitud formulario unico"] "licencia o desarrollo propio y descripcion tecnica del programa",
  rac "56" 1 ["declaracion tributaria"] "aportar informacion y justificacion segun impuesto",
  ley "95" 1 ["declaracion tributaria"] "aportar informacion segun impuesto",
  rac "57" 1 ["retenciones renta sufridas"] "informar en declaracion renta dentro plazo",
  rac "58" 1 ["auditoria fiscal"] "auditor nombrado con cualificacion contable",
  rac "58" 2 ["auditoria fiscal"] "cumplir normas tecnicas salvo contradiccion tributaria",
  rac "58" 2 ["auditoria fiscal"] "planear evaluar controles examinar pruebas y cuantificar incumplimientos",
  rac "58" 2 ["auditoria fiscal","tiene auxiliares"] "supervisar auxiliares",
  rac "58" 2 ["auditoria fiscal","incumplimiento ya subsanado"] "dejar constancia y cuantificar impacto",
  rac "59" 1 ["fusion acuerdo y balance mismo ejercicio"] "dictaminar inicio ejercicio hasta ultimo balance",
  rac "59" 1 ["fusion balance ejercicio posterior"] "dictaminar inicio ejercicio balance hasta inscripcion",
  rac "59" 1 ["fusion inscrita"] "dictaminar ejercicio siguiente completo",
  rac "59" 1 ["disolucion inscrita"] "dictaminar desde inicio ejercicio hasta fin liquidacion",
  rac "59" 1 ["liquidacion varios ejercicios"] "dictaminar cada ejercicio",
  rac "60" 1 ["supuesto CT131"] "debe nombrar auditor",
  ley "131" 1 ["supuesto CT131"] "debe nombrar auditor",
  rac "61" 1 ["supuesto CT131a o b"] "nombrar auditor primeros cinco meses",
  rac "61" 1 ["supuesto CT131c o d"] "nombrar auditor al acuerdo",
  rac "61" 2 ["auditor nombrado"] "informar nombramiento en treinta dias calendario",
  ley "131" 3 ["auditor nombrado"] "informar nombramiento en diez dias habiles",
  rac "61" 2 ["auditor sustituido"] "informar cambio en treinta dias calendario",
  ley "131" 4 ["auditor nombrado tras renuncia"] "informar nombramiento en cinco dias habiles",
  rac "61" 2 ["auditor nombrado"] "informar identificacion partes periodo tributos registro direccion telefono",
  rac "61" 4 ["auditor termina periodo"] "ratificar o nombrar nuevo",
  rac "61" 5 ["auditor suplente elegido"] "nombrar dentro plazo propietario",
  rac "62" 1 ["auditor nombrado","sin impedimento legal"] "no excusarse de dictamen",
  rac "62" 1 ["auditor nombrado","impedimento legal sobrevenido"] "comunicar y comprobar al contribuyente en un mes",
  rac "63" 1 ["auditor renuncia con causa"] "puede renunciar",
  rac "63" 1 ["auditor renuncia"] "nombrar sustituto diez dias habiles",
  ley "131" 4 ["auditor renuncia"] "nombrar sustituto diez dias habiles",
  ley "131" 3 ["auditor renuncia"] "informar renuncia cinco dias habiles",
  rac "64" 1 ["auditor emite dictamen"] "presentar carta dictamen estados anexos informe original y copia plazo CT134",
  rac "65" 1 ["dictamen fiscal"] "identificar destinatario responsabilidades alcance opinion firma sello y fecha",
  rac "65" 1 ["dictamen fiscal","incumplimientos detectados"] "distinguir formales sustantivos subsanados y cuantificar",
  rac "66" 1 ["estados financieros dictaminados"] "estados con notas firmas comparativo cifras y sello",
  rac "67" 1 ["anexos dictamen"] "presentar cuadros y conciliaciones aplicables con cifras auditadas",
  rac "67" 1 ["anexos dictamen","objeciones detectadas"] "detallar registro base legal y tributo por periodo",
  rac "67" 2 ["anexos dictamen"] "numerar anexos consecutivamente",
  rac "68" 1 ["informe fiscal"] "describir alcance pruebas procedimientos conciliaciones diferencias y contingencias",
  rac "68" 1 ["informe fiscal","incumplimiento detectado"] "cuantificar y relacionar base legal y anexos",
  rac "68" 1 ["informe fiscal","sin omision observada"] "declarar sin omision observada",
  rac "69" 1 ["contribuyente auditado"] "suministrar informacion solicitada auditor",
  ley "133" 1 ["contribuyente auditado"] "suministrar informacion solicitada auditor",
  rac "69" 1 ["contribuyente niega informacion"] "auditor informa a administracion",
  rac "70" 1 ["dictamen periodo ordinario"] "presentar hasta treinta y uno mayo siguiente",
  ley "134" 1 ["dictamen periodo ordinario"] "presentar hasta treinta y uno mayo siguiente",
  rac "70" 2 ["dictamen fusion sin inscripcion anticipada"] "presentar seis meses desde acuerdo fusion",
  ley "134" 2 ["dictamen sociedad acuerdo fusion"] "presentar dos meses desde cierre ejercicio acuerdo",
  rac "70" 2 ["dictamen disolucion sin final anticipado"] "presentar seis meses desde inscripcion disolucion",
  rac "70" 2 ["liquidacion o fusion completada antes seis meses"] "presentar antes solicitud inscripcion",
  rac "71" 1 ["dictamen presentado"] "administracion revisa requisitos",
  rac "71" 2 ["dictamen presentado"] "revision previa o simultanea fiscalizacion",
  rac "71" 2 ["dictamen presentado"] "opinion no vincula administracion",
  rac "71" 3 ["dictamen incumple requisitos tecnicos"] "informar consejo vigilancia",
  rac "72" 1 ["auditor nombrado"] "administracion puede requerir informacion aclaraciones y papeles de trabajo",
  rac "72" 1 ["papeles auditoria"] "propiedad contador publico",
  rac "109" 1 ["actuacion administracion"] "debe notificar segun CT165",
  ley "165" 1 ["actuacion administracion"] "debe notificar segun CT165",
  rac "109" 2 ["verificacion fedatario"] "notificar segun regla especial fedatario",
  rac "109" 3 ["notificacion departamento"] "acta por funcionario o empleado departamento",
  rac "109" 4 ["notificacion ordinaria sin excepcion legal"] "solo dia habil entre seis y diecinueve horas",
  rac "109" 5 ["negocio opera fuera horario y dias inhabiles"] "puede integrar excepcion CT172",
  rac "109" 6 ["documento identifica plenamente"] "puede acreditar identidad CT181",
  rac "110" 1 ["notificacion personal a legitimado"] "puede notificar en lugar distinto",
  rac "110" 2 ["verificacion fedatario","adulto al servicio en lugar incumplimiento"] "puede notificar a adulto al servicio",
  rac "111" 1 ["direccion notificacion valida","ningun receptor legitimado o negativa"] "fijar esquela visible",
  rac "111" 2 ["verificacion fedatario","receptor se niega"] "fijar esquela en lugar incumplimiento",
  rac "111" 3 ["esquela kiosco o movil"] "fijar esquela en lugar visible",
  rac "111" 4 ["notificacion por esquela"] "levantar acta circunstancias",
  rac "112" 1 ["esquela liquidacion o audiencia"] "identificar destinatario lugar fecha hora y sobre depositado",
  rac "113" 1 ["notificacion por esquela"] "advertir efecto al fijar y firmar delegado",
  rac "113" 2 ["esquela liquidacion o audiencia"] "acta con lugar fecha y circunstancias",
  rac "114" 1 ["apelacion liquidacion o multa aislada por esquela"] "computo recurso dia siguiente notificacion",
  rac "114" 2 ["apelacion liquidacion por edicto"] "computo recurso despues de setenta y dos horas",
  rac "114" 3 ["apelacion por esquela o edicto"] "retiro posterior sobre no altera inicio",
  rac "115" 1 ["notificacion por esquela"] "indicar lugar fecha hora sujeto causa texto y firma",
  rac "115" 2 ["notificacion por esquela"] "agregar copia al expediente",
  rac "116" 1 ["actuacion fedatario"] "notificacion personal o esquela",
  rac "131" 1 ["asalariado domiciliado renta exclusiva","retencion en exceso"] "derecho solicitar devolucion",
  rac "131" 1 ["asalariado solicita devolucion"] "administracion puede verificar entero",
  rac "132" 1 ["pago exceso o sin capacidad","peticion devolucion","informe ingreso fondo"] "ordenar devolver excedente",
  rac "132" 2 ["solicitud devolucion retencion exceso"] "resolver dentro ciento veinte dias previo informe tesoreria",
  rac "132" 3 ["multa o interes pagado reducido por resolucion firme"] "aplica procedimiento devolucion",
  rac "133" 1 ["cobro indebido retencion enterada"] "plazo devolucion dos anos desde pago",
  ley "212" 1 ["pago indebido"] "plazo devolucion dos anos desde pago",
  rac "133" 1 ["cobro indebido retencion enterada"] "accion civil no excluida",
  rac "134" 1 ["cargo eleccion publica o designacion constitucional","potestad decision"] "funcionario publico CT218",
  rac "135" 1 ["fianza tributaria"] "requiere clausula deposito un mes antes fin si sin informe pago",
  rac "136" 1 ["multa declaracion extemporanea","retenciones enteradas o anticipos ingresados"] "base multa excluye importes enterados",
  rac "137" 1 ["primera sancion firme","infraccion misma obligacion","dentro caducidad"] "califica reincidencia",
  rac "137" 1 ["liquidacion oportuna"] "plazo reincidencia tres anos",
  rac "137" 1 ["liquidacion omitida o tardia"] "plazo reincidencia cinco anos",
  rac "137" 2 ["acto tipificado reiterado"] "evaluar reiteracion",
  rac "138" 1 ["tributo liquidado propio"] "deuda incluye principal y accesorios liquidados",
  rac "138" 2 ["tributo liquidado oficio"] "deuda incluye principal y accesorios liquidados",
  rac "138" 3 ["varios ejercicios mismo contribuyente"] "deudas principales distintas por ejercicio",
  rac "139" 1 ["ejercicio finalizado"] "deuda principal existe al cierre medianoche",
  ley "264" 1 ["ejercicio finalizado"] "deuda principal existe dia siguiente",
  rac "139" 1 ["mora comienza"] "deuda intereses existe",
  ley "264" 1 ["mora comienza"] "deuda intereses existe",
  rac "139" 1 ["resolucion multa firme"] "deuda multa existe",
  ley "264" 1 ["resolucion multa firme"] "deuda multa existe",
  rac "140" 1 ["obligacion exigible"] "puede cobrar segun ley",
  ley "265" 1 ["plazo legal pago vencido"] "obligacion exigible",
  rac "141" 1 ["deuda no pagada totalmente"] "deuda subsiste",
  ley "266" 1 ["deuda no pagada totalmente"] "deuda subsiste",
  rac "142" 1 ["sancion por resolucion firme liquida"] "constituye deuda tributaria",
  rac "143" 1 ["pago efectivo total"] "extincion consta recibo autorizado",
  rac "143" 1 ["compensacion total"] "extincion consta resolucion",
  rac "143" 1 ["prescripcion declarada total"] "extincion consta resolucion",
  rac "143" 1 ["confusion total"] "extincion consta resolucion",
  rac "73" 1 ["contabilidad o registros especiales"] "orden permite reconstruir operaciones y situacion",
  rac "74" 1 ["registro contable"] "orden cronologico origen y desarrollo identificables",
  rac "74" 1 ["libro auxiliar o especial"] "empastar foliar identificar",
  rac "74" 2 ["contabilidad formal operacion"] "atraso maximo dos meses desde dia siguiente",
  ley "139" 4 ["contabilidad formal operacion"] "atraso maximo dos meses desde dia siguiente",
  rac "74" 2 ["ajuste contable"] "atraso maximo dos meses desde circunstancia ajuste",
  rac "74" 3 ["registro control IVA"] "atraso maximo quince dias",
  rac "75" 1 ["libros sustituidos por fusion o liquidacion"] "cerrar libros",
  rac "75" 1 ["libros sustituidos por aporte empresarial a sociedad"] "cerrar libros",
  rac "75" 1 ["fallecimiento sujeto pasivo","declaratoria definitiva herederos"] "cerrar libros",
  rac "75" 2 ["libros cerrados"] "conservar durante plazo CT147",
  rac "76" 1 ["operaciones con distinto tratamiento fiscal"] "separar operaciones costos gastos y creditos por tipo",
  rac "77" 1 ["contabilidad computarizada"] "conservar diseno diagramas programas cuando proceda y bases datos",
  rac "77" 1 ["contabilidad computarizada","requerimiento fiscalizacion"] "poner archivos equipo y tecnicos a disposicion",
  rac "78" 1 ["adopta sistema contable"] "registrar totalidad operaciones con controles y pruebas",
  rac "78" 1 ["adopta sistema contable"] "identificar inversiones fuentes financiamiento y evidencia",
  rac "78" 1 ["adopta sistema contable"] "formular balance resultados cambios patrimonio flujo notas y politicas",
  rac "78" 1 ["adopta sistema contable","vende produce o presta servicios"] "elaborar estado costos y anexos",
  rac "79" 1 ["estados financieros","sin regulador especial"] "normas consejo vigilancia o subsidiariamente NIC",
  rac "79" 1 ["estados financieros","regulador especial aplicable"] "cumplir normas regulador especial",
  rac "79" 1 ["estados financieros"] "conciliar cifras contables con normas fiscales",
  rac "79" 2 ["estados financieros","contador distinto del sujeto"] "firma contador responsable",
  rac "79" 2 ["estados financieros","sujeto lleva contabilidad propia"] "firma propia o designada segun ley",
  rac "80" 1 ["obligado llevar contabilidad"] "contratar contador con titulo reconocido",
  rac "80" 1 ["obligado llevar contabilidad","requerimiento acreditacion"] "comprobar calidad contador",
  rac "81" 1 ["obligado inventario","movimiento mercancia"] "registrar entradas salidas y retiros incluso fuerza mayor",
  rac "81" 2 ["obligado inventario","mercancia transformada o uso ajeno"] "registrar movimiento mercancia",
  rac "81" 3 ["obligado inventario"] "registro por establecimiento identificacion producto fecha documento unidades costos saldos",
  rac "81" 3 ["obligado inventario","control garantiza interes fiscal"] "puede consolidar inventarios",
  rac "81" 4 ["cierre ejercicio inventario"] "confrontar fisico valorado justificar diferencias y aplicar tratamiento fiscal",
  rac "82" 1 ["obligado libros IVA"] "llevar ventas consumidores exportaciones contribuyentes y compras",
  rac "82" 2 ["obligado libros IVA"] "empastar foliar identificar y totalizar mensualmente con firma",
  rac "83" 1 ["libro ventas consumidor final"] "identificar mes contribuyente NRC y rangos documentos por dia",
  rac "83" 1 ["libro ventas consumidor final","varias series"] "identificar establecimiento por serie",
  rac "83" 1 ["libro ventas consumidor final","equipo autorizado"] "identificar equipo",
  rac "84" 1 ["exportacion"] "anexar detalle exportacion con factura cliente aduana valor y total mensual",
  rac "85" 1 ["libro ventas contribuyentes"] "identificar periodo documento correlativo cliente NRC y montos",
  rac "85" 1 ["libro ventas contribuyentes","formulario unico autorizado"] "registrar numero preimpreso formulario unico",
  rac "86" 1 ["libro compras IVA"] "identificar periodo documento fecha proveedor y cantidades",
  rac "87" 1 ["ajuste disminuye operacion consumidor"] "registrar ajuste y nueva factura en mes del ajuste",
  rac "87" 1 ["ajuste disminuye operacion consumidor"] "cumplir plazo CT111",
  rac "88" 1 ["autorizar libros IVA"] "contador verifica requisitos sella hojas y firma razon",
  rac "88" 1 ["autorizar libros IVA nuevos"] "presentar libros anteriores al contador",
  rac "89" 1 ["sujeto pasivo"] "organizar resguardar informacion y tener disponible para fiscalizacion",
  rac "90" 1 ["solicita plazo reconstruccion registros"] "presentar prueba y evaluacion volumen mensual",
  rac "90" 2 ["informa perdida documentos"] "acreditar fehacientemente hechos",
  rac "91" 1 ["solicita anticipo superior"] "proponer porcentaje segun capacidad y cumplir todo ejercicio",
  rac "92" 1 ["ingreso deposito persona juridica retenido"] "excluir base anticipo",
  rac "92" 1 ["ingreso no renta o no gravable"] "excluir base anticipo",
  rac "92" 1 ["ingreso ya retenido"] "excluir base anticipo",
  rac "92" 1 ["dividendo o interes bursatil exento"] "excluir base anticipo",
  rac "92" 1 ["rebaja descuento devolucion ventas"] "excluir base anticipo",
  rac "93" 1 ["responsable retencion renta"] "retener proporcion legal y enterar en plazo",
  rac "94" 1 ["pago o acreditacion renta sujeta"] "retener al pago o acreditacion",
  rac "94" 1 ["premio sujeto a retencion entregado"] "retener al entregar",
  rac "94" 2 ["pago por operacion contable"] "fecha pago es fecha contabilizacion",
  rac "95" 1 ["servicio subordinado laboral temporal o indefinido"] "remuneracion permanente",
  rac "95" 2 ["aguinaldo con decreto exime retencion"] "no sujeto retencion",
  rac "96" 1 ["remuneracion personal gravada"] "sujeta retencion",
  rac "96" 2 ["remuneracion personal gravada","sin dependencia laboral"] "aplicar CT156 segun caso",
  rac "96" 3 ["prestacion por licencia o enfermedad gravada","persona natural domiciliada"] "retencion segun tabla",
  rac "96" 4 ["remuneracion especie"] "valorar precio mercado entrega",
  rac "96" 5 ["remuneracion especie sujeta"] "retener y enterar plazo legal",
  rac "97" 1 ["ingreso excluido renta o no gravable"] "no sujeto retencion",
  rac "97" 1 ["persona natural recolecta temporalmente productos temporada"] "no sujeto retencion",
  rac "98" 1 ["retencion por deuda morosa CT154"] "requiere designacion escrita identifica deuda monto plazo",
  rac "98" 1 ["retencion por deuda morosa CT154"] "no excluye cobro coactivo",
  rac "99" 1 ["pago ordinario remuneracion"] "periodo retencion es mes calendario",
  rac "100" 1 ["retencion renta practicada"] "enterar diez dias habiles tras mes",
  rac "100" 2 ["remuneracion diaria semanal quincenal o especial"] "consolidar retenciones mensualmente",
  rac "100" 3 ["entero retencion renta"] "presentar declaracion jurada formulario",
  rac "100" 4 ["entero retencion renta"] "conservar detalle sujetos montos e impuesto con copia",
  rac "101" 1 ["agente efectua retencion"] "extender constancia firmada requisitos CT145",
  rac "101" 1 ["entidad publica retiene"] "firma constancia responsable pago",
  rac "102" 1 ["premio gravado sin excepcion legal"] "retencion sobre monto premio",
  rac "102" 2 ["premio en especie"] "valorar precio establecimiento o subsidiariamente mercado",
  rac "103" 1 ["no domiciliado con retencion veinte por ciento"] "liquidar anual renta costos y acreditar retencion",
  rac "104" 1 ["operacion IVA gravada proveedor no domiciliado ni residente"] "adquirente o beneficiario retiene sea o no contribuyente",
  rac "104" 2 ["retencion IVA no domiciliado"] "enterar plazo IVA94 previa solicitud mandamiento con nomina y montos",
  rac "104" 2 ["mandamiento solicitado por retencion IVA no domiciliado"] "administracion emite mandamiento de inmediato",
  rac "105" 1 ["arrendamiento bien importado temporalmente reexportable"] "canon genera IVA retenido por receptor",
  rac "106" 1 ["adquirente habitual o beneficiario de proveedor contribuyente"] "puede designarse agente retencion IVA",
  rac "106" 2 ["designacion agente retencion IVA"] "considerar control giro e interes fiscal",
  rac "107" 1 ["designado agente percepcion","nuevo precio publico"] "informar precio ocho dias habiles antes vigencia",
  rac "107" 1 ["informe precio agente percepcion"] "identificar sujeto producto precio fecha y firma CT34",
  rac "108" 1 ["actos administrativos determinan cumplimiento tributario"] "procedimiento tributario",
  rac "117" 1 ["fiscalizacion"] "pueden participar uno o varios auditores",
  rac "117" 1 ["riesgo imparcialidad fiscalizacion"] "puede sustituir auditores",
  rac "117" 2 ["auditor impedimento justificado"] "devolver diligencias con informe detallado",
  rac "118" 1 ["requerimiento legal documentos fiscales a sujeto o tercero"] "proporcionar copias documentos registros y sistemas",
  rac "119" 1 ["auditoria renta predio rustico"] "puede analizar ubicacion tierra cultivos produccion y gastos",
  rac "120" 1 ["contabilidad requerida en fiscalizacion"] "exhibir libros inventarios estados balances y soportes del periodo",
  rac "121" 1 ["auditoria balance general"] "puede examinar activos pasivos depreciacion inversiones y saldos",
  rac "122" 1 ["auditoria estado resultados"] "verificar integridad ingresos y necesidad gastos deducciones",
  rac "123" 1 ["contribuyente sin contabilidad fiscalizado"] "investigar inmuebles establecimientos creditos otras rentas pensiones",
  rac "124" 1 ["auditoria renta concluida"] "informe circunstancias fuentes costos reparos fundamentos y calculos",
  rac "124" 1 ["auditoria IVA concluida"] "informe operaciones creditos debitos reparos y calculos del periodo",
  rac "125" 1 ["auditoria transferencia inmueble"] "puede informar contratantes predio pruebas valores y metodo tasacion",
  rac "126" 1 ["informe audiencia prueba"] "puede valorar argumentos pruebas ajustes y hallazgos confirmados o desvirtuados",
  rac "127" 1 ["pruebas en custodia judicial","administracion solicita certificacion"] "juez certifica pruebas",
  rac "128" 1 ["fedatario ejerce funciones"] "puede auxiliarse policia",
  rac "129" 1 ["resolucion oficio","plazo apelacion vencido sin recurso"] "resolucion definitiva administrativa",
  rac "129" 1 ["resolucion oficio","apelacion inadmisible"] "resolucion definitiva administrativa",
  rac "129" 1 ["resolucion oficio","apelacion resuelta"] "resolucion definitiva administrativa",
  rac "130" 1 ["medio prueba pertinente al asunto"] "medio prueba idoneo",
  rac "144" 1 ["libros IVA existentes al entrar CT","autorizados desde folio correspondiente"] "puede usar hasta agotamiento",
  rac "145" 1 ["hecho generador anterior entrada CT"] "aplicar norma sustantiva anterior",
  rac "145" 1 ["hecho generador desde entrada CT"] "aplicar norma sustantiva CT",
  rac "145" 2 ["actuacion etapa o plazo iniciado desde entrada CT"] "aplicar procedimiento CT",
  rac "145" 2 ["actuacion etapa o plazo iniciado antes entrada CT"] "culminar con procedimiento anterior",
  rac "146" 1 ["norma administrativa dentro marco legal tributario"] "administracion facultada dictarla",
  rac "148" 1 ["decreto reglamento publicado"] "entrada reglamento ocho dias despues publicacion"
]

def hechos (datos : List String) : List String :=
  (deducir reglas datos).map Resultado.hecho

def deduce (datos : List String) (objetivo : String) : Bool := (hechos datos).contains objetivo

theorem deduccion_valida (datos : List String) (objetivo : String)
    (v : String → Prop) (modelo : ModeloDe reglas datos v)
    (h : objetivo ∈ hechos datos) : v objetivo :=
  deducir_correcto h modelo

-- Concordancias, excepciones y límites. La ausencia de una consecuencia
-- no se transforma en su negación.
example : deduce ["consulta presentada"] "no suspende plazos" = true := by native_decide
example : deduce ["opinion escrita"] "debe divulgar opinion" = true := by native_decide
example : deduce ["opinion escrita"] "puede divulgar opinion" = true := by native_decide
example : deduce ["solicita acceso expediente"] "debe acreditar poder" = false := by native_decide
example : deduce ["solicita acceso expediente","actua apoderado"] "debe acreditar poder" = true := by native_decide
example : deduce ["denuncia presentada"] "debe proteger identidad denunciante" = true := by native_decide
example : deduce ["confusion parcial"] "extincion sustantiva" = false := by native_decide
example : deduce ["confusion parcial"] "extincion solo parte" = true := by native_decide
example : deduce ["tercero paga"] "pago tercero permitido" = false := by native_decide
example : deduce ["declaracion sin multa autoliquidada"] "no rechazar por falta de multa" = true := by native_decide
example : deduce ["requerimiento cobro notificado"] "interrumpe prescripcion" = true := by native_decide
example : deduce ["percepcion no enterada"] "cobro sin prescripcion" = true := by native_decide
example : deduce ["cambio dato basico"] "informar en cinco dias habiles" = true := by native_decide
example : deduce ["cierre definitivo","desvinculacion total","abandono","traslado fisico"] "informar en cinco dias habiles con razones y pruebas" = true := by native_decide
example : deduce ["cierre definitivo","desvinculacion total","abandono"] "cambio efectivo domicilio" = false := by native_decide
example : deduce ["obligado a declarar","faltan formularios"] "no exime declarar y pagar en plazo" = true := by native_decide
example : deduce ["receptor detecta error","contribuyente no corrige"] "receptor recibe declaracion" = false := by native_decide
example : deduce ["receptor detecta error","contribuyente no corrige","error no reduce impuesto ni aumenta saldo"] "receptor recibe declaracion" = true := by native_decide
example : deduce ["error formal","dentro dos anos"] "modificacion dentro plazo CT" = false := by native_decide
example : deduce ["error formal","dentro dos anos","sin notificacion fiscalizacion ni sancion"] "modificacion dentro plazo CT" = true := by native_decide
example : deduce ["reduce pago o aumenta saldo","sin pronunciamiento favorable"] "modificacion no sustituye original" = true := by native_decide
example : deduce ["modificacion causa pago original o adicional"] "declaracion original incorrecta" = true := by native_decide
example : deduce ["exportacion"] "emitir factura sin sustitucion" = true := by native_decide
example : deduce ["pedido impresion","numeracion repetida"] "abstenerse imprimir" = true := by native_decide

example : deduce ["traslado temporal feria","retorna lugar autorizado"] "informar antes evento lugar y plazo" = true := by native_decide
example : deduce ["traslado temporal feria","retorna lugar autorizado"] "requiere autorizacion traslado" = false := by native_decide
example : deduce ["traslado temporal feria","no retorna lugar autorizado"] "requiere autorizacion traslado" = true := by native_decide
example : deduce ["solicitud uso equipo","no propietario"] "acreditar derecho de uso" = true := by native_decide
example : deduce ["cinta electronica","interes fiscal garantizado"] "puede autorizar cinta electronica" = false := by native_decide

-- Plazos independientes, con unidades explícitas. Se presupone nombramiento
-- inicial (no sustitución), y que el calendario observado es válido.
def avisoReg (diasCalendario : Nat) : Bool := decide (diasCalendario ≤ 30)
def avisoLey (diasHabiles : Nat) : Bool := decide (diasHabiles ≤ 10)
theorem diferencia_aviso_auditor : avisoReg 21 = true ∧ avisoLey 15 = false := by decide
example : avisoReg 14 = true ∧ avisoLey 10 = true := by decide
example : avisoReg 31 = false := by decide

-- Meses ordinales desde el inicio del año del acuerdo, y presentación
-- en un mes intermedio, sin terminación anticipada. No se confunde el
-- cierre del ejercicio con la fecha del acuerdo.
def fusionReg (mesAcuerdo mesPresentacion : Nat) : Bool :=
  decide (mesPresentacion ≤ mesAcuerdo + 6)
def fusionLey (mesCierre mesPresentacion : Nat) : Bool :=
  decide (mesPresentacion ≤ mesCierre + 2)
theorem diferencia_plazo_fusion : fusionReg 11 15 = true ∧ fusionLey 12 15 = false := by decide
example : fusionReg 11 14 = true ∧ fusionLey 12 14 = true := by decide

def hallazgos : List Json :=
  (if avisoReg 21 && !avisoLey 15 then [
    fila "RAC61" "Plazos distintos para informar el nombramiento del auditor fiscal"
      "Reglamento del Código Tributario, art. 61 · Código Tributario, art. 131"
      "Para un nombramiento inicial, el reglamento concede 30 días calendario para informarlo; la edición legal de 2009 exige 10 días hábiles. Si se informa el día 21 calendario (15 días hábiles en un calendario sin feriados), satisface el plazo reglamentario pero no el legal. No se trata de una sustitución, que tiene reglas especiales. Debe comprobarse la vigencia simultánea y aplicar el plazo legal si procede."
      "Posible contradicción" [fuenteRepo ++ "reglamento-codigo-eregulations.txt#L1537-L1543",fuenteRepo ++ "codigo-tributario-oea.txt#L3392-L3403"]
  ] else []) ++
  (if fusionReg 11 15 && !fusionLey 12 15 then [
    fila "RAC70" "Plazos diferentes para presentar el dictamen fiscal tras un acuerdo de fusión"
      "Reglamento del Código Tributario, art. 70 · Código Tributario, art. 134(a)"
      "Una sociedad acuerda fusionarse en noviembre y cierra el ejercicio en diciembre, sin culminar la fusión anticipadamente. El reglamento concede seis meses desde el acuerdo; la ley histórica dispone dos meses desde el cierre del ejercicio. Una presentación en marzo del año siguiente sería oportuna según la lectura reglamentaria autónoma pero tardía según la ley. El cálculo compara los plazos de la sociedad que tomó el acuerdo, no los de la sociedad resultante."
      "Posible contradicción" [fuenteRepo ++ "reglamento-codigo-eregulations.txt#L1990-L1996",fuenteRepo ++ "codigo-tributario-oea.txt#L3445-L3459"]
  ] else [])

example : hallazgos.length = 2 := by native_decide

-- RAC 79 y 125 citan literales inexistentes en el propio reglamento.
-- La selección de los destinos probables se documenta como propuesta.
def literalesRAC : String → List String
  | "76" => []
  | "78" => ["a","b","c","d"]
  | "116" => []
  | "119" => ["a","b","c","d"]
  | _ => []
def referenciaExiste (art literal : String) : Bool := (literalesRAC art).contains literal

theorem rac79_referencia_inexistente : referenciaExiste "76" "c" = false ∧ referenciaExiste "78" "c" = true := by decide
theorem rac125_referencia_inexistente : (["a","b","c"].all fun l => !referenciaExiste "116" l) = true ∧
    (["a","b","c"].all fun l => referenciaExiste "119" l) = true := by decide

def hallazgosRemisiones : List Json :=
  (if !referenciaExiste "76" "c" then [
    fila "RAC79" "Referencia a un literal inexistente sobre estados financieros"
      "Reglamento del Código Tributario, arts. 79, 76 y 78"
      "El artículo 79 cita el literal c) del artículo 76 para identificar los componentes de los estados financieros. El artículo 76 no tiene literales y trata de separar operaciones. El literal c) del 78 sí enumera esos componentes. El 78(c) es una corrección plausible, que debe confirmarse en la fuente oficial."
      "Referencia defectuosa" [fuenteRepo ++ "reglamento-codigo-eregulations.txt#L2113-L2118",fuenteRepo ++ "reglamento-codigo-eregulations.txt#L2161-L2188"]
  ] else []) ++
  (if (["a","b","c"].all fun l => !referenciaExiste "116" l) then [
    fila "RAC125" "Referencia a literales inexistentes al valorar inmuebles"
      "Reglamento del Código Tributario, arts. 125(c), 116 y 119"
      "El artículo 125(c) remite a los literales a), b) y c) del 116 para describir el inmueble. El 116 trata de las notificaciones por fedatario y carece de esos literales. El 119(a–c) sí aborda ubicación, características de la tierra y cultivos, por lo que es un destino temáticamente plausible. La ley de transferencia inmobiliaria aún no forma parte del corpus."
      "Referencia defectuosa" [fuenteRepo ++ "reglamento-codigo-eregulations.txt#L2960-L2965",fuenteRepo ++ "reglamento-codigo-eregulations.txt#L3008-L3030",fuenteRepo ++ "reglamento-codigo-eregulations.txt#L3283-L3298"]
  ] else [])

example : hallazgosRemisiones.length = 2 := by native_decide

-- Exposición de las reglas efectivamente incorporadas, no de una declaración
-- de cobertura total. Se conserva la identificación de toda cláusula.
def articulosModelados : List String := ((reglas.filter fun r => r.fuente.articulo.decreto == 117).map fun r => r.fuente.articulo.numero).eraseDups

def informe : Json := toJson (reglas.map fun r =>
  Json.mkObj [("decreto", toJson r.fuente.articulo.decreto),
    ("articulo",toJson r.fuente.articulo.numero),("ordinal",toJson r.fuente.ordinal),
    ("premisas",toJson r.premisas),("conclusion",toJson r.conclusion)])

end CodigoTributario.Reglamentos.ClausulasRAC
