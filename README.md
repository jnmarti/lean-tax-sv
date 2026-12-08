# Código Tributario de El Salvador en Lean 4

El proyecto reúne el texto en español de una compilación histórica del Código Tributario y una primera formalización de sus plazos. La compilación identifica el Decreto Legislativo n.º 230, del 14 de diciembre de 2000, publicado en el Diario Oficial n.º 241, tomo 349, del 22 de diciembre de 2000. La última reforma que indica su ficha es el Decreto Legislativo n.º 233, publicado el 21 de diciembre de 2009. La cobertura del proyecto se limita a esa compilación histórica. [Ficha de El Salvador ante el MESICIC](https://www.oas.org/juridico/spanish/mesicic3_slv_sp.htm) · [PDF del Código](https://www.oas.org/juridico/spanish/mesicic3_slv_tributario.pdf)

El texto de referencia contiene las 163 páginas del PDF, incluidas sus notas y disposiciones transitorias. Se obtuvo con `pdftotext -layout`, se rotularon las páginas y se normalizaron los espacios al final de las líneas. El SHA-256 del PDF es `8700833a99a5d6dafe9c6ee700777dc5f72cf486e82294c2d5f5f8f9596618bb`. [Texto de referencia](fuentes/codigo-tributario-oea.txt)

## Cobertura en Lean

- **Artículo 10, página 6.** Cómputo de días hábiles desde el día siguiente a la notificación, vencimientos por meses o años y traslado del vencimiento de un procedimiento al día hábil siguiente cuando corresponda. Para la fracción de mes, el modelo compara la fecha con los dos aniversarios mensuales ajustados que la rodean. [Formalización](CodigoTributario/Plazos.lean)
- **Artículo 106, página 36.** Cómputo de los diez días hábiles del primer inciso para presentar declaraciones omitidas ante un emplazamiento válido. La comprobación se limita a si la fecha de presentación es igual o anterior al vencimiento. La validez de la notificación y del emplazamiento, el pago y las actuaciones posteriores requieren hechos y reglas adicionales. [Formalización](CodigoTributario/Plazos.lean)

Quien utilice el modelo aporta el calendario aplicable, incluidos los asuetos, y su intervalo de cobertura. Si ese intervalo resulta insuficiente para calcular el vencimiento, la comprobación devuelve `none`. Los ejemplos usan un calendario hipotético y fechas civiles sin horas.

## Verificación

Con el gestor de versiones de Lean `elan` instalado, ejecute desde la raíz del repositorio.

```sh
lake build
lake env lean Ejemplos.lean
```

Los ejemplos comprueban el cómputo con fines de semana y asuetos, los vencimientos al final del mes, una presentación en el último día, una posterior y un calendario con cobertura insuficiente. [Ejemplos verificados por Lean](Ejemplos.lean)
