import CodigoTributario.Cuantias

namespace CodigoTributario

open Cuantia (salarios puntos)

private def sancion (articulo : String) (ordinal : Nat) (conducta : String) (cuantia : Cuantia) : ReglaMulta :=
  ⟨⟨ct articulo, ordinal⟩, .hecho conducta, cuantia, none, .caso, []⟩

private def patrimonial (puntosBase minimo : Nat) : Cuantia :=
  .subsidiaria .patrimonioAjustado
    (.piso (puntos puntosBase .patrimonioAjustado) (salarios minimo)) (salarios 9)

private def minimo980 (puntosBase : Nat) (base : ConceptoMulta) : Cuantia :=
  .piso (puntos puntosBase base) (.colones 980)

/-- Cuantías de los arts. 235 a 240, vinculadas con sus literales y numerales. -/
def multasInscripcionYDocumentos : List ReglaMulta := [
  sancion "235" 2 "omisión de inscripción obligatoria" (salarios 3),
  sancion "235" 3 "inscripción extemporánea" (salarios 2),
  { sancion "235" 4 "cambio de dato básico sin informar a tiempo" (salarios 2) with
    supuesto := Condicion.salvo ["cambio de dato básico sin informar a tiempo"] ["cambio del lugar para recibir notificaciones"],
    referenciasAdicionales := [5] },
  sancion "235" 6 "error aritmético sancionable conforme al art. 235(d)"
    (.piso (puntos 1000 .diferenciaDeclaracion) (salarios 2)),
  sancion "235" 7 "información errónea en la inscripción" (salarios 2),
  sancion "235" 8 "dos o más números para el mismo registro" (salarios 4),
  sancion "236" 2 "omisión de número de inscripción cuando es exigible" (salarios 2),
  sancion "236" 3 "constancia o número falso de inscripción presentado" (salarios 4),
  sancion "236" 4 "uso de varios números o de uno ajeno en caso de identificación exigida" (salarios 4),
  sancion "237" 2 "lugar de notificaciones no fijado o informado en el medio obligatorio" (salarios 9),
  sancion "237" 3 "cambio de lugar para notificaciones no informado a tiempo en formulario" (salarios 9),
  sancion "237" 4 "cambio de lugar para notificaciones no informado a tiempo por apoderado" (salarios 5),
  sancion "237" 5 "cambio efectivo de domicilio, lugar o dirección no informado" (salarios 9),
  sancion "237" 6 "lugar de notificaciones falso, inexistente o incompleto informado" (salarios 9),
  sancion "238" 2 "omisión de declaración obligatoria" (.piso (puntos 4000 .impuestoDeterminado) (salarios 1)),
  { sancion "238" 4 "declaración con impuesto a pagar tardía hasta un mes" (puntos 500 .impuestoAPagarTardiamente) with referenciasAdicionales := [3, 8] },
  { sancion "238" 5 "declaración con impuesto a pagar tardía más de uno y hasta dos meses" (puntos 1000 .impuestoAPagarTardiamente) with referenciasAdicionales := [3, 8] },
  { sancion "238" 6 "declaración con impuesto a pagar tardía más de dos y hasta tres meses" (puntos 1500 .impuestoAPagarTardiamente) with referenciasAdicionales := [3, 8] },
  { sancion "238" 7 "declaración con impuesto a pagar tardía más de tres meses" (puntos 2000 .impuestoAPagarTardiamente) with referenciasAdicionales := [3, 8] },
  { sancion "238" 8 "declaración extemporánea sin impuesto a pagar" (salarios 1) with referenciasAdicionales := [3] },
  sancion "238" 9 "declaración incorrecta" (.piso (puntos 2000 .impuestoImpago) (salarios 1)),
  sancion "238" 10 "error aritmético sancionable conforme al art. 238(d)" (puntos 1000 .diferenciaDeclaracion),
  sancion "238" 11 "declaración con datos omitidos, inexactos o incompletos de los literales del art. 95 enumerados" (salarios 2),
  sancion "238" 12 "declaración de IVA con datos del art. 115-A omitidos, inexactos o incompletos" (salarios 4),
  { sancion "238-A" 2 "omisión de estados, conciliaciones o justificantes de renta" (patrimonial 50 1) with referenciasAdicionales := [7] },
  { sancion "238-A" 3 "presentación tardía de estados, conciliaciones o justificantes de renta" (patrimonial 20 1) with referenciasAdicionales := [7] },
  { sancion "238-A" 4 "estados, conciliaciones o justificantes de renta incompletos o defectuosos" (patrimonial 20 1) with referenciasAdicionales := [7] },
  { sancion "238-A" 5 "estado o declaración de renta incongruente con libros y justificantes" (patrimonial 20 1) with referenciasAdicionales := [7] },
  { sancion "238-A" 6 "cifras de estados presentados a entidades financieras o registros difieren de las fiscales" (patrimonial 20 1) with referenciasAdicionales := [7] },
  { sancion "238-B" 2 "declaración patrimonial omitida o extemporánea" (.piso (puntos 100 .patrimonio) (salarios 6)) with referenciasAdicionales := [4] },
  { sancion "238-B" 3 "declaración patrimonial con datos incompletos o requisitos técnicos incumplidos" (.piso (puntos 50 .patrimonio) (salarios 6)) with referenciasAdicionales := [4] },
  { sancion "239" 2 "omisión de emisión o entrega de documento fiscal exigido"
      (.piso (puntos 5000 .montoOperacion) (salarios 2)) with unidad := .documento },
  { sancion "239" 3 "valores del documento del emisor difieren del documento del adquirente o prestatario"
      (.piso (puntos 5000 .montoOperacion) (salarios 2)) with unidad := .documento, referenciasAdicionales := [2] },
  { sancion "239" 4 "documento obligatorio sin los requisitos o especificaciones formales"
      (.piso (puntos 3000 .montoOperacion) (salarios 2)) with unidad := .documento },
  sancion "239" 5 "crédito fiscal por alimentos o víveres a contribuyente fuera del giro de restaurante o similar"
    (.piso (puntos 1000 .montoOperacion) (salarios 1)),
  { sancion "239" 6 "numeración de documento duplicada y no declarada"
      (.piso (puntos 2500 .montoNoDeclarado) (.colones 490)) with unidad := .documento },
  { sancion "239" 7 "uso de máquina o sistema no autorizado para emitir tiquetes" (salarios 3) with unidad := .equipo },
  { sancion "239" 8 "traslado de máquina o sistema sin autorización previa" (salarios 3) with unidad := .equipo, referenciasAdicionales := [7] },
  { sancion "239" 9 "conducta del literal 239(f) respecto de máquinas de control o factura simplificada" (salarios 5) with unidad := .equipo },
  sancion "239" 10 "factura agrupa operaciones de distintos adquirentes o prestatarios"
    (.piso (puntos 5000 .montoOperacion) (salarios 2)),
  { sancion "239" 11 "uso para tiquetes de equipo desautorizado por incumplimiento legal" (salarios 3) with unidad := .equipo },
  { sancion "239" 12 "máquina o sistema no retirado dentro del plazo ordenado"
      (.suma (salarios 3) (.producto (.escala (3 / 10) (.base .salarioMinimoMensual)) (.base .diasDeAtraso))) with unidad := .equipo },
  sancion "240" 2 "comprobante de impresión defectuoso o con documentación no conservada" (salarios 4),
  sancion "240" 3 "impresión sin requisitos o formalidades legales" (salarios 4),
  sancion "240" 4 "listado de clientes de imprenta omitido, tardío o incompleto" (salarios 4)
]

