"""Het Arabische oor op de computerstem en op echte mensen: vrij verstaan, en met de drie woorden op het kaartje erbij (het goede en twee die erop lijken)."""
import json, os, re, subprocess, sys, glob, random, difflib
from concurrent.futures import ThreadPoolExecutor
B=__import__("os").environ.get("PROEF","."); soort=sys.argv[1]
kaal=lambda t: re.sub(r"[^\u0621-\u063a\u0641-\u064a ]","",re.sub(r"[\u064b-\u0652\u0670]","",t)).replace("أ","ا").replace("إ","ا").replace("آ","ا").replace("ى","ي").replace("ة","ه").replace("ء","").strip()
if soort=="stem":
    beste={}
    for r in json.load(open(B+"/stem/uit.json")):
        if r["soort"] in("letter","woord"):
            k=(r["stem"],r["soort"],r["tekst"]); 
            if k not in beste or r["lijkt"]>=beste[k]["lijkt"]: beste[k]=r
    # op schijf staat per tekst alleen de laatste poging
    rij=[{"soort":k[1],"woord":k[2],"wie":k[0],"pad":v["pad"]} for k,v in beste.items()]
    def om(r):
        r["f32"]=r["pad"][:-4]+".f32"; subprocess.run(["ffmpeg","-v","error","-y","-i",r["pad"],"-ar","16000","-ac","1","-f","f32le",r["f32"]],check=True)
    with ThreadPoolExecutor(8) as p: list(p.map(om,rij))
else: rij=[{**u,"wie":u["spreker"]} for u in json.load(open(B+"/mens/lijst.json")) if os.path.exists(f'{B}/mens/{i:03d}.f32')] if False else [{**u,"wie":u["spreker"],"f32":f"{B}/mens/{i:03d}.f32"} for i,u in enumerate(json.load(open(B+"/mens/lijst.json"))) if os.path.exists(f"{B}/mens/{i:03d}.f32")]
alle={s:sorted({kaal(r["woord"]) for r in rij if r["soort"]==s}) for s in("letter","woord")}
lot=random.Random(3)
for r in rij:
    w=kaal(r["woord"]); ander=[a for a in alle[r["soort"]] if a!=w]
    dicht=sorted(ander,key=lambda a:-difflib.SequenceMatcher(None,a,w).ratio())[:4]      # lastige buren
    r["kaartjes"]=[w]+lot.sample(dicht,min(2,len(dicht))); lot.shuffle(r["kaartjes"])
def draai(deel):
    p=subprocess.run(["node",B+"/hoor.mjs"],input="".join(json.dumps({"pad":r["f32"],"zinnen":r["kaartjes"]})+"\n" for r in deel),capture_output=True,text=True)
    if p.returncode: print(p.stderr[-800:])
    for r,u in zip(deel,p.stdout.splitlines()): r.update(json.loads(u))
N=8
with ThreadPoolExecutor(N) as p: list(p.map(draai,[rij[i::N] for i in range(N)]))
def kies(tekst,kaartjes):
    t=kaal(tekst or "")
    if not t: return None
    s=[max(difflib.SequenceMatcher(None,x,k).ratio() for x in t.split()+[t.replace(" ","")]) for k in kaartjes]
    m=max(s); return kaartjes[s.index(m)] if m>=.5 and s.count(m)==1 else None
for s in("letter","woord"):
    d=[r for r in rij if r["soort"]==s and "vrij" in r]
    if not d: continue
    vrij=sum(kaal(r["vrij"])==kaal(r["woord"]) for r in d); g=[kies(r["met"],r["kaartjes"]) for r in d]; goed=sum(a==kaal(r["woord"]) for a,r in zip(g,d)); fout=sum(a is not None and a!=kaal(r["woord"]) for a,r in zip(g,d)); leeg=sum(not kaal(r["vrij"]) for r in d)
    print(f"{soort} {s}: {len(d)} opnames | vrij letterlijk goed {vrij} | helemaal niets gehoord {leeg} | goede kaartje uit drie {goed}, verkeerde {fout}, geen {len(d)-goed-fout}")
    print("   vrij mis:",[(kaal(r['woord']),r['vrij']) for r in d if kaal(r['vrij'])!=kaal(r['woord'])][:30])
    print("   verkeerd kaartje:",[(kaal(r['woord']),r['met'],a) for a,r in zip(g,d) if a is not None and a!=kaal(r['woord'])][:20])
json.dump(rij,open(f"{B}/oor_{soort}.json","w"),ensure_ascii=False,indent=1)
