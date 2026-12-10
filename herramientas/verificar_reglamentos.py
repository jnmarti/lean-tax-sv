"""Comprueba el contrato del informe publicado y sus regresiones documentales."""
import json
import sys

with open(sys.argv[1], encoding="utf-8") as f:
    data = json.load(f)
assert data["remisionesComprobadas"] == 2
hallazgos = {h["id"]: h for h in data["hallazgos"]}
assert set(hallazgos) == {"RAC90", "RAC147"}
assert hallazgos["RAC90"]["clase"] == "Referencia defectuosa"
assert "literal a)" in hallazgos["RAC90"]["descripcion"]
assert "literal b)" in hallazgos["RAC90"]["descripcion"]
assert hallazgos["RAC147"]["clase"] == "Diferencia documental"
assert "119" in hallazgos["RAC147"]["descripcion"] and "199" in hallazgos["RAC147"]["descripcion"]
assert all(h["corte"] and h["fuentes"] and all(u.startswith("https://") for u in h["fuentes"]) for h in hallazgos.values())