/-- Cuantías de los arts. 241 a 245. El patrimonio ajustado es el del balance aplicable
menos el superávit por revalúo no realizado. -/
def multasInformacionYControl : List ReglaMulta := [
  { sancion "241" 2 "negativa, omisión u ocultamiento de información tributaria requerida" (patrimonial 50 1) with referenciasAdicionales := [14, 15, 16, 17] },
  { sancion "241" 3 "información tributaria requerida presentada fuera de plazo" (patrimonial 50 1) with referenciasAdicionales := [14, 15, 16, 17] },
  { sancion "241" 4 "información tributaria presentada sin requisitos o por medio incorrecto" (patrimonial 50 1) with referenciasAdicionales := [14, 15, 16, 17] },
  { sancion "241" 5 "información tributaria falsa, inexistente, incompleta, alterada o simulada" (patrimonial 50 1) with referenciasAdicionales := [14, 15, 16, 17] },
  { sancion "241" 6 "informe de retención, anticipo o percepción omitido, tardío o defectuoso" (patrimonial 10 1) with referenciasAdicionales := [14, 15, 16, 17] },
  sancion "241" 7 "aviso de pérdida o inutilización omitido o tardío, o falta de entrega oportuna para anulación" (salarios 4),
  { sancion "241" 8 "transmisión electrónica de operaciones o registros omitida, tardía o defectuosa"
      (.subsidiaria .patrimonioAjustado (puntos 50 .patrimonioAjustado) (salarios 9)) with referenciasAdicionales := [14, 15, 16, 17] },
  { sancion "241" 9 "informe o listado del art. 124 omitido, tardío o defectuoso" (patrimonial 10 3) with referenciasAdicionales := [14, 15, 16, 17] },
  { sancion "241" 10 "informe del art. 120-B omitido, tardío o defectuoso, o incumplimiento del art. 120-A" (patrimonial 10 1) with referenciasAdicionales := [14, 15, 16, 17] },
  sancion "241" 11 "incumplimiento del art. 121 por funcionario obligado o del art. 122 por notario" (salarios 5),
  { sancion "241" 12 "información del art. 125 omitida, tardía, incompleta o defectuosa" (patrimonial 10 4) with referenciasAdicionales := [14, 15, 16, 17] },
  { sancion "241" 13 "información del art. 122-A omitida, tardía, incompleta o defectuosa" (patrimonial 50 4) with referenciasAdicionales := [14, 15, 16, 17] },
  { sancion "241-A" 1 "incumplimiento de deber de exhibición o control del art. 126" (patrimonial 50 4) with referenciasAdicionales := [2, 3, 4, 5] },
  sancion "242" 2 "libros o registros obligatorios omitidos o llevados indebidamente" (salarios 4),
  sancion "242" 3 "operaciones omitidas del registro o asientos falsos, inexactos o incompletos" (salarios 9),
  sancion "242" 5 "atraso superior a dos meses en contabilidad de renta o registros especiales"
    (.tope (.suma (.colones 4970) (.escala 70 (.base .diasDeAtraso))) (salarios 20)),
  sancion "242" 6 "atraso superior a quince días calendario en registros del IVA"
    (.tope (.suma (.colones 4970) (.escala 490 (.base .diasDeAtraso))) (salarios 9)),
  sancion "242" 7 "asientos respaldados con documento fiscal falso, simulado o alterado"
    (.piso (puntos 3000 .montoOperacion) (salarios 9)),
  { sancion "242" 8 "libros o registros mantenidos en lugar no permitido" (salarios 9) with limiteSuperior := some (salarios 16) },
  { sancion "242" 9 "libros o registros no presentados o exhibidos dentro del plazo concedido"
      (patrimonial 50 20) with referenciasAdicionales := [10] },
  { sancion "243" 2 "registros de inventario obligatorios omitidos" (patrimonial 50 9) with referenciasAdicionales := [7] },
  { sancion "243" 3 "registros de inventario incumplen los arts. 142 y 142-A" (patrimonial 50 9) with referenciasAdicionales := [7] },
  { sancion "243" 4 "método de valuación ajeno al art. 143 sin autorización previa" (patrimonial 50 9) with referenciasAdicionales := [7] },
  { sancion "243" 5 "inventario físico del cierre omitido o parcial" (patrimonial 50 9) with referenciasAdicionales := [7] },
  { sancion "243" 6 "formulario o detalle de inventario físico omitido, tardío o por medio no previsto" (patrimonial 50 9) with referenciasAdicionales := [7] },
  sancion "244" 2 "inicio de actividades no informado en plazo" (salarios 2),
  sancion "244" 3 "aviso de inicio de actividades incompleto o incorrecto" (salarios 4),
  sancion "244" 4 "extravío de documentos legales del IVA sin informar a tiempo"
    (.tope (.escala 70 (.base .documentosExtraviados)) (salarios 9)),
  sancion "244" 5 "contabilidad no reconstruida dentro del plazo concedido"
    (.tope (.suma (.colones 4970) (.escala 490 (.base .mesesOFraccionesDeAtraso))) (salarios 16)),
  sancion "244" 7 "contratación de contador sin documentación del art. 149-B" (salarios 4),
  sancion "244" 8 "aclaraciones, información o ampliaciones requeridas no proporcionadas" (salarios 4),
  { sancion "244" 9 "lugar físico de libros o registros no informado en plazo" (patrimonial 50 20) with referenciasAdicionales := [16] },
  sancion "244" 10 "cese definitivo no informado en plazo" (salarios 4),
  { sancion "244" 11 "numeración de documentos no solicitada o estado de origen y aplicación de fondos omitido, tardío o incompleto"
      (patrimonial 50 4) with referenciasAdicionales := [16] },
  { sancion "244" 12 "constancia de retención de renta omitida, tardía o defectuosa" (salarios 1) with unidad := .constancia },
  sancion "244" 13 "incumplimiento del art. 244(k) relativo a solvencia, numeración de renta o informe de donaciones" (salarios 4),
  { sancion "244" 14 "informe de operaciones con relacionados o de régimen fiscal especial omitido, tardío o defectuoso"
      (patrimonial 50 3) with referenciasAdicionales := [16] },
  { sancion "244" 15 "representante permanente domiciliado no constituido o no mantenido"
      (patrimonial 50 4) with referenciasAdicionales := [16] },
  { sancion "245" 2 "negativa, oposición u obstaculización de verificación, inspección o control"
      (patrimonial 100 9) with referenciasAdicionales := [9, 10] },
  { sancion "245" 4 "ocultación o destrucción de pruebas o antecedentes comprendidos en el art. 245(b)"
      (patrimonial 200 9) with referenciasAdicionales := [9, 10] },
  { sancion "245" 5 "acceso denegado a establecimientos o lugares de registros conforme al art. 245(c)"
      (patrimonial 100 9) with referenciasAdicionales := [9, 10] },
  { sancion "245" 6 "documentación o registros no conservados o destruidos antes de plazo"
      (patrimonial 200 9) with referenciasAdicionales := [9, 10] },
  sancion "245" 7 "libros, registros o documentación conservados sin orden" (salarios 2)
]

