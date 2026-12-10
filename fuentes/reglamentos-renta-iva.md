# Reglamentos de Renta e IVA: cotejo parcial

Fuentes: [D.E. 101, Renta](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5857_Reglamento_de_la_ley_de_Impuesto_sobre_la_renta.pdf), 21/12/1992, D.O. 235, tomo 317; [D.E. 83, IVA](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5855_Reglamento_de_la_Ley_de_Impuesto_a_la_transferencia.pdf), 22/09/1992, D.O. 174, tomo 316; [D.E. 117, art. 147](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5854_Reglamento%20aplicacion%20Codigo%20Tributario.pdf#page=84), 11/12/2001, D.O. 234, tomo 353; [copia eRegulations](https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf#page=63). Se recuperó texto indexado, sin certificar compilaciones completas ni vigencia en 2026.

La lista de derogaciones en ambas copias coincide para todos los numerales examinados de IVA; las lecturas de Renta difieren en 84, 119 y 199. No enumerado no equivale a vigente: es solo el resultado de cotejar el art. 147, no otras derogaciones, reformas o transitorios. Las comparaciones se limitan a reglas no incluidas en esa lista y las leyes de 2009.

| Cotejo | Resultado |
|---|---|
| Renta art. 32 / ley art. 28 | Gasto común de 100, rentas 800 gravadas y 200 otras: deducción de 50 frente a 80; aritmética racional. |
| Renta art. 17 / ley arts. 37 y 42 | Ganancia de 1000 colones, bien poseído dos años, persona natural domiciliada, sin otros ingresos ni pérdidas o créditos: en la rama de umbral inferior 10 frente a 100 colones. |
| Renta art. 29 / ley art. 4.5 | Depósito bancario con saldo promedio de al menos 25000 dólares: exención reglamentaria solo bajo lectura autónoma suficiente; la ley no concede esa exención. Búsqueda Horn certificada con y sin dicha lectura. |
| IVA art. 22 / ley art. 107 | Remisión a disposición derogada, libros de compras (CT art. 141). |
| IVA art. 23 / ley art. 34 | Remisión a disposición derogada, retenciones. |

La comparación de cuantías no afirma que ambas reglas estuvieran simultáneamente vigentes; la prevalencia de la ley es condicional a la aplicabilidad. Se modela únicamente la rama inferior del art. 17 con ganancia total inferior al umbral, no el algoritmo completo. No se extrapola a las tablas actuales. El informe se genera con `lake exe reglamentos` y CI verifica los resultados. [Lean](../CodigoTributario/Reglamentos/RentaIva.lean).
