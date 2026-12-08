import CodigoTributario.Modelo

namespace CodigoTributario

open Condicion (alguna salvo todas)

private abbrev autoridad := "Administración Tributaria"
private abbrev sujetoPasivo := "sujeto pasivo"

/-- Título II. La obligación tributaria. -/
def reglasTituloII : List Regla := [
  reglaSi "16" .determina "obligación tributaria" ["hecho generador realizado", "sujeción a la soberanía del Estado"]
    "Nace un vínculo de derecho público exigible coactivamente",
  reglaSi "17" .determina "convenio entre particulares" ["convenio celebrado entre particulares"]
    "Es inoponible al Fisco y carece de eficacia para alterar el nacimiento de la obligación o el sujeto pasivo",
  regla "18" .determina "obligación tributaria"
    (.y (.hecho "hecho generador realizado") (alguna ["invalidez del acto", "objeto o efectos en otra rama jurídica"]))
    "La existencia de la obligación tributaria se mantiene",
  reglaSi "19" .determina "Estado" ["obligación tributaria"] "El Estado es el sujeto activo acreedor del tributo",
  reglaSi "20" .determina autoridad
    ["declaración unilateral en ejercicio de potestad administrativa", "efectos jurídicos singulares"]
    "La declaración es un acto administrativo, de trámite o definitivo",
  reglaSi "21" .determina autoridad [] "Es el Ministerio de Hacienda por medio de sus direcciones competentes",
  reglaSi "22" .permite autoridad ["tributo interno bajo su competencia"] "Administrar la aplicación del Código y la ley tributaria",
  reglaSi "23" .permite autoridad ["tributo interno bajo su competencia"]
    "Registrar y controlar sujetos, designar agentes, fiscalizar, liquidar, sancionar y gestionar el cobro",
  reglaSi "23" .obliga autoridad ["conocimiento de delito de defraudación al Fisco en fiscalización"]
    "Suspender el trámite administrativo, elaborar informe y comunicar a la Fiscalía General de la República",
  reglaSi "23" .permite autoridad ["sobreseimiento penal notificado"]
    "Determinar responsabilidad sustantiva y liquidar tributo y accesorios con reinicio de caducidad según el art. 175",
  regla "24" .obliga autoridad (alguna ["contribuyente inscrito", "persona con capacidad contributiva", "obligado formal o responsable"])
    "Llevar los registros pertinentes y conservar el expediente y la documentación aplicables",
  regla "25" .determina autoridad
    (salvo ["ejercicio de facultades de control tributario"] ["suministrar la información constituye delito para la persona"])
    "La reserva es inoponible a la Administración Tributaria",
  regla "25" .determina autoridad
    (salvo ["certificación o servicio de entidad enumerada y vinculado con atribuciones tributarias"]
      ["tasa o contribución especial municipal"])
    "La Administración Tributaria está exenta del gravamen por el servicio",
  reglaSi "26" .obliga autoridad ["consulta concreta escrita de sujeto pasivo o representante acreditado"]
    "Responder dentro de 45 días hábiles desde la presentación",
  reglaSi "26" .determina "consulta tributaria" ["consulta presentada"] "La presentación de la consulta carece de efecto suspensivo sobre el cumplimiento de las obligaciones",
  regla "26" .determina "consulta tributaria"
    (salvo ["respuesta escrita notificada del Director", "consulta previa al hecho generador"]
      ["respuesta contraria a norma expresa", "cambio de circunstancias y legislación", "criterio jurisprudencial diferente aplicable"])
    "La respuesta vincula a la Administración solo en el caso concreto",
  reglaSi "27" .obliga autoridad [] "Divulgar guías de orientación y las opiniones conforme al artículo",
  reglaSi "28" .determina "información tributaria" ["bases gravables o determinación del impuesto en poder de la Administración"]
    "La información tiene carácter reservado",
  reglaSi "28" .obliga "tercero con acceso por norma especial" ["acceso a información reservada"]
    "Guardar reserva y limitar su uso al cumplimiento de sus obligaciones",
  reglaSi "28" .obliga autoridad ["requerimiento de Fiscalía o juez competente en el caso"]
    "Proporcionar la información requerida para el ejercicio de sus atribuciones",
  reglaSi "29" .prohibe "personal de la Administración Tributaria" []
    "Ejercer privadamente, por sí o por intermediario, funciones vinculadas con la aplicación de las normas tributarias",
  regla "30" .determina "obligado" (alguna ["contribuyente obligado a la prestación", "responsable obligado a la prestación"])
    "El obligado tiene calidad de sujeto pasivo",
  regla "31" .determina "deudores" (alguna ["mismo hecho generador para varios obligados", "solidaridad prevista expresamente por ley"])
    "Cada deudor solidario responde por el total de la obligación",
  reglaSi "32" .permite "persona natural" [] "Actuar por sí o mediante representante o apoderado acreditado",
  reglaSi "32" .obliga "persona jurídica" ["actuación ante la Administración Tributaria"] "Actuar mediante su representante legal acreditado",
  reglaSi "33" .obliga sujetoPasivo ["cumplimiento de obligaciones tributarias"]
    "Identificarse con el nombre, razón social o denominación y el número de identificación tributaria",
  reglaSi "34" .obliga sujetoPasivo ["presentación de escrito"]
    "Presentar el escrito en lugar designado e incluir el destinatario y los demás datos exigidos",
  reglaSi "35" .permite sujetoPasivo ["solicitud escrita con formalidades del art. 34 y del reglamento"]
    "Solicitar acceso a su expediente tributario",
  reglaSi "36" .permite "persona natural o jurídica" ["conocimiento de posible infracción tributaria"] "Denunciar ante la Administración Tributaria",
  regla "36" .obliga autoridad (salvo ["denuncia recibida"] ["denuncia infundada"]) "Tramitar la denuncia",
  reglaSi "36" .permite autoridad ["denuncia infundada"] "Archivar la denuncia",
  reglaSi "37" .permite "contribuyente" ["plazo de defensa de los arts. 186 o 260"] "Aportar pruebas admitidas y documentación fehaciente",
  regla "38" .determina "persona" (alguna ["realización del hecho generador", "hecho generador verificado respecto de la persona"])
    "La persona tiene calidad de contribuyente",
  reglaSi "39" .obliga "contribuyente" [] "Pagar tributos, multas e intereses exigibles y cumplir obligaciones formales",
  reglaSi "40" .determina "sucesor a título universal" ["fallecimiento del contribuyente"]
    "Ejerce derechos y cumple obligaciones del causante, sujeto al beneficio de inventario",
  reglaSi "41" .obliga "intermediario" ["venta, transferencia, subasta o servicio habitual por cuenta ajena"]
    "Pagar el impuesto correspondiente a su comisión o remuneración",
  reglaSi "41" .obliga "mandante" ["venta, transferencia, subasta o servicio habitual por cuenta ajena"]
    "Pagar el impuesto que corresponde a la operación efectuada por su cuenta",
  reglaSi "41-A" .determina "agrupamiento organizado" ["realización de hechos generadores tributarios"]
    "Constituye unión de personas a efectos tributarios cualquiera que sea su modalidad o denominación",
  reglaSi "42" .determina "obligado por deuda ajena" ["disposición legal expresa que atribuye obligación del contribuyente"]
    "El obligado tiene calidad de responsable",
  reglaSi "43" .determina "representante enumerado" ["participación en el hecho que dio lugar a evasión"]
    "El representante responde solidariamente conforme a los límites y requisitos del artículo",
  reglaSi "44" .determina "adquirente o sucesor enumerado" ["deuda o incumplimiento tributario del anterior propietario"]
    "Responde solidariamente con el anterior propietario sujeto a los límites aplicables",
  reglaSi "45" .determina "intermediario del art. 41" ["mandante no pagó el IVA de la operación efectuada por su cuenta"]
    "El intermediario responde subsidiariamente por el IVA de la operación y puede repetir lo pagado",
  reglaSi "46" .permite "heredero o legatario" ["impuesto sobre la renta adeudado por sucesión", "interés fiscal garantizado"]
    "Pedir la distribución a prorrata de sus derechos sucesorios",
  reglaSi "47" .determina "agente" ["designación legal o administrativa de retención o percepción"]
    "Es responsable directo de efectuar la retención o percepción aplicable",
  reglaSi "48" .obliga "agente" ["retención o percepción efectuada"] "Enterar como único responsable el importe retenido o percibido",
  reglaSi "48" .determina "agente" ["omisión de retener o percibir"] "Responde solidariamente por el importe omitido",
  regla "49" .determina "responsable" (alguna ["socio o cotitular en supuesto del art. 49(a)", "integrante de unión de personas"])
    "Responde solidariamente en el supuesto previsto en el art. 49",
  reglaSi "50" .determina "representante o titular de entidad del art. 6(c) de la Ley de Renta"
    ["documentación de donación en supuesto del art. 50", "deducción indebida de la donación"]
    "Responde solidariamente con el sujeto pasivo por el impuesto determinado por la deducción",
  reglaSi "51" .determina "responsabilidad solidaria" ["intereses accesorios a obligación principal solidaria"]
    "La solidaridad comprende los intereses",
  reglaSi "52" .determina "domicilio tributario" ["asiento principal de dirección y administración efectiva identificable"]
    "El asiento principal constituye el domicilio tributario",
  regla "53" .determina sujetoPasivo (alguna ["persona natural con residencia por más de 200 días consecutivos en un año calendario",
    "entidad, sucesión u otro supuesto de domicilio del art. 53"])
    "El sujeto se considera domiciliado en el país para efectos tributarios",
  reglaSi "54" .determina "persona natural" ["residencia habitual identificable"] "La residencia habitual constituye su domicilio en el país",
  reglaSi "54" .determina "persona natural" ["residencia habitual desconocida o difícil de determinar", "actividad civil o comercial localizable"]
    "El lugar de la actividad constituye su domicilio en el país",
  reglaSi "55" .determina "persona jurídica u otra entidad enumerada" ["dirección o administración efectiva localizable en el país"]
    "El lugar de la dirección o administración efectiva constituye su domicilio en el país",
  reglaSi "56" .determina "funcionario o empleado público salvadoreño" ["desempeño de cargo oficial en el extranjero"]
    "Se considera domiciliado en el país mientras desempeñe el cargo",
  reglaSi "56" .obliga "funcionario o empleado público salvadoreño" ["desempeño de cargo oficial en el extranjero"]
    "Designar apoderado en el territorio nacional",
  reglaSi "57" .obliga "contribuyente o responsable" ["cambio de domicilio tributario"]
    "Informar por escrito a la Administración Tributaria dentro de los diez días previstos",
  reglaSi "58" .determina "presupuesto legal" ["realización del presupuesto tributario establecido por ley"]
    "Se realiza el hecho generador y nace la obligación tributaria",
  reglaSi "59" .determina "hecho generador" ["preponderancia legal de aspectos fácticos o económicos", "circunstancias materiales o temporales cumplidas"]
    "Se tiene por realizado el hecho generador",
  reglaSi "59" .determina "hecho generador" ["preponderancia legal de aspectos jurídicos", "situación definitivamente constituida según el derecho aplicable"]
    "Se tiene por realizado el hecho generador",
  reglaSi "60" .permite "legislador" ["consumación previsible y materia imponible cuantificable"]
    "Separar por ley el nacimiento de la obligación de la consumación del hecho generador y anticipar el nacimiento",
  reglaSi "61" .obliga autoridad ["formas jurídicas manifiestamente inadecuadas para la intención económica efectiva"]
    "Prescindir de las formas jurídicas para determinar el hecho generador real",
  reglaSi "62" .determina "base imponible" [] "Es la cuantificación económica del hecho generador en moneda de curso legal",
  reglaSi "62" .obliga "liquidador del impuesto" ["base imponible en moneda extranjera"]
    "Convertir al tipo de cambio del día del hecho generador, con el tratamiento legal de las diferencias cambiarias",
  reglaSi "62-A" .obliga "contribuyente" ["operación con sujeto relacionado"]
    "Determinar la contraprestación con precios de mercado en operaciones comparables entre independientes",
  reglaSi "63" .determina "alícuota" [] "Es la proporción legal que se aplica a la base conforme a las deducciones aplicables",
  reglaSi "64" .determina "exención" [] "Dispensa legal de la obligación tributaria sustantiva",
  reglaSi "65" .obliga "legislador" ["establecimiento de una exención"]
    "Especificar condiciones, requisitos, tributos, alcance total o parcial y, cuando proceda, duración",
  regla "66" .determina "exención" (salvo [] ["disposición tributaria expresa y específica en contrario"])
    "La exención recae sobre los tributos existentes",
  regla "67" .permite "legislador" (salvo ["ley posterior"] ["exención con duración cierta"])
    "Modificar o derogar la exención",
  regla "68" .determina "obligación tributaria sustantiva"
    (alguna ["pago extintivo", "compensación extintiva", "confusión extintiva", "prescripción declarada"])
    "La obligación tributaria sustantiva se extingue en la medida correspondiente",
  reglaSi "68" .determina "impuesto extranjero" ["pago a fisco de otro país, estado o territorio"]
    "El pago carece de efecto como crédito contra el impuesto a pagar en El Salvador",
  reglaSi "69" .determina "pago" ["prestación efectiva de la obligación tributaria"] "La prestación constituye pago",
  regla "70" .permite "obligado tributario"
    (alguna ["pago en efectivo", "título autorizado", "cheque certificado", "acreditamiento legal de retenciones, anticipos o créditos"])
    "Efectuar el pago por ese medio conforme al Código",
  reglaSi "71" .determina "contribuyente" ["retención o percepción efectivamente practicada", "retención o percepción debidamente enterada"]
    "Existe pago hasta el importe retenido o percibido y enterado",
  reglaSi "72" .permite "tercero" ["tributo legalmente exigible"]
    "Pagar por cuenta de otro y subrogarse por lo pagado con las garantías, preferencias y privilegios sustantivos",
  reglaSi "73" .obliga "obligado a anticipar" ["anticipo dispuesto o autorizado expresamente por ley"]
    "Enterar en el plazo legal y efectuar la autoliquidación definitiva del ejercicio en la forma correspondiente",
  reglaSi "74" .obliga "obligado tributario" ["tributo, anticipo, retención o percepción exigible"]
    "Pagar o enterar en los lugares y plazos establecidos por el Código y la ley respectiva",
  reglaSi "74-A" .obliga autoridad ["fiscalización determina disminución del saldo a favor"] "Liquidar el saldo a favor legalmente procedente",
  reglaSi "75" .determina sujetoPasivo ["impuesto impagado a la fecha debida"]
    "Incurre en mora sin requerimiento, con exigibilidad coactiva e intereses moratorios aplicables",
  reglaSi "76" .permite sujetoPasivo ["pago de deuda tributaria"] "Determinar a qué deuda se imputa el pago",
  reglaSi "76" .obliga autoridad ["pago sin designación de deuda"]
    "Imputar a deuda no prescrita más antigua y, a igual antigüedad, a la de mayor valor, según el orden legal",
  reglaSi "77" .obliga autoridad ["créditos recíprocos administrados por la Administración Tributaria", "créditos firmes, líquidos y exigibles"]
    "Compensar de oficio o a petición comenzando por los créditos más antiguos y respetando el orden legal",
  reglaSi "78" .determina "acción de compensación" ["transcurso de dos años desde el día siguiente al vencimiento para declarar el saldo"]
    "Caduca la acción del contribuyente para solicitar compensación",
  reglaSi "79" .permite sujetoPasivo ["saldo a favor declarado", "declaración del período inmediatamente siguiente del mismo impuesto"]
    "Aplicar el saldo a favor en la declaración",
  reglaSi "79" .permite sujetoPasivo ["oportunidad de aplicación vencida", "devolución o compensación procedente"]
    "Solicitar la devolución o la compensación del saldo",
  reglaSi "80" .obliga autoridad ["aplicación improcedente de saldo a favor en período posterior"]
    "Corregir la autoliquidación en que se determinó el saldo a favor",
  reglaSi "80" .permite autoridad ["aplicación improcedente de saldo a favor en período posterior"] "Liquidar las sanciones que procedan",
  reglaSi "81" .determina "obligación tributaria" ["concurren las calidades de acreedor y deudor"]
    "Hay confusión extintiva en la parte concurrente y con efectos del pago",
  regla "82" .determina "acción de cobro"
    (salvo ["inacción durante el plazo legal de prescripción", "prescripción declarada"] ["retención o percepción efectuada y no enterada"])
    "Se extingue la acción de exigir la obligación, multa o accesorio por prescripción",
  reglaSi "82" .determina "cómputo de la prescripción" ["requerimiento administrativo de cobro válidamente notificado al sujeto pasivo o responsable solidario"]
    "Se interrumpe la prescripción",
  reglaSi "83" .determina "prescripción" ["alegación del interesado", "declaración de la Administración Tributaria"]
    "La prescripción declarada produce sus efectos",
  reglaSi "83" .obliga "interesado" ["solicitud de prescripción tributaria"] "Acompañar las certificaciones judiciales y fiscales exigidas",
  reglaSi "83" .obliga autoridad ["solicitud de prescripción tributaria"] "Verificar los extremos alegados con el expediente o los registros antes de resolver",
  regla "84" .determina "prescripción" (alguna ["obligación tributaria sustantiva", "multa impuesta aisladamente"])
    "El plazo de prescripción es de diez años desde el inicio que establece el artículo",
  reglaSi "84" .determina "prescripción" ["multa o accesorio ligado a obligación principal"]
    "Prescribe junto con la obligación principal"
]

end CodigoTributario
