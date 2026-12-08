#!/usr/bin/env python3
"""Extrae las remisiones que involucran la Ley de IVA de la compilación de la OEA."""

import argparse
import json
import re

from generar_clausulas import repartir, segmentar
from generar_cruces_renta import ID, articulos_con_texto, formatear_remisiones
from generar_indice import FUENTE, RAIZ, localizar
from generar_iva import FUENTE_IVA, localizar_iva, repartir_iva, segmentar_iva
from generar_renta import FUENTE_RENTA, localizar_renta, repartir_renta, segmentar_renta

DESTINO = RAIZ / 'CodigoTributario' / 'Auditoria' / 'CrucesIvaDatos.lean'
REMISION = re.compile(
    rf'\b(?:art[íi]culos?|arts?\.)\s*(?P<numeros>{ID}(?:(?:\s*,\s*|\s+[yo]\s+){ID})*)\s+'
    r'(?P<ley>del c[óo]digo tributario|de la ley de impuesto sobre la renta|'
    r'de la ley de (?:impuestos? a la )?transferencia de bienes muebles y a la prestaci[óo]n de servicios|'
    r'de (?:esta|la presente) ley)\b', re.I)

# Formulaciones en que la identificación de la ley o del artículo depende del contexto.
# Se comprueba que cada cita se encuentre en un único bloque del artículo indicado.
CONTEXTUALES = {
    (230, '162'): [('artículo 94 de la ley que regula dicho impuesto', 296, '94', [])],
    (230, '163'): [('artículo 94 de la ley que regula dicho impuesto', 296, '94', [])],
    (230, '86'): [('artículo 30 de la referida ley', 296, '30', [])],
    (134, '29'): [('Art. 70 de la Ley que regula el último impuesto citado', 296, '70', [])],
    (296, '5'): [('artículo 7 literal d) de esta ley', 296, '7', ['d'])],
    (296, '9'): [('artículo 62 numeral 1o.) letra a) de esta ley', 296, '62', ['a'])],
    (296, '11'): [('Art. 6 literal c) inciso segundo de la Ley de Impuesto sobre la Renta', 134, '6', ['c'])],
    (296, '16'): [('Art. 32 Num, 4) Inc. 5º. de la Ley de Impuesto sobre la Renta', 134, '32', [])],
    (296, '17'): [('artículo 51 literal a) de la presente ley', 296, '51', ['a'])],
    (296, '19'): [('artículo 48 literal g) de esta ley', 296, '48', ['g'])],
    (296, '45'): [('artículos 44 y 46 ni los exceptuados en el Art. 174', 296, '44', []),
                  ('artículos 44 y 46 ni los exceptuados en el Art. 174', 296, '46', []),
                  ('artículo 6 literal c) inciso segundo de la Ley de Impuesto sobre la Renta', 134, '6', ['c'])],
    (296, '46'): [('artículo 6 de la ley que regula el referido Impuesto', 134, '6', [])],
    (296, '60'): [('artículos 31 y 65 de la misma', 296, '31', []),
                  ('artículos 31 y 65 de la misma', 296, '65', [])],
    (296, '165'): [('artículos 7 literal m), 17 literales p) y q)', 296, '7', ['m']),
                   ('artículos 7 literal m), 17 literales p) y q)', 296, '17', ['p', 'q']),
                   ('artículo 65-A literal c) e inciso cuarto', 296, '65-A', ['c'])],
    (296, '167-A'): [('literal h) del artículo 45', 296, '45', ['h']),
                     ('artículo 45 literal h) de esta ley', 296, '45', ['h'])],
    (495, '23'): [('artículo 77 de la Ley, reformado por este decreto', 296, '77', [])],
    (495, '14'): [('artículo 46 literal f) de la Ley de Impuesto a la Transferencia de Bienes Muebles',
                   296, '46', ['f'])],
}


def extraer(configuracion):
    for decreto, articulo, bloques in articulos_con_texto(*configuracion):
        for ordinal, texto in enumerate(bloques, 1):
            for cita in REMISION.finditer(texto):
                ley = cita['ley'].lower()
                if 'transferencia' in ley or (decreto == 296 and ley in ('de esta ley', 'de la presente ley')):
                    destino = 296
                elif configuracion[0] == FUENTE_IVA and ley.endswith('código tributario'):
                    destino = 230
                elif configuracion[0] == FUENTE_IVA and ley.endswith('sobre la renta'):
                    destino = 134
                else:
                    continue
                for numero in re.findall(ID, cita['numeros'], re.I):
                    yield decreto, articulo, ordinal, destino, re.sub(r'\s', '', numero).upper(), [], cita[0]
        for cita, destino, numero, letras in CONTEXTUALES.get((decreto, articulo), []):
            coincidencias = [ordinal for ordinal, texto in enumerate(bloques, 1) if cita in texto]
            if len(coincidencias) != 1:
                raise ValueError(f'No se localizó una sola vez en D.L. {decreto} art. {articulo}: {cita}')
            yield decreto, articulo, coincidencias[0], destino, numero, letras, cita


def generar():
    configuraciones = ((FUENTE, localizar, repartir, segmentar),
                       (FUENTE_RENTA, localizar_renta, repartir_renta, segmentar_renta),
                       (FUENTE_IVA, localizar_iva, repartir_iva, segmentar_iva))
    remisiones = (remision for configuracion in configuraciones for remision in extraer(configuracion))
    datos = formatear_remisiones(remisiones, 'remisionesIva', 'generar_cruces_iva')
    articulos = next(bloques for decreto, articulo, bloques in articulos_con_texto(*configuraciones[0])
                     if (decreto, articulo) == (230, '281'))
    literal_b = next(texto for texto in articulos if texto.startswith('b) Las disposiciones del Decreto Legislativo No. 296'))
    enumeracion = literal_b.split('artículos:', 1)[1]
    # El art. 93 sólo se deroga en parte. No se incorpora a la relación de derogaciones completas.
    enumeracion = enumeracion.replace('93 incisos 3º, 5º y 6º,', '')
    derogatorias = re.findall(ID, enumeracion, re.I)
    if '93' in derogatorias or not {'97', '100', '165'} <= set(derogatorias):
        raise ValueError('Cambió la enumeración de derogaciones de IVA en el Código Tributario')
    grupos = [json.dumps(derogatorias[i:i + 14])[1:-1] for i in range(0, len(derogatorias), 14)]
    return datos.replace('\nend CodigoTributario.Auditoria\n',
                         '\n/-- Derogaciones completas de IVA enumeradas en CT 281(b). -/\n'
                         'def derogatoriasCompletasIva : List String := [\n  '
                         + ',\n  '.join(grupos) + '\n]\n\nend CodigoTributario.Auditoria\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verificar', action='store_true')
    args = parser.parse_args()
    resultado = generar()
    if args.verificar:
        if DESTINO.read_text(encoding='utf-8') != resultado:
            parser.exit(1, 'Las remisiones de IVA no coinciden con las transcripciones.\n')
    else:
        DESTINO.write_text(resultado, encoding='utf-8')


if __name__ == '__main__':
    main()
