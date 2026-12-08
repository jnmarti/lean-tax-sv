#!/usr/bin/env python3
"""Regenera el índice de párrafos y enumeraciones de la edición histórica de la OEA."""

import argparse
from collections import defaultdict
from dataclasses import dataclass
import re

from generar_indice import DECRETOS_NOTAS, FIN_NOTA, FUENTE, PAGINA, RAIZ, localizar


DESTINO = RAIZ / "CodigoTributario" / "ClausulasDatos.lean"
DIVISION = re.compile(r"^(?:T[IÍ]TULO|CAP[IÍ]TULO|SECCI[OÓ]N) (?:[IVX]+|[A-ZÁÉÍÓÚÑ]+)$")
CIERRE_DECRETO = re.compile(r"^DADO EN EL SAL[ÓO]N AZUL")
ENUMERADOR = re.compile(r"^\s*(?:(?P<letra>[a-z]{1,3})\)|(?P<romano>[ivx]+)\.|"
                        r"(?P<numero>\d+)(?:\.-|[.)-])|(?P<guion>[-–•]))\s+\S", re.I)

# Estos artículos aparecen sin rúbrica en esta edición. El bloque precedente es
# parte del artículo anterior. El art. 110 tiene dos líneas de rúbrica separadas.
SIN_RUBRICA = {"149-A", "158-A", "165-B", "238-A", "238-B", "241-A", "242"}
INICIOS_RUBRICAS = {(230, "110"): 2236}
# La sangría en estos lugares cambia entre páginas o dentro de una lista de la misma clase.
SANGRIAS = {2429: 16, 2436: 8, 2439: 9, 2470: 8, 2488: 16, 2605: 7}

# Páginas cuyo primer renglón continúa un párrafo de la página precedente.
# Son líneas de los separadores de página en la transcripción verificada.
PAGINAS_CONTINUADAS = {
    465, 525, 586, 1177, 1354, 1416, 1889, 2007, 2367, 2664, 2965, 3026,
    3621, 3801, 3982, 4043, 4102, 4161, 4279, 4521, 4764, 4825, 5124,
    5302, 5363, 5424, 5544, 6080, 6143, 6205, 6266, 6386, 6506, 6919,
    7098, 7512, 7690, 7987, 8223, 8868, 9577,
}


@dataclass
class Clausula:
    primera: int
    ultima: int
    forma: str
    padre: int | None


def rubrica_previa(lineas, inicio):
    ultima = inicio - 1
    while ultima > 0 and (not lineas[ultima - 1].strip() or PAGINA.fullmatch(lineas[ultima - 1])):
        ultima -= 1
    primera = ultima
    while primera > 1 and lineas[primera - 2].strip() and not PAGINA.fullmatch(lineas[primera - 2]):
        primera -= 1
    return primera, ultima


def repartir(lineas, registros):
    comienzos = {linea: (decreto, numero) for decreto, numero, _, _, linea, _ in registros}
    rubricas = {}
    for linea, articulo in comienzos.items():
        if articulo[0] == 230 and articulo[1] in SIN_RUBRICA:
            continue
        primera, ultima = rubrica_previa(lineas, linea)
        rubricas[articulo] = (INICIOS_RUBRICAS.get(articulo, primera), ultima)

    inicios_rubricas = {primera for primera, _ in rubricas.values()}
    propietario = None
    anteriores = []
    cuerpos = defaultdict(list)
    paginas = [0]
    for numero, linea in enumerate(lineas, 1):
        texto = linea.strip()
        marca = PAGINA.fullmatch(texto)
        paginas.append(int(marca[1]) if marca else paginas[-1])
        if numero in DECRETOS_NOTAS:
            anteriores.append(propietario)
            propietario = None
        elif FIN_NOTA.match(texto):
            propietario = anteriores.pop()
            continue
        elif numero in comienzos:
            propietario = comienzos[numero]
        elif numero in inicios_rubricas or DIVISION.fullmatch(texto) or CIERRE_DECRETO.match(texto):
            propietario = None
        if propietario is not None:
            cuerpos[propietario].append((numero, linea))

    if anteriores:
        raise ValueError("Hay una nota editorial sin cierre")
    return rubricas, cuerpos, paginas


def leer_forma(linea):
    marca = ENUMERADOR.match(linea)
    if not marca:
        return None
    if letra := marca["letra"]:
        return f'.literal "{letra.lower()}"'
    if numero := marca["numero"]:
        return f'.numeral {int(numero)}'
    if romano := marca["romano"]:
        return f'.romano "{romano.lower()}"'
    return '.guion'


