"""Echte kinderen (Abjad-Kids, MIT) zeggen losse Arabische letters en woorden; wat maakt ons Arabische oor ervan?  meet_kids.py letter|woord [deel/van]"""
import json, re, subprocess, sys, random, difflib, collections
from concurrent.futures import ThreadPoolExecutor
B=__import__("os").environ.get("PROEF",".")          # de map met kids/lijst.json en de geluiden
L=dict(Alif="ألف",Ba="باء",Ta="تاء",Tha="ثاء",Jeem="جيم",Hha="حاء",Kha="خاء",Dal="دال",zal="ذال",Ra="راء",Zai="زاي",Seen="سين",Sheen="شين",sad="صاد",Dad="ضاد",Tah="طاء",Zah="ظاء",Ayn="عين",Gheen="غين",Fa="فاء",Qaf="قاف",Kaf="كاف",Lam="لام",Meem="ميم",Noon="نون",Ha="هاء",Wow="واو",Ya="ياء")
W=dict(Alam="علم",Arnab="أرنب",Asfour="عصفور",Assal="عسل",Bab="باب",Bathenjan="باذنجان",Beit="بيت",Dalu="دلو",Daraj="درج",Defda="ضفدع",Dob="دب",Fam="فم",Farasha="فراشة",Feel="فيل",Ghaba="غابة",Ghaima="غيمة",Ghazal="غزال",Hadeka="حديقة",Hadeya="هدية",Halib="حليب",Hatef="هاتف",Helal="هلال",Jamal="جمل",Jaras="جرس",Kalb="كلب",Ketab="كتاب",Khait="خيط",Kharouf="خروف",Khobz="خبز",Kora="كرة",Leimon="ليمون",Maa="ماء",Meqas="مقص",Nafetha="نافذة",Najm="نجم",Namla="نملة",Om="أم",Patta="بطة",Qalam="قلم",Qamar="قمر",Qerd="قرد",Raml="رمل",Resha="ريشة",Romman="رمان",Saa="ساعة",Sama="سماء",Saqer="صقر",Shajara="شجرة",Shams="شمس",Tamr="تمر",Tefel="طفل",Thahab="ذهب",Thoum="ثوم",Tofaha="تفاحة",Up="أب",Warda="وردة",Yad="يد",Zahra="زهرة",Zaiton="زيتون",Zarafa="زرافة",Zarf="ظرف")
soort=sys.argv[1]; N=T=L if soort=="letter" else W
kaal=lambda t: re.sub(r"[^\u0621-\u063a\u0641-\u064a ]","",re.sub(r"[\u064b-\u0652\u0670]","",t)).replace("أ","ا").replace("إ","ا").replace("آ","ا").replace("ى","ي").replace("ة","ه").replace("ء","").replace("ئ","ي").strip()
import os
rij=[r for r in json.load(open(B+"/kids/lijst.json")) if r["map"] in T and .3<r["s"]<8 and os.path.exists(r["f32"])]
if len(sys.argv)>2: a,n=map(int,sys.argv[2].split("/")); rij=rij[a::n]
alle=sorted({kaal(v) for v in T.values()}); lot=random.Random(5)
# de lastigste buren: bij letters wat op elkaar LIJKT (zelfde romp) en wat op elkaar KLINKT, bij woorden wat er in letters op lijkt
FAM=["باء تاء ثاء نون ياء","جيم حاء خاء هاء","دال ذال ضاد ظاء","راء زاي","سين شين صاد","ضاد دال صاد","طاء تاء","ظاء ذال زاي","عين غين","فاء قاف كاف","لام ألف","ميم نون","واو قاف"]
def buren(w):
    if soort=="letter":
        s=[kaal(x) for f in FAM if w in [kaal(y) for y in f.split()] for x in f.split()]; s=[x for x in dict.fromkeys(s) if x!=w]
        return s if len(s)>=2 else s+[x for x in alle if x!=w and x not in s][:3]
    return sorted((a for a in alle if a!=w),key=lambda a:-difflib.SequenceMatcher(None,a,w).ratio())[:4]
for r in rij:
    r["woord"]=kaal(T[r["map"]]); b=buren(r["woord"]); r["kaartjes"]=[r["woord"]]+lot.sample(b,2); lot.shuffle(r["kaartjes"])
def draai(deel):
    p=subprocess.run(["node",B+"/hoor.mjs"],input="".join(json.dumps({"pad":r["f32"],"zinnen":r["kaartjes"]})+"\n" for r in deel),capture_output=True,text=True)
    if p.returncode: print(p.stderr[-500:])
    for r,u in zip(deel,p.stdout.splitlines()): r.update(json.loads(u))
P=int(os.environ.get("P","10"))
with ThreadPoolExecutor(P) as p: list(p.map(draai,[rij[i::P] for i in range(P)]))
def kies(tekst,k):
    t=kaal(tekst or "")
    if not t: return None
    s=[max(difflib.SequenceMatcher(None,x,q).ratio() for x in t.split()+[t.replace(" ","")]) for q in k]; m=max(s)
    return k[s.index(m)] if m>=.5 and s.count(m)==1 else None
d=[r for r in rij if "vrij" in r]
for r in d: r["keuze"]=kies(r["met"],r["kaartjes"])
goed=sum(r["keuze"]==r["woord"] for r in d); fout=sum(r["keuze"] not in (None,r["woord"]) for r in d); vrij=sum(kaal(r["vrij"])==r["woord"] for r in d); stil=sum(not kaal(r["vrij"]) for r in d); mstil=sum(not kaal(r["met"] or "") for r in d)
print(f"KINDEREN {soort}: {len(d)} opnames van {len({r['kind'] for r in d})} kinderen | vrij letterlijk {vrij} ({vrij/len(d):.0%}) | vrij niets {stil}, met kaartjes niets {mstil} | goede kaartje {goed} ({goed/len(d):.0%}), verkeerde {fout} ({fout/len(d):.0%}), geen {len(d)-goed-fout}")
per=collections.defaultdict(lambda:[0,0,0])
for r in d: per[r["woord"]][0]+=r["keuze"]==r["woord"]; per[r["woord"]][1]+=r["keuze"] not in(None,r["woord"]); per[r["woord"]][2]+=1
print("  slechtste:",sorted([(k,f"{v[0]}/{v[2]}",f"fout {v[1]}") for k,v in per.items()],key=lambda q:eval(q[1]))[:14])
json.dump(d,open(f"{B}/kids_{soort}.json","w"),ensure_ascii=False,indent=1)
