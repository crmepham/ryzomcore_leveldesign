#!/usr/bin/env python3
"""Adds the phrases a compiled rite mission uses to translation/translated/phrase_<lang>.txt when they are missing.

usage: add_rite_phrases.py R_05_15 [R_xx_yy ...]   (reads translation/work/phrases/rites/rite_AA_TT_*_wk.txt)

For a missing phrase K:
 - if the translations already have K_1 or K_1_1 (older compile of the same mission) whose French text equals the
   work text, that phrase's translations are copied under K (clause identifiers renamed to the work ones);
 - otherwise the French work text is used in every language and the entry gets HASH_VALUE 0000000000000000, so the
   translation tools list it as changed (to retranslate).
New entries are appended at the end of each file. Also adds #include lines for new work files to phrase_rites_wk.txt.
"""
import glob, os, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'translation_tools'))
import ryi18n

LD = os.path.abspath(os.path.join(HERE, '..', '..'))
PHR = os.path.join(LD, 'translation', 'work', 'phrases', 'rites')
TR = os.path.join(LD, 'translation', 'translated')
LANGS = ['en', 'fr', 'de', 'es', 'ru', 'ja', 'pt', 'wk']


def norm(p):
    return [' '.join(t.split()) for (_, _, t) in p['clauses']]


def fmt(p, hash_):
    out = '// HASH_VALUE %s\n%s (%s)\n{\n' % (hash_, p['id'], p['params'])
    for cond, cid, t in p['clauses']:
        out += '\t\t%s%s\t[%s]\n' % (cond + ' ' if cond else '', cid, ryi18n.escape(t))
    return out + '\n}\n\n'


def main():
    files = []
    for r in sys.argv[1:]:
        files += sorted(glob.glob(os.path.join(PHR, 'rite_%s_*_wk.txt' % r[2:])))
    tr = {}
    for l in LANGS:
        s, bom = ryi18n.read_text(os.path.join(TR, 'phrase_%s.txt' % l))
        tr[l] = (s, bom, {p['id']: p for p in ryi18n.parse_phrases(s)})
    add = {l: '' for l in LANGS}
    copied = fallback = 0
    seen = set()
    for f in files:
        wk = ryi18n.parse_phrases(ryi18n.read_text(f)[0])
        for p in wk:
            k = p['id']
            if k in tr['en'][2] or k in seen:
                continue
            seen.add(k)
            sib = None
            for suf in ('_1', '_1_1'):
                q = tr['fr'][2].get(k + suf)
                if q and norm(q) == norm(p):
                    sib = k + suf
                    break
            if sib:
                copied += 1
                h = ryi18n.phrase_hash(p)
                for l in LANGS:
                    q = tr[l][2].get(sib)
                    pp = dict(p)
                    if q and len(q['clauses']) == len(p['clauses']):
                        pp['clauses'] = [(c[0], p['clauses'][i][1], q['clauses'][i][2]) for i, c in enumerate(q['clauses'])]
                        add[l] += fmt(pp, h)
                    else:
                        add[l] += fmt(p, '0000000000000000')
            else:
                fallback += 1
                for l in LANGS:
                    add[l] += fmt(p, '0000000000000000')
    for l in LANGS:
        if add[l]:
            path = os.path.join(TR, 'phrase_%s.txt' % l)
            s, bom, _ = tr[l]
            if not s.endswith('\n'):
                s += '\n'
            s += add[l]
            ryi18n.parse_phrases(s)
            ryi18n.write_text(path, s, bom)
    # includes
    inc = os.path.join(PHR, 'phrase_rites_wk.txt')
    s, bom = ryi18n.read_text(inc)
    for f in sorted(glob.glob(os.path.join(PHR, 'rite_*_wk.txt'))):
        line = '#include "%s"' % os.path.basename(f)
        if line not in s:
            s = s.rstrip('\n') + '\n' + line + '\n'
            print('include added', os.path.basename(f))
    ryi18n.write_text(inc, s, bom)
    print('phrases copied from siblings: %d, French fallback: %d' % (copied, fallback))


main()