def segmentar(renglones, *, paginas_continuadas=PAGINAS_CONTINUADAS, codigo=True):
    clausulas = []
    niveles = []
    renglon_anterior = 0
    separacion = False
    pagina_continuada = False
    separada_por_nota = False
    for numero, linea in renglones:
        separada_por_nota = separada_por_nota or (renglon_anterior != 0 and numero > renglon_anterior + 1)
        renglon_anterior = numero
        if PAGINA.fullmatch(linea):
            pagina_continuada = numero in paginas_continuadas
            separacion = False
            continue
        if not linea.strip():
            separacion = True
            continue

        forma = leer_forma(linea)
        sangria = len(linea) - len(linea.lstrip())
        if codigo:
            sangria = SANGRIAS.get(numero, sangria)
        if codigo and 7630 < numero < 7764 and forma:
            sangria = 8
        if codigo and 2443 <= numero <= 2462 and forma and forma.startswith('.numeral'):
            sangria = 16
        if codigo and 2472 <= numero <= 2483 and forma and forma.startswith('.numeral'):
            sangria = 16
        if not clausulas or forma or (separacion and not pagina_continuada) or separada_por_nota:
            if forma or sangria:
                while niveles and niveles[-1][0] >= sangria:
                    niveles.pop()
            else:
                niveles.clear()
            padre = niveles[-1][1] if niveles else None
            clausulas.append(Clausula(numero, numero, forma or '.parrafo', padre))
            niveles.append((sangria, len(clausulas)))
        else:
            clausulas[-1].ultima = numero
        separacion = False
        pagina_continuada = False
        separada_por_nota = False
    return clausulas


def tramo(primera, ultima, paginas):
    return f'⟨{primera}, {ultima}, {paginas[primera]}, {paginas[ultima]}⟩'


def generar():
    lineas = FUENTE.read_text(encoding="utf-8").splitlines()
    registros = localizar(lineas)
    rubricas, cuerpos, paginas = repartir(lineas, registros)
    bloques = []
    for decreto, numero, _, _, inicio, _ in registros:
        articulo = (decreto, numero)
        rubrica = 'none'
        if articulo in rubricas:
            rubrica = f'some {tramo(*rubricas[articulo], paginas)}'
        clausulas = segmentar(cuerpos[articulo])
        if not clausulas or clausulas[0].primera != inicio:
            raise ValueError(f"Sin comienzo de artículo en {articulo}")
        renglones = {linea for linea, _ in cuerpos[articulo]}
        filas = []
        for ordinal, clausula in enumerate(clausulas, 1):
            if any(linea not in renglones for linea in range(clausula.primera, clausula.ultima + 1)):
                raise ValueError(f"La cláusula {articulo}/{ordinal} cruza un límite de artículo")
            padre = 'none' if clausula.padre is None else f'some {clausula.padre}'
            fuente = tramo(clausula.primera, clausula.ultima, paginas)
            filas.append(f'    ⟨{ordinal}, {clausula.forma}, {padre}, {fuente}⟩')
        bloques.append(f'  ⟨⟨{decreto}, "{numero}"⟩, {rubrica}, #[\n' + ',\n'.join(filas) + '\n  ]⟩')

    fragmentos = []
    nombres = []
    for inicio in range(0, len(bloques), 16):
        nombre = f'articulado{len(nombres) + 1}'
        nombres.append(nombre)
        fragmentos.append(f'private def {nombre} : Array ArticuloFuente := #[\n'
                          + ',\n'.join(bloques[inicio:inicio + 16]) + '\n]')

    return '''-- Generado con herramientas/generar_clausulas.py.
import CodigoTributario.TextoEstructura

namespace CodigoTributario

''' + '\n\n'.join(fragmentos) + '\n\ndef articulado : Array ArticuloFuente :=\n  (' \
        + ' ++\n    '.join(' ++ '.join(nombres[i:i + 4]) for i in range(0, len(nombres), 4)) \
        + ')\n\nend CodigoTributario\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verificar", action="store_true", help="comprueba el índice sin escribirlo")
    argumentos = parser.parse_args()
    resultado = generar()
    if argumentos.verificar:
        if DESTINO.read_text(encoding="utf-8") != resultado:
            parser.exit(1, "El índice de cláusulas no coincide con el texto de referencia.\n")
    else:
        DESTINO.write_text(resultado, encoding="utf-8")


if __name__ == "__main__":
    main()
