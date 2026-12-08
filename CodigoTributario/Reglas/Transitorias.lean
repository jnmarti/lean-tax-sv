import CodigoTributario.Modelo

namespace CodigoTributario

open Condicion (salvo todas)

/-- Título VI. Aplicación temporal, derogación y entrada en vigor del Código. -/
def reglasTituloVI : List Regla := [
  reglaSi "278" .permite "sujeto pasivo" ["existencia de documentos legales de IVA al entrar en vigor el Código", "numeración y tipo de documentos informados"]
    "Continuar usando los documentos hasta un año desde la vigencia inicial, sujeto a la prórroga del D.L. 672",
  regla "279" .determina "disposición tributaria anterior"
    (salvo ["disposición anterior aplicable a impuesto o contribución bajo competencia tributaria"]
      ["derogación expresa", "contradicción con el Código"])
    "La disposición sigue aplicándose en lo pertinente al entrar en vigor el Código",
  reglaSi "280" .determina "norma sustantiva" ["hecho generador periódico"] "Aplica desde el ejercicio de imposición de 2001",
  reglaSi "280" .determina "norma sustantiva" ["hecho generador instantáneo"] "Aplica desde el período de declaración siguiente a la entrada en vigor",
  reglaSi "280" .determina "trámite o plazo" ["inicio bajo ley precedente"] "Concluye conforme a la ley precedente",
  regla "280" .determina "norma procesal del Código" (salvo ["Código vigente"] ["actuación, etapa o plazo iniciado bajo ley precedente"])
    "Es inmediatamente aplicable al procedimiento",
  reglaSi "280-A" .permite "contribuyente autorizado a pagar renta a plazos"
    ["pago a plazos autorizado desde el ejercicio 2006", "condiciones del inciso tercero del art. 219 cumplidas"]
    "Obtener la autorización del art. 219",
  reglaSi "281" .deroga "disposición enumerada en el art. 281" ["entrada en vigor del Código"] "Queda derogada la disposición indicada",
  reglaSi "282" .determina "Decreto Legislativo 230" [] "Entra en vigor el 1 de enero de 2001"
]

private def nota (decreto : Nat) (numero : String) (modalidad : Modalidad) (sujeto : String)
    (requisitos : List String) (efecto : String) : Regla :=
  ⟨⟨decreto, numero⟩, todas requisitos, ⟨modalidad, sujeto, efecto⟩⟩

/-- Disposiciones de reforma o transición que reproduce la compilación. -/
def reglasOtrosDecretos : List Regla := [
  nota 730 "1" .determina "requerimiento del Código, art. 218(d) y (e)" []
    "Suspendido desde el 16 de junio hasta el 31 de diciembre de 2005",
  nota 936 "1" .determina "requerimiento del Código, art. 218(d) y (e)" []
    "Suspendido por treinta días hábiles desde el 1 de enero de 2006",
  nota 961 "1" .determina "suspensión del D.L. 936" [] "Prorrogada treinta días hábiles a partir del 9 de febrero de 2006",
  nota 984 "1" .determina "prórroga del D.L. 961" [] "Prorrogada sesenta días hábiles a partir del 22 de marzo de 2006",
  nota 672 "1" .determina "vigencia del Código, art. 278" [] "Prorrogada hasta el 31 de diciembre de 2002",
  nota 497 "83" .permite "contribuyente" ["documentos de IVA en existencia al entrar en vigor el D.L. 497", "informe y anexos remitidos en el plazo legal"]
    "Usar la numeración existente hasta su agotamiento",
  nota 497 "83" .obliga "contribuyente" ["uso transitorio de documentos existentes"]
    "Remitir números correlativos, orden de pedido y copia de comprobante de la imprenta en treinta días desde el día siguiente a la vigencia",
  nota 233 "89" .permite "contribuyente" ["máquina o sistema no conforme existente al entrar en vigor el D.L. 233"]
    "Usar durante un máximo de 180 días desde el día siguiente a la vigencia, sujeto a las sanciones correspondientes",
  nota 233 "89" .permite "sujeto pasivo" ["documentos legales de IVA en existencia al entrar en vigor el D.L. 233", "numeración y tipos informados en treinta días"]
    "Continuar usándolos hasta agotar la numeración autorizada",
  nota 233 "90" .obliga "gran contribuyente" ["deber de registro de inventarios del art. 142-A"]
    "Adecuar el sistema de información en cuatro meses desde el día siguiente a la vigencia",
  nota 233 "90" .obliga "contribuyente no clasificado como grande" ["deber de registro de inventarios del art. 142-A"]
    "Adecuar el sistema de información en doce meses desde el día siguiente a la vigencia",
  nota 233 "91" .obliga "gran contribuyente" ["nueva obligación de percepción del art. 163"]
    "Adecuar sistemas y aplicar la percepción en tres meses desde el día siguiente a la vigencia",
  nota 233 "92" .determina "declaración patrimonial del Código, art. 91" [] "Es obligatoria desde el ejercicio 2010",
  nota 233 "93" .determina "norma sustantiva de renta anual" [] "Aplica desde el ejercicio de imposición de 2010",
  nota 233 "93" .determina "norma sustantiva de obligación mensual cubierta" [] "Aplica desde el período de declaración siguiente a la entrada en vigor",
  ⟨⟨233, "93"⟩, salvo ["trámite o plazo iniciado bajo la ley precedente"] ["sometimiento expreso y voluntario a los procedimientos del D.L. 233"],
    ⟨.determina, "trámite o plazo", "Concluye conforme a la ley precedente"⟩⟩,
  nota 233 "93" .determina "interés moratorio" ["pago o entero extemporáneo comprendido en el literal c)"]
    "El período o plazo relevante debe iniciar a partir de la vigencia conforme al supuesto del literal c)",
  nota 233 "94" .determina "Decreto Legislativo 233" [] "Entra en vigor ocho días después de su publicación en el Diario Oficial"
]

end CodigoTributario
