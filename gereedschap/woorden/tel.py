# Telt hoe vaak elk grondwoord (lemma) en elke wortel voorkomt in het woord-voor-woord-bestand (Quranic Arabic Corpus, GPL; via github mustafa0x/quran-morphology).
import sys, collections, re
lem = collections.Counter(); soort = {}; wortel = collections.Counter(); wortel_van = {}; vormen = collections.defaultdict(collections.Counter)
for r in open(sys.argv[1], encoding='utf-8'):
    d = r.rstrip('\n').split('\t')
    if len(d) < 4: continue
    kenm = d[3].split('|')
    l = next((k[4:] for k in kenm if k.startswith('LEM:')), None)
    w = next((k[5:] for k in kenm if k.startswith('ROOT:')), None)
    if l is None: continue
    lem[l] += 1; soort.setdefault(l, collections.Counter())[d[2] + ('/' + kenm[0] if kenm[0] in ('PN','PREF','P','DET','CONJ','PRON','DEM','REL','NEG','INTG','T','LOC','COND','SUB','ACC','VOC','EMPH','PRP','RES','EXP','CERT','INC','SUP','AMD','ANS','AVR','CAUS','CIRC','COM','EQ','EXH','EXL','FUT','IMPN','INT','PREV','PRO','REM','RET','RSLT','SUR') else '')] += 1
    vormen[l][d[1]] += 1
    if w: wortel[w] += 1; wortel_van[l] = w
n = int(sys.argv[2]) if len(sys.argv) > 2 else 400
with open(sys.argv[3] if len(sys.argv) > 3 else '/dev/stdout', 'w', encoding='utf-8') as uit:
    uit.write('rang\tgrondwoord\taantal\tsoort\twortel\tvaakste vormen\n')
    for i, (l, a) in enumerate(lem.most_common(n), 1):
        uit.write('%d\t%s\t%d\t%s\t%s\t%s\n' % (i, l, a, soort[l].most_common(1)[0][0], wortel_van.get(l, ''), ' '.join('%s(%d)' % v for v in vormen[l].most_common(4))))
print(len(lem), 'grondwoorden,', sum(lem.values()), 'stukjes;', len(wortel), 'wortels')
