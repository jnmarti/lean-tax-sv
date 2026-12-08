import CodigoTributario.Modelo

namespace CodigoTributario

open Condicion (alguna salvo)

private abbrev autoridad := "Administración Tributaria"
private abbrev sujetoPasivo := "sujeto pasivo"
private abbrev contribuyente := "contribuyente"

/-- Título III. Deberes formales, autoliquidación, retenciones y percepciones. -/
def reglasTituloIII : List Regla := [
  reglaSi "85" .determina "persona" ["deber legal de dar, hacer o abstenerse para asegurar el pago"]
    "Tiene calidad de obligado formal",
  reglaSi "86" .obliga autoridad [] "Llevar el Registro de Contribuyentes de los impuestos que administra",
  regla "86" .obliga sujetoPasivo
    (salvo ["sujeción al registro conforme a la ley"] ["exclusión de IVA sin opción ejercida conforme a la Ley de IVA"])
    "Inscribirse dentro de quince días del inicio de actividades, con el punto de partida especial aplicable a las entidades",
  reglaSi "86" .obliga "contribuyente registrado" ["cambio en datos básicos del registro"]
    "Informar a la Administración dentro de los cinco días hábiles siguientes",
  regla "86" .obliga "sociedad o liquidador" (alguna ["disolución", "liquidación", "fusión", "transformación", "otra modificación de sociedad"])
    "Dar aviso documentado dentro de los quince días siguientes",
  regla "86" .obliga "unión de personas o sociedad de hecho" (alguna ["modificación cubierta del acuerdo", "finalización del acuerdo"])
    "Informar con el formulario y el documento certificado dentro de diez días hábiles desde el día siguiente",
  reglaSi "87" .determina "Registro de Contribuyentes" []
    "Incluye identificación, establecimientos, NIT, NRC, actividad y demás datos básicos enumerados",
  reglaSi "88" .obliga "contribuyente inscrito" ["actuación o presentación ante la Administración Tributaria"] "Indicar NIT y NRC",
  reglaSi "89" .obliga autoridad ["omisión de inscripción en el plazo del art. 86"] "Ordenar de oficio la inscripción con los datos disponibles",
  reglaSi "90" .obliga sujetoPasivo ["inscripción en el registro"] "Fijar en el formulario un lugar admisible en el país para recibir notificaciones",
  reglaSi "90" .obliga sujetoPasivo ["cambio de lugar para recibir notificaciones"] "Informar el cambio conforme al procedimiento del artículo",
  regla "91" .obliga sujetoPasivo
    (salvo ["impuesto bajo potestad de la Administración Tributaria"] ["excepción expresa a la declaración en la ley tributaria respectiva"])
    "Presentar declaración dentro del plazo legal, aun sin impuesto a pagar",
  regla "91" .obliga "contribuyente de renta"
    (salvo [] ["rentas exclusivamente salariales", "persona natural con rentas diversas de hasta 30000 dólares",
      "obligación de nombrar e informar auditor cumplida para el ejercicio"])
    "Adjuntar estados y conciliaciones si lleva contabilidad o estado de ingresos y gastos en caso contrario",
  reglaSi "91" .obliga "persona natural sujeta a tributos internos"
    ["rentas superiores a 362 salarios mínimos mensuales en el ejercicio", "ejercicio sujeto a la obligación conforme al D.L. 233"]
    "Anexar la declaración de estado patrimonial a la declaración de renta",
  reglaSi "92" .obliga sujetoPasivo ["presentación de declaración tributaria"] "Usar formularios o medios autorizados por la Administración Tributaria",
  reglaSi "92" .permite autoridad ["resolución de autorización"] "Autorizar la presentación por redes de comunicación o medios tecnológicos",
  reglaSi "93" .determina "información declarada" ["declaración tributaria en medio admitido"] "Tiene carácter de declaración jurada",
  reglaSi "94" .obliga sujetoPasivo ["obligación de declarar"] "Presentar en los lugares y plazos de la ley tributaria respectiva",
  reglaSi "94" .permite autoridad [] "Disponer la recepción por otras entidades públicas o privadas, incluidos bancos",
  reglaSi "95" .obliga sujetoPasivo ["formulario de declaración tributaria"]
    "Consignar datos de identificación, período y los datos requeridos por el artículo y por la naturaleza del impuesto",
  reglaSi "96" .obliga sujetoPasivo ["matriz y sucursales, establecimientos o agencias constituyen una sola entidad"] "Presentar una declaración consolidada",
  reglaSi "97" .determina "período mensual" ["declaración mensual dispuesta por ley"] "Comprende del primer al último día del mes calendario",
  reglaSi "98" .determina "ejercicio de imposición" ["declaración por ejercicio anual"] "Comprende del 1 de enero al 31 de diciembre",
  regla "98" .determina "período de imposición"
    (alguna ["el obligado deja de existir antes del cierre", "retiro definitivo del país y cese de actividades antes del cierre"])
    "Comprende del 1 de enero hasta el día del evento correspondiente",
  regla "99" .determina "declaración tributaria"
    (salvo ["declaración posterior a notificación de fiscalización"]
      ["subsanación voluntaria admisible durante fiscalización", "subsanación requerida y admisible en audiencia y prueba"])
    "La declaración se tiene por no presentada",
  reglaSi "100" .obliga sujetoPasivo ["exclusión de la obligación de renta conforme al art. 6 de la Ley de Renta"] "Presentar la declaración de renta",
  regla "101" .permite sujetoPasivo (alguna ["modificatoria aumenta impuesto", "modificatoria disminuye excedente o remanente"])
    "Modificar la declaración, sujeto a fiscalización y sanciones aplicables",
  reglaSi "101" .determina "declaración modificatoria" ["modificación de saldo a favor"] "Se aplican los plazos de devolución o reintegro del Código",
  reglaSi "102" .permite contribuyente ["error en requisito formal del art. 95"] "Subsanar por declaración modificatoria conforme al artículo",
  reglaSi "103" .determina "declaración original" ["corrección posterior origina pago original o complementario"]
    "La declaración original se considera incorrecta",
  regla "104" .permite sujetoPasivo
    (.y (alguna ["modificatoria disminuye impuesto", "modificatoria aumenta saldo a favor"])
      (salvo ["dentro de dos años del vencimiento para declarar"] ["auto de fiscalización notificado"]))
    "Presentar declaración modificatoria para verificación",
  regla "104" .determina "declaración modificatoria" (salvo ["modificatoria del art. 104"] ["pronunciamiento favorable de procedencia"])
    "La modificatoria carece de efecto sustitutivo mientras se verifica",
  reglaSi "104" .determina "caducidad de devolución" ["modificatoria con saldo a favor", "verificación administrativa en curso"]
    "Se suspende el cómputo de la caducidad hasta el pronunciamiento de procedencia",
  regla "105" .permite sujetoPasivo
    (salvo ["dentro de dos años del vencimiento para declarar"]
      ["modifica valor a pagar", "modifica saldo a favor", "auto de fiscalización notificado"])
    "Corregir la declaración sin sanción",
  regla "106" .permite autoridad (salvo ["una o más declaraciones omitidas"] ["fiscalización iniciada"])
    "Emplazar al sujeto pasivo para presentar las declaraciones y pagar o enterar lo correspondiente",
  reglaSi "106" .obliga sujetoPasivo ["emplazamiento válido por declaraciones omitidas", "notificación del emplazamiento"]
    "Presentar las declaraciones y pagar o enterar lo correspondiente en diez días hábiles desde el día siguiente",
  regla "106" .obliga autoridad
    (.y (.hecho "plazo del emplazamiento vencido") (alguna ["emplazamiento desatendido", "cumplimiento incompleto del emplazamiento"]))
    "Emplazar públicamente por medio de comunicación y en el sitio del Ministerio de Hacienda",
  reglaSi "107" .obliga "contribuyente de IVA" ["operación con otro contribuyente de IVA"] "Emitir y entregar comprobante de crédito fiscal por operación",
  reglaSi "107" .obliga "contribuyente de IVA" ["operación con consumidor final"] "Emitir factura o documento equivalente autorizado",
  reglaSi "108" .obliga "intermediario" ["operación realizada por cuenta de tercero"]
    "Emitir el comprobante o factura a nombre propio y documentar la liquidación al mandante conforme al artículo",
  reglaSi "109" .obliga "contribuyente de IVA" ["entrega o remisión de bienes sin comprobante de crédito fiscal simultáneo"] "Emitir y entregar nota de remisión",
  reglaSi "110" .obliga "contribuyente de IVA" ["ajuste posterior a la emisión del comprobante de crédito fiscal"]
    "Emitir y entregar la nota de débito o de crédito que corresponda",
  reglaSi "111" .obliga "emisor de factura" ["disminución, anulación o rescisión posterior de operación facturada"]
    "Documentar el ajuste conforme al procedimiento de la disposición",
  reglaSi "112" .obliga "adquirente o prestatario agente" ["retención de IVA"] "Emitir y entregar comprobante de retención",
  reglaSi "113" .permite autoridad ["medio alternativo de control de operaciones"] "Disponer o autorizar la sustitución de los documentos de la sección",
  reglaSi "114" .obliga "emisor de documento fiscal" ["documento sujeto al art. 114"] "Cumplir especificaciones y menciones del tipo documental correspondiente",
  reglaSi "115" .permite autoridad ["emisión de facturas impráctica o difícil por naturaleza del negocio o sistema de ventas"]
    "Autorizar por resolución máquinas registradoras o sistemas computarizados conforme al artículo",
  reglaSi "115-A" .permite autoridad ["documentos sujetos a numeración correlativa del artículo"] "Asignar y autorizar la numeración correlativa",
  reglaSi "116" .obliga "imprenta autorizada" ["impresión de documentos fiscales para un contribuyente"]
    "Verificar la autorización de numeración y cumplir los deberes de impresión, registro e información",
  reglaSi "117" .obliga "adquirente o prestatario" ["operación documentada a efectos de IVA"] "Exigir y retirar el documento fiscal aplicable",
  reglaSi "118" .permite autoridad [] "Organizar premios, rifas, sorteos o concursos para consumidores finales que remitan documentos admitidos",
  reglaSi "119" .obliga "contribuyente de IVA" ["documento recibido de un contribuyente en operación cubierta"]
    "Exigir que en el original y copia consten los datos de identificación tributaria requeridos",
  reglaSi "120" .obliga "entidad o persona requerida" ["requerimiento válido de información tributaria"]
    "Proporcionar los datos, informes, antecedentes y justificantes tributarios en la forma y plazo exigidos",
  reglaSi "120-A" .obliga "entidad financiera" ["cliente o usuario obligado a contabilidad en supuesto del artículo"]
    "Exigir estados financieros con los requisitos legales",
  reglaSi "120-B" .obliga "entidad financiera" ["estados financieros sujetos a informe"]
    "Presentar a la Administración el informe electrónico con los datos exigidos",
  reglaSi "121" .obliga "Centro Nacional de Registros o municipalidad" ["información de operaciones o registros cubierta por el artículo"]
    "Proporcionar la información a la Administración conforme a las periodicidades y especificaciones aplicables",
  reglaSi "122" .permite autoridad ["ejercicio de facultades de control"] "Solicitar a la Corte Suprema datos de actos jurídicos realizados ante notario",
  reglaSi "122" .obliga "notario o juez" ["acto sujeto a información conforme al artículo"] "Remitir los datos y documentos previstos",
  reglaSi "122-A" .obliga "propietario o administrador de hospital o clínica" ["cirugías, operaciones o tratamientos en sus instalaciones"]
    "Presentar el informe semestral en los medios y condiciones del artículo",
  reglaSi "123" .obliga "agente de retención de renta" ["retenciones efectuadas en el ejercicio anterior"] "Remitir en enero el informe de retenciones",
  reglaSi "123-A" .obliga "agente de retención, percepción o anticipo de IVA" ["operaciones sujetas al informe"]
    "Presentar el informe de retención, percepción o anticipo conforme al artículo",
  reglaSi "124" .obliga "persona jurídica" ["distribución de dividendos, excedentes o utilidades en el año anterior"]
    "Informar en enero las distribuciones mediante el formulario respectivo",
  regla "124-A" .obliga contribuyente
    (.y (alguna ["operaciones con sujetos relacionados", "operaciones con sujetos de régimen fiscal territorial cubierto"])
      (.hecho "operaciones individuales o conjuntas de al menos 571429 dólares en el ejercicio"))
    "Presentar el informe de operaciones dentro de los primeros tres meses siguientes al cierre del ejercicio fiscal",
  reglaSi "125" .obliga sujetoPasivo ["ingresos iguales o superiores a 2753 salarios mínimos mensuales"]
    "Suministrar en enero y julio la información semestral de proveedores, clientes, acreedores y deudores",
  reglaSi "126" .obliga sujetoPasivo ["requerimiento o ejercicio válido del control tributario"]
    "Presentar o exhibir la información exigida, facilitar el control y conservar acceso a los elementos pertinentes",
  reglaSi "127" .obliga "persona jurídica, fideicomiso, sociedad de hecho o unión de personas" []
    "Mantener representante o apoderado con facultades suficientes y avisar en los casos previstos",
  reglaSi "128" .obliga "informante de los arts. 121 a 125" ["requerimiento de la Administración"]
    "Entregar en el medio y con las especificaciones técnicas exigidas",
  reglaSi "129" .determina "dictamen e informe fiscal" [] "El dictamen expresa la opinión del auditor y el informe detalla el trabajo y sus resultados",
  reglaSi "130" .determina "dictamen fiscal ordinario" ["ejercicio anual sujeto a dictamen"] "Comprende del 1 de enero al 31 de diciembre",
  regla "131" .obliga contribuyente
    (alguna ["activo al cierre previo superior a 10000000 colones", "ingresos anuales previos superiores a 5000000 colones",
      "ejercicio de fusión o transformación o el siguiente en persona jurídica resultante", "período sujeto a dictamen en liquidación"])
    "Nombrar auditor para dictamen fiscal",
  reglaSi "131" .obliga contribuyente ["nombramiento ordinario de auditor fiscal"] "Informar el nombramiento en diez días hábiles",
  reglaSi "131" .obliga contribuyente ["renuncia de auditor fiscal"] "Informar en cinco días hábiles y nombrar sustituto en diez días hábiles",
  reglaSi "132" .obliga "auditor fiscal" ["elaboración de dictamen e informe fiscal"]
    "Ajustarse a la normativa, firmar, sellar con registro y presentar por escrito dentro del plazo",
  reglaSi "133" .obliga contribuyente ["auditor nombrado"] "Suministrar estados, notas, conciliaciones e información necesaria para el dictamen",
  reglaSi "134" .obliga "auditor fiscal" ["dictamen fiscal sujeto a plazo ordinario"]
    "Presentar dictamen, informe y anexos a más tardar el 31 de mayo del año siguiente al período dictaminado",
  regla "134" .obliga "auditor fiscal" (alguna ["fusión", "disolución", "liquidación"])
    "Presentar dictamen, informe y anexos dentro del plazo especial que corresponda a la operación",
  reglaSi "135" .obliga "auditor fiscal" [] "Emitir dictamen e informe conformes al art. 132 y mantener independencia según el artículo",
  reglaSi "136" .determina "dictamen e informe fiscal" ["causa de invalidez enumerada en el art. 136"] "Carecen de validez para la Administración Tributaria",
  reglaSi "137" .obliga "auditor fiscal persona natural" ["nombramiento para dictaminar fiscalmente"] "Poseer registro profesional vigente asignado por el Consejo",
  reglaSi "138" .obliga "persona jurídica auditora" ["dictamen fiscal por entidad constituida bajo ley salvadoreña"]
    "Estar inscrita en el Registro de Comercio y designar auditores que cumplan los requisitos profesionales",
  reglaSi "139" .determina "contabilidad formal" ["método contable apropiado y aplicado consistentemente", "libros legalmente autorizados"]
    "La contabilidad cumple la definición de contabilidad formal",
  reglaSi "139" .obliga sujetoPasivo ["obligado a contabilidad conforme a otras leyes aplicables"] "Llevar contabilidad formal",
  regla "140" .obliga sujetoPasivo (salvo [] ["exclusión de registros especiales prevista en el art. 140"])
    "Llevar registros especiales documentados conforme al régimen de su actividad",
  reglaSi "141" .obliga "contribuyente de IVA inscrito" [] "Llevar libros o registros de compras y ventas y los registros y archivos especiales aplicables",
  reglaSi "142" .obliga sujetoPasivo ["transferencia de bienes muebles corporales como actividad"]
    "Llevar registros veraces de inventarios con sus movimientos, valuación y resultados",
  reglaSi "142-A" .obliga "obligado a control de inventarios" [] "Incluir identificación, correlativo, fecha, detalle, unidades, costos y saldos conforme al artículo",
  reglaSi "143" .permite contribuyente ["método de valuación permitido y técnicamente apropiado"]
    "Elegir el método de inventarios si se usa constantemente y permite la fiscalización",
  reglaSi "144" .obliga sujetoPasivo ["cese definitivo de la actividad o negocio"] "Informar por escrito dentro del plazo de quince días del artículo",
  reglaSi "145" .obliga "agente de retención" ["última retención del ejercicio por servicios permanentes"]
    "Entregar constancia a más tardar un mes después de la última retención",
  reglaSi "146" .obliga "entidad del art. 6 de la Ley de Renta" ["donación recibida"]
    "Informar la donación y la identificación del donante en los diez primeros días hábiles del mes siguiente",
  reglaSi "147" .obliga "persona o entidad con documentación comprendida" [] "Conservar la información y pruebas durante diez años desde su emisión o recibo",
  reglaSi "148" .obliga "entidad financiera" ["contrato con cliente"] "Exigir identificación tributaria y dejar constancia en el contrato",
  reglaSi "149" .obliga contribuyente ["pérdida de registros, archivos o documentos legales"]
    "Informar en cinco días y reconstruir la contabilidad conforme al plazo y condiciones del artículo",
  reglaSi "149-A" .obliga "destinatario o receptor de acto de comunicación" ["solicitud de identidad por delegado tributario"] "Exhibir y presentar documento de identidad",
  reglaSi "149-B" .obliga sujetoPasivo ["contratación de contador para efectos tributarios"] "Documentar mediante contrato escrito o carta oferta debidamente firmada",
  reglaSi "149-C" .obliga "contador tributario" [] "Cumplir los requisitos técnicos y legales y acreditar el número de contador autorizado en los documentos exigidos",
  reglaSi "150" .obliga contribuyente ["impuesto autoliquidado"] "Pagar en el plazo de la ley tributaria mediante declaración jurada en formulario oficial",
  reglaSi "151" .obliga "obligado a pago a cuenta de renta" ["ingresos sujetos al sistema de anticipo"] "Enterar el anticipo en la cuantía y plazo aplicables",
  reglaSi "152" .obliga "obligado a pago a cuenta de renta" ["mes calendario que se liquida"]
    "Presentar declaración jurada en los diez días hábiles siguientes al mes, con el anticipo si corresponde",
  reglaSi "153" .permite "obligado a pago a cuenta de renta" ["remanente a favor en declaración anual"] "Compensar el remanente conforme al artículo",
  regla "154" .determina "pagador" (alguna ["retención de rentas impuesta por el Código", "designación como agente de retención"])
    "El pagador tiene calidad de agente de retención",
  regla "155" .obliga "pagador" (salvo ["remuneración por servicios permanentes de persona natural domiciliada"] ["aguinaldo de diciembre dentro del límite legal"])
    "Retener anticipo de renta según las tablas aplicables",
  regla "156" .obliga "pagador enumerado"
    (salvo ["pago cubierto a persona natural sin dependencia laboral"] ["premio sujeto al art. 160", "recolección agrícola de temporada temporal o eventual"])
    "Retener el 10 % como anticipo de renta o el porcentaje superior autorizado a petición",
  reglaSi "156-A" .obliga "pagador enumerado" ["contraprestación cubierta por intangibles o derechos", "perceptor persona natural domiciliada"]
    "Retener el 10 % como anticipo de renta",
  reglaSi "156-A" .obliga "pagador enumerado" ["contraprestación cubierta por intangibles o derechos", "perceptor domiciliado distinto de persona natural"]
    "Retener el 5 % como anticipo de renta",
  regla "156-B" .obliga "pagador enumerado"
    (salvo ["rendimiento, indemnización, retiro o anticipo cubierto pagado a domiciliado"]
      ["dividendo cuyo distribuidor pagó el impuesto correspondiente", "indemnización laboral dentro del límite legal"])
    "Retener el 10 % de la suma pagada o acreditada",
  reglaSi "157" .obliga "juez competente" ["resolución final de juicio ejecutivo con renta sujeta a retención"] "Ordenar la retención de renta al pagador o encargado de fondos",
  reglaSi "158" .obliga "pagador domiciliado" ["pago de renta salvadoreña a persona o entidad no domiciliada"]
    "Retener el impuesto de renta según la tarifa, excepciones y casos especiales del artículo",
  reglaSi "158-A" .obliga "pagador domiciliado" ["pago a sujeto comprendido en régimen fiscal preferente de la disposición"]
    "Retener el 25 % como pago definitivo, dentro del ámbito y excepciones del artículo",
  reglaSi "159" .obliga "institución financiera" ["rendimiento gravado de depósito pagado o acreditado a domiciliado"] "Retener el 10 % de renta en el supuesto general",
  regla "160" .obliga "pagador domiciliado" (salvo ["premio de concurso, lotería, rifa, sorteo o juego pagado a domiciliado"] ["premio de entidad exceptuada hasta 30 salarios mínimos mensuales"])
    "Retener el 15 % del premio como pago definitivo",
  reglaSi "160" .obliga "pagador domiciliado" ["premio de concurso, lotería, rifa, sorteo o juego pagado a no domiciliado"] "Retener el 25 % del premio",
  reglaSi "161" .obliga "adquirente, prestatario o beneficiario" ["proveedor sin domicilio ni residencia en el país"] "Pagar el IVA y efectuar la retención que corresponda",
  reglaSi "162" .obliga "gran contribuyente adquirente" ["adquisición de bienes corporales o servicios de contribuyente no grande", "precio de al menos 100 dólares"]
    "Retener el 1 % de la base sin IVA y enterarlo íntegramente en el período de adquisición según el plazo legal",
  reglaSi "162-A" .obliga "contribuyente afiliado" ["operación gravada con IVA pagada por tarjeta de crédito o débito"] "Enterar el anticipo de IVA del 2 % por medio del agente perceptor",
  reglaSi "162-A" .obliga "emisor o administrador de tarjetas" ["pago, acreditación o puesta a disposición al afiliado por operación cubierta"]
    "Percibir el anticipo en calidad de agente perceptor",
  reglaSi "162-B" .obliga "tribunal competente" ["sentencia definitiva de juicio ejecutivo con IVA sujeto a retención"] "Ordenar la retención de IVA al pagador o encargado de fondos",
  reglaSi "163" .obliga "gran contribuyente vendedor" ["transferencia de bienes corporales al activo realizable de contribuyente no grande", "precio de al menos 100 dólares"]
    "Percibir el 1 % del precio neto sin IVA y enterarlo íntegramente en el período de transferencia",
  reglaSi "164" .obliga "agente de retención o percepción de IVA" ["IVA retenido o percibido"] "Enterar íntegramente en el plazo legal sin deducir crédito fiscal"
]

end CodigoTributario
