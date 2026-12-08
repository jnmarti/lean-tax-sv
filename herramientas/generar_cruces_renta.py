#!/usr/bin/env python3
"""Extrae remisiones entre los dos estatutos y remisiones internas expresas de renta."""

import argparse
import json
import re

from generar_clausulas import repartir, segmentar
from generar_indice import FUENTE, PAGINA, RAIZ, localizar
from generar_renta import FUENTE_RENTA, localizar_renta, repartir_renta, segmentar_renta

DESTINO = RAIZ / 'CodigoTributario' / 'Auditoria' / 'CrucesRentaDatos.lean'
ID = r'\d+(?:\s*-\s*[a-z])?'
REMISION = re.compile(
    r'\b(?:(?P<literales>literal(?:es)?\s+[a-z]\)(?:(?:\s*,\s*|\s+[yo]\s+)[a-z]\))*)\s+del\s+)?'
    rf'(?:art[íi]culos?|arts?\.)\s*(?P<articulos>{ID}(?:(?:\s*,\s*|\s+[yo]\s+){ID})*)\s+'
    r'(?P<familia>del\s+c[óo]digo tributario|de\s+la\s+ley\s+(?:del?|sobre)\s+impuesto\s+sobre\s+la\s+renta'
    # La referencia del art. 130-A al art. 22 pertenece a la ley anterior.
    r'|de\s+esta\s+ley|de\s+la\s+presente\s+ley)\b(?!\s+derogada\b)', re.I)

# Referencias cuyo destino se desprende del contexto o cuya redacción tiene
# numerales e incisos intercalados. Cada cita debe localizarse en su artículo.
CONTEXTUALES = {
    '14-A': [('Art. 4 numeral 13 de esta Ley', 134, '4')],
    '29': [('artículo 4 numeral 3) inciso segundo de esta ley', 134, '4'),
           ('artículo 3 numeral 1) de esta ley', 134, '3'),
           ('Art. 142 del Código referido', 230, '142')],
    '29-A': [('artículo 62 inciso segundo de esta ley', 134, '62')],
    '30': [('artículo 28 inciso final de esta ley', 134, '28')],
    '30-A': [('Art. 28 inciso final de esta Ley', 134, '28')],
    '33': [('numeral 7) del articulo 29', 134, '29')],
    '34': [('tabla del artículo 37', 134, '37')],
    '35': [('tabla del artículo 37', 134, '37')],
    '36': [('tabla del artículo 37', 134, '37')],
    '39': [('límite señalado en el artículo anterior', 134, '38')],
    '105-A': [('inciso 6º del artículo 72', 134, '72'),
              ('para los efectos del artículo 107', 134, '107')],
    '126': [('artículo 29 numerales 1), 4), 5), 11) e inciso final', 134, '29'),
            ('artículo 29-A numerales 3), 6), 16 y 20) todos de la presente ley', 134, '29-A')],
}


def articulos_con_texto(fuente, localizar_documento, repartir_documento, segmentar_documento):
    lineas = fuente.read_text(encoding='utf-8').splitlines()
    registros = localizar_documento(lineas)
    _, cuerpos, _ = repartir_documento(lineas, registros)
    for decreto, articulo, *_ in registros:
        textos = []
        for clausula in segmentar_documento(cuerpos[decreto, articulo]):
            texto = ' '.join(' '.join(linea.split()) for linea in lineas[clausula.primera - 1:clausula.ultima]
                             if linea.strip() and not PAGINA.fullmatch(linea))
            textos.append(texto)
        yield decreto, articulo, textos


def extraer(*configuracion):
    for decreto, articulo, textos in articulos_con_texto(*configuracion):
        contextuales = CONTEXTUALES.get(articulo, []) if decreto == 134 else []
        encontradas = []
        for ordinal, texto in enumerate(textos, 1):
            for remision in REMISION.finditer(texto):
                familia = remision['familia'].lower()
                if familia.startswith('del código') or familia.startswith('del codigo'):
                    destino = 230
                elif 'impuesto' in familia or decreto == 134:
                    destino = 134
                else:
                    continue
                if decreto == 230 and destino == 230:
                    continue
                literales = re.findall(r'([a-z])\)', (remision['literales'] or '').lower())
                for numero in re.findall(ID, remision['articulos'], re.I):
                    normal = re.sub(r'\s', '', numero).upper()
                    yield decreto, articulo, ordinal, destino, normal, literales, remision[0]
            for candidata in contextuales:
                cita, destino, numero = candidata
                if cita in texto:
                    encontradas.append(candidata)
                    yield decreto, articulo, ordinal, destino, numero, [], cita
        if sorted(encontradas) != sorted(contextuales):
            raise ValueError(f'Cambió la ubicación de las remisiones contextuales de {decreto} art. {articulo}')


def formatear_remisiones(remisiones, nombre, generador):
    filas = []
    for de, art, ordinal, destino, numero, literales, cita in remisiones:
        letras = json.dumps(literales, ensure_ascii=False)
        cita = json.dumps(cita, ensure_ascii=False)
        filas.append(f'  ⟨⟨⟨{de}, "{art}"⟩, {ordinal}⟩, ⟨{destino}, "{numero}"⟩, {letras}, {cita}⟩')
    return (f'-- Generado con herramientas/{generador}.py.\nimport CodigoTributario.Auditoria.Remision\n\n'
            f'namespace CodigoTributario.Auditoria\n\ndef {nombre} : List Remision := [\n'
            + ',\n'.join(filas) + '\n]\n\nend CodigoTributario.Auditoria\n')


def generar():
    configuraciones = ((FUENTE, localizar, repartir, segmentar),
                       (FUENTE_RENTA, localizar_renta, repartir_renta, segmentar_renta))
    return formatear_remisiones((r for c in configuraciones for r in extraer(*c)),
                                'crucesRentaExpresos', 'generar_cruces_renta')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verificar', action='store_true')
    args = parser.parse_args()
    resultado = generar()
    if args.verificar:
        if DESTINO.read_text(encoding='utf-8') != resultado:
            parser.exit(1, 'El catálogo de cruces de renta no coincide con las transcripciones.\n')
    else:
        DESTINO.write_text(resultado, encoding='utf-8')


if __name__ == '__main__':
    main()
