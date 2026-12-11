# Formalización ampliada de los tres reglamentos

El objetivo es pasar del inventario de referencias a reglas verificables. Cada regla vincula hechos de un caso con una consecuencia normativa; se conserva el decreto, artículo y ordinal de la disposición que motiva la interpretación. Los ordinales identifican párrafos o agrupaciones temáticas de literales dentro del artículo, no constituyen un mapa exhaustivo de todos los literales. Los resultados de Lean certifican la derivación desde las premisas y reglas modeladas, **no** la corrección de la interpretación jurídica ni su vigencia.

## Fuentes y reproducibilidad

* RAC (D.E. 117, 11/12/2001, D.O. 234, tomo 353): [PDF de eRegulations](https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf), SHA-256 `9960bff0d65e4a14dd6b0230b96c54be96ad5e33b2e88f7f40423b0a51b16f5d`. [Texto extraído](reglamento-codigo-eregulations.txt), con páginas numeradas; extracción con `pdftotext -layout`. La lectura 199 y la discrepancia del artículo 84 en RAC 147 se conservan tal como aparecen en esa edición, sin corregir el original.
* RIR (D.E. 101, 21/12/1992, D.O. 235, tomo 317): [compilación del TAIIA](https://www.taiia.gob.sv/wp-content/uploads/2023/08/REGLAMENTO-DE-LA-LEY-DEL-IMPUESTO-SOBRE-LA-RENTA.pdf). La lectura accesible por índice PDF incluye reformas DE 8, 39 y 117. El texto conserva el artículo 84 y marca el 119 como derogado; ello corrobora la lectura de Hacienda, pero no sustituye el Diario Oficial.
* RIVA (D.E. 83, 22/9/1992, D.O. 174, tomo 316): [compilación publicada por el Ministerio de Salud](https://asp.salud.gob.sv/regulacion/pdf/docexternos/83%20Reglamento%20de%20la%20Ley%20de%20IVA.pdf), con notas de DE 60, 10 y 117.
* Leyes comparadas: [Código Tributario](codigo-tributario-oea.txt), [Ley de Renta](ley-impuesto-renta-oea.txt) y [Ley de IVA](ley-iva-oea.txt), corte histórico diciembre de 2009. Las descargas directas de los PDF de Renta e IVA devolvieron páginas de error; se consultaron mediante el índice de búsqueda, no se afirma haber archivado esos PDF.

## Cobertura inicial formalizada

| Reglamento | Identificadores | Modelo parcial | Derogación consultada | Discrepancia documental |
|---|---:|---:|---:|---:|
| RAC | 148 | 148 | 0 | 0 |
| RIR | 145 | 36 | 107 | 2 |
| RIVA | 52 | 26 | 26 | 0 |
| Total | 345 | 210 | 133 | 2 |

No quedan identificadores solamente en el nivel referencial o de cotejo parcial. Esto no implica que se hayan modelado todas las cláusulas. Las 133 derogaciones no se tratan como reglas simultáneamente aplicables; los arts. RIR 84 y 119 quedan en discrepancia documental aun cuando se representa el contenido disponible del 84. Las reglas son deliberadamente parciales en artículos con requisitos múltiples o fuentes jurídicas externas.

Los módulos [ClausulasRAC](../CodigoTributario/Reglamentos/ClausulasRAC.lean), [ClausulasRentaIva](../CodigoTributario/Reglamentos/ClausulasRentaIva.lean) y [ClausulasIntegradas](../CodigoTributario/Reglamentos/ClausulasIntegradas.lean) exponen reglas con antecedentes y consecuencias mediante `lake exe reglamentos`, en los campos `reglasClausulasRAC`, `reglasClausulasRentaIva` y `enlacesClausulas`. El cierre común usa el motor deductivo certificado; incluye pruebas encadenadas sobre suministros al trabajador (RIR 28/RAC 97), documentación de exportaciones y autoconsumo. Los comprobantes de existencia de reglas y las regresiones se ejecutan en CI. Los átomos negativos representan hechos aportados, no inferencias por ausencia.

## Nuevos hallazgos

| Disposiciones | Resultado |
|---|---|
| RAC 61 / CT 131 | Diferencia de plazo para informar nombramiento inicial de auditor: 30 días calendario frente a 10 hábiles. Ejemplo: 21 calendario y 15 hábiles. |
| RAC 70 / CT 134(a) | Diferencia de plazo del dictamen de la sociedad que acuerda fusionarse; seis meses desde acuerdo frente a dos meses desde cierre. |
| RAC 79 / RAC 76, 78 | Se cita un literal inexistente; el artículo 78(c) contiene la descripción pertinente. |
| RAC 125(c) / RAC 116, 119 | Se citan literales inexistentes de un artículo sobre notificación en vez de las características de un inmueble. La posible referencia de destino es 119(a–c). |
| RIVA 26 / LIVA 71 / CT 107 | En una venta no sujeta de activo fijo entre contribuyentes, fuera del giro y tras cuatro años, la regla reglamentaria autónoma permite otro documento frente al comprobante fiscal de ley, bajo las premisas declaradas. |

Las diferencias de plazos y documentos son condicionales; las dos referencias internas son defectos del texto consultado que requieren confirmación en el Diario Oficial. No se suman como contradicciones jurídicas firmes. El informe generado conserva los 19 hallazgos previos.

## Límites y continuación

Las fuentes históricas de los tres decretos se han podido leer, pero no se ha reconstruido su historia completa de reformas. Para cerrar la fase en sentido jurídico y de cobertura de cláusulas falta desagregar los requisitos técnicos agrupados (en particular RAC 2, 41–55, 65–68, 78–88 y 120–125), comprobar todos los ordinales, contrastar las normas externas (Notariado, Comercio, Contaduría, transferencia inmobiliaria y ley del tribunal de apelaciones), completar las fórmulas no representadas numéricamente y verificar las fechas de aplicación, derogación y transición contra las publicaciones oficiales. No se debe marcar fase 2 como concluida hasta que estas tareas se realicen.

## Modelos cuantitativos adicionales

El módulo [ClausulasCalculos](../CodigoTributario/Reglamentos/ClausulasCalculos.lean) incorpora cálculos exactos de recobro de bienes (RIR 13), intereses y reintegro del precio de rentas vitalicias (RIR 25, con dominio explícito), proporción de obras plurianuales (RIR 27), renta de seguros y exportaciones (RIR 33–34), conversión aduanera (RIVA 18), remanente de crédito (RIVA 24), cuota histórica por inventarios (RIVA 50) y multa por declaración tardía (RAC 136/CT 238). No atribuye deducciones a partidas no comprobadas ni extrapola el régimen transitorio de 1992 a otros años.

## Segunda pasada: literales, numerales y cronología reglamentaria

Se incorporan 290 reglas con coordenadas textuales de 37 artículos del RAC en
[DetalleRAC](../CodigoTributario/Reglamentos/DetalleRAC.lean), y 45 reglas de Renta e IVA en
[DetalleRentaIva](../CodigoTributario/Reglamentos/DetalleRentaIva.lean).
Estas reglas forman parte del cierre deductivo común y se exportan con el literal
y un ordinal interno separado. Se prueba explícitamente, entre otros:
los subtotales de tiquetes solo cuando el giro lo requiere, la no comparación de
estados financieros de períodos menores de un año, documentos de equipos donados,
deducciones de seguros con su correspondiente hecho y distribución de créditos
fiscales no identificables de exportadores con ventas locales.

El [inventario de marcadores RAC](inventario-literales-rac.json) conserva 301
candidatos de literales/numerales extraídos de la copia archivada, con página,
línea y sangría. Es un índice de revisión, no una certificación de que cada
marcador tenga ya una interpretación completa. Las frases sin marcador,
subcondiciones, referencias externas y demás literales todavía requieren
revisión semántica. No debe inferirse completitud por el número de reglas.

### Cotejo de reformas

[VigenciaReglamentaria](../CodigoTributario/Reglamentos/VigenciaReglamentaria.lean)
registra los decretos y publicaciones de los tres reglamentos: tres emisiones
y seis relaciones de reforma, incluidas las dos derogatorias de D.E. 117.
Las fechas iniciales se calculan usando los artículos 144 RIR, 52 RIVA y 148 RAC
(ocho días después de la publicación), sin extrapolar esta cláusula a otros
decretos. La consulta de fecha separa 131 derogaciones coincidentes desde
el 19/12/2001, dos derogaciones anteriores de fecha de efecto todavía no cotejada,
dos discrepancias y 210 identificadores sin vigencia integral certificada.
Se demuestra en Lean que la clasificación de derogación de 2001 no se aplica
retroactivamente antes de esa fecha.

| Decreto | Emisión | D.O. fecha, número y tomo | Efecto documentado |
|---|---|---|---|
| 8 (RIR) | 08/01/1993 | 21/01/1993, 14, 318 | Notas RIR 32 y 141, supresión inciso tercero de 141. |
| 39 (RIR) | 15/04/1993 | 15/04/1993, 68, 319 | Notas RIR 12, 16, 18 y 33. |
| 60 (RIVA) | 07/06/1993 | 28/07/1993, 142, 320 | Notas RIVA 2, 28, 29, 30, 36, 45 y 50. |
| 10 (RIVA) | 02/02/1996 | 09/02/1996, 28, 330 | Nota RIVA 30. |
| 117 (RAC, RIR, RIVA) | 11/12/2001 | 11/12/2001, 234, 353 | Lista de derogaciones desde entrada en vigor calculada. |

La [copia judicial de D.E. 117](https://www.jurisprudencia.gob.sv/DocumentosBoveda/D/2/2000-2009/2001/12/89024.PDF)
incluye tanto RIR 84 como 119, a diferencia de Hacienda (119, no 84) y
eRegulations (84 y lectura anómala 199). La discrepancia no se declara resuelta.
La [Sala de lo Contencioso Administrativo, 593-2013](https://www.jurisprudencia.gob.sv/DocumentosBoveda/D/1/2010-2019/2018/10/D336C.PDF)
corrobora la derogación de los arts. RIR 45, 69 y 70 y explica la transición
de procedimientos; refuerza que fecha de derogación y aplicación a un trámite
anterior son preguntas distintas.

Se buscaron reformas posteriores en el índice de Hacienda y el portal judicial
sin encontrar un decreto posterior que modifique expresamente estos tres
reglamentos. Esto **no** demuestra su ausencia ni sustituye la revisión del
Diario Oficial. Las reformas de las leyes habilitantes pueden afectar la
aplicabilidad reglamentaria aunque el texto reglamentario no cambie.
Las fechas de efecto de D.E. 8, 39, 60 y 10 y el texto previo a sus reformas
siguen pendientes de cotejo de los decretos originales. La fase no se cierra.

## Tercera pasada: inventario verificable de cláusulas

La revisión añade 284 reglas: 161 RAC y 123 RIR/RIVA. El detalle acumulado
contiene 451 reglas RAC y 168 RIR/RIVA; junto con la primera modelización
se agregan 1.216 reglas y enlaces en esta propuesta. Las nuevas reglas
separan definiciones, obligaciones documentales, tipos de sujetos, condiciones
de deducciones y requisitos concurrentes de reincidencia, entre otros.

El [registro de cobertura de marcadores](cobertura-proposiciones-rac.json)
coteja los 301 candidatos del RAC: 287 marcadores con reglas explícitas,
11 encabezados con hijos y tres continuaciones de referencias, sin marcadores
no clasificados. Los identificadores numéricos enlazan con las reglas
exportadas por Lean; no aseguran que todas las proposiciones contenidas en
un marcador compuesto estén modeladas.

El [inventario de bloques del RAC](inventario-parrafos-rac.json) cubre los
148 artículos de la edición archivada y conserva los intervalos de líneas,
huellas SHA-256 y vínculos parciales a reglas de detalle y de primera pasada.
De 877 bloques documentales candidatos, 357 tienen vínculo explícito parcial,
244 tienen vínculo base parcial, 11 son encabezados con hijos, 9 son
introducciones de listas y 256 títulos estructurales. No quedan bloques sin
clasificación documental. Los vínculos siguen requiriendo cotejo semántico
para confirmar que cada proposición atómica está representada. CI comprueba
reproducibilidad de inventarios y existencia de sus vínculos a reglas.

Para RIR y RIVA se volvieron a consultar los textos oficiales indexados
(TAIIA, Ministerio de Salud); las descargas directas y sus alternativas
agotaron tiempo o devolvieron HTML, por lo que no se dispone todavía de
archivos locales completos con huella verificable. Los modelos adicionales
se refieren al texto visible de esas compilaciones, incluyendo RIR 84 como
texto disputado, sin atribuirle vigencia.

No se certifica cobertura semántica exhaustiva: los marcadores son un
subconjunto de las proposiciones, y las equivalencias de interpretación y
los bloques no numerados requieren cotejo. La verificación temporal es
independiente de esta tarea.
