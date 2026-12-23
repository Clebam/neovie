#!/usr/bin/env python3
"""Builds app/assets/drugs.json from the BDPM files (base de données publique des médicaments).

Usage: python3 -I scripts/bdpm_extract.py <bdpm_dir> <output.json> <update date dd/mm/yyyy>
<bdpm_dir> holds CIS_bdpm.txt, CIS_COMPO_bdpm.txt (Latin-1) and CIS_CIP_bdpm.txt (UTF-8),
downloaded from https://base-donnees-publique.medicaments.gouv.fr/telechargement.

Keeps marketed oral / sublingual specialities: brand name, substances, and per strength
the form, the box sizes in units and whether the tablets are scored (« sécable »). Anything unreadable is left out, never guessed.
`cips` maps each box code (CIP13, stopped presentations included) to its drug, strength and
units, as [delta from the previous CIP13, drug index, strength index, units or null].
"""

import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ROUTES = {'orale', 'sublinguale', 'buccale'}
COUNT_UNITS = r'(?:comprimé|gélule|capsule|sachet|pastille|lyophilisat)'


def rows(path, encoding):
    with open(path, encoding=encoding) as f:
        for line in f:
            yield [c.strip() for c in line.rstrip('\n').split('\t')]


def app_form(bdpm_form):
    f = bdpm_form.lower()
    for key, form in [
        ('gélule', 'gélule'),
        ('comprimé', 'comprimé'),
        ('capsule', 'capsule'),
        ('sachet', 'sachet'),
        ('granulé', 'sachet'),
        ('buvable', 'solution buvable'),
        ('sirop', 'solution buvable'),
    ]:
        if key in f:
            return form
    return 'autre'


NUMBER = r'\d+(?:[ \u00a0]\d{3})*(?:[.,]\d+)?'
UNIT = r'(?:mg|g|µg|microgrammes?|milligrammes?|M\.?\s?U\.?I\.?|MILLIONS? (?:d\')?U\.?I\.?|U\.?I\.?|' \
    r'U|%|POUR CENT|ml|mL|IR|mEq)(?![\w.])'
AMOUNT = NUMBER + r'\s*' + UNIT
# "500 mg", "600 mg/300 mg", "20 mg/1 ml", "93,3 mg-162,1 mg"
STRENGTH = re.compile(
    r'(?<![\w,.])(' + AMOUNT + r'(?:\s*[/+-]\s*(?:' + AMOUNT + r'|(?:\d+(?:[.,]\d+)?\s*)?(?:ml|mL|g)\b))*)'
)


def scored_flag(values):
    """1 when every tablet of the strength is scored (« sécable »), 0 when none is,
    None when unknown or mixed."""
    return {frozenset({True}): 1, frozenset({False}): 0}.get(frozenset(values))


def title(words):
    return ' '.join(w.capitalize() if w.isupper() else w for w in words.split())


def brand_and_strength(denomination, composition=None):
    """'PROGRAF 0,5 mg, gélule' → ('Prograf', '0,5 mg'): the strength printed on the box.

    Words before the strength stay in the name ("MACROGOL 4000 ARROW 10 g"), words after it
    (flavour, "SANS SUCRE") are dropped; no readable strength → None. "MAG 2 100 mg" reads as
    "Mag 2" at 100 mg when the [composition] strength says 100 mg, not 2100 mg.
    """
    head = denomination.split(',')[0] if re.search(r'\d,\d', denomination) is None \
        else re.split(r',\s', denomination)[0]
    m = STRENGTH.search(head)
    if m is None:
        return title(re.split(r'\s(?=\d)', head, maxsplit=1)[0]), None
    start, strength = m.start(), m.group(1)
    if composition and re.match(r'\d+ \d{3}', strength):
        rest = strength.split(' ', 1)[1]
        if clean_dosage(rest) == composition:
            start, strength = start + len(strength) - len(rest), rest
    return title(head[:start].rstrip(' (')), clean_dosage(strength)


SALTS = r'\b(mono|di|tri|hémi|sesqui)?hydraté(e)?s?\b|\b(sodique|potassique|calcique|' \
    r'magnésique|disodique|anhydre)\b|^(chlorhydrate|bromhydrate|maléate|tartrate|fumarate|' \
    r'succinate|mésilate|bésilate|sulfate|citrate) d[e\']\s?'


def inn_name(substance):
    t = re.sub(SALTS, '', substance.lower()).strip()
    return re.sub(r'\s+', ' ', t)


def clean_dosage(text):
    t = re.sub(r'(\d)[ \u00a0](?=\d{3}\b)', r'\1', text.strip())
    t = re.sub(r'(?<![\d,.])([1-9]\d{0,2})\.(\d{3})(?!\d)', r'\1\2', t)
    t = re.sub(r'(\d)\.(\d+)(?=\s*(?:mg|g|µg|UI|%|ml|mL)\b)', r'\1,\2', t)
    t = re.sub(r'(\d+(?:,\d+)?)\s*(?:M\.?\s?U\.?I\.?|MILLIONS? (?:d\')?U\.?I\.?)',
               lambda m: f"{round(float(m.group(1).replace(',', '.')) * 1000000)} UI", t)
    t = re.sub(r'\s*POUR CENT\b', ' %', t)
    t = re.sub(r'\s*[/-]\s*1\s*ml\b', '/mL', t, flags=re.I)
    t = re.sub(r'\bml\b', 'mL', t)
    t = re.sub(r'\s*[+-]\s*(?=\d)', '/', t)
    t = re.sub(r',(\d*?)0+\b', lambda m: ',' + m.group(1) if m.group(1) else '', t)
    t = re.sub(r'\bmicrogrammes?\b', 'µg', t)
    t = re.sub(r'\bmilligrammes?\b', 'mg', t)
    t = re.sub(r'\bU\.?I\.?(?=\W|$)', 'UI', t)
    return t


