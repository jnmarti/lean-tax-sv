# Inventario y barrido reglamentario

Universo de las compilaciones consultadas: [RIR, D.E. 101](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5857_Reglamento_de_la_ley_de_Impuesto_sobre_la_renta.pdf) (1–144 y 65-A), [RIVA, D.E. 83](https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5855_Reglamento_de_la_Ley_de_Impuesto_a_la_transferencia.pdf) (1–52), [RAC, D.E. 117](https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf) (1–148). Los 345 identificadores incluyen disposiciones derogadas y transitorias; **no constituyen un inventario de normas actualmente vigentes**.

El inventario individual se genera en el campo `cobertura` de `lake exe reglamentos`. Las categorías son disjuntas: derogación en ambas listas de 2001, derogación anterior indicada por la compilación de IVA (36 y 45, D.E. 60 de 1993), discrepancia documental (RIR 84 y 119; la lectura 199 queda fuera del universo), cotejo parcial, modelo parcial y pendiente. Una prueba verifica la partición. El estado modelo parcial indica al menos una regla o comparación formalizada, no todo el artículo. No se cuenta un artículo completo solo porque se comprobó una referencia. Ninguna categoría certifica vigencia.

| Reglamento | IDs | Derogados por listas coincidentes | Derogados antes | Discrepancia | Modelo parcial | Cotejo parcial | Cotejo referencial | Pendiente |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| RIR | 145 | 107 | 0 | 2 | 36 | 0 | 0 | 0 |
| RIVA | 52 | 24 | 2 | 0 | 26 | 0 | 0 | 0 |
| RAC | 148 | 0 | 0 | 0 | 148 | 0 | 0 | 0 |
| Total | 345 | 131 | 2 | 2 | 210 | 0 | 0 | 0 |

El [barrido referencial final](reglamentos-barrido-final.md) identifica los 160 pendientes del inventario anterior, con tres comparaciones nuevas formalizadas. La categoría referencial indica tema, posición en fuente y objetivos legales localizados, no cotejo semántico de todas las cláusulas.

La [formalización ampliada](reglamentos-formalizacion.md) cubre los 210 identificadores con al menos un modelo o regla (no equivale a cobertura de cada cláusula). El índice referencial se conserva para trazabilidad del barrido original.

## Primer barrido en orden y controles transversales

Los cotejos siguientes usan el corte legal histórico de diciembre de 2009. Una coincidencia parcial no descarta otras incompatibilidades.

| Artículo | Comparación concreta | Resultado y trabajo pendiente |
|---|---|---|
| RIR 2 | [LISR 6](ley-impuesto-renta-oea.txt#L420-L445) | El literal f mezcla fundaciones públicas y de utilidad pública; la exigencia de calificación de LISR se refiere a las últimas. El propio RIR 7 distingue ambas. Falta resolver alcance de la conjunción y modelar todos los sujetos. |
| RIR 6 | [LISR 6](ley-impuesto-renta-oea.txt#L420-L445) | Coinciden las cuatro categorías excluidas del pago. Los deberes formales requieren cotejo separado con CT. |
| RIR 7 | [LISR 6](ley-impuesto-renta-oea.txt#L420-L445) | Coincide calificación previa y revocación para entidades de utilidad pública; quedan condiciones documentales y efectos de revocación. |
| RIR 9 | [LISR 2](ley-impuesto-renta-oea.txt#L82-L89) | Ambas describen ingresos percibidos o devengados; no implica que toda renta esté gravada. Falta comparar cada categoría y excepciones. |
| RIR 10 | [LISR 17 y 24](ley-impuesto-renta-oea.txt#L663-L681) | Disponibilidad equivale a percepción y el devengo rige en acumulación. Quedan ejemplos particulares y opción del método. |
| RIR 11 | [LISR 16](ley-impuesto-renta-oea.txt#L616-L657) | Coincide la fuente por actividades locales y remuneraciones públicas en el exterior; la ley contiene más supuestos, incluidos servicios usados localmente. El silencio reglamentario no demuestra exclusión. |
| RIR 12 | [LISR 24](ley-impuesto-renta-oea.txt#L747-L751) | **Diferimiento:** utilidad devengada 900; parte proporcional pendiente 600; crédito a 36 meses. Regla general legal 900 frente a 300 si se ejerce opción reglamentaria. Se presupone ausencia de autorización especial legal; no es una afirmación de vigencia ni de inexistencia de toda autorización. Pruebas con plazo de 24 meses y sin pendiente. |
| RIR 59 | [LISR 64](ley-impuesto-renta-oea.txt#L2075-L2082) | Ambos contemplan jornada parcial en servicio permanente. No se iguala toda prestación parcial al trabajo dependiente. |
| RIVA 4 | [LIVA 11](ley-iva-oea.txt#L263-L280) | Coinciden exclusión de traslados necesarios al activo fijo y excepción por fuerza mayor; falta comparar alcance de terceros, donaciones y exigencias probatorias. |
| RIVA 5 | [LIVA 16](ley-iva-oea.txt#L432-L446) | Coinciden autoconsumo de servicios por familiares y terceros; la ley exceptúa ciertas donaciones, que no se deben declarar gravadas por silencio reglamentario. |
| RIVA 9 | [LIVA 28](ley-iva-oea.txt#L720-L733) | Los dos umbrales son necesarios, no suficientes; el modelo comprueba estrictamente 50 000 y 20 000 colones y las excepciones de sociedades e importadores (un solo local y negocio en operación). |
| RIVA 24 | [LIVA 67](ley-iva-oea.txt#L1710-L1714) | Ambos contemplan remanente a trasladar a períodos siguientes; no implica reintegro en efectivo. Falta cotejar condiciones particulares. |
| RAC 145 | [CT 280](codigo-tributario-oea.txt#L9305-L9319) | Coincide continuidad de procedimientos ya iniciados; el inicio de aplicación a hechos instantáneos requiere separar fecha de vigencia y período de declaración siguiente. No se concluye contradicción sin reconstruir la transición. |

## Segundo barrido

El [cotejo RAC 3–23](reglamentos-rac-3-23.md) añade 21 artículos con revisión parcial, tres de ellos modelados y publicados como posibles contradicciones.

## Continuación

El siguiente paso es desagregar los requisitos agrupados y cotejar cada cláusula con fuentes oficiales completas, incluyendo excepciones y alcance temporal. No cerrar la fase por número de hallazgos. Persisten las limitaciones de las fuentes oficiales completas y de vigencia simultánea.
