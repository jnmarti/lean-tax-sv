#!/usr/bin/env python3
"""Extrae del articulado las remisiones explícitas a un artículo de este Código."""

import argparse
import json
import re

from generar_clausulas import repartir, segmentar
from generar_indice import FUENTE, PAGINA, RAIZ, localizar


DESTINO = RAIZ / "CodigoTributario" / "Auditoria" / "RemisionesDatos.lean"
# Se exige la mención expresa a este Código. Se reconocen listas de literales con
# paréntesis cuando van inmediatamente antes de la referencia al artículo.
REMISION = re.compile(
    r"\b(?:(?P<literales>literal(?:es)?\s+[a-z]\)(?:(?:\s*[,;]\s*|\s+[yo]\s+)"
    r"[a-z]\))*)\s+d(?:el|e los)\s+)?"
    r"(?:art[íi]culo|art\.)\s*(?P<numero>\d+(?:\s*-\s*[a-z])?)\s+"
    r"(?:d(?:e est[ée](?: mismo)?|el presente)\s+(?:c[óo]digo|cuerpo legal)|del c[óo]digo tributario)\b",
    re.IGNORECASE,
)


def extraer():
    lineas = FUENTE.read_text(encoding="utf-8").splitlines()
    registros = localizar(lineas)
    _, cuerpos, _ = repartir(lineas, registros)
    for decreto, articulo, _, _, _, _ in registros:
        if decreto != 230:
            continue
        for ordinal, clausula in enumerate(segmentar(cuerpos[decreto, articulo]), 1):
            texto = ' '.join(' '.join(linea.split())
                             for linea in lineas[clausula.primera - 1:clausula.ultima]
                             if linea.strip() and not PAGINA.fullmatch(linea))
            for remision in REMISION.finditer(texto):
                destino = re.sub(r"\s+", "", remision["numero"]).upper()
                literales = re.findall(r"([a-z])\)", (remision["literales"] or "").lower())
                yield articulo, ordinal, destino, literales, remision[0]


def generar():
    filas = []
    for articulo, ordinal, destino, literales, cita in extraer():
        letras = json.dumps(literales, ensure_ascii=False)
        cita = json.dumps(cita, ensure_ascii=False)
        filas.append(f'  ⟨⟨ct "{articulo}", {ordinal}⟩, ct "{destino}", {letras}, {cita}⟩')
    return '''-- Generado con herramientas/generar_remisiones.py.
import CodigoTributario.Auditoria.Remision

namespace CodigoTributario.Auditoria

def remisionesExpresas : List Remision := [
''' + ',\n'.join(filas) + '''
]

end CodigoTributario.Auditoria
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verificar", action="store_true", help="comprueba el catálogo sin escribirlo")
    args = parser.parse_args()
    resultado = generar()
    if args.verificar:
        if DESTINO.read_text(encoding="utf-8") != resultado:
            parser.exit(1, "El catálogo de remisiones no coincide con el texto de referencia.\n")
    else:
        DESTINO.write_text(resultado, encoding="utf-8")


if __name__ == "__main__":
    main()
