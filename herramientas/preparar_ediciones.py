#!/usr/bin/env python3
"""Importación reproducible de PDFs oficiales. No modifica las fuentes OEA.
Obtención explícita; la comprobación local no accede a la red."""
import argparse
import hashlib
import json
import pathlib
import subprocess
import tempfile
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "fuentes/ediciones-posteriores.json"

def sha(data):
    return hashlib.sha256(data).hexdigest()

def normalize(raw):
    pages = raw.split("\f")
    if pages and not pages[-1].strip():
        pages.pop()
    if not pages or any(not p.strip() for p in pages):
        raise ValueError("Página sin texto; verificar OCR o edición antes de importar")
    return "\n".join(
        f"—— Página {ix} del PDF ——\n" +
        "\n".join(line.rstrip() for line in page.splitlines()).strip("\n") + "\n"
        for ix, page in enumerate(pages, 1)
    ), len(pages)

def prepare(directory, edition, download):
    file = directory / (edition["id"] + ".pdf")
    if download and not file.exists():
        with urllib.request.urlopen(edition["url"], timeout=90) as response:
            data = response.read(50_000_001)
        if len(data) > 50_000_000 or not data.startswith(b"%PDF-"):
            raise ValueError("Descarga no es un PDF válido o excede el límite")
        file.write_bytes(data)
    source = file.read_bytes()
    if not source.startswith(b"%PDF-"):
        raise ValueError(f"No es PDF: {file}")
    raw = subprocess.run(["pdftotext", "-layout", "-enc", "UTF-8", str(file), "-"],
                         check=True, capture_output=True).stdout.decode("utf-8")
    text, pages = normalize(raw)
    if pages < 20:
        raise ValueError("Número de páginas inesperado; revisar fuente")
    content = text.encode("utf-8")
    return {**edition, "pdf_sha256": sha(source), "txt_sha256": sha(content),
            "paginas": pages}, content

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--directorio", type=pathlib.Path, required=True)
    p.add_argument("--descargar", action="store_true")
    p.add_argument("--verificar", action="store_true")
    args = p.parse_args()
    if args.descargar and args.verificar:
        p.error("Verificación no descarga")
    directory = args.directorio.resolve()
    if directory == ROOT or directory == ROOT / "fuentes":
        p.error("Usar directorio independiente para las ediciones")
    directory.mkdir(parents=True, exist_ok=True)
    editions = json.loads(MANIFEST.read_text())["ediciones"]
    results = [prepare(directory, e, args.descargar) for e in editions]
    lock = directory / "ediciones.lock.json"
    expected = json.dumps({"schema": 1, "ediciones": [e for e, _ in results]},
                          ensure_ascii=False, indent=2) + "\n"
    if args.verificar:
        if lock.read_text(encoding="utf-8") != expected:
            raise ValueError("El manifiesto de huellas cambió")
        for e, content in results:
            if (directory / (e["id"] + ".txt")).read_bytes() != content:
                raise ValueError("La transcripción cambió")
    else:
        if lock.exists() and lock.read_text(encoding="utf-8") != expected:
            raise ValueError("Ediciones diferentes: usar otro directorio, no sobrescribir")
        for e, content in results:
            (directory / (e["id"] + ".txt")).write_bytes(content)
        lock.write_text(expected, encoding="utf-8")
    print(f"{len(results)} ediciones; {sum(e['paginas'] for e, _ in results)} páginas.")

if __name__ == "__main__":
    main()
