#!/usr/bin/env python3
"""Checks a new drugs.json before it replaces the current one, and sums up what changed.

Usage: python3 -I scripts/bdpm_check.py <current.json> <new.json>
Prints a Markdown summary. Exit code: 0 = changed and plausible, 3 = nothing changed, 1 = refused.
"""

import json
import sys
from pathlib import Path

MIN_DRUGS = 4000
MIN_BOXES = 10500
MAX_VARIATION = 0.05
LISTED = 30


def load(path):
    data = json.loads(Path(path).read_text(encoding='utf-8'))
    cips, cip = {}, 0
    for delta, drug, strength, units in data['cips']:
        cip += delta
        name, _, variants = data['drugs'][drug]
        cips[cip] = (name, *variants[strength][:2], units)
    return {d[0]: d[1:] for d in data['drugs']}, cips


def refusals(old, new):
    for label, before, after, floor in [
        ('spécialités', old[0], new[0], MIN_DRUGS),
        ('boîtes', old[1], new[1], MIN_BOXES),
    ]:
        if len(after) < floor:
            yield f'{len(after)} {label}, minimum attendu {floor}'
        kept = len(before.keys() & after.keys())
        lost, added = len(before) - kept, len(after) - kept
        if max(lost, added) > MAX_VARIATION * len(before):
            yield f'{label} : {added} ajouts et {lost} retraits, maximum attendu {MAX_VARIATION:.0%}'
        changed = sum(before[k] != after[k] for k in before.keys() & after.keys())
        if changed > MAX_VARIATION * len(before):
            yield f'{label} : {changed} modifiées, maximum attendu {MAX_VARIATION:.0%}'


def names(title, items):
    if items:
        more = f' … et {len(items) - LISTED} autres' if len(items) > LISTED else ''
        print(f'\n**{title} ({len(items)})** : {", ".join(sorted(items)[:LISTED])}{more}')


def main(current, new):
    old, fresh = load(current), load(new)
    if old == fresh:
        print('Aucun changement.')
        return 3
    print('| | Avant | Après |\n|---|---|---|')
    print(f'| Spécialités | {len(old[0])} | {len(fresh[0])} |')
    print(f'| Boîtes (CIP13) | {len(old[1])} | {len(fresh[1])} |')
    common = old[0].keys() & fresh[0].keys()
    names('Ajoutées', fresh[0].keys() - old[0].keys())
    names('Retirées', old[0].keys() - fresh[0].keys())
    names('Modifiées', {n for n in common if old[0][n] != fresh[0][n]})
    for title, a, b in [('Boîtes ajoutées', fresh[1], old[1]), ('Boîtes retirées', old[1], fresh[1])]:
        names(title, {f'{" ".join(a[cip][:2])} ({cip})' for cip in a.keys() - b.keys()})
    refused = list(refusals(old, fresh))
    for reason in refused:
        print(f'\nREFUSÉ : {reason}')
    return 1 if refused else 0


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    sys.exit(main(*sys.argv[1:]))