/-- Cuantías de retenciones, anticipos y auditoría fiscal de los arts. 246 a 249-A. -/
def multasRetencionesYDictamen : List ReglaMulta := [
  { sancion "246" 2 "impuesto retenido o percibido y no enterado" (minimo980 10000 .montoRetenidoNoEnterado) with referenciasAdicionales := [6] },
  { sancion "246" 3 "retención o percepción obligatoria omitida" (minimo980 7500 .montoNoRetenido) with referenciasAdicionales := [6] },
  { sancion "246" 4 "entero tardío de retención o percepción" (minimo980 5000 .montoEnteradoTarde) with referenciasAdicionales := [6] },
  { sancion "246" 5 "entero oportuno inferior a la retención o percepción debida" (minimo980 3000 .montoFaltante) with referenciasAdicionales := [6] },
  sancion "246-A" 2 "contribución de conservación vial no enterada por agente" (puntos 10000 .montoRetenidoNoEnterado),
  sancion "246-A" 3 "contribución de conservación vial enterada tarde por agente" (puntos 5000 .montoEnteradoTarde),
  sancion "246-A" 4 "contribución vial no pagada al proveedor por mal uso de exclusión DIF" (puntos 10000 .contribucionVialNoPagada),
  sancion "246-A" 5 "devolución de contribución vial cobrada o solicitada indebidamente o en exceso" (puntos 10000 .devolucionIndebidaSolicitada),
  { sancion "247" 2 "omisión de entero del anticipo obligatorio" (minimo980 7500 .anticipoOmitido) with referenciasAdicionales := [6] },
  { sancion "247" 3 "entero extemporáneo del anticipo" (minimo980 5000 .montoEnteradoTarde) with referenciasAdicionales := [6] },
  { sancion "247" 4 "entero incompleto del anticipo en plazo" (minimo980 3000 .montoFaltante) with referenciasAdicionales := [6] },
  { sancion "247" 5 "omisión de declaración del anticipo" (minimo980 5000 .anticipoOmitido) with referenciasAdicionales := [6] },
  sancion "248" 2 "dictamen omitido conforme al plazo de un año del art. 248(a)" (salarios 12),
  sancion "248" 3 "dictamen y anexos presentados fuera del plazo aplicable" (salarios 9),
  sancion "248" 4 "dictamen incumple los requisitos del art. 132" (salarios 4),
  sancion "248" 5 "incumplimiento de los literales a), b), c), d) o f) del art. 135" (salarios 5),
  sancion "248" 6 "incumplimiento del literal e) del art. 135" (salarios 12),
  { sancion "248" 7 "impuesto complementario de sujeto dictaminado superior al 30 % del declarado" (puntos 500 .impuestoComplementario) with
    supuesto := Condicion.salvo ["impuesto complementario de sujeto dictaminado superior al 30 % del declarado", "impuesto complementario determinado firme"]
      ["error excusable"] },
  { sancion "248" 8 "impuesto original determinado en fiscalización" (puntos 500 .impuestoDeterminado) with
    supuesto := Condicion.salvo ["impuesto original determinado en fiscalización", "impuesto original determinado firme"] ["error excusable"] },
  { sancion "249" 2 "auditor omitido o nombrado fuera del plazo legal" (patrimonial 50 4) with referenciasAdicionales := [5] },
  { sancion "249" 3 "nombramiento o renuncia de auditor no informados en plazo" (patrimonial 10 4) with referenciasAdicionales := [5] },
  { sancion "249" 4 "información del art. 133 omitida o incompleta ante el auditor nombrado" (patrimonial 10 4) with referenciasAdicionales := [5] },
  sancion "249-A" 2 "incumplimiento de obligaciones al que remite el literal 249-A(a)" (salarios 5),
  sancion "249-A" 3 "informe de autorizaciones o modificaciones del contador omitido o tardío" (salarios 5)
]

