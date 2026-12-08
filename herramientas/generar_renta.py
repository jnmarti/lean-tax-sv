#!/usr/bin/env python3
"""Genera los localizadores de la Ley de Impuesto sobre la Renta de la OEA."""

import argparse
from collections import defaultdict
import re

from generar_clausulas import CIERRE_DECRETO, DIVISION, rubrica_previa, segmentar, tramo
from generar_indice import FIN_NOTA, PAGINA, RAIZ

FUENTE_RENTA = RAIZ / 'fuentes' / 'ley-impuesto-renta-oea.txt'
DESTINO = RAIZ / 'CodigoTributario' / 'Renta' / 'Datos.lean'
ARTICULO = re.compile(r'^(?:Art\.|Artículo)\s*(\d+(?:\.-[A-Z]|-[A-Z])?)(?:\.-|\.\s)\s*(.*)$')
REPELE = re.compile(r'^\s*(?:DEROGADO|SUPRIMIDO)\b', re.I)
TITULO = re.compile(r'^T[IÍ]TULO ([IVX]+)$')
# La variante parlamentaria del art. 91 es material editorial, no una norma vigente.
NOTAS = {90: 629, 1775: None, 2376: None, 2667: None, 2678: None, 2744: 496, 2789: 236}
CONTINUADAS = {409, 528, 587, 645, 824, 885, 1064, 1124, 1244, 1305, 1541, 1601, 1722}
SIN_RUBRICA = {'26', '128', '130.-A', '130-A'}


def localizar_renta(lineas):
    registros = []
    pagina = 0
    titulo = ''
    decreto = 134
    cuerpo_principal = True
    for posicion, linea in enumerate(lineas, 1):
        texto = linea.strip()
        if pagina_actual := PAGINA.fullmatch(texto):
            pagina = int(pagina_actual[1])
        if texto == 'REFORMAS:':
            cuerpo_principal = False
            decreto = None
        if posicion in NOTAS:
            if 'NOTA' not in texto:
                raise ValueError(f'Marca de nota inesperada en L{posicion}')
            decreto = NOTAS[posicion]
        if FIN_NOTA.match(texto):
            decreto = 134 if cuerpo_principal else None
        if titulo_actual := TITULO.match(texto):
            titulo = titulo_actual[1]
        if decreto and (articulo := ARTICULO.match(texto)):
            registros.append((decreto, articulo[1], titulo if decreto == 134 else '', pagina,
                              posicion, bool(REPELE.match(articulo[2]))))
    ids = {(decreto, numero) for decreto, numero, *_ in registros}
    if pagina != 50 or len(ids) != len(registros) or any((134, str(i)) not in ids for i in range(1, 134)):
        raise ValueError('Cambió la estructura de la compilación de renta')
    return registros


def repartir_renta(lineas, registros):
    comienzos = {linea: (decreto, numero) for decreto, numero, _, _, linea, _ in registros}
    rubricas = {}
    anterior = 0
    for posicion, articulo in comienzos.items():
        primera, ultima = rubrica_previa(lineas, posicion)
        if (articulo[0] == 134 and articulo[1] not in SIN_RUBRICA
                and primera > anterior and not DIVISION.fullmatch(lineas[primera - 1].strip())
                and not FIN_NOTA.match(lineas[primera - 1].strip())
                and not lineas[primera - 1].strip().startswith(('INCISO ', 'DEROGADO', 'SUPRIMIDO'))):
            rubricas[articulo] = (primera, ultima)
        anterior = posicion

    inicios_rubrica = {comienzo for comienzo, _ in rubricas.values()}
    propietario = None
    anterior_a_nota = None
    cuerpos = defaultdict(list)
    paginas = [0]
    for posicion, linea in enumerate(lineas, 1):
        texto = linea.strip()
        pagina = PAGINA.fullmatch(texto)
        paginas.append(int(pagina[1]) if pagina else paginas[-1])
        if posicion in NOTAS:
            anterior_a_nota = propietario
            propietario = None
        elif FIN_NOTA.match(texto):
            propietario = anterior_a_nota
            anterior_a_nota = None
            continue
        elif posicion in comienzos:
            propietario = comienzos[posicion]
        elif (posicion in inicios_rubrica or DIVISION.fullmatch(texto.rstrip('.'))
              or CIERRE_DECRETO.match(texto) or texto == 'REFORMAS:'):
            propietario = None
        if propietario is not None:
            cuerpos[propietario].append((posicion, linea))
    return rubricas, cuerpos, paginas


def segmentar_renta(renglones):
    return segmentar(renglones, paginas_continuadas=CONTINUADAS, codigo=False)


def formatear_datos(registros, rubricas, cuerpos, paginas, segmentar_documento, nombre, generador):
    indices = []
    bloques = []
    for decreto, numero, titulo, pagina, inicio, derogado in registros:
        articulo = (decreto, numero)
        identificador = f'⟨{decreto}, "{numero}"⟩'
        indices.append(f'  ⟨{identificador}, "{titulo}", {pagina}, {inicio}, {str(derogado).lower()}⟩')
        rubrica = f'some {tramo(*rubricas[articulo], paginas)}' if articulo in rubricas else 'none'
        clausulas = segmentar_documento(cuerpos[articulo])
        if not clausulas or clausulas[0].primera != inicio:
            raise ValueError(f'Falta el encabezado de {articulo}')
        renglones = {linea for linea, _ in cuerpos[articulo]}
        filas = []
        for ordinal, clausula in enumerate(clausulas, 1):
            if any(linea not in renglones for linea in range(clausula.primera, clausula.ultima + 1)):
                raise ValueError(f'Una cláusula de {articulo} cruza sus límites')
            padre = f'some {clausula.padre}' if clausula.padre else 'none'
            fuente = tramo(clausula.primera, clausula.ultima, paginas)
            filas.append(f'    ⟨{ordinal}, {clausula.forma}, {padre}, {fuente}⟩')
        bloques.append(f'  ⟨{identificador}, {rubrica}, #[\n' + ',\n'.join(filas) + '\n  ]⟩')

    nombres = []
    grupos = []
    for inicio in range(0, len(bloques), 16):
        nombre_grupo = f'{nombre.lower()}{len(nombres) + 1}'
        nombres.append(nombre_grupo)
        grupos.append(f'private def {nombre_grupo} : Array ArticuloFuente := #[\n'
                      + ',\n'.join(bloques[inicio:inicio + 16]) + '\n]')
    return (f'-- Generado con herramientas/{generador}.py.\nimport CodigoTributario.Indice\n'
            'import CodigoTributario.TextoEstructura\n\nnamespace CodigoTributario\n\n'
            f'def indice{nombre} : Array Localizador := #[\n' + ',\n'.join(indices) + '\n]\n\n'
            + '\n\n'.join(grupos) + f'\n\ndef articulado{nombre} : Array ArticuloFuente :=\n  '
            + ' ++ '.join(nombres) + '\n\nend CodigoTributario\n')


def generar():
    lineas = FUENTE_RENTA.read_text(encoding='utf-8').splitlines()
    registros = localizar_renta(lineas)
    return formatear_datos(registros, *repartir_renta(lineas, registros), segmentar_renta, 'Renta', 'generar_renta')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verificar', action='store_true')
    args = parser.parse_args()
    resultado = generar()
    if args.verificar:
        if DESTINO.read_text(encoding='utf-8') != resultado:
            parser.exit(1, 'El índice de renta no coincide con el texto de referencia.\n')
    else:
        DESTINO.write_text(resultado, encoding='utf-8')


if __name__ == '__main__':
    main()
