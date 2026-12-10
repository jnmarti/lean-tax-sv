# Fase I: artículos 35 y 37 de Renta

La [auditoría histórica congelada](../informes/historico-2009.json) corresponde al commit 1db804359d1c8a2bf855dbd30aca7541bed84dc6 y la ejecución 48451212359 (458 comprobaciones, 22 hallazgos). CI compara el JSON completo, no solo los totales. No se modifican los textos OEA ni sus fuentes.

## Fuentes y períodos

- Edición histórica: [artículos 35 y 37](ley-impuesto-renta-oea.txt#L1806-L1848), SHA-256 del PDF en README. No equivale automáticamente a la ley aplicable durante el ejercicio 2009.
- [D.L. 957](https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/9371A.HTML?embedded=true), 14/12/2011, D.O. 235, tomo 393, 15/12/2011. Arts. 3, 10(a), 11(a), 12: nueva tabla en dólares y derogación del segundo inciso del art. 35 desde el ejercicio 2012. El art. 37 también establece el 30 % para personas naturales, sucesiones y fideicomisos no domiciliados y excluye las rentas objeto de retención definitiva del cálculo.
- [D.L. 293, Diario Oficial](https://www.diariooficial.gob.sv/seleccion/31505#page=22), 30/04/2025, D.O. 79, tomo 447, art. 1: aumenta la base exenta de US$4.064 a US$6.600, conserva la cuota fija de US$212,12, modifica el exceso del segundo tramo y deja los restantes tramos intactos. El considerando II confirma la configuración del D.L. 957. El art. 3 dispone ocho días después de publicar: por consistencia con los cotejos anteriores, no se decide el 08/05/2025 y se consulta el nuevo texto desde el 09/05. Corte documental conservador 31/05/2025, no fecha de derogación.

Se consulta el texto y el ejercicio por separado. No se presume que la tabla publicada en mayo de 2025 sea automáticamente aplicable a cualquier liquidación anual 2025; falta cotejar instrucciones oficiales del ejercicio de transición. El cálculo solo representa la aplicación literal de la tabla a una base elegible ya determinada. Se conserva la moneda de cada versión. No se modelan deducciones, redondeo, retenciones definitivas o demás disposiciones. No se han descargado los PDF de los decretos para calcular sus huellas; se enlazan los textos oficiales y se conserva la huella del corpus histórico existente.

## Ejemplo

Para una base imponible elegible de US$6.600, la tabla del D.L. 293 da cero. Con US$6.600,01 da US$212,121 antes de redondeo. En US$9.142,86 da US$466,406 y en US$9.142,87 da US$720,002. Estos saltos se conservan fielmente, no se corrigen por conveniencia matemática. Son observaciones del texto y no una declaración de inconstitucionalidad.

El hallazgo histórico del art. 35 no se elimina: su segundo inciso deja de ser candidato al comparar las reglas del ejercicio 2012. Una fecha posterior al corte produce incertidumbre. La consulta temporal de fase I no pretende sustituir ni actualizar los otros 21 hallazgos; no se comparte un conteo de conflictos vigentes.
