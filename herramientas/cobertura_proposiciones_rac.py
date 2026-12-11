"""Ledger reproducible de marcadores explícitos RAC, con vínculos a reglas Lean.

No certifica equivalencia semántica ni cobertura de párrafos no numerados.
Un marcador puede contener más de una proposición.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FUENTE = ROOT / "fuentes/reglamento-codigo-eregulations.txt"
INDICE = ROOT / "fuentes/inventario-literales-rac.json"
SALIDA = ROOT / "fuentes/cobertura-proposiciones-rac.json"
REGLAS = ROOT / "CodigoTributario/Reglamentos/DetalleRAC.lean"
# Estas tres líneas son continuaciones de referencias, no nuevos literales.
CONTINUACIONES = {718: "29", 936: "42", 1504: "61"}
# Encabezados introductorios que tienen hijos (no son proposiciones autónomas).
CONTENEDORES = {109, 145, 1289, 1362, 1371, 1464, 1681, 1755, 1907, 3224, 3257}
# Coordenadas anidadas: la sangría original cambia al saltar de página.
def etiqueta(r):
    a, n, m = r["articulo"], r["linea"], r["marcador"].rstrip(".)-")
    if a == "2" and 115 <= n <= 131: return "4." + m
    if a == "2" and 147 <= n <= 157: return "5." + m
    if a == "50" and m.isdigit(): return "d." + m
    if a == "53" and m.isdigit(): return "b." + m
    if a == "55" and m in ("1","2"): return "d." + m
    if a == "55" and m in ("i","ii","iii","iv","v"): return "d.2." + m
    if a == "59" and m.isdigit(): return "a." + m
    if a == "67" and 1685 <= n <= 1745:
        return ("b." if m.isdigit() else "b.3.") + m
    if a == "67" and 1758 <= n <= 1768: return "c." + m
    if a == "68" and 1912 <= n <= 1920: return "e." + m
    if a == "124" and n not in (3224,3257): return ("1." if n < 3257 else "2.") + m
    return m

def generar():
    reglas = []
    for l in REGLAS.read_text().splitlines():
        if m := re.match(r'  ⟨"(\d+)", "([^"]+)"', l):
            reglas.append((m[1], m[2]))
    indice = json.loads(INDICE.read_text())
    resultado = []
    for r in indice:
        line = r["linea"]
        label = etiqueta(r)
        entry = {"articulo": r["articulo"], "linea": line, "pagina": r["pagina"],
                 "marcador": r["marcador"], "literal": label}
        if line in CONTINUACIONES:
            entry.update(estado="continuacion_referencia", reglas=[])
        elif line in CONTENEDORES:
            # Parent has no independent obligation beyond its children; the
            # surrounding introduction remains in paragraph coverage review.
            entry.update(estado="encabezado_con_hijos", reglas=[])
        else:
            ids = [1000+i for i,(a,l) in enumerate(reglas)
                   if a == r["articulo"] and (l == label or l.startswith(label+"."))]
            entry.update(estado="modelo_vinculado" if ids else "sin_modelo", reglas=ids)
        resultado.append(entry)
    return resultado

def main():
    datos = generar()
    texto = json.dumps(datos, ensure_ascii=False, indent=2) + "\n"
    if "--verificar" in sys.argv:
        assert SALIDA.read_text() == texto
        assert all(r["estado"] != "sin_modelo" for r in datos), "Hay marcadores sin modelo"
    else:
        SALIDA.write_text(texto)
    from collections import Counter
    print(Counter(r["estado"] for r in datos))
    for r in datos:
        if r["estado"] == "sin_modelo": print(r)
if __name__ == "__main__": main()
