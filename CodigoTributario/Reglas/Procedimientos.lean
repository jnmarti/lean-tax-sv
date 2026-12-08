import CodigoTributario.Modelo

namespace CodigoTributario

open Condicion (alguna salvo)

private abbrev autoridad := "Administración Tributaria"

/-- Título IV, capítulos I a VII. Actuaciones, prueba, devoluciones y solvencia. -/
def reglasProcedimientos : List Regla := [
  reglaSi "165" .obliga autoridad ["actuación tributaria"] "Notificar por funcionario habilitado y medio admitido, con las formalidades aplicables",
  reglaSi "165-A" .obliga autoridad ["notificación por medio de curador, heredero o apoderado"] "Aplicar las formalidades y direcciones especiales del artículo",
  reglaSi "165-B" .permite autoridad ["verificación a no inscrito", "lugar donde se constató incumplimiento"]
    "Notificar allí al sujeto o a persona mayor de edad a su servicio en los términos del artículo",
  reglaSi "166" .obliga autoridad ["notificación del auto de audiencia y apertura a pruebas"] "Remitir el informe de auditoría junto con el auto y cumplir las formalidades especiales",
  reglaSi "167" .obliga autoridad ["notificación de liquidación de oficio", "hallazgos o ilícitos total o parcialmente desvirtuados"]
    "Notificar con las formalidades aplicables y entregar el informe correspondiente",
  reglaSi "168" .obliga autoridad ["notificación por correo"] "Enviar por correo certificado una copia del acto a la dirección designada",
  reglaSi "168" .determina "notificación por correo" ["entrega en la dirección informada", "constancia de recepción expedida por empresa de correos"]
    "Se tiene por efectuada en la fecha de entrega",
  reglaSi "169" .obliga "apoderado procesal" ["designación expresa por escrito"] "Señalar dirección para notificaciones en territorio salvadoreño conforme al artículo",
  reglaSi "170" .obliga autoridad ["envío de notificación devuelto por el correo"] "Dar aviso de los actos devueltos mediante publicación de circulación nacional",
  regla "171" .determina "notificación con defecto formal"
    (alguna ["sujeto da cumplimiento al acto", "sujeto interviene después de la notificación", "sujeto interpone recurso procedente"])
    "La notificación se tiene por válida por conducta concluyente",
  regla "172" .obliga autoridad (salvo ["práctica de notificación"] ["disposición contraria aplicable"])
    "Practicar en las horas y días hábiles previstos en el artículo",
  reglaSi "173" .permite autoridad ["control de obligaciones tributarias"]
    "Fiscalizar, inspeccionar, investigar y controlar, incluso a beneficiarios de exención, franquicia o incentivo, con las facultades del artículo",
  reglaSi "173-A" .obliga autoridad ["decomiso de mercadería procedente"] "Levantar acta de hechos y detalle de la mercadería, con firmas y trámite previstos",
  regla "173-B" .permite autoridad (salvo ["solicitud de subsidio de GLP para consumo doméstico"] ["subsidio pagado al importador exceptuado"])
    "Verificar los valores solicitados y ejercer las facultades de control previstas",
  reglaSi "174" .obliga autoridad ["ejercicio de fiscalización por auditores"] "Designar auditores conforme al artículo y documentar sus actuaciones en informes",
  regla "175" .determina "caducidad de fiscalización, liquidación y sanciones conexas"
    (salvo ["liquidación presentada en plazo", "tres años desde vencimiento para presentar liquidación"]
      ["exclusión de caducidad del art. 175", "incidencia penal que modifica el cómputo"])
    "Caducan las facultades de fiscalización, liquidación de oficio y sanción conexa",
  regla "175" .determina "caducidad de fiscalización, liquidación y sanciones conexas"
    (salvo ["liquidación omitida", "cinco años desde vencimiento para presentar liquidación"]
      ["exclusión de caducidad del art. 175", "incidencia penal que modifica el cómputo"])
    "Caducan las facultades de fiscalización, liquidación de oficio y sanción conexa",
  regla "175" .determina "caducidad de fiscalización, liquidación y sanciones conexas"
    (salvo ["liquidación extemporánea", "tres años desde el día siguiente a la presentación"]
      ["exclusión de caducidad del art. 175", "incidencia penal que modifica el cómputo"])
    "Caducan las facultades de fiscalización, liquidación de oficio y sanción conexa",
  regla "175" .determina "caducidad de requerimiento de liquidaciones"
    (salvo ["cinco años desde vencimiento para presentar liquidación"]
      ["exclusión de caducidad del art. 175", "incidencia penal que modifica el cómputo"])
    "Caduca la facultad de requerir la liquidación del tributo",
  regla "175" .determina "caducidad de sanción aislada"
    (salvo ["sanción aislada del art. 175(c)", "tres años desde el día siguiente de la infracción"]
      ["liquidación de tributo, retención o pago a cuenta omitida", "exclusión de caducidad del art. 175",
        "incidencia penal que modifica el cómputo"])
    "Caduca la facultad de imponer la sanción aislada",
  regla "175" .determina "caducidad de sanción aislada"
    (salvo ["sanción aislada del art. 175(c)", "liquidación de tributo, retención o pago a cuenta omitida", "plazo especial de cinco años vencido"]
      ["exclusión de caducidad del art. 175", "incidencia penal que modifica el cómputo"])
    "Caduca la facultad de imponer la sanción aislada",
  reglaSi "175" .determina "caducidad de sanción por contribución vial" ["sanción de los literales c) o d) del art. 246-A"]
    "El plazo es de tres años desde el día siguiente al documento que constata mal uso o a la solicitud de devolución, según el literal",
  reglaSi "175" .determina "caducidad" ["denuncia ante Fiscalía por defraudación al Fisco"]
    "El plazo se suspende desde la denuncia y se reinicia al notificarse la resolución que pone fin al proceso penal",
  reglaSi "175" .obliga autoridad ["resolución sujeta al plazo de caducidad"] "Emitir y notificar la resolución dentro del plazo aplicable",
  reglaSi "176" .permite autoridad ["fiscalización o control", "necesidad de proteger el interés fiscal"]
    "Solicitar las medidas precautorias previstas conforme a los artículos siguientes",
  reglaSi "177" .obliga autoridad ["supuesto legal de necesidad de medida precautoria"] "Canalizar la solicitud al Fiscal General por la dirección respectiva",
  reglaSi "178" .obliga "juez competente" ["solicitud del Fiscal General", "prueba de hechos del art. 177"] "Ordenar la medida precautoria conforme al art. 176",
  reglaSi "179" .permite autoridad ["verificación de facturación o inscripción"] "Comisionar a un Fedatario",
  reglaSi "180" .determina "Fedatario" [] "Es el representante tributario facultado para las verificaciones descritas en el artículo",
  reglaSi "181" .obliga "Fedatario" ["visita de verificación"]
    "Actuar como adquirente o prestatario, verificar la emisión, entrega y requisitos, y documentar su actuación conforme al artículo",
  regla "182" .determina "sujeto verificable por Fedatario" (alguna ["inscrito en el registro del IVA", "no inscrito en el registro del IVA"])
    "Puede ser sujeto de verificación con las reglas de acreditación aplicables",
  regla "183" .obliga autoridad
    (.y (alguna ["declaración tributaria obligatoria omitida", "declaración o documentación dudosa, errónea o incompleta",
      "contabilidad, soporte o aclaración insuficiente conforme al art. 183(c)"])
      (.no (.hecho "remisión por defraudación a Fiscalía sin agotar vía administrativa")))
    "Liquidar de oficio mediante resolución razonada",
  reglaSi "183" .determina "liquidación por defraudación" ["remisión por defraudación a Fiscalía sin agotar vía administrativa"]
    "El juez de la causa determina el impuesto evadido",
  reglaSi "184" .permite autoridad ["liquidación de oficio", "elementos que permiten conocer directamente la base"] "Liquidar sobre base cierta",
  reglaSi "184" .permite autoridad ["liquidación de oficio", "antecedentes aptos para base estimativa o mixta"] "Liquidar sobre la base admitida que corresponda a los antecedentes",
  reglaSi "185" .obliga autoridad ["error declarado susceptible de propuesta de sustitución", "plazo de caducidad vigente"]
    "Proponer declaración sustituta y acompañarla con carta de exhorto explicativa",
  reglaSi "185" .permite "contribuyente" ["recepción de propuesta de declaración sustituta y carta de exhorto"]
    "Ser oído, aportar prueba o presentar modificatoria en quince días hábiles y perentorios desde el día siguiente",
  reglaSi "186" .obliga autoridad ["procedimiento de liquidación de oficio y multas conexas en sede tributaria"]
    "Conceder cinco días hábiles para audiencia y diez para prueba desde el día siguiente a su fin, entregar informe y resolver tras valorar la prueba",
  reglaSi "186" .determina "defensa por defraudación" ["remisión a Fiscalía conforme al art. 23"] "Las garantías de audiencia y defensa se ejercen ante el juez conforme a la normativa penal",
  reglaSi "187" .deroga "Código Tributario" [] "Artículo derogado por el D.L. 497, según la nota (2)",
  reglaSi "188" .determina "resolución tributaria" ["falta de recurso dentro del término legal"] "Se tiene por definitiva, sin perjuicio de la caducidad",
  reglaSi "189" .obliga autoridad ["materia imponible desconocida con certeza", "elementos conocidos suficientes para estimar"]
    "Estimar mediante elementos que permitan presumir la obligación fiscal",
  reglaSi "190" .obliga autoridad ["estimación sobre base presunta"] "Fundarla en hechos e indicios con vínculo normal con el hecho imponible que permitan deducir existencia y monto",
  reglaSi "191" .determina "presunción legal" ["deducción de antecedentes o circunstancias determinados por norma tributaria"] "La presunción tiene carácter legal",
  reglaSi "192" .determina "presunción de derecho" ["ley establece presunción de derecho", "antecedentes o circunstancias verificados"]
    "Es inadmisible la prueba en contrario",
  regla "192-A" .determina "ingreso por intereses" (salvo ["contrato de préstamo de dinero"] ["prueba contraria a la presunción de intereses"])
    "Se presume ingreso por intereses calculado sobre el préstamo según la tasa prevista",
  regla "193" .determina "ventas omitidas" (salvo ["diferencia de inventario calculada conforme al artículo"] ["prueba contraria a la presunción de ventas omitidas"])
    "La diferencia se presume venta omitida de declarar",
  reglaSi "194" .determina "estimación por control directo" ["operaciones controladas en al menos diez días conforme al muestreo del artículo"]
    "Aplicar el promedio observado en la estimación bajo los períodos y ajustes de la disposición",
  regla "195" .determina "renta obtenida" (alguna ["incremento patrimonial no justificado", "gasto con origen de recursos no justificado"])
    "Constituye renta obtenida a efectos del impuesto sobre la renta",
  reglaSi "196" .determina "presunción de ingresos gravados" ["comparación con terceros demuestra compras omitidas de bienes para venta"]
    "Presumir ingresos gravados omitidos según el procedimiento del artículo",
  reglaSi "197" .determina "estimación de ingresos" ["compra no registrada de insumos para fabricar bienes o prestar servicios"]
    "Determinar ingresos omitidos conforme al método de insumos, producción o servicios aplicable",
  reglaSi "198" .determina "ingresos por operaciones registradas" ["ingresos registrados sin justificantes legales idóneos"]
    "Aplicar la presunción tributaria de la disposición a las operaciones registradas",
  reglaSi "199" .determina "presunción de ingresos omitidos" ["documentos de arts. 107 y 110 faltantes, sin registrar ni justificar conforme al artículo"]
    "Presumir operaciones e ingresos omitidos en los términos del artículo",
  reglaSi "199-A" .permite autoridad ["base imponible de operación en supuesto de estimación del art. 199-A"] "Estimar la base imponible conforme al criterio legal de mercado",
  reglaSi "199-B" .determina "precio de mercado local" ["operación local sometida a comparación"] "Tomar precios de establecimientos nacionales no relacionados conforme al artículo",
  regla "199-C" .determina "sujetos relacionados"
    (alguna ["dirección o control de otro sujeto", "participación directa o indirecta de al menos 25 %", "otro vínculo del art. 199-C"])
    "Existe relación a efectos de las leyes tributarias",
  reglaSi "199-D" .obliga "evaluador de comparabilidad" ["determinación del precio de mercado"]
    "Comparar características económicas relevantes de operaciones y eliminar diferencias en los términos del artículo",
  regla "200" .permite "interesado" (salvo ["medio de prueba admitido por el derecho"] ["testimonio ajeno a las excepciones del art. 200"])
    "Invocar el medio de prueba",
  reglaSi "201" .obliga "valorador de prueba" ["valoración de idoneidad probatoria"] "Aplicar la ley tributaria y, a falta de esta, el derecho común",
  reglaSi "202" .obliga "aportante de prueba" ["prueba en procedimiento tributario"] "Aportarla en las oportunidades y con los alcances del artículo",
  reglaSi "203" .obliga "sujeto pasivo o responsable" ["hecho declarado o alegado a su favor"] "Probar el hecho",
  reglaSi "203" .obliga autoridad ["hecho no declarado e imputado al sujeto pasivo"] "Probar el hecho imputado",
  reglaSi "204" .determina "manifestación" ["escrito del sujeto pasivo dirigido a la Administración", "manifestación sin vicio de hecho en los términos del artículo"]
    "Configura confesión",
  reglaSi "205" .permite "contribuyente" ["documento tributario individualizado con fecha, número y oficina"] "Invocar el documento emitido por la Administración como prueba",
  reglaSi "206" .obliga "sujeto pasivo" ["deducción tributaria"] "Respaldar con documentos idóneos que cumplan las formalidades legales",
  reglaSi "206-A" .obliga "sujeto que deduce" ["pago deducible por al menos 58 salarios mínimos según el cómputo del artículo"]
    "Usar cheque, transferencia bancaria o tarjeta de crédito o débito, además del soporte requerido",
  reglaSi "206-A" .obliga "sujeto que deduce" ["operación no dineraria cubierta por al menos 58 salarios mínimos según el cómputo del artículo"]
    "Formalizar en contrato escrito, escritura pública u otro documento civil o mercantil admitido",
  reglaSi "207" .determina "copia impresa" ["imagen no modificable del original tributario reproducida por la Administración"]
    "Tiene el valor probatorio atribuido por el artículo",
  reglaSi "208" .determina "acta de Fedatario" ["acta suscrita conforme a las formalidades del Código"] "Tiene valor de prueba documental",
  reglaSi "209" .determina "libros de contabilidad" ["asientos respaldados por partidas y documentos que acreditan el origen"] "Constituyen elemento de prueba",
  reglaSi "210" .determina "preferencia probatoria" ["contradicción entre declaración tributaria y estados financieros"] "Prevalece el estado financiero sobre la declaración",
  reglaSi "211" .obliga autoridad ["liquidación de oficio requiere colaboración experta"] "Nombrar perito especializado en la materia",
  regla "212" .permite "contribuyente"
    (.y (alguna ["saldo a favor con derecho a devolución", "pago indebido o en exceso"])
      (.hecho "dentro de dos años del vencimiento para declarar o de la fecha del pago, según corresponda"))
    "Solicitar la devolución",
  reglaSi "212" .determina "tercero no inscrito" ["cobro indebido de tributo, retención o percepción soportado por tercero no inscrito"]
    "Su acción se rige por el derecho común, con la posibilidad de petición del sujeto pasivo en los términos del artículo",
  regla "213" .determina "acción de devolución" (salvo ["término del art. 212 vencido"] ["solicitud tempestiva", "aplicación de saldo procedente ejercida"])
    "Caduca la acción de devolución",
  reglaSi "214" .permite autoridad ["solicitud de devolución"] "Comprobar existencia, cuantía y procedencia del saldo y hechos relevantes",
  reglaSi "215" .obliga autoridad ["solicitud de devolución o compensación procedente"]
    "Resolver dentro de sesenta días hábiles de la solicitud, previas las compensaciones aplicables",
  regla "216" .obliga autoridad (alguna ["suma ya devuelta, compensada, aplicada o imputada", "solicitud improcedente según art. 216"])
    "Denegar devolución o compensación mediante resolución sin más trámite",
  regla "217" .prohibe "registro público"
    (salvo ["instrumento sujeto a control del art. 218"] ["solvencia comprobada", "autorización procedente", "condición de no contribuyente demostrada"])
    "Inscribir el instrumento",
  regla "218" .obliga "interesado en acto o trámite del artículo"
    (salvo ["acto sujeto al art. 218"] ["suspensión o excepción aplicable al acto"])
    "Comprobar solvencia, autorización previa o condición de no contribuyente conforme al supuesto",
  reglaSi "219" .obliga autoridad ["petición de interesado legitimado", "requisitos del certificado procedente acreditados"]
    "Expedir constancia de solvencia, autorización o constancia de no contribuyente según corresponda",
  reglaSi "220" .obliga "notario" ["escritura o acto sujeto a advertencia en materia de solvencia"] "Advertir lo exigido sobre la constancia o autorización e incorporar la advertencia conforme al artículo",
  reglaSi "221" .permite "solicitante de autorización" ["garantía de tipo admitido"] "Ofrecer garantía para asegurar el cumplimiento de la deuda tributaria",
  reglaSi "222" .obliga autoridad ["calificación de garantía"] "Verificar suficiencia, eficacia y mínimo aplicable y autorizar la aceptación por resolución razonada si procede",
  reglaSi "223" .obliga "depositante de garantía en dinero" [] "Depositar a favor del Fisco en colecturía del Servicio de Tesorería",
  reglaSi "224" .deroga "Código Tributario" [] "Artículo derogado por el D.L. 497, según la nota (2)",
  reglaSi "225" .deroga "Código Tributario" [] "Artículo derogado por el D.L. 497, según la nota (2)"
]

end CodigoTributario
