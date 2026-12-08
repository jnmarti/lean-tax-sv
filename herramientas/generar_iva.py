#!/usr/bin/env python3
"""Genera los localizadores de la compilación histórica de IVA remitida a la OEA."""

import argparse
from collections import defaultdict
import re

from generar_clausulas import DIVISION, rubrica_previa, segmentar
from generar_indice import FIN_NOTA, PAGINA, RAIZ
from generar_renta import ARTICULO, formatear_datos

FUENTE_IVA = RAIZ / 'fuentes' / 'ley-iva-oea.txt'
DESTINO = RAIZ / 'CodigoTributario' / 'Iva' / 'Datos.lean'
TITULO = re.compile(r'^T[IÍ]TULO ([IVX]+|PRELIMINAR|FINAL)$')
INICIO_NOTA = re.compile(r'^\*?INICIO DE NOTA[:*]?$')
CIERRE = re.compile(r'^DADO EN EL (?:SAL[ÓO]N AZUL|PALACIO LEGISLATIVO)')
DEROGADO = re.compile(r'^(?:DEROGAD[OA]|SUPRIMID[OA])\b', re.I)
# Los dos D.L. 495 son de años distintos. Los artículos aquí reproducidos son distintos.
NOTAS = {315: 645, 876: 820, 2616: 634, 2797: 495, 2820: 406, 2855: 713, 2884: 495}
CONTINUADAS = {54, 353, 468, 527, 704, 1117, 1238, 1890, 2065, 2637}


def localizar_iva(lineas):
    registros = []
    pagina = 0
    titulo = ''
    principal = True
    decreto = 296
    for posicion, renglon in enumerate(lineas, 1):
        texto = renglon.strip()
        if marca := PAGINA.fullmatch(texto):
            pagina = int(marca[1])
        if texto == 'REFORMAS:':
            principal = False
            decreto = None
        if INICIO_NOTA.fullmatch(texto):
            decreto = NOTAS[posicion]
        elif FIN_NOTA.match(texto):
            decreto = 296 if principal else None
        if division := TITULO.fullmatch(texto):
            titulo = division[1]
        if decreto and (articulo := ARTICULO.match(renglon)):
            numero, contenido = articulo.groups()
            registros.append((decreto, numero, titulo if decreto == 296 else '', pagina, posicion,
                              bool(DEROGADO.match(contenido))))

    ids = {(decreto, numero) for decreto, numero, *_ in registros}
    if (pagina != 50 or len(registros) != 192 or len(ids) != len(registros)
            or any((296, str(numero)) not in ids for numero in range(1, 176))):
        raise ValueError('Cambió la estructura de la compilación de IVA')
    return registros


def repartir_iva(lineas, registros):
    comienzos = {linea: (decreto, numero) for decreto, numero, _, _, linea, _ in registros}
    rubricas = {}
    for linea, articulo in comienzos.items():
        if articulo[0] != 296:
            continue
        primera, ultima = rubrica_previa(lineas, linea)
        candidata = ' '.join(lineas[primera - 1:ultima]).strip()
        if (candidata.isupper() and candidata[0].isalpha() and not FIN_NOTA.match(candidata)
                and not candidata.startswith(('ARTÍCULO ', 'ART. ', 'INCISO '))
                and not DIVISION.fullmatch(candidata)):
            rubricas[articulo] = (primera, ultima)

    inicios_rubrica = {primera for primera, _ in rubricas.values()}
    propietario = anterior_a_nota = None
    cuerpos = defaultdict(list)
    paginas = [0]
    for posicion, renglon in enumerate(lineas, 1):
        texto = renglon.strip()
        marca = PAGINA.fullmatch(texto)
        paginas.append(int(marca[1]) if marca else paginas[-1])
        if posicion in NOTAS:
            if not INICIO_NOTA.fullmatch(texto):
                raise ValueError(f'Marca de nota imprevista en L{posicion}')
            anterior_a_nota, propietario = propietario, None
        elif FIN_NOTA.match(texto):
            propietario, anterior_a_nota = anterior_a_nota, None
            continue
        elif posicion in comienzos:
            propietario = comienzos[posicion]
        elif (posicion in inicios_rubrica or DIVISION.fullmatch(texto) or TITULO.fullmatch(texto)
              or CIERRE.match(texto) or texto == 'REFORMAS:'):
            propietario = None
        if propietario is not None:
            cuerpos[propietario].append((posicion, renglon))
    return rubricas, cuerpos, paginas


def segmentar_iva(renglones):
    return segmentar(renglones, paginas_continuadas=CONTINUADAS, codigo=False)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verificar', action='store_true')
    args = parser.parse_args()
    lineas = FUENTE_IVA.read_text(encoding='utf-8').splitlines()
    registros = localizar_iva(lineas)
    resultado = formatear_datos(registros, *repartir_iva(lineas, registros), segmentar_iva, 'Iva', 'generar_iva')
    if args.verificar:
        if DESTINO.read_text(encoding='utf-8') != resultado:
            parser.exit(1, 'El índice de IVA no coincide con el texto de referencia.\n')
    else:
        DESTINO.parent.mkdir(exist_ok=True)
        DESTINO.write_text(resultado, encoding='utf-8')


if __name__ == '__main__':
    main()
