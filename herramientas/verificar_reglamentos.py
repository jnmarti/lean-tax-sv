"""Comprueba el contrato del informe publicado y sus regresiones documentales."""
import json
import sys

with open(sys.argv[1], encoding="utf-8") as f:
    data = json.load(f)
assert data["remisionesComprobadas"] == 6
hallazgos = {h["id"]: h for h in data["hallazgos"]}
assert set(hallazgos) == {"RAC90", "RAC147", "RIR32", "RIR17", "RIR29", "RIVA22", "RIVA23", "RIR39", "RIVA20", "RIR38", "RIVA17", "RAC103", "RIR12", "RAC11", "RAC12", "RAC19", "RAC28", "RAC45", "RAC135"}
assert hallazgos["RAC90"]["clase"] == "Referencia defectuosa"
assert "literal a)" in hallazgos["RAC90"]["descripcion"]
assert "literal b)" in hallazgos["RAC90"]["descripcion"]
assert hallazgos["RAC147"]["clase"] == "Diferencia documental"
assert "119" in hallazgos["RAC147"]["descripcion"] and "199" in hallazgos["RAC147"]["descripcion"]
assert all(h["corte"] and h["fuentes"] and all(u.startswith("https://") for u in h["fuentes"]) for h in hallazgos.values())

assert all(hallazgos[k]["clase"] == "Posible contradicción" for k in ("RIR32", "RIR17", "RIR29", "RIR39", "RIVA20", "RIR38", "RIVA17", "RAC103", "RIR12", "RAC11", "RAC12", "RAC19"))
assert all(hallazgos[k]["clase"] == "Referencia defectuosa" for k in ("RIVA22", "RIVA23"))

cobertura = {n["norma"]: n for n in data["cobertura"]}
assert set(cobertura) == {"RIR", "RIVA", "RAC"}
for norma, total in {"RIR": 145, "RIVA": 52, "RAC": 148}.items():
    n = cobertura[norma]
    assert n["total"] == total == len(n["articulos"])
    assert len({a["articulo"] for a in n["articulos"]}) == total
    assert sum(n["estados"].values()) == total
    from collections import Counter
    assert all(Counter(a["estado"] for a in n["articulos"])[k] == v for k, v in n["estados"].items())
    assert set(a["estado"] for a in n["articulos"]) <= set(n["estados"])
assert cobertura["RIR"]["estados"] == {"derogado_lista_2001":107,"derogado_anterior":0,"discrepancia_documental":2,"pendiente":0,"cotejo_referencial":23,"cotejo_parcial":7,"modelo_parcial":6}
assert cobertura["RIVA"]["estados"] == {"derogado_lista_2001":24,"derogado_anterior":2,"discrepancia_documental":0,"pendiente":0,"cotejo_referencial":17,"cotejo_parcial":3,"modelo_parcial":6}
assert cobertura["RAC"]["estados"] == {"derogado_lista_2001":0,"derogado_anterior":0,"discrepancia_documental":0,"pendiente":0,"cotejo_referencial":117,"cotejo_parcial":19,"modelo_parcial":12}

assert hallazgos["RAC28"]["clase"] == "Referencia defectuosa"
assert hallazgos["RAC45"]["clase"] == "Posible contradicción"
entradas = data["indiceReferencial"]
assert len(entradas) == len({(e["norma"], e["articulo"]) for e in entradas}) == 160
estados = {(n, a["articulo"]): a["estado"] for n, c in cobertura.items() for a in c["articulos"]}
assert {(e["norma"], e["articulo"]) for e in entradas} == {k for k,v in estados.items() if v == "cotejo_referencial"} | {("RAC","28"),("RAC","45"),("RAC","135")}
assert all(e["tema"] and e["lineaWeb"] > 0 and e["fuente"].startswith("https://") for e in entradas)
assert all(a["linea"] is not None and a["derogado"] is not None for e in entradas for a in e["objetivos"])
assert hallazgos["RAC135"]["clase"] == "Referencia defectuosa"
