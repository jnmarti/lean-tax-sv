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
