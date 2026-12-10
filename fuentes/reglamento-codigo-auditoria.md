# Auditoría de las remisiones y derogaciones del Reglamento del Código Tributario

## Fuentes y delimitación

D.E. 117, publicado el 11/12/2001, D.O. 234, tomo 353. Cotejo del Reglamento del Código Tributario (RAC) con la edición histórica del Código de diciembre de 2009. Se recuperó el texto de las cláusulas seleccionadas a través de los índices de documentos públicos; la descarga íntegra del PDF no se completó. Falta verificar en el Diario Oficial el texto promulgado, reformas posteriores y vigencia simultánea actual. No se presume la vigencia de las disposiciones de los reglamentos de 1992.

- [Ministerio de Hacienda](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5854_Reglamento%20aplicacion%20Codigo%20Tributario.pdf), art. 90 (págs. impresas 57–58), art. 147 (pág. 85).
- [Copia alojada por INDES](https://sgas.indes.gob.sv/secure_docs/leyesvinculadas/Reglamento%20aplicacion%20Codigo%20Tributario.pdf), art. 90.
- [Copia eRegulations](https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf#page=63), art. 147.
- [Código art. 149](codigo-tributario-oea.txt#L4122-L4129), literales a y b.
- [Sala de lo Contencioso Administrativo, 303-2008](https://www.jurisprudencia.gob.sv/DocumentosBoveda/D/1/2010-2019/2016/02/BA91B.PDF#page=24), que recoge la referencia al literal b para la reconstrucción y el plazo mínimo.

## Resultados

| Disposición reglamentaria | Literal citado | Contenido del artículo 149 del Código | Resultado |
| --- | --- | --- | --- |
| RAC 90, inciso 1, reconstrucción | a | informar pérdida | remisión invertida |
| RAC 90, inciso 2, aviso de pérdida | b | reconstruir | remisión invertida |

El modelo compara el propósito de la remisión con el deber que identifica el literal. Calcula dos errores y prueba que corregir el literal según su contenido elimina ambas discrepancias. La corrección es una propuesta de revisión, no una reforma ni una interpretación vinculante. Las obligaciones en sí pueden coexistir.

La consulta deductiva enlaza los deberes legales con la evaluación de operaciones para solicitar el plazo y la acreditación de la pérdida al avisar. Bajo los hechos seleccionados, un plazo hipotético inferior a diez días incumpliría el mínimo del Código; el reglamento no fija tal plazo. El motor certifica la existencia del testigo hipotético y la ausencia de testigo sin esa observación. No se contabiliza como contradicción real. Los ordinales de las fuentes reglamentarias corresponden a los incisos 1 y 2 de este cotejo; los del Código son los del catálogo histórico.

En el RAC 147(a), la copia de Hacienda enumera 119 entre 118 y 120, mientras la de eRegulations enumera 199. El modelo calcula la diferencia entre esas dos secuencias parciales. No se afirma que haya una derogación de 119 o 199 hasta contrastar la publicación oficial. Este hallazgo es especialmente relevante al incorporar el reglamento de Renta (D.E. 101); el art. 147(b) también deroga partes del reglamento de IVA (D.E. 83). El cotejo íntegro de ambos decretos y el régimen transitorio queda pendiente.

## Reproducción

`lake exe reglamentos` genera el informe JSON que se integra a Lex SV. CI ejecuta las pruebas de Lean y verifica el contrato del informe sin alterar el resultado histórico. [Modelo](../CodigoTributario/Reglamentos/Auditoria.lean).
