import CodigoTributario.Modelo

namespace CodigoTributario

open Condicion (alguna salvo)

/-- Título I. Disposiciones preliminares. -/
def reglasTituloI : List Regla := [
  reglaSi "1" .determina "Código Tributario" ["tributo interno bajo competencia de la Administración Tributaria"]
    "Son aplicables los principios y normas del Código Tributario",
  regla "2" .determina "relación tributaria"
    (salvo ["relación originada en un tributo estatal"] ["relación aduanera", "relación tributaria municipal"])
    "La relación se encuentra en el ámbito del Código Tributario",
  reglaSi "3" .obliga "Administración Tributaria" ["actuación tributaria"]
    "Observar justicia, igualdad, legalidad, celeridad, proporcionalidad, economía, eficacia y verdad material",
  reglaSi "4" .permite "administrado" [] "Presentar peticiones a la Administración Tributaria",
  reglaSi "4" .obliga "Administración Tributaria" ["petición presentada por el administrado"]
    "Comunicar por escrito la respuesta al administrado",
  reglaSi "4" .permite "administrado" ["ejercicio del derecho de contradicción"]
    "Usar medios de prueba admitidos, ofrecer y aportar pruebas, alegar su mérito e interponer recursos",
  reglaSi "4" .obliga "Administración Tributaria" ["ejercicio del derecho de contradicción"]
    "Conceder audiencia y plazo de defensa y emitir una decisión fundada",
  reglaSi "4" .permite "administrado" []
    "Acceder al expediente por sí o por representante o apoderado acreditado",
  regla "5" .determina "ordenamiento tributario"
    (alguna ["disposición constitucional", "ley, tratado o convención con fuerza de ley",
      "reglamento ejecutivo de aplicación", "jurisprudencia sobre constitucionalidad de ley tributaria"])
    "La disposición es fuente del ordenamiento tributario",
  reglaSi "5" .determina "ordenamiento tributario"
    ["tres sentencias uniformes e ininterrumpidas de un órgano indicado en el art. 5",
      "materias idénticas en casos semejantes"] "La doctrina legal es fuente supletoria",
  regla "6" .determina "reserva de ley"
    (alguna ["creación, modificación o supresión de tributo o definición de sus elementos",
      "otorgamiento de beneficio fiscal", "regulación de intereses, infracciones, sanciones o procedimientos",
      "regulación de facilidades o prórrogas de pago", "regulación de la extinción de la obligación",
      "modificación de la caducidad o prescripción tributaria", "establecimiento de preferencias o garantías"])
    "La materia requiere ley",
  reglaSi "7" .obliga "intérprete" ["interpretación de norma tributaria"]
    "Aplicar los criterios admitidos en derecho en el contexto de la Constitución",
  reglaSi "7" .prohibe "intérprete" ["interpretación de norma tributaria"]
    "Extender por analogía el hecho imponible o las exenciones más allá de sus términos estrictos",
  reglaSi "7" .obliga "intérprete" ["término no definido en el ordenamiento tributario"]
    "Emplear el sentido jurídico, técnico o usual que corresponda",
  reglaSi "8" .obliga "intérprete" ["caso sin solución en el Código y sin solución en la ley tributaria específica"]
    "Aplicar los principios materiales y formales tributarios y, en su defecto, los compatibles de otras ramas",
  regla "9" .determina "conflicto de normas"
    (salvo ["conflicto de norma tributaria con norma de otra índole"] ["disposición constitucional en conflicto"])
    "Predominan en su orden el Código y las leyes tributarias de la materia específica",
  reglaSi "10" .determina "plazo del Código" [] "El plazo es perentorio",
  regla "10" .determina "plazo de procedimiento"
    (.y (.hecho "vencimiento de un plazo de procedimiento") (alguna ["día inhábil", "día de asueto"]))
    "El plazo se extiende al primer día hábil siguiente",
  reglaSi "10" .determina "plazo en días" ["plazo en días", "notificación del acto administrativo"]
    "Se cuentan días hábiles a partir del día siguiente al de la notificación",
  reglaSi "10" .determina "plazo en meses o años" ["plazo en meses o años"]
    "Vence en la fecha equivalente o en el último día del mes si no hay día equivalente",
  reglaSi "10" .determina "fracción de mes" ["tiempo excedente al último mes completo"]
    "El tiempo excedente constituye fracción de mes",
  reglaSi "11" .determina "prestación"
    ["obligación impuesta por el Estado", "prestación en dinero para obtener recursos para fines estatales"]
    "La prestación es un tributo",
  reglaSi "12" .determina "tributo" [] "Los tributos se clasifican en impuestos, tasas y contribuciones especiales",
  reglaSi "13" .determina "tributo" ["tributo sin contraprestación", "hecho que manifiesta capacidad contributiva"]
    "El tributo es un impuesto",
  reglaSi "14" .determina "tributo" ["servicio público individualizado efectivo o potencial como hecho generador"]
    "El tributo es una tasa",
  reglaSi "14" .determina "contraprestación" ["pago del usuario por servicio no inherente al Estado"]
    "La contraprestación carece de la calidad de tasa",
  reglaSi "15" .determina "tributo" ["beneficio por obra pública o actividad estatal como hecho generador"]
    "El tributo es una contribución especial",
  reglaSi "15" .prohibe "Estado" ["contribución especial"]
    "Destinar su producto a un fin ajeno a financiar la obra o actividad que la genera",
  reglaSi "15" .determina "contribución de mejora" ["obra pública que valoriza inmuebles"]
    "El límite total es el gasto de la obra y el individual es el incremento de valor del inmueble beneficiado",
  reglaSi "15" .determina "contribución de seguridad social" ["patrono o trabajador del grupo beneficiado"]
    "La prestación se destina a financiar el servicio de salud y previsión"
]

end CodigoTributario
