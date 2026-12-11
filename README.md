# Legislación tributaria de El Salvador en Lean 4

El proyecto incorpora el texto completo de la compilación histórica del Código Tributario y un modelo de sus seis títulos. El índice abarca 324 artículos del Decreto Legislativo n.º 230, incluidos los artículos con sufijo y los tres marcados como derogados, y 12 disposiciones de otros decretos reproducidas en las notas. Cada entrada identifica el decreto, el artículo, la página y la línea de la transcripción. Sus 1572 cláusulas registran los párrafos y enumeradores de la edición y la relación entre cada enumeración y su encabezado inmediato. [Catálogo de Lean](CodigoTributario/Catalogo.lean) · [Consulta de cláusulas](CodigoTributario/Clausulas.lean)

El Decreto Legislativo n.º 230, del 14 de diciembre de 2000, se publicó en el Diario Oficial n.º 241, tomo 349, del 22 de diciembre de 2000. La última reforma indicada en la compilación es el Decreto Legislativo n.º 233, publicado el 21 de diciembre de 2009. La edición de referencia es la que El Salvador remitió a la OEA. [Ficha de El Salvador ante el MESICIC](https://www.oas.org/juridico/spanish/mesicic3_slv_sp.htm) · [PDF del Código](https://www.oas.org/juridico/spanish/mesicic3_slv_tributario.pdf)

Las 163 páginas del PDF se extrajeron con `pdftotext -layout`. Se rotularon las páginas y se normalizaron los espacios al final de las líneas. El texto completo está disponible desde Lean mediante `textoFuente`. El SHA-256 del PDF es `8700833a99a5d6dafe9c6ee700777dc5f72cf486e82294c2d5f5f8f9596618bb`. [Transcripción](fuentes/codigo-tributario-oea.txt)

## ¿Para qué sirve este proyecto?

Busca posibles errores, contradicciones y diferencias de cálculo en tres leyes tributarias salvadoreñas. La idea es estudiar las consecuencias de las disposiciones como un sistema de reglas relacionadas: una conclusión de un artículo puede servir como punto de partida para aplicar otro, aunque no se citen entre sí. Lean comprueba matemáticamente el razonamiento formalizado; los hallazgos siguen sujetos a revisión jurídica. Se utilizan ediciones históricas de 2009, no la legislación vigente.

## Reformas posteriores a 2009

El [inventario de las tres compilaciones oficiales](fuentes/inventario-reformas.md) recoge 33 entradas posteriores al corte histórico. Cinco decretos adicionales tienen [consultas en Lean](CodigoTributario/ReformasPosteriores.lean) sobre crédito de exportación, documentos electrónicos, rentas exteriores, identificación en facturas y retención bursátil. Las ventanas documentales llegan hasta abril de 2026.

El corte del primer cotejo es el **31 de octubre de 2013**. Incluye la derogación del segundo inciso del art. 35 de Renta, el anticipo general del art. 151 del Código y la exención de una transferencia de vehículos de transporte público del art. 45(i) de IVA. La auditoría mantiene los cálculos históricos y explica cuáles de estos efectos se verificaron después. [Decretos, vigencia y cobertura pendiente](fuentes/reformas-2011-2013.md) · [Consultas por fecha](CodigoTributario/Reformas.lean)

## Auditoría temporal (fase I)

La edición histórica y sus 22 hallazgos se conservan sin cambios. CI compara el informe completo con el [resultado congelado](informes/historico-2009.json). La consulta temporal reevalúa únicamente el par del art. 35 de Renta y selecciona la tabla del art. 37 según la fecha documental:

```sh
lake exe auditar --version historica-2009 --json
lake exe auditar --fecha 2012-04-01 --ejercicio 2011
lake exe auditar --fecha 2012-04-01 --ejercicio 2012
lake exe auditar --fecha 2025-05-09 --ejercicio 2025
```

El ejercicio es independiente de la fecha de consulta. Las consultas de texto abarcan las reformas D.L. 957 (2012) y D.L. 293 (2025) hasta el corte documental del 31 de mayo de 2025. Se conserva la incertidumbre del día limítrofe y no se presume el tratamiento de liquidaciones anuales de transición de 2025. No es una auditoría de la legislación vigente completa. [Fuentes, supuestos y límites](fuentes/vigencia-renta-35-37.md) · [Modelo](CodigoTributario/Renta/Vigencia.lean).

## Revisión de hallazgos (fase II)

Se cotejaron las 22 entradas históricas con decretos y compilaciones oficiales posteriores. Los resultados distinguen remisiones persistentes, numeración reutilizada, diferencias documentales, normas transitorias, errores editoriales, conflictos condicionados y pares resueltos por reforma. Cada entrada identifica su fuente y corte; los cortes son distintos y no certifican vigencia integral.

```sh
lake exe revisar
lake exe revisar --json
```

[Revisión en lenguaje accesible](fuentes/revision-fase-ii.md) · [Resultado JSON](informes/revision-fase-ii.json) · [Modelo y pruebas](CodigoTributario/RevisionHallazgos.lean). La consulta de fase I por fecha sigue limitada al art. 35, y la auditoría histórica permanece intacta.

## Auditoría de reformas (fase III)

El [inventario ampliado y documentación](fuentes/fase-iii.md) registra 35 publicaciones por ley, incluidas dos adicionales. El [modelo](CodigoTributario/FaseIII.lean) incorpora consultas acotadas sobre anticipos, retenciones, documentación, auditor fiscal, depreciación, IVA y aguinaldo 2026. Ejecuta búsquedas de casos para la reforma de identificación de facturas de 2024, distingue lagunas de posibles solapamientos y conserva los dos informes previos.

```sh
lake exe actualizar --json
```

La [herramienta de importación](herramientas/preparar_ediciones.py) permite preparar y verificar las tres ediciones oficiales completas por huella y páginas, sin sobrescribir el corpus histórico. Su adquisición binaria no pudo completarse en el entorno de trabajo; el nuevo corpus aún es parcial. No se certifica legislación vigente integral.

## Reglamentos de aplicación (fase 2)

El [piloto de jerarquía normativa y reserva de ley](fuentes/reglamento-codigo-piloto.md) incorpora los arts. 1 y 2.1 del Reglamento de Aplicación del Código Tributario (D.E. 117). Distingue el desarrollo de una ley de una posible innovación reglamentaria en materia reservada y exige evidencia de vigencia simultánea. El primer cotejo identifica una concordancia documental, no una contradicción. La cobertura sigue siendo parcial; la adquisición de fuentes pendientes de la fase 1 no bloquea este trabajo. El [cotejo de los arts. 90 y 147](fuentes/reglamento-codigo-auditoria.md) detecta referencias con contenido invertido y diferencias entre ediciones de una lista de derogaciones. `lake exe reglamentos` produce el informe JSON generado para la web; las consultas de Horn verifican escenarios sobre reconstrucción y aviso de pérdida sin afirmar una contradicción que el texto no establece.

El [cotejo de Renta e IVA](fuentes/reglamentos-renta-iva.md) incorpora la lista de derogaciones de 2001, dos comparaciones de cuantías, un solapamiento condicionado y referencias derogadas.
El [cotejo de requisitos y anticipos](fuentes/reglamentos-comparaciones.md) añade dos testigos sobre documentación, una concordancia sobre anticipos y controles del reintegro.
El [cotejo de cuantías y retenciones](fuentes/reglamentos-cuantias.md) amplía las comparaciones a deudas incobrables, arrendamiento con opción de compra y retención definitiva de no domiciliados.
El [inventario de cobertura](fuentes/reglamentos-cobertura.md) registra los 345 identificadores y genera estados por artículo en el JSON, sin equiparar cobertura parcial con vigencia.
El [barrido referencial final](fuentes/reglamentos-barrido-final.md) identifica todos los restantes y formaliza tres diferencias adicionales; no certifica modelos completos ni vigencia.

El [barrido RAC 3–23](fuentes/reglamentos-rac-3-23.md) incorpora los primeros 21 artículos pendientes del reglamento del Código y tres comparaciones de responsabilidad y compensación.

La [formalización ampliada de los reglamentos](fuentes/reglamentos-formalizacion.md) incorpora reglas deductivas y comprobaciones de los 210 identificadores no derogados ni controvertidos en el inventario; incluye consultas encadenadas entre reglamentos. No certifica la vigencia ni una interpretación completa de cada cláusula.

## Uso

Importe `CodigoTributario` para consultar el articulado y evaluar los supuestos de un artículo. `ct` identifica artículos del Código. Para una disposición reproducida de otro decreto, use su número de decreto y su número de artículo. El ordinal de una cláusula empieza en uno y sigue el orden de los bloques de ese artículo en la edición. `partesDocumento` conserva el orden físico de la transcripción, incluidos las rúbricas y los materiales de la edición que rodean el articulado. [Estructura de la edición](CodigoTributario/TextoEstructura.lean)

```lean
import CodigoTributario

open CodigoTributario

#eval textoDeArticulo (ct "106")
#eval textoDeArticulo ⟨497, "83"⟩
#eval textoDeClausula ⟨ct "238", 4⟩
#eval evaluarArticulo (ct "2") fun hecho =>
  match hecho with
  | "relación originada en un tributo estatal" => some true
  | "relación aduanera" => some false
  | "relación tributaria municipal" => some false
  | _ => none
```

Cada regla representa una consecuencia para el sujeto indicado cuando se cumple su supuesto. Las condiciones usan hechos, conjunciones, disyunciones y excepciones. `some true` confirma el supuesto, `some false` lo descarta y `none` indica que hacen falta hechos para decidirlo. La cobertura por artículo recoge sus efectos principales. El texto de cada cláusula queda disponible para consultar los requisitos, excepciones y remisiones que aún dependen de interpretación o de hechos externos. El evaluador devuelve las reglas y el estado de sus supuestos. [Modelo proposicional](CodigoTributario/Modelo.lean) · [Reglas por título](CodigoTributario/Reglas)

`plazosDe` devuelve las reglas de plazo formalizadas para el artículo. Cada regla señala la cláusula, el hecho inicial y la forma de contar. Se aporta la fecha del hecho y, para días hábiles, un calendario que cubra el intervalo e incluya los asuetos. El cálculo da el vencimiento nominal bajo la regla elegida. Las suspensiones, interrupciones y prórrogas requieren determinar su procedencia en el caso. [Plazos por cláusula](CodigoTributario/PlazosPorClausula.lean)

`multasDe` devuelve las cuantías vinculadas con cada literal o numeral correspondiente. Las reglas usan aritmética racional exacta en colones, ofrecen importes por caso, documento, equipo o constancia y conservan el intervalo cuando la ley fija una banda. Para bases patrimoniales se distingue la ausencia legalmente determinada del balance de la falta de datos del caso. Se aportan el balance del ejercicio legalmente pertinente y los demás importes en la unidad histórica indicada. Los ajustes de los arts. 261, 262 y 262-A se calculan como reglas propias sobre la multa estipulada. La aplicación conjunta o sucesiva de estas reglas requiere determinar su procedencia y orden. [Multas por cláusula](CodigoTributario/Multas.lean) · [Modelo de cuantías](CodigoTributario/Cuantias.lean)

## Auditoría de irregularidades

```sh
lake exe auditar
```

La auditoría verifica las remisiones expresas reconocidas a un artículo de este Código y busca en el texto los literales de artículos distintos con la misma redacción antes de `Sanción:`. Luego ejecuta comprobaciones jurídicas sobre reglas comparables que se han formalizado para un mismo caso. Los hallazgos incluyen la cláusula, la página del PDF y la línea de origen. Se puede ejecutar `lake exe auditar --estricto` para devolver un código de salida distinto de cero cuando se detectan hallazgos. [Auditoría](Auditar.lean)

- **Remisión del art. 249-A(a).** Cita los literales a) a e) del art. 149-B, que carece de esos literales en la edición. El art. 149-C contiene literales a) a e) bajo la rúbrica de obligaciones del contador. [Texto de la remisión](fuentes/codigo-tributario-oea.txt#L8233) · [Artículo 149-C](fuentes/codigo-tributario-oea.txt#L4177)
- **Cuantía de los arts. 235(d) y 238(d).** Ambos describen la presentación de una declaración con error aritmético. Con una diferencia hipotética de 1000 colones y un salario mínimo de 500 colones, el art. 235(d) arroja 1000 colones y el art. 238(d) arroja 100. La diferencia es un hallazgo bajo la hipótesis de que ambos fijan una única multa para el mismo caso. [Artículo 235(d)](fuentes/codigo-tributario-oea.txt#L7344) · [Artículo 238(d)](fuentes/codigo-tributario-oea.txt#L7441)
- **Excepción del art. 155.** La búsqueda proposicional puede encontrar hechos que activen la regla general de retención y la exclusión de la porción comprendida del aguinaldo. Al aplicar la excepción expresa, el par queda resuelto en el modelo. [Artículo 155](fuentes/codigo-tributario-oea.txt#L4364)

La búsqueda de mandatos contrapuestos evalúa los hechos booleanos de cada par normalizado y aplica las preferencias directas expresadas en el modelo. Lean prueba que todo testigo satisface la condición examinada y que la búsqueda encuentra un testigo si existe una asignación que la satisface. Las bandas monetarias que el comparador declara disjuntas carecen de un importe común. El catálogo jurídico comparable es parcial. Ampliarlo exige formalizar los actos, sujetos, condiciones de vigencia y relaciones de precedencia pertinentes. [Búsqueda proposicional](CodigoTributario/Auditoria/Logica.lean) · [Comparación de multas](CodigoTributario/Auditoria/Multa.lean) · [Reglas auditadas](CodigoTributario/Auditoria.lean)

## Ley de Impuesto sobre la Renta

La transcripción incluye las 50 páginas de la compilación que El Salvador remitió a la OEA, con 151 entradas y 488 cláusulas, incluidas disposiciones reproducidas de tres decretos. La ley original es el D.L. n.º 134, publicado el 21 de diciembre de 1991. La última reforma indicada en la edición es el D.L. n.º 236, publicado el 21 de diciembre de 2009 y vigente a partir del 1 de enero de 2010. Se usa esta edición histórica para cotejarla con la del Código Tributario. El SHA-256 del PDF es `28901b00cea35f07b4ca2ef776bfe57edcc8fc873bf340c430cf9d5b17639c53`. [PDF de la ley](https://www.oas.org/juridico/spanish/mesicic3_slv_renta.pdf) · [Transcripción](fuentes/ley-impuesto-renta-oea.txt)

Las dos compilaciones tienen el mismo corte de publicación, el Diario Oficial n.º 239 del 21 de diciembre de 2009. El analizador compara el texto consolidado de esas ediciones. La aplicabilidad conjunta de dos disposiciones a un caso requiere verificar sus fechas de vigencia, sus reglas transitorias y su relación jurídica. Un ejemplo son las remisiones del art. 105-A de la Ley de Renta a disposiciones que el propio Código derogó al entrar en vigor. [Código, arts. 281 y 282](fuentes/codigo-tributario-oea.txt#L9343)

Las cuantías conservan la unidad que usa cada disposición. La Ley de Integración Monetaria fijó el tipo de **8,75 colones por dólar** y dio curso legal al dólar. El uso de colones en una disposición puede persistir luego de la dolarización. Al comparar importes expresados en una misma moneda, convertir ambos al mismo tipo preserva la igualdad o la diferencia. Las reformas posteriores pueden cambiar la regla y sus cuantías. [Ley de Integración Monetaria, arts. 1, 3 y 5](https://sv.vlex.com/vid/ley-integracion-378069366)

```lean
import CodigoTributario

open CodigoTributario

#eval textoDeArticulo (lisr "35")
#eval textoDeClausula ⟨lisr "35", 2⟩
#eval plazosDe (lisr "48")
#eval multasDe (lisr "105-A")
```

`partesDocumentoRenta` permite reconstruir la transcripción completa, incluidas las rúbricas y las notas editoriales. `lake exe auditar` comprueba 53 remisiones adicionales, contrasta la numeración y las derogaciones completas del art. 281(a) del Código, y busca casos con reglas contrapuestas entre 22 mandatos y exclusiones y 21 reglas de cuantía. Compara las reglas de cuantía que representan la misma consecuencia y base. Lean prueba que el comparador de tramos afines encuentra una diferencia si existe en algún céntimo de la intersección, incluso si el tramo carece de límite superior. [Auditoría de renta](CodigoTributario/Renta/Auditoria.lean) · [Pruebas de comparación de tramos](CodigoTributario/Auditoria/Tramos.lean)

- **Art. 35.** En la compilación de 2009, los dos incisos dicen «sucesiones domiciliadas». Con una renta neta imponible de 1000 colones, la tabla del primer inciso arroja 0 y el 25% del segundo arroja 250. El D.L. n.º 957, publicado el 15 de diciembre de 2011, derogó el segundo inciso a partir del ejercicio 2012 y sustituyó la tabla del art. 37 por una en dólares. [Texto de la OEA](fuentes/ley-impuesto-renta-oea.txt#L1806) · [Compilación posterior, art. 35 y nota (19)](https://ssf.gob.sv/wp-content/uploads/ssf2018/Otras%20Leyes/Ley_impuesto_sobre_la_renta.pdf#page=35)
- **Art. 105-A.** Remite a los arts. 72 y 107, marcados como derogados. Si las dos leyes fijaran una sola multa aplicable al mismo caso de omisión de la declaración del anticipo, incluso con 0 colones por enterar, el art. 105-A fijaría un mínimo de 1000 colones y el art. 247(d) del Código un mínimo de 980. [Art. 105-A](fuentes/ley-impuesto-renta-oea.txt#L2405) · [Art. 247(d) y su mínimo](fuentes/codigo-tributario-oea.txt#L8138)
- **Cruces entre leyes.** El informe presenta casos de solapamiento para el gravamen de conjuntos no domiciliados, los intereses de depósitos y la imputación del impuesto pagado en el extranjero. Estos casos dependen de si dos disposiciones deben regir la misma consecuencia y de la precedencia que corresponda. [Reglas de cuantía](CodigoTributario/Renta/Cuantias.lean)

La transcripción y su índice cubren toda la edición. La verificación lógica cubre los supuestos, las relaciones de precedencia y las consecuencias formalizadas. Las cláusulas pendientes de formalizar y las reformas posteriores quedan fuera de esa verificación. `lake exe auditar --estricto` devuelve 1 cuando hay hallazgos bajo sus comprobaciones actuales.

## Ley de IVA

La *Ley de Impuesto a la Transferencia de Bienes Muebles y a la Prestación de Servicios* se incorpora mediante la compilación que El Salvador remitió a la OEA junto con las del Código y de Renta. La ley original es el D.L. n.º 296, publicado el 31 de julio de 1992. La última reforma indicada en la compilación es el D.L. n.º 224, publicado el 17 de diciembre de 2009. La transcripción conserva las 50 páginas, con 178 artículos del D.L. 296 y 14 disposiciones reproducidas de otros decretos, para un total de 441 cláusulas. El SHA-256 del PDF es `7fb9d17fcc07d6a05088ceb26e8f9ce5617bbbaad4bc8dc01b93fb5de9398950`. [PDF de IVA](https://www.oas.org/juridico/spanish/mesicic3_slv_transferencia.pdf) · [Transcripción](fuentes/ley-iva-oea.txt)

```lean
import CodigoTributario

open CodigoTributario

#eval textoDeArticulo (iva "94")
#eval plazosDe (iva "94")
#eval creditoProporcionalIva 1300 600 300 100
#eval reintegroExportadorMixtoIva 300 500 1000
```

El auditor verifica 74 remisiones asociadas a IVA, compara plazos y busca solapamientos de cuantías y mandatos. La base de `TasaIva.cuota` se expresa en centavos de dólar sin IVA para las retenciones y percepciones ordinarias indicadas. La cuota se devuelve en dólares exactos. Se distinguen los anticipos del débito fiscal. Las reglas de crédito comprueban requisitos documentales y de registro y calculan la proporcionalidad del art. 66 y el límite de reintegro del art. 77(c) sobre los datos elegibles aportados. Los resultados corresponden a la compilación histórica y a los supuestos formalizados. [Reglas y cálculos](CodigoTributario/Iva/Reglas.lean) · [Auditoría](CodigoTributario/Iva/Auditoria.lean)

- **Plazos concordantes.** El art. 94 fija diez días hábiles del mes siguiente. Es el plazo al que remiten los arts. 162 y 163 del Código, y coincide en su cómputo con el del art. 162-A para las percepciones por tarjeta. El plazo de pago de liquidaciones de oficio coincide entre el art. 81 de IVA y el art. 74 del Código. [Art. 94](fuentes/ley-iva-oea.txt#L2061) · [Art. 81](fuentes/ley-iva-oea.txt#L1940)
- **Remisiones a disposiciones derogadas.** El informe detecta ocho citas en seis artículos de IVA. Los arts. 18, 49, 57 y 62 todavía mencionan documentos de los arts. 97 o 100, que el Código derogó. La regulación de los documentos y del comprobante de retención figura en los arts. 107 y 112 del Código. El informe también señala citas de los arts. 44 y 73. [Art. 18 de IVA](fuentes/ley-iva-oea.txt#L534) · [Art. 107 del Código](fuentes/codigo-tributario-oea.txt#L2130) · [Art. 112 del Código](fuentes/codigo-tributario-oea.txt#L2280)
- **Posible solapamiento en dietas laborales.** El art. 17(p) de IVA excluye las dietas regidas por la legislación laboral, mientras que el art. 162 del Código menciona dietas al regular una retención del 13%. El testigo supone que la retención cubre esa misma dieta y que la exclusión se aplica a la retención. El alcance de ambos supuestos requiere interpretación conjunta. [Art. 17(p) de IVA](fuentes/ley-iva-oea.txt#L512) · [Art. 162 del Código](fuentes/codigo-tributario-oea.txt#L4736)

## Cómo leer los informes automáticos

Cada informe separa los **posibles errores o conflictos**, que surgen de las comprobaciones automáticas, de **otros puntos que conviene verificar**, como diferencias entre versiones de una disposición. Los enlaces en el nombre de cada artículo o literal abren directamente el texto correspondiente en la versión del repositorio que se analizó. No hace falta buscar el archivo ni su número de línea.

Por ejemplo, si dos artículos establecen multas diferentes por un mismo hecho, el informe indica qué situación se examinó, cuánto daría cada disposición y qué debe confirmar la persona encargada de la revisión. Los datos de los ejemplos son hipotéticos: no describen expedientes reales. Un resultado sin hallazgos solo significa que las comprobaciones realizadas no encontraron conflictos. El motor deductivo del apartado «Investigación deductiva» se ejecuta también en CI como piloto independiente; aún no incorpora todas sus posibles conclusiones al informe de hallazgos.

## Integración continua

GitHub Actions ejecuta la auditoría en cada actualización de `main` y al abrir, actualizar o reabrir un pull request. El informe se publica en un comentario del commit o del pull request. Las ejecuciones siguientes actualizan el comentario correspondiente. El flujo que publica los comentarios debe estar en la rama predeterminada del repositorio.

Cada remisión, número de artículo normalizado, par comparable de mandatos o de cuantías y caso de multa evaluado cuenta como una comprobación. El informe presenta un ejemplo por comprobación que detecta un problema y distingue las observaciones que requieren revisión, como las diferencias entre versiones de un artículo. El total de comprobaciones excluye las pruebas de regresión y las verificaciones de generación de archivos. CI falla cuando no puede completar esas verificaciones o ejecutar el auditor. Los hallazgos jurídicos se informan en el comentario y en el registro de la ejecución. `lake exe auditar --json` genera el mismo informe estructurado. [Flujo de auditoría](.github/workflows/lean-audit.yml) · [Flujo de publicación](.github/workflows/lean-audit-comment.yml)

## Verificación

Ejecute estos comandos desde la raíz del repositorio con `elan` y Python 3 instalados.

```sh
lake build
lake env lean Ejemplos.lean
python3 herramientas/generar_indice.py --verificar
python3 herramientas/generar_clausulas.py --verificar
python3 herramientas/generar_remisiones.py --verificar
python3 herramientas/generar_renta.py --verificar
python3 herramientas/generar_cruces_renta.py --verificar
python3 herramientas/generar_iva.py --verificar
python3 herramientas/generar_cruces_iva.py --verificar
```

Los ejemplos prueban casos de aplicación con hechos conocidos o pendientes, fechas límite, bandas y mínimos de multas. Comprueban que cada artículo indexado del Código tiene una regla, que las reglas normalizadas señalan sus cláusulas y que las partes reconstruyen exactamente las transcripciones. [Ejemplos](Ejemplos.lean)

## Investigación deductiva

`lake exe investigar` encadena cláusulas sobre un mismo caso. En la compilación histórica, la primera consulta enlaza los arts. 14, 12 y 11. La segunda pregunta si los dos incisos del art. 155 permiten exigir y excluir la retención de la misma porción. Antes de aplicar la excepción hay un testigo. Al exigir que la excepción esté descartada y prohibir que esa observación coexista con todos sus requisitos, la búsqueda certifica que no existe tal caso dentro del modelo. [Motor simbólico](CodigoTributario/Investigacion/Simbolico.lean) · [Reglas históricas](CodigoTributario/Investigacion/Piloto.lean)

El fragmento admite implicaciones de Horn positivas, dos objetivos positivos y grupos de observaciones incompatibles. Un grupo prohíbe observar simultáneamente todos sus elementos. La búsqueda parte de todas las observaciones permitidas. Si un grupo cabe entero, prueba ramas que excluyen una de sus observaciones. En cada hoja basta examinar el caso máximo restante, porque retirar datos solo puede eliminar consecuencias. El testigo puede incluir hechos irrelevantes y conserva la primera justificación de cada hecho. `cierre_exacto` prueba que el cierre contiene exactamente los hechos verdaderos en todos los modelos de las reglas y los datos. `buscarCertificado` entrega un caso con ambas consecuencias o una prueba de que ningún subconjunto admisible las tiene. Un ciclo sin hechos de partida no demuestra sus propios átomos. La certificación se refiere a las reglas formalizadas y no establece su interpretación jurídica, vigencia simultánea ni factibilidad material.

La agenda indexa cada aparición de una premisa y descuenta un contador por aviso. En una hoja, construir el índice, propagar y comprobar el cierre requieren trabajo esperado lineal en datos, reglas y apariciones de premisas con operaciones hash de coste esperado constante y acceso amortizado a los arreglos. La comprobación independiente valida la inclusión de los datos y el cierre de todas las reglas. Si falla, un saturador de reserva vuelve a recorrer las reglas pendientes y puede costar más. La búsqueda puede explorar hasta el producto de los tamaños de los grupos no vacíos, con trabajo adicional por rama para comprobar el grupo y filtrar los observables. Un grupo vacío descarta toda la rama. La búsqueda se detiene en el primer testigo y reconstruye su traza. Con 65 observables y sin grupos hay una sola hoja frente a los 2⁶⁵ subconjuntos de la enumeración anterior. La regresión comprueba este caso sin construir el conjunto potencia.

**Ampliación del catálogo.** Seleccione cláusulas de la edición histórica y resuelva sus identificadores por decreto, artículo y ordinal. Introduzca constructores compartidos para hechos y consecuencias solo después de cotejar sujeto, conducta, objeto, período y unidades. Distinga hechos observables de consecuencias inferidas al generar escenarios. Normalice cada conjunción en premisas, y cada alternativa en otra regla. Modele excepciones mediante premisas explícitas y documente el filtro de factibilidad. Añada una derivación esperada con sus fuentes y un caso que deba fallar. Las reglas con descripciones libres siguen disponibles en el auditor original. Las prioridades generales, las excepciones sobre hechos inferidos y la equivalencia con el conjunto de reglas históricas quedan fuera de este fragmento. [Pruebas del piloto](CodigoTributario/Investigacion/Pruebas.lean)

## Red de proposiciones en Lex SV

`python3 herramientas/generar_grafo.py` compila todos los módulos de la biblioteca
`CodigoTributario` y exporta el archivo `site/grafo.json`. Las conexiones se extraen
del tipo y del cuerpo elaborados de cada declaración (incluidas las pruebas,
declaraciones privadas y auxiliares de Lean), no de coincidencias de nombres en el
texto. La red conserva las declaraciones aisladas. Los vínculos se limitan al
proyecto, no incluyen dependencias de Lean ni de la biblioteca estándar.

El explorador permite filtrar teoremas, consultar todas las declaraciones y navegar
sus dependencias directas en ambos sentidos. Además exporta las implicaciones
explícitas de clasificación y retención del piloto deductivo y el catálogo de
reglas generales, mandatos, cuantías, tasas, multas, plazos y preferencias. La
red de declaraciones es exhaustiva dentro de la biblioteca; el modelo de leyes
sigue siendo parcial. El catálogo de reglas no presume conexiones deductivas
entre descripciones textuales. La publicación de Pages regenera los datos
asociados al commit analizado; CI comprueba la extracción y la identificación de
todos los teoremas explícitos.
