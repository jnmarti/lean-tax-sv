# Hoja de ruta de la formalización tributaria

El objetivo es ampliar las relaciones jurídicas que pueden verificarse matemáticamente en Lean, no solo el número de artículos transcritos. La base histórica de diciembre de 2009 del Código Tributario, la Ley de Impuesto sobre la Renta y la Ley de IVA debe conservarse.

## Fases

- [ ] **1. Actualización y vigencia temporal de las tres leyes existentes (parcial; pendiente de fuentes).** Incorporar las reformas posteriores al corte de 2009 hasta una fecha de corte explícita, a partir de fuentes oficiales. Conservar las versiones históricas, fechas de publicación y entrada en vigor, derogaciones, disposiciones transitorias y trazabilidad de cada cláusula. Distinguir las normas simultáneamente aplicables y los hallazgos históricos, vigentes, corregidos o de vigencia incierta.
- [ ] **2. Reglamentos de aplicación (barrido referencial terminado; formalización en curso).** Incorporar el Reglamento de Aplicación del Código Tributario, el Reglamento de la Ley de Impuesto sobre la Renta y el Reglamento de la Ley del IVA. Investigar requisitos, plazos y cálculos incompatibles, teniendo en cuenta la jerarquía normativa.
- [ ] **3. Otros tributos internos y registro.** Incorporar la Ley de Impuesto sobre Transferencia de Bienes Raíces y la Ley del Registro y Control Especial de Contribuyentes al Fisco.
- [ ] **4. Regímenes especiales e incentivos.** Incorporar las leyes de Zonas Francas Industriales y de Comercialización, de Servicios Internacionales, de Fomento a la Innovación y Manufactura de Tecnologías y de Turismo; extender a otros incentivos fiscales pertinentes. Investigar el solapamiento de exenciones, condiciones de elegibilidad y plazos.
- [ ] **5. Tributos municipales, aduanas y recursos.** Incorporar la Ley General Tributaria Municipal y legislación municipal pertinente; CAUCA, RECAUCA, Ley de Simplificación Aduanera y Ley Especial para Sancionar Infracciones Aduaneras; Ley de Organización y Funcionamiento del Tribunal de Apelaciones de los Impuestos Internos y de Aduanas.
- [ ] **6. Impuestos específicos y contribuciones especiales.** Incorporar la legislación sobre alcohol, tabaco, bebidas, combustibles y demás tributos específicos pertinentes.

**Avance de la fase 1.** Las fases I–III de la migración temporal se incorporaron; el [inventario ampliado](fuentes/fase-iii.md) registra 35 publicaciones por ley. Sigue pendiente la adquisición de las compilaciones oficiales completas (la descarga falló), el cotejo de cláusulas restantes y el cierre independiente del Diario Oficial. Se difiere ese trabajo sin dar por terminada la fase ni certificar vigencia integral. No bloquea la fase 2: cada comparación deberá declarar su cobertura y vigencia.

**Avance de la fase 2.** Se inicia con el [piloto de jerarquía y reserva de ley](fuentes/reglamento-codigo-piloto.md), que coteja los arts. 1 y 2.1 del Reglamento de Aplicación del Código Tributario (D.E. 117). El [cotejo de los arts. 90 y 147](fuentes/reglamento-codigo-auditoria.md) incorpora dos remisiones invertidas, una divergencia documental y consultas deductivas certificadas sobre las obligaciones por pérdida de registros. Se incorporó el [cotejo parcial de Renta e IVA](fuentes/reglamentos-renta-iva.md), con la lista de derogaciones del art. 147, dos diferencias de cálculo, una exención condicionada y dos referencias derogadas. El [cotejo de requisitos y anticipos](fuentes/reglamentos-comparaciones.md) añade dos testigos sobre documentos escolares y autoconsumo, una concordancia sobre anticipos y dos controles numéricos del reintegro. El [cotejo de cuantías y retenciones](fuentes/reglamentos-cuantias.md) incorpora dos diferencias cuantitativas condicionadas y una sobre liquidación anual de no domiciliados, con controles de concordancia. El [inventario de 345 identificadores y barrido inicial](fuentes/reglamentos-cobertura.md) separa derogaciones, discrepancias documentales, modelos parciales, cotejos parciales y pendientes. La prioridad pasa a completar las cláusulas de los artículos parcialmente revisados y los pendientes por orden, sin certificar vigencia. El [barrido RAC 3–23](fuentes/reglamentos-rac-3-23.md) revisa 21 artículos y formaliza tres posibles conflictos sobre responsabilidad y compensación; quedaban 160 identificadores sin cotejo inicial. El [barrido referencial final](fuentes/reglamentos-barrido-final.md) los localiza y agrega tres comparaciones formalizadas (RAC 28, 45 y 135). No quedan identificadores sin clasificación inicial: 24 modelos parciales, 29 cotejos parciales, 157 cotejos referenciales, 133 derogaciones consultadas y 2 discrepancias documentales. Siguen pendientes el corpus completo, las reformas y la verificación de vigencia y transitorios.

## Criterios de aceptación

- Fuentes oficiales identificadas por decreto, Diario Oficial, fecha, artículo y cláusula; fechas de vigencia verificadas y dudas documentadas.
- Conservar versiones históricas y no mezclar reglas de períodos incompatibles. No inferir vigencia actual únicamente de una compilación.
- Extender el modelo deductivo y sus pruebas en Lean; distinguir la corrección matemática de la interpretación jurídica y la cobertura parcial.
- Mantener ejemplos reproducibles, pruebas de regresión, auditoría automática y compilación de CI. Los informes deben explicar los hallazgos en español claro, con enlaces directos a las disposiciones y sin afirmar contradicciones jurídicas no verificadas.
- Actualizar la documentación y la información pública del proyecto según la cobertura realmente alcanzada. No marcar una fase completa si faltan fuentes, reglas o validación; documentar el alcance exacto.

## Puntos de partida para la fase 1

- [Código Tributario, compilación con reformas hasta septiembre de 2024](https://sitio.aduana.gob.sv/wp-content/uploads/download-manager-files/C%C3%93DIGO-TRIBUTARIO-ACTUALIZADO-CON-EL-D.O.-N%C2%B0-178-TOMO-444-DE-FECHA-19-DE-SEPTIEMBRE-DEL-2024.pdf).
- [Reforma de renta de marzo de 2024](https://www.asamblea.gob.sv/leyes-y-decretos/view/5827).
- [Reforma de documentos tributarios de septiembre de 2024](https://asamblea.gob.sv/node/13291).

Estas referencias son puntos de partida, no una certificación de vigencia ni un inventario exhaustivo de reformas.
