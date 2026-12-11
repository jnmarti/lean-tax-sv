"""Extrae el inventario mecánico de numerales/literales de la copia RAC archivada.

Los marcadores son candidatos de estructura, no interpretaciones ni prueba de cobertura.
Se conservan página, línea, sangría y texto identificador para revisión humana.
"""
import json
import re
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "fuentes/reglamento-codigo-eregulations.txt"
OUTPUT = ROOT / "fuentes/inventario-literales-rac.json"

def inventario():
    entries = []
    article = None
    page = None
    for i, line in enumerate(SOURCE.read_text().splitlines(), 1):
        if m := re.search(r"Página (\d+) del PDF", line):
            page = int(m[1])
        if m := re.match(r"\s*Artículo (\d+)\.-", line):
            article = m[1]
        if article and (m := re.match(r"^(\s*)((?:[a-z]|[0-9]+|[ivx]+)[.)](?:-)?)(?:\s+)(\S.*)", line)):
            entries.append({"articulo": article, "pagina": page, "linea": i,
                            "sangria": len(m[1]), "marcador": m[2], "inicio": m[3]})
    return entries

def main():
    data = json.dumps(inventario(), ensure_ascii=False, indent=2) + "\n"
    if "--verificar" in sys.argv:
        assert OUTPUT.read_text() == data, "Inventario de literales desactualizado"
    else:
        OUTPUT.write_text(data)
    print(f"{len(inventario())} marcadores candidatos RAC")
if __name__ == "__main__":
    main()
