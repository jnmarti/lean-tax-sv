# Cotejo de requisitos y anticipos (fase 2)

Corte de la ley: diciembre de 2009. Los reglamentos proceden de las compilaciones de Hacienda de los D.E. 101 y 83 (1992) y del D.E. 117 (2001). No se certifica vigencia actual ni simultánea. Las disposiciones RIR 39 y RIVA 20 no aparecen en las dos listas comparadas del art. 147 del RAC; esto no equivale a certificar vigencia.

| Comparación | Fuente reglamentaria | Fuente legal | Resultado |
|---|---|---|---|
| Deducción escolar | [RIR art. 39, segundo inciso](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5857_Reglamento_de_la_ley_de_Impuesto_sobre_la_renta.pdf) | [LISR art. 33 b y último inciso](ley-impuesto-renta-oea.txt#L1759-L1773) | Dispensa legal expresa de anexos frente a exigencia reglamentaria de adjuntarlos. |
| Autoconsumo IVA | [RIVA art. 20](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5855_Reglamento_de_la_Ley_de_Impuesto_a_la_transferencia.pdf) | [LIVA art. 58](ley-iva-oea.txt#L1301-L1306) | La ley admite un documento equivalente autorizado; el texto reglamentario pide factura. |
| Anticipo de renta | [RAC art. 92, p. 44](https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf#page=44) | [CT art. 151, inciso de profesionales liberales](codigo-tributario-oea.txt#L4295-L4298) | Concordancia para rentas de profesionales liberales ya sujetas a retención. No se extrapola a otros sujetos. |
| Reintegro a exportadores mixtos | [RIVA art. 30](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5855_Reglamento_de_la_Ley_de_Impuesto_a_la_transferencia.pdf) | [LIVA art. 77 c–e](ley-iva-oea.txt#L1884-L1905) | La asignación de créditos comunes por ventas no elimina por sí sola el límite legal del reintegro; no se publica como contradicción. |

## Método reproducible

`CodigoTributario.Reglamentos.Comparaciones` reutiliza el motor de búsqueda simbólica certificado y las coordenadas de las cláusulas históricas. Los hechos de elegibilidad de gastos escolares comprenden los demás requisitos legales; se considera el caso de estudios profesionales, que está dentro del texto reglamentario. No anexar no significa no guardar. Para IVA se exige autorización expresa del documento equivalente y se presupone que no es factura, comprobante de crédito fiscal ni nota de débito. No se presume una autorización real.

Las pruebas negativas comprueban que sin conservación de documentos, sin autorización del documento equivalente o sin retención no se obtiene el testigo respectivo. En el reintegro se reutiliza `reintegroExportadorMixtoIva`: remanente 400, exportaciones 1000 y ventas gravadas 2000 dan 130, no 200, por el límite del 13%; con remanente 100 corresponde 50. No se equipara la asignación reglamentaria de créditos comunes con el reintegro total.

El cotejo no decide derogaciones tácitas ni la interpretación administrativa. Se publican únicamente los dos testigos de cumplimiento/incumplimiento bajo lectura literal, como posibles contradicciones, y se documentan aparte los controles sin contradicción.
