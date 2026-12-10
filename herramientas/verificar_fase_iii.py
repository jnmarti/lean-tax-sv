"""Regresión de inventario y búsqueda de casos de la fase III."""
import json
import pathlib
import sys
from preparar_ediciones import normalize

root = pathlib.Path(__file__).resolve().parents[1]
manifest = json.loads((root / "fuentes/ediciones-posteriores.json").read_text())
assert {e["ley"] for e in manifest["ediciones"]} == {"CT", "Renta", "IVA"}
assert normalize("a  \n\fb\n\f") == ("—— Página 1 del PDF ——\na\n\n—— Página 2 del PDF ——\nb\n", 2)
result = json.loads(pathlib.Path(sys.argv[1]).read_text())
assert result["comprobaciones"] == 18
entries = result["entradas"]
assert len(entries) == 35
assert len({(e["ley"], e["decreto"], e["publicacion"]) for e in entries}) == 35
assert all(e["fuente"].startswith("https://") and e["clausulas"] for e in entries)
expected = {
    "P94-M": [(2499999, True), (2500001, False)],
    "P94-S": [(2499999, True), (2500001, False)],
    "P94-U": [(2500000, True)],
}
assert {a["id"]: [(c["centavos"], c["deducir"]) for c in a["casos"]] for a in result["alertas"]} == expected
print("Fase III: 35 entradas; 18 comprobaciones; 3 alertas de un mismo decreto.")