def strengths(compo_rows):
    """Per-unit strength ("5 mg", "800 mg/160 mg") and substances; None if not per unit."""
    groups = defaultdict(dict)
    for r in compo_rows:
        if len(r) < 8:
            continue
        groups[r[7]][r[6]] = r
    dosages, substances = [], []
    for link in sorted(groups, key=lambda k: int(k) if k.isdigit() else 0):
        r = groups[link].get('FT') or groups[link].get('SA')
        if r is None:
            continue
        substances.append(inn_name(r[3]))
        if not re.match(r'^(un|une)\s', r[5].lower()) or not r[4]:
            dosages = None
        elif dosages is not None:
            dosages.append(clean_dosage(r[4]))
    strength = '/'.join(dosages) if dosages else None
    return strength, ' + '.join(dict.fromkeys(substances))


def box_size(label):
    """Units in a box: "5 plaquette(s) … de 10 comprimé(s)" → 50; None if not countable."""
    lead = re.match(r'^(\d+)\s', label)
    per = re.search(r'\bde\s+(\d+)\s*' + COUNT_UNITS, label)
    if per:
        return int(per.group(1)) * (int(lead.group(1)) if lead else 1)
    direct = re.match(r'^(\d+)\s*' + COUNT_UNITS, label)
    return int(direct.group(1)) if direct else None


def main(src, out, updated):
    src = Path(src)
    specialities = {}
    for r in rows(src / 'CIS_bdpm.txt', 'latin-1'):
        if len(r) < 7 or r[6] != 'Commercialisée' or 'homéo' in r[5].lower():
            continue
        if re.search(r'TEINTURE M[EÈ]RE|MAC[EÉ]RAT|\b\d+\s?(?:CH|DH|TM)\b|\bBOIRON\b', r[1], re.I):
            continue
        if not ROUTES & set(r[3].split(';')):
            continue
        specialities[r[0]] = r
    compo = defaultdict(list)
    for r in rows(src / 'CIS_COMPO_bdpm.txt', 'latin-1'):
        if r[0] in specialities:
            compo[r[0]].append(r)
    boxes = defaultdict(set)
    presentations = []  # (CIP13, CIS, units), stopped ones included: old boxes are still scanned
    for r in rows(src / 'CIS_CIP_bdpm.txt', 'utf-8'):
        if r[0] not in specialities or len(r) < 7:
            continue
        n = box_size(r[2])
        n = n if n and 1 < n <= 1000 else None
        if re.fullmatch(r'\d{13}', r[6]):
            presentations.append((int(r[6]), r[0], n))
        if 'commercialisation' in r[4].lower() and 'arrêt' not in r[4].lower() and n:
            boxes[r[0]].add(n)

    drugs = defaultdict(lambda: defaultdict(set))
    scored = defaultdict(set)
    inns = {}
    variant_of = {}  # CIS -> (name, strength, form)
    for cis, r in specialities.items():
        compo_strength, inn = strengths(compo[cis])
        name, printed = brand_and_strength(r[1], compo_strength)
        strength = printed or compo_strength
        if not name or not inn or re.search(r'\d\s?(?:CH|DH)\b', strength or ''):
            continue
        inns.setdefault(name, inn)
        form = app_form(r[2])
        countable = form in ('gélule', 'comprimé', 'capsule', 'sachet')
        drugs[name][(strength or '', form)] |= boxes[cis] if countable else set()
        variant_of[cis] = (name, strength or '', form, countable)
        if form == 'comprimé':
            scored[(name, strength or '', form)].add('sécable' in r[2].lower())

    def strength_key(s):
        m = re.match(r'([\d,]+)\s*(µg|mg|g)?', s)
        if not m:
            return (1, 0, s)
        value = float(m.group(1).replace(',', '.') or 0)
        return (0, value * {'µg': 0.001, 'g': 1000}.get(m.group(2), 1), s)

    result = [
        [
            name,
            inns[name],
            [
                [s, f, sorted(b), scored_flag(scored[(name, s, f)])]
                for (s, f), b in sorted(variants.items(), key=lambda v: strength_key(v[0][0]))
            ],
        ]
        for name, variants in sorted(drugs.items(), key=lambda d: d[0].lower())
    ]
    index = {
        (d[0], v[0], v[1]): (i, j)
        for i, d in enumerate(result)
        for j, v in enumerate(d[2])
    }
    cips = []
    previous = 0
    for cip, cis, n in sorted(presentations):
        if cis not in variant_of:
            continue
        name, strength, form, countable = variant_of[cis]
        i, j = index[(name, strength, form)]
        # Delta from the previous CIP13 keeps the file small.
        cips.append([cip - previous, i, j, n if countable else None])
        previous = cip
    data = {
        'source': 'Base de données publique des médicaments (ANSM, HAS, UNCAM)',
        'updated': updated,
        'drugs': result,
        'cips': cips,
    }
    Path(out).write_text(json.dumps(data, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
    print(f'{len(result)} drugs, {sum(len(d[2]) for d in result)} variants, '
          f'{len(cips)} boxes (CIP13) -> {out}')


if __name__ == '__main__':
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
