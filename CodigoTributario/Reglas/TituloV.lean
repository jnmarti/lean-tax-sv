import CodigoTributario.Modelo

namespace CodigoTributario

open Condicion (alguna salvo)

private abbrev autoridad := "Administración Tributaria"
private abbrev fiscalia := "Fiscalía General de la República"
private abbrev tesoreria := "Dirección General de Tesorería"

/-- Título V. Deuda tributaria, cobro y garantías. -/
def reglasTituloV : List Regla := [
  reglaSi "264" .determina "deuda de impuesto" ["fin del período o ejercicio de imposición"] "Existe desde el día siguiente al fin del período",
  reglaSi "264" .determina "deuda de intereses" ["mora tributaria"] "Existe desde el día de la mora",
  reglaSi "264" .determina "deuda de multa" ["resolución sancionatoria firme"] "Existe desde la firmeza de la resolución",
  reglaSi "265" .determina "deuda tributaria" ["plazo legal de pago concluido"] "Es exigible desde el día siguiente al vencimiento del plazo legal de pago",
  reglaSi "266" .determina "deuda tributaria" ["deuda no satisfecha en su totalidad"] "Subsiste como deuda única aunque la cosa debida sea fraccionable",
  reglaSi "267" .determina "deuda autoliquidada" ["plazos legales de pago vencidos"] "Adquiere firmeza a efectos de remisión para cobro",
  reglaSi "267" .determina "deuda liquidada de oficio" ["firmeza conforme al art. 188"] "Adquiere firmeza a efectos de remisión para cobro",
  reglaSi "267" .obliga "Dirección General de Impuestos Internos" ["deuda tributaria impagada y firme"]
    "Remitir a Tesorería en treinta días hábiles con los documentos ejecutivos y anexos aplicables",
  regla "268" .determina "crédito tributario"
    (salvo ["concurrencia de acreedores"]
      ["pensión alimenticia fijada por sentencia ejecutoriada", "salario o prestación social", "derecho real inscrito con prioridad al Fisco"])
    "El crédito tributario es preferente",
  reglaSi "268" .permite autoridad ["cobro de crédito tributario"] "Satisfacer sobre bienes del deudor o responsable solidario, con el orden legal de preferencias",
  reglaSi "269" .determina "documento de deuda tributaria" ["título enumerado en el art. 269"] "El documento tiene fuerza ejecutiva",
  reglaSi "270" .obliga tesoreria ["recepción de deuda tributaria firme"] "Iniciar cobro en treinta días hábiles contados desde el día siguiente a la recepción",
  reglaSi "270" .obliga tesoreria ["requerimiento inicial de cobro"] "Notificar al deudor con plazo de veinte días hábiles desde el día siguiente a la notificación",
  reglaSi "270" .obliga tesoreria ["requerimiento de cobro desatendido en su plazo"]
    "Emplazar al deudor por veinte días hábiles para definir pago, rendir fianza o solicitar pago a plazos cuando proceda",
  regla "270" .permite "deudor de impuesto sobre la renta"
    (salvo ["imposibilidad de pago total", "voluntad de cumplir la obligación tributaria"] ["certificación de deuda remitida a Fiscalía"])
    "Solicitar pago a plazos a Tesorería según las condiciones legales",
  reglaSi "270-A" .obliga fiscalia ["certificación de deuda recibida"] "Investigar bienes del deudor y proceder al cobro judicial conforme al artículo",
  reglaSi "270-B" .permite "Fisco por medio de la Fiscalía" ["requerimiento de cobro notificado", "deudor o responsable solidario realiza actos que generan insolvencia"]
    "Solicitar que se dejen sin efecto los actos o contratos del supuesto legal",
  regla "271" .obliga "órgano que declara la apertura" (alguna ["concurso de acreedores", "quiebra de comerciante"])
    "Notificar el auto a la dirección encargada del cobro tributario para su comparecencia",
  reglaSi "272" .obliga "representante legal o, en su defecto, socios" ["sociedad entra en causal de disolución"]
    "Informar a la entidad de cobro tributario dentro de los quince días siguientes",
  reglaSi "273" .permite autoridad ["sujeto bajo fiscalización", "riesgo de insolvencia, ocultación o salida del país según el artículo"]
    "Promover las actuaciones preventivas del artículo",
  reglaSi "273-A" .permite autoridad ["deuda tributaria líquida, firme y exigible"]
    "Ejercer acciones de cobro enumeradas, incluida retención de hasta el 25 % en pagos cubiertos",
  reglaSi "273-B" .permite fiscalia ["deuda tributaria sujeta a anotación preventiva"]
    "Practicar anotación preventiva sobre bienes en registros o entidades de depósito, respetando prioridad registral",
  reglaSi "274" .permite fiscalia ["deuda líquida, firme y exigible", "cobro administrativo o judicial en curso"]
    "Solicitar medidas cautelares conforme a requisitos y oportunidad de la medida",
  regla "275" .obliga autoridad
    (alguna ["incumplimiento de obligación afianzada", "fianza vencida sin cumplimiento ni renovación"])
    "Notificar requerimiento de cumplimiento al afianzador y seguir el trámite de ejecución de la garantía",
  reglaSi "275-A" .obliga "Administración competente en cobro" ["procedencia de responsabilidad solidaria"]
    "Emitir y notificar acto que individualice responsables, presupuesto de hecho y deuda, y seguir el procedimiento",
  reglaSi "275-B" .obliga "Administración competente en cobro" ["cobro ejecutivo infructuoso al principal y, si procede, solidarios por causa prevista"]
    "Tramitar la declaración y exigencia de responsabilidad subsidiaria conforme al artículo",
  reglaSi "275-C" .obliga "órgano de cobro" ["fallecimiento del obligado", "sucesión en supuesto legal"]
    "Continuar el cobro frente a herederos o legatarios con constancia del fallecimiento, notificación y límites legales",
  reglaSi "276" .permite autoridad [] "Celebrar convenios con la Fiscalía para coordinar el cobro y la acción penal por delitos contra la Hacienda Pública",
  reglaSi "277" .obliga autoridad ["sujeto pasivo posee deuda firme, líquida y exigible"]
    "Divulgar el nombre del sujeto por medios de comunicación"
]

end CodigoTributario
