# Código Tributario de El Salvador en Lean 4

El proyecto incorpora el texto completo de la compilación histórica del Código Tributario y un modelo de sus seis títulos. El índice abarca 324 artículos del Decreto Legislativo n.º 230, incluidos los artículos con sufijo y los tres marcados como derogados, y 12 disposiciones de otros decretos reproducidas en las notas. Cada entrada identifica el decreto, el artículo, la página y la línea de la transcripción. Sus 1572 cláusulas registran los párrafos y enumeradores de la edición y la relación entre cada enumeración y su encabezado inmediato. [Catálogo de Lean](CodigoTributario/Catalogo.lean) · [Consulta de cláusulas](CodigoTributario/Clausulas.lean)

El Decreto Legislativo n.º 230, del 14 de diciembre de 2000, se publicó en el Diario Oficial n.º 241, tomo 349, del 22 de diciembre de 2000. La última reforma indicada en la compilación es el Decreto Legislativo n.º 233, publicado el 21 de diciembre de 2009. La edición de referencia es la que El Salvador remitió a la OEA. [Ficha de El Salvador ante el MESICIC](https://www.oas.org/juridico/spanish/mesicic3_slv_sp.htm) · [PDF del Código](https://www.oas.org/juridico/spanish/mesicic3_slv_tributario.pdf)

Las 163 páginas del PDF se extrajeron con `pdftotext -layout`. Se rotularon las páginas y se normalizaron los espacios al final de las líneas. El texto completo está disponible desde Lean mediante `textoFuente`. El SHA-256 del PDF es `8700833a99a5d6dafe9c6ee700777dc5f72cf486e82294c2d5f5f8f9596618bb`. [Transcripción](fuentes/codigo-tributario-oea.txt)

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

## Verificación

Ejecute estos comandos desde la raíz del repositorio con `elan` y Python 3 instalados.

```sh
lake build
lake env lean Ejemplos.lean
python3 herramientas/generar_indice.py --verificar
python3 herramientas/generar_clausulas.py --verificar
```

Los ejemplos prueban casos de aplicación con hechos conocidos o pendientes, fechas límite, bandas y mínimos de multas. También comprueban que cada artículo indexado tiene una regla, que cada multa y plazo modelados señalan una cláusula y que las partes reconstruyen exactamente la transcripción. [Ejemplos](Ejemplos.lean)
