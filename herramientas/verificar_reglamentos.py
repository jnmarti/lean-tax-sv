"""Comprueba el contrato del informe publicado y sus regresiones documentales."""
import json
import sys

with open(sys.argv[1], encoding="utf-8") as f:
    data = json.load(f)
assert data["remisionesComprobadas"] == 6
hallazgos = {h["id"]: h for h in data["hallazgos"]}
assert set(hallazgos) == {"RAC90", "RAC147", "RIR32", "RIR17", "RIR29", "RIVA22", "RIVA23", "RIR39", "RIVA20", "RIR38", "RIVA17", "RAC103", "RIR12", "RAC11", "RAC12", "RAC19", "RAC28", "RAC45", "RAC135", "RAC61", "RAC70", "RAC79", "RAC125", "RIVA26"}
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
assert cobertura["RIR"]["estados"] == {"derogado_lista_2001":107,"derogado_anterior":0,"discrepancia_documental":2,"pendiente":0,"cotejo_referencial":0,"cotejo_parcial":0,"modelo_parcial":36}
assert cobertura["RIVA"]["estados"] == {"derogado_lista_2001":24,"derogado_anterior":2,"discrepancia_documental":0,"pendiente":0,"cotejo_referencial":0,"cotejo_parcial":0,"modelo_parcial":26}
assert cobertura["RAC"]["estados"] == {"derogado_lista_2001":0,"derogado_anterior":0,"discrepancia_documental":0,"pendiente":0,"cotejo_referencial":0,"cotejo_parcial":0,"modelo_parcial":148}

assert hallazgos["RAC28"]["clase"] == "Referencia defectuosa"
assert hallazgos["RAC45"]["clase"] == "Posible contradicción"
entradas = data["indiceReferencial"]
assert len(entradas) == len({(e["norma"], e["articulo"]) for e in entradas}) == 160
estados = {(n, a["articulo"]): a["estado"] for n, c in cobertura.items() for a in c["articulos"]}
assert {k for k,v in estados.items() if v == "cotejo_referencial"} <= {(e["norma"], e["articulo"]) for e in entradas}
assert all(estados[e["norma"],e["articulo"]] in ("cotejo_referencial","modelo_parcial") for e in entradas)
assert all(e["tema"] and e["lineaWeb"] > 0 and e["fuente"].startswith("https://") for e in entradas)
assert all(a["linea"] is not None and a["derogado"] is not None for e in entradas for a in e["objetivos"])
assert hallazgos["RAC135"]["clase"] == "Referencia defectuosa"

reglas = data["reglasClausulasRAC"]
assert len(reglas) == len({(r["decreto"],r["articulo"],r["ordinal"],tuple(r["premisas"]),r["conclusion"]) for r in reglas})
assert {r["articulo"] for r in reglas if r["decreto"] == 117} == {str(a) for a in list(range(3,147))+[148]}
assert all(r["premisas"] and r["conclusion"] and r["ordinal"] > 0 for r in reglas)
assert all(estados["RAC",r["articulo"]] == "modelo_parcial" for r in reglas if r["decreto"] == 117)

reglas_ri = data["reglasClausulasRentaIva"]
for norma, decreto in (("RIR",101),("RIVA",83)):
    modelados = {r["articulo"] for r in reglas_ri if r["decreto"] == decreto}
    assert {a for (n,a),e in estados.items() if n == norma and e == "modelo_parcial"} <= modelados
    assert all(estados[norma,a] in ("modelo_parcial","discrepancia_documental") for a in modelados)
assert all(r["premisas"] and r["conclusion"] and r["ordinal"] > 0 for r in reglas_ri)
assert all(hallazgos[k]["clase"] == "Posible contradicción" for k in ("RAC61","RAC70","RIVA26"))
assert all(hallazgos[k]["clase"] == "Referencia defectuosa" for k in ("RAC79","RAC125"))

# Las reglas detalladas conservan coordenadas textuales no confundibles con
# los ordinales internos de la primera modelización.
detalle = data["detalleRAC"]
detalle_ri = data["detalleRentaIva"]
assert len(detalle) == 451
assert len({r["articulo"] for r in detalle}) == 65
assert len(detalle_ri) == 168
assert len({r["ordinal"] for r in detalle + detalle_ri}) == len(detalle + detalle_ri)
assert all(r["literal"] and r["premisas"] and r["conclusion"] for r in detalle + detalle_ri)
assert all(estados["RAC", r["articulo"]] == "modelo_parcial" for r in detalle)
assert all(estados["RIR" if r["decreto"] == 101 else "RIVA", r["articulo"]] in ("modelo_parcial","discrepancia_documental") for r in detalle_ri)
assert {"a","b","c","d","e","f","g","h","i"} <= {r["literal"] for r in detalle if r["articulo"] == "45"}
assert set("abcdefghijklm") <= {r["literal"] for r in detalle_ri if r["decreto"] == 101 and r["articulo"] == "33"}
vigencia = data["vigenciaReglamentaria"]
assert len(vigencia["publicaciones"]) == 9
assert len(vigencia["estados"]) == 345
from collections import Counter
assert Counter(r["estado"] for r in vigencia["estados"]) == {
    "derogado_desde_20011219_segun_textos_coincidentes": 131,
    "derogacion_anterior_fecha_incierta": 2,
    "discrepancia_documental": 2,
    "vigencia_no_certificada": 210,
}
assert all(p["fuente"].startswith("https://") for p in vigencia["publicaciones"])
assert all(p["entradaCalculada"] is None for p in vigencia["publicaciones"] if p["decreto"] in (8,39,60,10))
assert vigencia["fuenteJudicial"] in hallazgos["RAC147"]["fuentes"]


# Todo marcador explícito válido tiene una regla o una clasificación estructural.
from pathlib import Path
root = Path(__file__).resolve().parents[1]
ledger = json.loads((root / "fuentes/cobertura-proposiciones-rac.json").read_text())
by_id = {r["ordinal"]: r for r in detalle}
assert len(ledger) == 301
assert Counter(r["estado"] for r in ledger) == {
    "modelo_vinculado": 287, "encabezado_con_hijos": 11, "continuacion_referencia": 3}
assert len({r["linea"] for r in ledger}) == len(ledger)
for row in ledger:
    assert bool(row["reglas"]) == (row["estado"] == "modelo_vinculado")
    for rid in row["reglas"]:
        assert by_id[rid]["articulo"] == row["articulo"]
        assert (by_id[rid]["literal"] == row["literal"] or
                by_id[rid]["literal"].startswith(row["literal"] + "."))
paragraphs = json.loads((root / "fuentes/inventario-parrafos-rac.json").read_text())
assert len(paragraphs["bloques"]) == 877
assert Counter(r["estado"] for r in paragraphs["bloques"]) == {
    "vinculo_explicito_parcial": 357, "vinculo_base_parcial": 244,
    "titulo_estructural": 256, "encabezado_con_hijos": 11,
    "introduccion_lista_o_definiciones": 9,
}
base_coords = {(r["articulo"],r["ordinal"]) for r in reglas if r["decreto"] == 117}
assert {r["articulo"] for r in paragraphs["bloques"]} == {str(a) for a in range(1,149)}
for row in paragraphs["bloques"]:
    assert all(by_id[rid]["articulo"] == row["articulo"] for rid in row["reglas"])
    assert all((row["articulo"], o) in base_coords for o in row["ordinalesBase"])
    assert row["lineaInicio"] <= row["lineaFin"]
    assert len(row["sha256"]) == 64
