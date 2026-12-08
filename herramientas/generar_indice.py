#!/usr/bin/env python3
"""Regenera los localizadores de artículos en la edición histórica de la OEA."""

import argparse
from pathlib import Path
import re


RAIZ = Path(__file__).resolve().parents[1]
FUENTE = RAIZ / "fuentes" / "codigo-tributario-oea.txt"
DESTINO = RAIZ / "CodigoTributario" / "Indice.lean"
ARTICULO = re.compile(
    r"^\s*(?:artículo|art\.)\s*(\d+)(?:\s*-\s*([a-z]))?\s*(?:\.-|\.\s|:\s)\s*(.*)$",
    re.IGNORECASE,
)
TITULO = re.compile(r"^T[IÍ]TULO ([IVX]+)$")
PAGINA = re.compile(r"^—— Página (\d+) del PDF ——$")
FIN_NOTA = re.compile(r"^\*?\s*FIN DE NOTA[*.]?")
# Las notas reproducen disposiciones de otros decretos. Las claves son las líneas
# de las marcas de apertura, incluida la nota final de la compilación.
DECRETOS_NOTAS = {6972: 730, 6985: 936, 6996: 961, 7006: 984, 9276: 672, 9442: 497, 9502: 233}


def localizar(lineas):
    registros = []
    decreto = 230
    titulo = ""
    pagina = 0
    for numero_linea, linea in enumerate(lineas, 1):
        texto = linea.strip()
        if coincidencia := PAGINA.fullmatch(texto):
            pagina = int(coincidencia[1])
        if coincidencia := TITULO.fullmatch(texto):
            titulo = coincidencia[1]
        if numero_linea in DECRETOS_NOTAS:
            if "INICIO DE NOTA" not in texto:
                raise ValueError(f"Marca de nota modificada en la línea {numero_linea}")
            decreto = DECRETOS_NOTAS[numero_linea]
        elif FIN_NOTA.match(texto):
            decreto = 230
        if coincidencia := ARTICULO.match(linea):
            numero, sufijo, contenido = coincidencia.groups()
            identificador = numero + (f"-{sufijo.upper()}" if sufijo else "")
            derogado = contenido.startswith("DEROGADO")
            registros.append((decreto, identificador, titulo if decreto == 230 else "",
                              pagina, numero_linea, derogado))

    ids = {(decreto, numero) for decreto, numero, *_ in registros}
    codigos = sum(decreto == 230 for decreto, *_ in registros)
    if len(ids) != len(registros) or len(registros) != 336 or codigos != 324 or pagina != 163:
        raise ValueError("El índice no coincide con la estructura de la edición histórica")
    if any((230, str(numero)) not in ids for numero in range(1, 283)):
        raise ValueError("Falta un artículo de la numeración principal del Código")
    return registros


def generar():
    registros = localizar(FUENTE.read_text(encoding="utf-8").splitlines())
    entradas = [f'  ⟨⟨{decreto}, "{numero}"⟩, "{titulo}", {pagina}, {linea}, {str(derogado).lower()}⟩'
                for decreto, numero, titulo, pagina, linea, derogado in registros]
    return '''-- Generado con herramientas/generar_indice.py.
import CodigoTributario.Modelo

namespace CodigoTributario

/-- Localizador de la apertura de un artículo en la transcripción de la OEA. -/
structure Localizador where
  articulo : ArticuloId
  /-- El número romano identifica el título del Código. Una cadena vacía indica otro decreto. -/
  titulo : String
  pagina : Nat
  linea : Nat
  derogado : Bool
  deriving Repr

def indice : Array Localizador := #[\n''' + ",\n".join(entradas) + '''
]

end CodigoTributario
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verificar", action="store_true", help="comprueba el índice sin escribirlo")
    argumentos = parser.parse_args()
    resultado = generar()
    if argumentos.verificar:
        if DESTINO.read_text(encoding="utf-8") != resultado:
            parser.exit(1, "El índice no coincide con el texto de referencia.\n")
    else:
        DESTINO.write_text(resultado, encoding="utf-8")


if __name__ == "__main__":
    main()
