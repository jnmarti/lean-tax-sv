import CodigoTributario.Modelo

namespace CodigoTributario

open Condicion (alguna salvo)

private abbrev autoridad := "Administración Tributaria"
private abbrev sujetoPasivo := "sujeto pasivo"

/-- Título IV, capítulo VIII. Responsabilidad, infracciones y sanciones. -/
def reglasSanciones : List Regla := [
  reglaSi "226" .determina "conducta" ["acción u omisión tipificada como violación o incumplimiento tributario"] "La conducta constituye infracción tributaria",
  reglaSi "227" .determina "concurrencia de infracciones" ["incumplimiento de varias obligaciones tributarias"]
    "Cada incumplimiento constituye infracción independiente y recibe su sanción específica aunque se decidan en un acto",
  regla "228" .determina "salario mínimo para fines tributarios"
    (salvo ["norma tributaria usa salario mínimo o salario mínimo mensual"] ["valor distinto previsto expresamente"])
    "Equivale a treinta jornadas ordinarias diurnas al salario mínimo decretado para trabajadores del comercio",
  reglaSi "228" .determina "sanción tributaria" ["infracción tributaria acreditada"] "Se aplica la medida específica por la autoridad competente",
  reglaSi "229" .permite autoridad ["infracción tributaria sancionable"] "Imponer sanción en la liquidación tributaria o en resolución independiente",
  reglaSi "230" .determina sujetoPasivo ["incumplimiento de obligación tributaria en tiempo o forma"] "Es responsable individual de la infracción",
  reglaSi "231" .determina "autor u obligado" ["infracción atribuible"] "La responsabilidad es personal, con transmisión sucesoria en los supuestos legales",
  reglaSi "232" .determina "representante" ["infracción de obligación propia de la representación"] "Responde personalmente, sin perjuicio de la responsabilidad del representado",
  reglaSi "233" .determina "persona jurídica" ["incumplimiento de obligación tributaria propia"]
    "Responde sin necesidad de establecer responsabilidad de las personas naturales que actúan por ella",
  reglaSi "234" .determina "patrono o empleador" ["infracción cometida por dependiente en tal calidad"] "Responde por la infracción del dependiente",
  reglaSi "235" .sanciona sujetoPasivo ["omisión de inscripción obligatoria"] "Multa de tres salarios mínimos mensuales",
  reglaSi "235" .sanciona sujetoPasivo ["inscripción extemporánea"] "Multa de dos salarios mínimos mensuales",
  regla "235" .sanciona sujetoPasivo (salvo ["cambio de dato básico sin informar a tiempo"] ["cambio del lugar para recibir notificaciones"])
    "Multa de dos salarios mínimos mensuales",
  reglaSi "235" .sanciona sujetoPasivo ["error aritmético en la declaración", "aplicación del literal 235(d)"]
    "Multa del 10 % de la diferencia determinada, con mínimo de dos salarios mínimos",
  reglaSi "235" .sanciona sujetoPasivo ["información errónea en la inscripción"] "Multa de dos salarios mínimos mensuales",
  reglaSi "235" .sanciona sujetoPasivo ["dos o más números para el mismo registro"] "Multa de cuatro salarios mínimos mensuales",
  reglaSi "236" .sanciona "contribuyente inscrito" ["omisión de número de inscripción cuando es exigible"] "Multa de dos salarios mínimos mensuales",
  reglaSi "236" .sanciona sujetoPasivo ["otro incumplimiento de acreditación de inscripción enumerado"] "Aplicar la multa del literal correspondiente",
  reglaSi "237" .sanciona sujetoPasivo ["incumplimiento tipificado de fijar, informar o actualizar lugar de notificación"]
    "Aplicar la multa correspondiente al incumplimiento de lugar para notificaciones",
  reglaSi "238" .sanciona sujetoPasivo ["omisión de declaración obligatoria"] "Multa del 40 % del impuesto determinado, con mínimo de un salario mínimo mensual",
  reglaSi "238" .sanciona sujetoPasivo ["declaración extemporánea con impuesto a pagar"]
    "Multa del 5 %, 10 %, 15 % o 20 % del impuesto a pagar extemporáneamente según el tramo de retardo del literal b)",
  reglaSi "238" .sanciona sujetoPasivo ["declaración extemporánea sin impuesto a pagar"] "Multa de un salario mínimo",
  reglaSi "238" .sanciona sujetoPasivo ["declaración incorrecta"] "Multa del 20 % del impuesto no pagado a tiempo, con mínimo de un salario mínimo mensual",
  reglaSi "238" .sanciona sujetoPasivo ["error aritmético en la declaración", "aplicación del literal 238(d)"]
    "Multa del 10 % de la diferencia determinada",
  reglaSi "238" .sanciona sujetoPasivo ["declaración con datos omitidos, inexactos o incompletos de los literales del art. 95 enumerados"]
    "Multa de dos salarios mínimos mensuales",
  reglaSi "238" .sanciona sujetoPasivo ["declaración de IVA con datos del art. 115-A omitidos, inexactos o incompletos"]
    "Multa de cuatro salarios mínimos mensuales",
  reglaSi "238-A" .sanciona sujetoPasivo ["incumplimiento tipificado de presentación de estados anexos a la declaración de renta"]
    "Aplicar la multa patrimonial y el mínimo del literal correspondiente",
  reglaSi "238-B" .sanciona sujetoPasivo ["declaración patrimonial omitida o extemporánea"] "Multa del 1 % del patrimonio con mínimo de seis salarios mínimos mensuales",
  reglaSi "238-B" .sanciona sujetoPasivo ["otro incumplimiento tipificado de la declaración patrimonial"] "Aplicar la multa del literal correspondiente",
  reglaSi "239" .sanciona sujetoPasivo ["omisión de emisión o entrega de documento fiscal exigido"]
    "Multa del 50 % del monto de la operación por documento, con mínimo de dos salarios mínimos mensuales",
  reglaSi "239" .sanciona sujetoPasivo ["otra infracción tipificada de emisión o entrega de documentos"] "Aplicar la multa del literal correspondiente",
  reglaSi "240" .sanciona "imprenta o emisor obligado" ["incumplimiento tipificado en la impresión de documentos fiscales"]
    "Aplicar la multa conforme al literal infringido",
  reglaSi "241" .sanciona "sujeto obligado a informar" ["negativa, omisión, ocultamiento u otro incumplimiento tipificado de información"]
    "Aplicar la sanción específica del supuesto de información",
  reglaSi "241-A" .sanciona sujetoPasivo ["incumplimiento de deber de exhibición o control del art. 126"]
    "Multa del 0,5 % de patrimonio o capital contable ajustado, con mínimo de cuatro salarios mínimos mensuales",
  reglaSi "242" .sanciona "obligado a registros" ["incumplimiento tipificado de registros contables, especiales o de IVA"]
    "Aplicar la multa correspondiente al tipo de registro y conducta",
  reglaSi "243" .sanciona "obligado a control de inventario" ["incumplimiento tipificado de inventarios o valuación"]
    "Aplicar la multa patrimonial con base, requisitos y mínimo según el literal correspondiente",
  reglaSi "244" .sanciona "obligado formal" ["otra infracción formal enumerada en el art. 244"] "Aplicar la multa específica del literal infringido",
  reglaSi "245" .sanciona "sujeto controlado" ["negativa u obstaculización de verificación, inspección o control"]
    "Aplicar la multa patrimonial o medida específica con las condiciones de la disposición",
  reglaSi "246" .sanciona "agente" ["impuesto retenido o percibido y no enterado"] "Multa del 100 % de la suma no enterada con mínimo de 980 colones, sin perjuicio del entero",
  reglaSi "246" .sanciona "agente" ["retención o percepción obligatoria omitida"] "Multa del 75 % de la suma omitida con mínimo de 980 colones",
  reglaSi "246" .sanciona "agente" ["entero tardío de retención o percepción"] "Multa del 50 % de la suma correspondiente con mínimo de 980 colones",
  reglaSi "246" .sanciona "agente" ["entero oportuno inferior a la retención o percepción debida"] "Multa del 30 % de la diferencia con mínimo de 980 colones",
  reglaSi "246-A" .sanciona "obligado por la contribución vial" ["infracción tipificada relativa a la contribución de conservación vial"]
    "Aplicar la sanción específica con debido procedimiento, sin perjuicio del entero exigible",
  reglaSi "247" .sanciona "obligado a pago a cuenta" ["omisión de entero del anticipo obligatorio"] "Multa del 75 % del anticipo omitido con mínimo de 980 colones",
  reglaSi "247" .sanciona "obligado a pago a cuenta" ["entero extemporáneo del anticipo"] "Multa del 50 % de la suma enterada tarde con mínimo de 980 colones",
  reglaSi "247" .sanciona "obligado a pago a cuenta" ["entero incompleto del anticipo en plazo"] "Multa del 30 % del monto faltante con mínimo de 980 colones",
  reglaSi "247" .sanciona "obligado a pago a cuenta" ["omisión de declaración del anticipo"] "Multa del 50 % de la suma no enterada con mínimo de 980 colones aun sin entero a efectuar",
  reglaSi "248" .sanciona "auditor fiscal" ["incumplimiento tipificado de presentación de dictamen, informe o anexos"] "Aplicar la multa específica de la conducta",
  reglaSi "249" .sanciona "contribuyente obligado a dictamen" ["incumplimiento tipificado de nombrar, informar o suministrar datos al auditor"]
    "Aplicar la multa sobre la base y con el mínimo del literal aplicable",
  reglaSi "249-A" .sanciona "contador" ["incumplimiento de obligaciones al que remite el literal 249-A(a)"] "Multa de cinco salarios mínimos mensuales",
  reglaSi "249-A" .sanciona "contador" ["omisión o retraso del informe de autorizaciones comprendido en el literal 249-A(b)"] "Aplicar la multa del literal b)",
  reglaSi "250" .determina "defraudación tributaria" ["fraude induce en error al Fisco", "provecho indebido", "perjuicio a la percepción íntegra del impuesto"]
    "La conducta constituye defraudación tributaria",
  regla "251" .determina "dolo en defraudación"
    (salvo ["circunstancia de presunción enumerada en art. 251"] ["prueba contraria al dolo"])
    "Se presume el dolo",
  reglaSi "252" .sanciona "infractor" ["defraudación tributaria acreditada"] "Multa del 100 % del impuesto defraudado, sin perjuicio de sanciones penales",
  regla "253" .sanciona "contribuyente"
    (salvo ["evasión por declaración omitida o incorrecta", "determinación administrativa de la base imponible"] ["evasión intencional del art. 254", "error excusable"])
    "Multa del 25 % del tributo a pagar con mínimo de 4970 colones",
  reglaSi "254" .sanciona "contribuyente o tercero" ["intento de producir o facilitación de evasión total o parcial"]
    "Multa del 50 % del tributo a pagar con mínimo de nueve salarios mínimos mensuales",
  regla "254" .determina "intención de evadir" (salvo ["circunstancia de presunción enumerada en art. 254"] ["prueba contraria a la intención de evadir"])
    "Se presume intención de evadir",
  regla "255" .determina "infracción especial" (alguna ["comercio clandestino tipificado", "violación de clausura tipificada", "sustracción de especies tipificada"])
    "La conducta constituye infracción",
  regla "255" .determina "dolo en infracción especial" (salvo ["infracción del art. 255"] ["prueba contraria al dolo"])
    "Se presume el dolo",
  reglaSi "256" .sanciona "infractor" ["infracción del art. 255 numeral 1"] "Aplicar la multa del art. 173-A",
  regla "256" .sanciona "infractor" (alguna ["infracción del art. 255 numeral 2", "infracción del art. 255 numeral 3"])
    "Aplicar el decomiso y demás consecuencias del artículo por autoridad competente",
  reglaSi "257" .sanciona "propietario del establecimiento" ["reincidencia en infracción del art. 239"]
    "Cierre temporal en los lugares, plazos y condiciones de ejecución del artículo",
  reglaSi "258" .sanciona "infractor" ["obligación infringida sin sanción específica", "infracción sin omisión de pago"]
    "Multa de 980 a 4970 colones según el supuesto legal",
  reglaSi "258" .sanciona "infractor" ["obligación infringida sin sanción específica", "infracción ocasiona omisión de pago"]
    "Aplicar la sanción genérica correspondiente a la omisión de impuesto según el artículo",
  regla "259" .obliga autoridad (salvo ["infracción sancionable del Código"] ["competencia especial expresamente prevista"])
    "Sancionar mediante resolución razonada",
  regla "260" .obliga autoridad (salvo ["procedimiento para imponer sanción aislada"] ["sanción de arresto"])
    "Conceder tres días hábiles de audiencia y ocho de prueba desde el día siguiente al término de audiencia, y emitir resolución fundada",
  regla "261" .sanciona "infractor"
    (salvo ["subsanación voluntaria"] ["requerimiento o emplazamiento previo", "auto de fiscalización notificado", "agravante del art. 262"])
    "Reducir en 75 % la sanción",
  regla "261" .sanciona "infractor" (salvo ["subsanación en plazo administrativo concedido"] ["agravante del art. 262"])
    "Reducir en 30 % la sanción",
  reglaSi "262" .determina "reincidencia" ["sanción anterior firme", "nueva infracción de la misma obligación dentro del plazo de tres años"]
    "Existe reincidencia en los términos del artículo",
  regla "262" .sanciona "infractor" (salvo ["reincidencia", "sanción pecuniaria"] ["sanción específica por reincidencia"])
    "Incrementar en 75 % la sanción y excluir atenuación del art. 261",
  reglaSi "262" .sanciona "infractor" ["reiteración de la misma obligación sin sanción firme previa"]
    "Incrementar en 50 % la sanción y excluir atenuación del art. 261",
  regla "262-A" .sanciona "obligado"
    (salvo ["cumplimiento extemporáneo sujeto a sanción administrativa"] ["declaración tributaria extemporánea regida por art. 238"])
    "Aplicar el 35 %, 50 %, 75 % o 100 % de la multa base según el retardo, con mínimo de tres salarios mínimos y sujeto a los arts. 261 y 262",
  reglaSi "263" .obliga "obligado al pago de multa independiente" ["acto, resolución o sentencia sancionatoria causa estado"]
    "Pagar en treinta días desde que causa estado"
]

end CodigoTributario
