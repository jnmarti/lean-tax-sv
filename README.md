# Código Tributario de El Salvador en Lean 4

El proyecto incorpora el texto completo de la compilación histórica del Código Tributario y un modelo de sus seis títulos. El índice abarca 324 artículos del Decreto Legislativo n.º 230, incluidos los artículos con sufijo y los tres marcados como derogados, y 12 disposiciones de otros decretos reproducidas en las notas. Cada entrada identifica el decreto, el artículo, la página y la línea de la transcripción. [Catálogo de Lean](CodigoTributario/Catalogo.lean) · [Índice](CodigoTributario/Indice.lean)

El Decreto Legislativo n.º 230, del 14 de diciembre de 2000, se publicó en el Diario Oficial n.º 241, tomo 349, del 22 de diciembre de 2000. La última reforma indicada en la compilación es el Decreto Legislativo n.º 233, publicado el 21 de diciembre de 2009. La edición de referencia es la que El Salvador remitió a la OEA. [Ficha de El Salvador ante el MESICIC](https://www.oas.org/juridico/spanish/mesicic3_slv_sp.htm) · [PDF del Código](https://www.oas.org/juridico/spanish/mesicic3_slv_tributario.pdf)

Las 163 páginas del PDF se extrajeron con `pdftotext -layout`. Se rotularon las páginas y se normalizaron los espacios al final de las líneas. El texto completo está disponible desde Lean mediante `textoFuente`. El SHA-256 del PDF es `8700833a99a5d6dafe9c6ee700777dc5f72cf486e82294c2d5f5f8f9596618bb`. [Transcripción](fuentes/codigo-tributario-oea.txt)

## Uso

Importe `CodigoTributario` para consultar el índice y evaluar los supuestos de un artículo. `ct` identifica artículos del Código. Para una disposición reproducida de otro decreto, use su número de decreto y su número de artículo.

```lean
import CodigoTributario

open CodigoTributario

#eval buscarArticulo (ct "106")
#eval buscarArticulo ⟨497, "83"⟩
#eval leerFuente 2095 7
#eval evaluarArticulo (ct "2") fun hecho =>
  match hecho with
  | "relación originada en un tributo estatal" => some true
  | "relación aduanera" => some false
  | "relación tributaria municipal" => some false
  | _ => none
```

Cada regla representa una consecuencia para el sujeto indicado cuando se cumple su supuesto. Las condiciones usan hechos, conjunciones, disyunciones y excepciones. `some true` confirma el supuesto, `some false` lo descarta y `none` indica que hacen falta hechos para decidirlo. Las reglas por artículo recogen sus efectos principales. Algunos supuestos, remisiones, requisitos y literales siguen siendo hechos que aporta quien usa el modelo o que se consultan en la edición de referencia. El evaluador devuelve las reglas y el estado de sus supuestos. La determinación del efecto jurídico final puede requerir otras normas y la verificación de los hechos. [Modelo proposicional](CodigoTributario/Modelo.lean) · [Reglas por título](CodigoTributario/Reglas)

Las funciones de fechas incluyen el cómputo de días, meses y años, el emplazamiento por declaraciones omitidas, la prescripción nominal, el plazo ordinario de dictamen fiscal, la declaración de pago a cuenta y el inicio del cobro administrativo. Para contar días hábiles se aporta el intervalo del calendario y la condición de cada día, incluidos los asuetos. [Plazos de los arts. 10, 84, 106, 134, 152 y 270](CodigoTributario/Plazos.lean)

Las funciones monetarias calculan multas base de los arts. 238, 246, 247 y 262-A con aritmética racional exacta. Presuponen que el supuesto legal y los importes pertinentes están determinados. Los resultados se expresan antes de ajustes externos, como el redondeo y, cuando corresponda, las atenuantes y agravantes. [Cálculos](CodigoTributario/Calculos.lean)

## Verificación

Ejecute estos comandos desde la raíz del repositorio con `elan` y Python 3 instalados.

```sh
lake build
lake env lean Ejemplos.lean
python3 herramientas/generar_indice.py --verificar
```

Los ejemplos prueban casos de aplicación con hechos conocidos o pendientes, fechas límite y tramos de multas. También comprueban que cada artículo indexado tiene una regla y que todas las reglas tienen un localizador en la fuente. [Ejemplos](Ejemplos.lean)