private def sancionTardia (ordinal puntosBase : Nat) (tramo : String) : ReglaMulta :=
  { sancion "262-A" ordinal tramo (.piso (puntos puntosBase .multaEstipulada) (salarios 3)) with
    supuesto := Condicion.salvo ["cumplimiento extemporáneo sujeto a sanción administrativa", tramo]
      ["declaración tributaria extemporánea regida por art. 238"],
    referenciasAdicionales := [1, 6, 7] }

/-- Multas especiales, genéricas y factores sobre la multa estipulada. -/
def multasEspecialesYAjustes : List ReglaMulta := [
  { sancion "173-A" 9 "decomiso con multa procedente conforme al art. 173-A"
      (puntos 6500 .valorMercaderia) with referenciasAdicionales := [8, 13] },
  sancion "252" 1 "defraudación tributaria acreditada" (puntos 10000 .impuestoDefraudado),
  { sancion "253" 1 "evasión por declaración omitida o incorrecta" (.piso (puntos 2500 .tributoAPagar) (.colones 4970)) with
    supuesto := Condicion.salvo ["evasión por declaración omitida o incorrecta", "determinación administrativa de la base imponible"]
      ["evasión intencional del art. 254", "error excusable"], referenciasAdicionales := [2] },
  sancion "254" 1 "intento de producir o facilitación de evasión total o parcial"
    (.piso (puntos 5000 .tributoAPagar) (salarios 9)),
  sancion "256" 1 "infracción del art. 255 numeral 1" (puntos 6500 .valorMercaderia),
  sancion "257" 9 "reincidencia del art. 257 en centro hospitalario o educativo" (puntos 500 .ingresoBrutoMesAnterior),
  { sancion "258" 1 "obligación infringida sin sanción específica" (.colones 980) with
    supuesto := Condicion.salvo ["obligación infringida sin sanción específica"] ["infracción ocasiona omisión de pago"],
    limiteSuperior := some (.colones 4970) },
  { sancion "258" 1 "infracción ocasiona omisión de pago" (minimo980 5000 .impuestoImpago) with
    supuesto := Condicion.todas ["obligación infringida sin sanción específica", "infracción ocasiona omisión de pago"] },
  { sancion "261" 2 "subsanación voluntaria" (puntos 2500 .multaEstipulada) with
    supuesto := Condicion.salvo ["subsanación voluntaria"]
      ["requerimiento o emplazamiento previo", "auto de fiscalización notificado", "agravante del art. 262"] },
  { sancion "261" 3 "subsanación en plazo administrativo concedido" (puntos 7000 .multaEstipulada) with
    supuesto := Condicion.salvo ["subsanación en plazo administrativo concedido"] ["agravante del art. 262"] },
  { sancion "262" 2 "reincidencia en sanción pecuniaria" (puntos 17500 .multaEstipulada) with
    supuesto := Condicion.salvo ["reincidencia", "sanción pecuniaria"] ["sanción específica por reincidencia"],
    referenciasAdicionales := [4] },
  { sancion "262" 3 "reiteración de la misma obligación sin sanción firme previa" (puntos 15000 .multaEstipulada) with referenciasAdicionales := [4] },
  sancionTardia 2 3500 "retardo de hasta diez días",
  sancionTardia 3 5000 "retardo de más de diez y hasta veinte días",
  sancionTardia 4 7500 "retardo de más de veinte y hasta treinta días",
  sancionTardia 5 10000 "retardo de más de treinta días",
  sancion "275" 2 "afianzador no paga a tiempo ante el primer requerimiento" (puntos 1000 .montoAfianzado)
]

def multas : List ReglaMulta :=
  multasInscripcionYDocumentos ++ multasInformacionYControl ++ multasRetencionesYDictamen ++ multasEspecialesYAjustes ++ [
    ⟨⟨lisr "105-A", 1⟩, .hecho "omisión de declaración del anticipo",
      .piso (puntos 5000 .anticipoOmitido) (.colones 1000), none, .caso, []⟩
  ]

def multasDe (articulo : ArticuloId) : List ReglaMulta :=
  multas.filter fun multa => multa.fuente.articulo == articulo

end CodigoTributario
