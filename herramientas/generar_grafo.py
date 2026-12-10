"""Exporta dependencias del entorno de Lean, no coincidencias de nombres en texto."""
from pathlib import Path
import json
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
modules = sorted(ROOT.glob("CodigoTributario/**/*.lean")) + [ROOT / "CodigoTributario.lean"]
names = [str(p.relative_to(ROOT).with_suffix("")).replace("/", ".") for p in modules]
subprocess.run(["lake", "build", *names], cwd=ROOT, check=True)
with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp) / "GrafoGenerado.lean"
    path.write_text("import Lean\n" + "".join(f"import {m}\n" for m in names)
                    + (ROOT / "herramientas/Grafo.lean").read_text())
    subprocess.run(["lake", "env", "lean", str(path)], cwd=ROOT, check=True)
raw = ROOT / "site/grafo-raw.json"
data = json.loads(raw.read_text())
raw.unlink()
nodes = data["declaraciones"]
ids = {n["id"] for n in nodes}
assert len(ids) == len(nodes)
assert all(d in ids for n in nodes for d in n["tipo"] + n["cuerpo"])
# Identificar teoremas escritos por el proyecto (incluidos los privados) sin
# confundirlos con ecuaciones y auxiliares generados por el elaborador.
for n in nodes:
    n["principal"] = False
    n["linea"] = None
for path, module in zip(modules, names):
    for match in re.finditer(r"^\s*(?:private\s+|protected\s+)?(?:theorem|lemma|axiom|def|abbrev|structure|inductive|opaque)\s+([\w.₀-₉']+)", path.read_text(), re.M):
        name = match[1]
        candidates = [n for n in nodes if n["modulo"] == module and
                      (n["nombre"] == name or n["nombre"].endswith("." + name))]
        if len(candidates) == 1:
            n = candidates[0]
            n["linea"] = path.read_text().count("\n", 0, match.start(1)) + 1
            n["principal"] = True
        if re.search(r"\b(theorem|lemma|axiom)\s+", match[0]):
            assert len(candidates) == 1, (module, name, candidates)
            assert candidates[0]["clase"] in ("teorema", "axioma"), (module, name)
data["declaraciones"] = sorted(nodes, key=lambda n: n["id"])
data["sha"] = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
data["modulos"] = names
(ROOT / "site/grafo.json").write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n")
print(f'{len(nodes)} declaraciones; {sum(n["principal"] and n["clase"]=="teorema" for n in nodes)} teoremas explícitos; {len(data["catalogo"])} reglas catalogadas')
