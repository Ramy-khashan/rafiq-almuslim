"""Builds assets/json/mushaf_pages.json from the QUL downloads.

Inputs (not bundled in the app):
  assets/quran_data/quran_data.db  - KFGQPC V2 (1421H) 15-line page layout
  assets/quran_data/qpc-v2.db      - QPC V2 glyphs, word by word
  <fonts dir>/p1.ttf ... p604.ttf  - QPC V2 page fonts (for line widths)

Output: a JSON list of 604 pages. Each page is
  {"e": widest ayah line in em, "l": [line, ...]} where a line is
  ["s", surah]                      surah name header
  ["b"]                             basmala
  ["a", centered, [[glyph, surah, ayah], ...]]  ayah words

Usage: python3 tool/build_mushaf_layout.py <fonts dir>   (needs fonttools)
"""
import json
import os
import sqlite3
import sys

from fontTools.ttLib import TTFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = sys.argv[1]
OUT = os.path.join(ROOT, 'assets/json/mushaf_pages.json')

layout = sqlite3.connect(os.path.join(ROOT, 'assets/quran_data/quran_data.db'))
words_db = sqlite3.connect(os.path.join(ROOT, 'assets/quran_data/qpc-v2.db'))
words = {
    i: (text.replace(' ', ''), s, a)
    for i, s, a, text in words_db.execute('select id, surah, ayah, text from words')
}

pages = [None] * 604
font = None
font_page = 0
for page, _, kind, centered, first, last, surah in layout.execute(
    'select * from pages order by page_number, line_number'
):
    if font_page != page:
        f = TTFont(os.path.join(FONTS, f'p{page}.ttf'))
        font = (f.getBestCmap(), f['hmtx'], f['head'].unitsPerEm)
        font_page = page
        pages[page - 1] = {'e': 0, 'l': []}
    entry = pages[page - 1]
    if kind == 'surah_name':
        entry['l'].append(['s', surah])
    elif kind == 'basmallah':
        entry['l'].append(['b'])
    else:
        cmap, hmtx, upm = font
        line = [list(words[i]) for i in range(first, last + 1)]
        em = sum(hmtx[cmap[ord(c)]][0] for w in line for c in w[0]) / upm
        entry['e'] = max(entry['e'], round(em, 3))
        entry['l'].append(['a', 1 if centered else 0, line])

assert all(pages), 'missing pages'
with open(OUT, 'w', encoding='utf-8') as out:
    json.dump(pages, out, ensure_ascii=False, separators=(',', ':'))
print('wrote', OUT, os.path.getsize(OUT), 'bytes')
