# SPDX-License-Identifier: GPL-3.0-or-later
class_name Schrijver
extends RefCounted
## De letters als pennenstreken, en het oordeel over wat een kind schreef. Pure functies zonder beeld; ui/tekenvlak.gd tekent. De streken staan in
## kern/letters.json en komen uit het lettertype (gereedschap/streken/). Een sleutel is letter en vorm: "baa_los", "alif_eind".
##   Schrijver.romp("baa_los")             de streken van de romp: x naar rechts, y omlaag, 0 = de regel, Alif is 150 hoog (letterhonderdsten)
##   Schrijver.puntjes("baa_los")          waar zijn lichtjes horen, van rechts naar links
##   Schrijver.oordeel("baa_los", lijnen)  wat staat er? {"soort", "teken", "letter", "romp" (staat deze romp er?), "puntjes", "horen", "mist"}
##       goed    het is deze letter, of een van `ook`: `teken` zegt welke
##       wacht   de romp staat er, er is nog geen lichtje
##       ander   het is een andere letter: `letter` ("noen", "taa")
##       zoekt   de romp staat er, maar met zulke puntjes bestaat er geen letter
##       stuk    er mist een stuk van de romp: `mist`, als lijnen op de plek waar ze in deze tekening horen
##       anders  dit is geen letter      leeg   er staat nog (bijna) niets
##   Schrijver.streepje(lijnen, vak, 1.0)  staat er een a-streepje boven de letter in `vak`? "goed" "onder" "anders" "leeg"
##   Schrijver.klinker(lijnen, vak, 1.0)   welk klinkerteken staat er bij die letter? "streepje" "krul" "istreepje" "anders" "leeg"
## `lijnen` = per keer dat de vinger neer was een PackedVector2Array, y omlaag; een tikje is een lijn van een punt. Hoe groot en waar maakt niet uit.
##
## Eerst gaan de kleine losse streken eruit: dat zijn de puntjes. De rest is de romp. Romp en tekening krijgen dezelfde maat, worden over elkaar gelegd en een
## beetje gerekt en gekanteld tot ze zo goed mogelijk passen. Dan telt: is elk stuk van de romp er, en is er niet veel dat er niet bij hoort? Volgorde, richting
## en het aantal streken doen niet mee. De puntjes worden geteld. Een ander aantal is geen fout, het is een andere letter. Vast aan een buur mag de arm zo lang zijn
## als het kind wil: die telt niet mee.

const BESTAND := "res://kern/letters.json"
const N := 36                          ## punten per vorm
const FIJN := 3.0                      ## afstand tussen de punten van romp(), in letterhonderdsten

## Knoppen van het oordeel over de romp; gemeten met tests/kinderhand.gd.
const AFSTAND := 4.5                   ## zo zwaar telt een punt ernaast (afstand in het kwadraat, 1 = de spreiding van de letter)
const HELLING := 0.45                  ## zo zwaar telt een lijn die daar dwars op staat
const KAP := 1.6                       ## erger dan dit kan een punt niet zijn
const STIJF := 0.08                    ## zo weinig rekt de tekening mee
const LEEG := 0.25                     ## zo ver ernaast: dit stukje van de letter is er niet
const BUIG := 0.2                      ## zo weinig buigt ze mee, en wat dat kost
const BOCHT := 1.0
const SMAL := 0.8                      ## zoveel smaller of breder schuift vanzelf recht (macht van e), en wat het kost
const SCHEEL := 0.35
const RECHT := 1.5                     ## smaller dan dit (macht van e) is een letter een rechte streep
const KROM := 0.25                     ## wat rekken en scheef trekken kost
const ZEKER := 0.44                    ## onder deze score is hij goed ...
const MARGE := 0.06                    ## ... als geen andere romp zoveel beter past
const TWEELING := 0.12                 ## twee rompen die zo dicht bij elkaar liggen zijn met de hand hetzelfde
const GAT := 0.13                      ## zo'n groot stuk mag er niet ontbreken
const VEEL := 2.2                      ## zoveel keer de lijn die nodig is: dat is gekras, geen letter die iemand nog eens overtrok ...
const EXTRA := 0.6                     ## ... en zoveel kost de lijn daarvoor (macht van e, boven een kwart te veel)
const NAAST := 17.0                    ## zo ver ernaast hoort het er nog bij ...
const BIJNA := 0.4                     ## ... en gemiddeld niet meer dan dit; en als het ook op een andere letter lijkt ...
const PRECIES := 0.13                  ## ... dan dit

## Knoppen van de puntjes, in letterhonderdsten van de tekening. Ruim in waar een puntje staat, streng in hoeveel het er zijn.
const VRIJ := 13.0                     ## een puntje komt nergens zo dicht bij de romp ...
const LANG := 62.0                     ## ... en is nooit zo groot, ook niet als er twee een streepje werden
const VER := 75.0                      ## zo ver van de romp en de andere puntjes was het een hand op het glas
const EIND := 24.0                     ## zo dicht bij een eind van de romp: een streek is dan een vervolg, en een tikje van ervoor was zoeken
const SAMEN := 10.0                    ## twee tikjes zo dicht op elkaar zijn er een
const DIK := 11.0                      ## zo dik is een puntje; een streepje dat drie keer zo lang is als dik, zijn er twee

## De arm waarmee een letter zijn buur vasthoudt, naast de hoogte van de letter.
const ARM := {"begin": 1.0, "eind": 0.5}      ## breder dan dit is het arm ...
const PLAT := 0.42                     ## ... als wat er dan nog uitsteekt niet hoger komt dan dit, van onderen af
const TWEE_ARMEN := 1.15               ## in het midden steekt er aan allebei de kanten een uit: zo ver naast het tandje telt nog mee
const TAND_GOED := 0.22                ## een net tandje op een lijn past zo goed; elke afwijking komt erbij
const TAND_LAAG := 0.15                ## lager dan dit deel van de breedte wordt het een lijn ...
const TAND_HOOG := 0.65                ## ... en hoger een punt

## Raa en Daal zijn met de hand bijna hetzelfde: allebei een bocht naar links. Waar begin, midden en eind liggen (vanaf het midden van de tekening, 1 = haar spreiding) zegt het meest: bij
## Daal steekt de bocht ver naar rechts, en ligt het eind bijna onder het begin; Raa is een ruime boog die ver naar links weggaat. Zo zwaar telt dat:
const TWEESTRIJD := ["raa_los", "daal_los"]
const HOEK_BEGIN := Vector2(-0.1, 0.25) ## zijn begin ...
const HOEK_MIDDEN := Vector2(0.47, 0.43) ## ... halverwege de streek ...
const HOEK_EIND := Vector2(0.06, 0.16) ## ... en zijn eind ...
const HOEK_NUL := 0.013                ## ... en dit komt erbij: op nul is het precies tussen de twee in

## Letters met een romp die verder niemand heeft. Kent het kind zo'n letter nog niet, dan ziet het oordeel hem ook niet (`negeer`): een Raa met een hoekje is dan gewoon een Raa.
const EIGEN_ROMP := ["waaw", "daal", "jaa"]

## Knoppen van het a-streepje, in letterhonderdsten.
const STREEP_KORT := 13.0              ## korter is het een tikje
const STREEP_LANG := 160.0
const STREEP_RECHT := 0.72             ## zo recht is een streepje: van begin tot eind, naast hoe lang het is
const STREEP_STEIL := 0.94             ## rechter overeind dan dit is het een Alif (sinus van de hoek)
const STREEP_OPZIJ := 90.0             ## zo ver naast de letter mag het staan: boven zijn buur is ook goed, want er is er maar een aan de beurt

## Knoppen van de oe-krul: hoe groot (de diagonaal, in letterhonderdsten), hoe ver rond, en hoe lang de lijn mag zijn naast zijn diagonaal.
const KRUL_KLEIN := 22.0
const KRUL_GROOT := 160.0
const KRUL_ROND := 3.7                 ## (een halve slag is 3,14)
const KRUL_LANG := 4.2
const KRUL_DICHT := 0.2                ## zo dicht komt de lijn weer bij zichzelf, naast zijn diagonaal: daar gaat de lus dicht

## Een romp of een tekening, klaar om te vergelijken: midden op 0, spreiding 1.
class Vorm:
	var lijnen := []
	var punt := PackedVector2Array()
	var kant := PackedVector2Array()       ## richting van de lijn als dubbele hoek, zodat heen en terug hetzelfde is
	var plek: Array[Vector2] = []          ## (streek, waar daarop 0..1)
	var midden := Vector2.ZERO
	var maat := 1.0
	var lang := 0.0                        ## alle lijn bij elkaar
	var breed := 0.0                       ## hoe breed tegen hoe hoog, als macht van e

## De drie klinkertekens: zo heten ze overal in het spel, en zo in letters.json. (Met opzet geen _ in hun naam: letter() knipt daarop.)
const KLINKERS := {"streepje": "streepje_boven", "krul": "krul_boven", "istreepje": "istreepje_onder"}

static var _bron := {}
static var _boek := {}                     ## sleutel -> wat we van deze letter weten

static func bron() -> Dictionary:
	if _bron.is_empty(): _bron = JSON.parse_string(FileAccess.get_file_as_string(BESTAND))["letters"]
	return _bron

## Alle vormen die een kind hier kan schrijven. Op zijn plekjes (ui/plekjes.gd) zijn er nog drie te zien; die vraagt verhaal 1 en 2 nergens, en dan tellen ze bij het herkennen ook niet mee.
const ALLEEN_TE_ZIEN := ["baa_eind", "taa_eind", "noen_eind"]
static var _tekens: Array = []
static func tekens() -> Array:
	if _tekens.is_empty(): _tekens = bron().keys().filter(func(t: String) -> bool: return not t in ALLEEN_TE_ZIEN)
	return _tekens
## "baa" en "los" uit "baa_los", en "taa_dik" en "los" uit "taa_dik_los": de vorm staat achter het laatste streepje.
static func letter(teken: String) -> String: return teken.left(teken.rfind("_")) if "_" in teken else teken
static func vorm(teken: String) -> String: return teken.get_slice("_", teken.get_slice_count("_") - 1) if "_" in teken else ""
static func romp(teken: String) -> Array[PackedVector2Array]: return (_van(teken)["romp"] as Array[PackedVector2Array]).duplicate(true)
static func puntjes(teken: String) -> PackedVector2Array: return (_van(teken)["puntjes"] as PackedVector2Array).duplicate()
## Wie dezelfde romp en dezelfde vorm heeft is familie: alleen aan de puntjes zie je wie het is.
static func familie(teken: String) -> String: return _van(teken)["familie"]

static func _van(teken: String) -> Dictionary:
	if not _boek.has(teken):
		var romp_: Array[PackedVector2Array] = []
		var punt := PackedVector2Array()
		for l in lees(bron()[teken]):
			if l.size() > 1: romp_.append(l)
			else: punt.append(l[0])
		var boven := punt.size() > 0 and is_boven(punt[0], romp_)
		var kaal: Array = zonder_arm(teken, romp_) if vorm(teken) == "midden" else romp_
		_boek[teken] = {"romp": romp_, "puntjes": punt, "boven": punt.size() if boven else 0, "onder": 0 if boven else punt.size(), "familie": (bron()[teken] as String).get_slice(" / ", 0) + vorm(teken), "vorm": maak(kaal), "groot": kader(kaal).size.length()}
	return _boek[teken]

## Van tekst naar punten: "x,y x,y | x,y / x,y". Een / begint een nieuwe streek, een | maakt een hoek.
static func lees(tekst: String) -> Array[PackedVector2Array]:
	var uit: Array[PackedVector2Array] = []
	for streek in tekst.split("/"):
		var lijn := PackedVector2Array()
		for deel in streek.split("|"):
			var p := PackedVector2Array() if lijn.is_empty() else PackedVector2Array([lijn[-1]])
			for xy in deel.split(" ", false):
				var g := xy.split_floats(",")
				p.append(Vector2(g[0], -g[1]))
			if lijn.is_empty(): lijn.append(p[0])
			var bocht := PackedVector2Array([p[0]])
			for i in p.size() - 1:
				var n := maxi(1, roundi(p[i].distance_to(p[i + 1]) / FIJN))
				for k in range(1, n + 1): bocht.append(p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], float(k) / n))
			if p.size() > 2: for i in 3: bocht = glad(bocht)
			lijn.append_array(bocht.slice(1))
		uit.append(lijn)
	return uit

# ------------------------------------------------------------------ het oordeel

## `plek` = waar de letter ongeveer verwacht werd: van de maat van romp() naar die van `lijnen`. `ook` = wat ook goed is, als sleutels: een andere letter ("noen_los"),
## of deze letter in een andere vorm ("alif_los" bij "alif_eind"). Een smalle vorm telt daar pas als zijn puntjes er ook staan: anders is een halve Baa er al een.
## `negeer` = letters die het kind nog nooit zag (EIGEN_ROMP): die staan er dan ook niet.
static func oordeel(teken: String, lijnen: Array, plek := Transform2D(), ook: Array = [], negeer: Array = []) -> Dictionary:
	var uit := {"soort": "leeg", "teken": teken, "letter": "", "romp": false, "puntjes": PackedVector2Array(), "horen": PackedVector2Array(), "mist": []}
	var s := splits(teken, lijnen, plek.get_scale().x)
	if kader(s["romp"]).size.length() < 0.3 * _van(teken)["groot"] * plek.get_scale().x: return uit
	uit["puntjes"] = s["puntjes"]
	var boven := 0
	for p: Vector2 in s["puntjes"]: boven += int(is_boven(p, s["romp"]))
	var onder: int = s["puntjes"].size() - boven
	var romp_ := zonder_arm(teken, s["romp"])
	var d := maak(romp_)
	var wie := _welke(teken, d, boven, onder, negeer)
	uit["letter"] = letter_van(wie, boven, onder)
	if wie != "" and familie(wie) == familie(teken):
		uit["romp"] = true
		uit["horen"] = horen(teken, romp_)
		uit["soort"] = "goed" if uit["letter"] == letter(teken) else "ander" if uit["letter"] != "" else "wacht" if boven + onder == 0 else "zoekt"
		if uit["soort"] in ["goed", "wacht"]: return uit
	var een := _een_van(ook, maak(s["romp"]), boven, onder) if not ook.is_empty() else ""
	if een != "" and boven + onder == 0: for i in 2:               # was alleen Daal ook goed, en is dit een Raa (of andersom)? Dan is het die
		var t: String = TWEESTRIJD[i]
		if familie(een) == familie(TWEESTRIJD[1 - i]) and not letter(t) in negeer and not ook.any(func(q: String) -> bool: return letter(q) == letter(t)) and _past(t, d) + _strijd(een, t, d) + MARGE < _past(een, d):
			uit["letter"] = letter(t)
			een = ""
			break
	if een != "":
		uit.merge({"teken": een, "letter": letter(een), "romp": true, "horen": horen(een, s["romp"]), "soort": "goed" if letter_van(een, boven, onder) == letter(een) else "wacht"}, true)
		if boven + onder == 0: uit["mist"] = _mist(_van(teken)["vorm"], d, plek, PRECIES)      # of is het toch een begin van wat er gevraagd was?
		return uit
	if uit["romp"]: return uit
	if uit["letter"] == "" or boven + onder == 0:                   # een halve Baa lijkt op een Raa: is het precies een stuk van deze letter, dan gaat dat voor
		uit["mist"] = _mist(_van(teken)["vorm"], d, plek, BIJNA if uit["letter"] == "" else PRECIES)
	uit["soort"] = "stuk" if not uit["mist"].is_empty() else "anders" if uit["letter"] in ["", letter(teken)] else "ander"      # dezelfde letter in een andere vorm is het ook niet
	return uit

## Welke van deze sleutels past het best? "" = geen.
static func _een_van(ook: Array, d: Vorm, boven: int, onder: int) -> String:
	var beste := ZEKER
	var wie := ""
	if d == null: return wie
	for t: String in ook:
		var klopt := letter_van(t, boven, onder) == letter(t)
		if not klopt and (boven + onder > 0 or vorm(t) != "los"): continue
		var x := _past(t, d) + (0.0 if klopt else MARGE)
		if x < beste:
			beste = x
			wie = t
	return wie

## De romp zonder de arm naar zijn buur: vooraan gaat die naar links, en achteraan komt hij van rechts. In het midden heeft hij er twee: dan telt alleen het tandje, met aan elke kant een
## stukje arm.
static func zonder_arm(teken: String, romp_: Array) -> Array:
	var v := vorm(teken)
	var k := kader(romp_)
	var links := -INF
	var rechts := INF
	if v == "midden":
		var van := Vector2(INF, 0.0)                     # de regel loopt van het ene uiteinde naar het andere: zo telt een scheve lijn ook als recht, en is het tandje wat erboven uitsteekt
		var tot := Vector2(-INF, 0.0)
		for l: PackedVector2Array in romp_: for p in l:
			if p.x < van.x: van = p
			if p.x > tot.x: tot = p
		var hoog := func(p: Vector2) -> float: return lerpf(van.y, tot.y, (p.x - van.x) / maxf(tot.x - van.x, 0.001)) - p.y
		var top := 0.0
		var waar := van.x
		for l: PackedVector2Array in romp_: for p in l: if hoog.call(p) > top:
			top = hoog.call(p)
			waar = p.x
		var arm := maxf(TWEE_ARMEN * top, 0.12 * k.size.x)
		links = waar - arm
		rechts = waar + arm
		for l: PackedVector2Array in romp_: for p in l: if (p.x < links or p.x > rechts) and hoog.call(p) > 0.75 * top: return romp_      # daar steekt nog een tandje uit: dat is geen arm
	elif not ARM.has(v) or k.size.x <= ARM[v] * k.size.y: return romp_
	elif v == "eind": rechts = k.position.x + ARM[v] * k.size.y
	else: links = k.end.x - ARM[v] * k.size.y
	var uit := []
	for l: PackedVector2Array in romp_:
		var deel := PackedVector2Array()
		for p in l:
			if p.x > rechts or p.x < links:
				if v != "midden" and p.y < k.end.y - PLAT * k.size.y: return romp_             # wat daar uitsteekt gaat omhoog: dat hoort bij de letter, zoals bij een losse Baa
				if deel.size() > 1: uit.append(deel)
				deel = PackedVector2Array()
			else: deel.append(p)
		if deel.size() > 1: uit.append(deel)
	return uit if not uit.is_empty() else romp_

## Staat er een a-streepje boven de letter? `vak` = waar die letter staat, `schaal` = hoeveel een letterhonderdste daar is. Schuin, plat, dun of wat krom: het is allemaal
## goed, als het maar een streepje is, en erboven.
static func streepje(lijnen: Array, vak: Rect2, schaal := 1.0) -> String:
	var l := PackedVector2Array()
	for x: PackedVector2Array in lijnen: if lengte(x) > lengte(l): l = x
	var lang := lengte(l) / schaal
	if lang < STREEP_KORT: return "leeg"
	var k := kader([l])
	var ver := l[0].distance_to(l[-1]) / schaal
	if lang > STREEP_LANG or ver < STREEP_RECHT * lang or absf(l[-1].y - l[0].y) / schaal > STREEP_STEIL * ver: return "anders"
	if absf(k.get_center().x - vak.get_center().x) > vak.size.x * 0.5 + STREEP_OPZIJ * schaal: return "anders"
	return "goed" if k.get_center().y < vak.position.y + vak.size.y * 0.35 else "onder" if k.get_center().y > vak.end.y - vak.size.y * 0.2 else "anders"

## Welk klinkerteken staat er bij de letter in `vak`? Net zo ruim als het a-streepje. Een streepje erboven is de a, eronder de i, en alles met een lus is de oe-krul: ook een negen, een
## rondje met een staart, of een kleine Waaw. Waar die staat maakt niet uit; is hij zo groot als een letter, dan is het er een.
static func klinker(lijnen: Array, vak: Rect2, schaal := 1.0) -> String:
	var groot := kader(lijnen).size.length() / schaal
	if groot > KRUL_KLEIN and groot < KRUL_GROOT and _is_een_lus(lijnen): return "krul"
	var s := streepje(lijnen, vak, schaal)
	return {"goed": "streepje", "onder": "istreepje"}.get(s, s)

## Draait deze lijn helemaal rond, zonder dat het gekras is? Een lus komt weer bij zichzelf uit. En we volgen welke kant hij op gaat: een rechte streep blijft die kant op, een boog draait
## een halve slag, en een lus een hele.
static func _is_een_lus(lijnen: Array) -> bool:
	var l := PackedVector2Array()
	for x: PackedVector2Array in lijnen: if x.size() > 1: l.append_array(x)
	if l.size() < 3 or lengte(l) > KRUL_LANG * kader([l]).size.length(): return false
	l = glad(glad(verdeel(l, 30)))
	var dicht := INF
	for i in 20: for j in range(i + 10, 30): dicht = minf(dicht, l[i].distance_to(l[j]))
	if dicht > KRUL_DICHT * kader([l]).size.length(): return false
	var was := (l[1] - l[0]).angle()
	var nu := 0.0
	var laagst := 0.0
	var hoogst := 0.0
	for i in range(2, l.size()):
		if l[i].distance_to(l[i - 1]) < 0.001: continue
		var kant := (l[i] - l[i - 1]).angle()
		nu += angle_difference(was, kant)
		was = kant
		laagst = minf(laagst, nu)
		hoogst = maxf(hoogst, nu)
	return hoogst - laagst > KRUL_ROND

## Wat Stip vraagt als de romp er staat.
static func vraag_om_lichtjes(teken: String) -> Array: return ["en_zijn_lichtjes" if puntjes(teken).size() == 2 else "en_zijn_lichtje"]

## Welke romp staat er? Goed is goed, tenzij een andere duidelijk beter past. "" = geen.
static func _welke(teken: String, d: Vorm, boven: int, onder: int, negeer: Array = []) -> String:
	if d == null: return ""
	var eigen := _past(teken, d)
	var strijd := not TWEESTRIJD.any(func(t: String) -> bool: return letter(t) in negeer)      # kent het kind er maar een van de twee, dan valt er niets te kiezen
	var zeker := eigen < ZEKER * 0.25                    # dan is hij het. Alleen bij Raa en Daal kijken we nog of het de ander van de twee is
	if zeker and not (strijd and familie(teken) in TWEESTRIJD.map(familie)): return teken
	var klopt := letter_van(teken, boven, onder) == letter(teken)
	var beste := INF
	var wie := ""
	for t: String in TWEESTRIJD if zeker else _anderen(teken):
		if letter(t) in negeer or familie(t) == familie(teken): continue
		var x := _past(t, d) + (MARGE if klopt and letter_van(t, boven, onder) == "" else 0.0)      # de puntjes kloppen, en met die andere romp zijn ze geen letter: dan is er meer voor nodig
		if strijd and x < INF: x += _strijd(teken, t, d)
		if x < beste:
			beste = x
			wie = t
	if eigen < ZEKER and eigen < beste + MARGE: return teken
	return wie if beste < ZEKER * 0.7 and beste < eigen - MARGE else ""

## Raa naast Daal: zoveel slechter past `t` dan zijn maat zegt, als `teken` gevraagd werd. Bij alle andere letters nul.
static func _strijd(teken: String, t: String, d: Vorm) -> float:
	var fs := TWEESTRIJD.map(familie)
	var wie := fs.find(familie(t))
	if wie < 0: return 0.0
	var h := _hoekig(d) * (1.0 if wie == 0 else -1.0)      # hoe meer Daal, hoe minder het een Raa is
	return h if familie(teken) in fs else maxf(0.0, h)

## Is deze bocht meer Daal of meer Raa? Boven nul lijkt hij op Daal, eronder op Raa. (Gewogen met 7500 letters van tests/kinderhand.gd: Raa, Daal,
## en Daal zoals hij tot 25 december 2026 in het spel stond, met een schuine voet. Wie hem zo leerde schrijft hem nog steeds goed.)
static func _hoekig(d: Vorm) -> float:
	var rij := d.lijnen.map(func(l: PackedVector2Array) -> PackedVector2Array:      # van boven naar beneden, ook als het kind onderaan begon of losliet
		if l[0].y <= l[-1].y: return l
		var om := l.duplicate()
		om.reverse()
		return om)
	rij.sort_custom(func(a: PackedVector2Array, b: PackedVector2Array) -> bool: return a[0].y < b[0].y)
	var l := PackedVector2Array()
	for x: PackedVector2Array in rij: l.append_array(x)
	l = glad(glad(verdeel(l, 48)))
	var midden := Vector2.ZERO
	for p in l: midden += p / l.size()
	var spreiding := 0.0
	for p in l: spreiding += p.distance_squared_to(midden) / l.size()
	if spreiding <= 0.0: return 0.0
	var plek := Transform2D(0.0, Vector2.ONE / sqrt(spreiding), 0.0, Vector2.ZERO) * Transform2D(0.0, -midden)
	return clampf(HOEK_NUL + HOEK_BEGIN.dot(plek * l[0]) + HOEK_MIDDEN.dot(plek * l[l.size() / 2]) + HOEK_EIND.dot(plek * l[-1]), -0.3, 0.3)

## Hoe slecht past deze tekening op die romp? 0 = precies; INF = er mist een stuk, of het is gekras.
static func _past(teken: String, d: Vorm) -> float:
	var t: Vorm = _van(teken)["vorm"]
	var past := INF
	if d.lang < t.lang * VEEL:
		var u := leg_op(t, d)
		if u["gat"] < GAT: past = float(u["score"])
	return past if vorm(teken) != "midden" else minf(past, _tandje(d))

## Het tandje in het midden van een woord is maar een bobbel op een lijn, en een kind maakt hem hoog, laag, breed of scheef: over elkaar leggen zegt daar weinig. Daarom kijken we ook zo:
## een lijn met aan allebei de kanten een arm, een top ertussen, en verder niets. Geeft hoe slecht dat klopt, net als _past().
static func _tandje(d: Vorm) -> float:
	const N_ := 24                                       # we kijken in zoveel stroken naast elkaar
	var k := kader(d.lijnen)
	if k.size.x <= 0.0: return INF
	var top := PackedFloat32Array()
	var laag := PackedFloat32Array()
	top.resize(N_)
	laag.resize(N_)
	top.fill(INF)
	laag.fill(-INF)
	var lang := 0.0
	for l: PackedVector2Array in d.lijnen:
		lang += lengte(l)
		for i in range(1, l.size()):
			var n := maxi(1, ceili(l[i].distance_to(l[i - 1]) / k.size.x * N_ * 2.0))
			for j in n + 1:
				var p := l[i - 1].lerp(l[i], float(j) / n)
				var s := clampi(int((p.x - k.position.x) / k.size.x * N_), 0, N_ - 1)
				top[s] = minf(top[s], p.y)
				laag[s] = maxf(laag[s], p.y)
	var gaten := 0
	for s in N_: if top[s] == INF:                       # hier liet het kind even los
		gaten += 1
		top[s] = top[s - 1]
		laag[s] = laag[s - 1]
	var van := (laag[0] + laag[1] + laag[2]) / 3.0       # de armen liggen op de regel, ook als die scheef loopt
	var tot := (laag[N_ - 1] + laag[N_ - 2] + laag[N_ - 3]) / 3.0
	var hoogst := 0.0
	var waar := 0
	var diep := 0.0
	for s in N_:
		var regel := lerpf(van, tot, float(s) / (N_ - 1))
		top[s] = regel - top[s]
		diep = maxf(diep, laag[s] - regel)
		if top[s] > hoogst:
			hoogst = top[s]
			waar = s
	if hoogst <= 0.0: return INF
	var nog_een := 0.0                                   # komt er naast de top nog een?
	for kant: Array in [range(waar, -1, -1), range(waar, N_)]:
		var dal := hoogst
		for s: int in kant:
			dal = minf(dal, top[s])
			nog_een = maxf(nog_een, (top[s] - dal) / hoogst)
	var steil := hoogst / k.size.x
	var plek := float(waar) / N_
	return TAND_GOED + maxf(0.0, TAND_LAAG - steil) * 5.0 + maxf(0.0, steil - TAND_HOOG) + (maxf(0.0, 0.3 - plek) + maxf(0.0, plek - 0.8)) * 2.0 + maxf(0.0, diep / k.size.x - 0.06) * 2.0 + maxf(0.0, nog_een - 0.25) * 1.5 \
		+ maxf(0.0, lang / (k.size.x + 2.0 * hoogst) - 1.1) * 1.5 + float(gaten) / N_

## De rompen waar een kind deze mee kan verwarren, elk een keer: dezelfde vorm, en in een woord ook de losse letters. Zijn eigen andere vormen niet, en ook niet
## wat met de hand hetzelfde is, zoals een tandje en een kleine Raa.
static func _anderen(teken: String) -> Array:
	var van := _van(teken)
	if not van.has("anderen"):
		var gehad := [van["familie"]]
		van["anderen"] = tekens().filter(func(t: String) -> bool:
			if letter(t) == letter(teken) or familie(t) in gehad or vorm(t) != vorm(teken) and (vorm(t) != "los" or leg_op(van["vorm"], _van(t)["vorm"])["score"] < TWEELING): return false
			gehad.append(familie(t))
			return true)
	return van["anderen"]

## Wie is dit, met zoveel puntjes boven en onder? "" = zo'n letter bestaat niet.
static func letter_van(teken: String, boven: int, onder: int) -> String:
	if teken != "": for t: String in tekens(): if familie(t) == familie(teken) and _van(t)["boven"] == boven and _van(t)["onder"] == onder: return letter(t)
	return ""

# ------------------------------------------------------------------ de puntjes

## Haalt de puntjes eruit: {"romp": [lijn, ...], "puntjes": het midden van elk puntje}. Een streepje geeft er twee. `schaal` = zo groot werd de letter verwacht.
static func splits(teken: String, lijnen: Array, schaal := 1.0) -> Dictionary:
	var groot := lijnen.map(func(l: PackedVector2Array) -> float: return kader([l]).size.length())
	var rij := range(lijnen.size())
	rij.sort_custom(func(a: int, b: int) -> bool: return groot[a] > groot[b])
	if rij.is_empty(): return {"romp": [], "puntjes": PackedVector2Array()}
	var begin: int = rij[0]
	var maat := _maat(teken, rij.filter(func(i: int) -> bool: return groot[i] >= groot[begin] * 0.25).map(func(i: int) -> PackedVector2Array: return lijnen[i]))
	var romp_ := [lijnen[begin]]                                     # de grootste streek is van de romp, en wat eraan vast zit ook
	var k := 1
	while k < rij.size():
		var l: PackedVector2Array = lijnen[rij[k]]
		var g: float = groot[rij[k]]
		if g > LANG * maat or _ver(l, romp_) < VRIJ * maat or g > 1.5 * DIK * maat and _bij_eind(l, romp_, EIND * minf(maat, _maat(teken, romp_))):
			if g > 4.0 * maat: romp_.append(l)                       # een tik op de lijn zelf zie je niet
			rij.remove_at(k)
			k = 1
		else: k += 1
	maat = _maat(teken, romp_)
	var los := rij.slice(1).filter(func(i: int) -> bool: return i > begin or groot[i] > 4.0 * maat or not _bij_eind(lijnen[i], romp_, EIND * maat)).map(func(i: int) -> PackedVector2Array: return lijnen[i])      # eerst even op de pijl tikken is geen puntje
	var vak := kader(romp_)
	los.sort_custom(func(a: PackedVector2Array, b: PackedVector2Array) -> bool: return _naast(vak, a[0]) < _naast(vak, b[0]))
	var uit := PackedVector2Array()
	for l: PackedVector2Array in los: for p in _tel(l, DIK * maat):
		if _naast(vak, p) > VER * maxf(maat, schaal) or range(uit.size()).any(func(i: int) -> bool: return uit[i].distance_to(p) < SAMEN * maat): continue
		uit.append(p)
		vak = vak.expand(p)
	return {"romp": romp_, "puntjes": uit}

## Zo groot is wat er staat, naast de romp van `teken`. Horen er twee puntjes bij, of steken er twee armen uit, dan tellen die armen niet mee: met lange armen leek de letter zo groot dat twee
## puntjes er een werden.
static func _maat(teken: String, lijnen: Array) -> float:
	var kort: bool = vorm(teken) == "midden" or vorm(teken) == "begin" and _van(teken)["puntjes"].size() > 1
	return clampf(kader(zonder_arm(teken, lijnen) if kort else lijnen).size.length() / _van(teken)["groot"], 0.4, 2.0)

static func _naast(vak: Rect2, p: Vector2) -> float: return p.distance_to(p.clamp(vak.position, vak.end))

static func _bij_eind(l: PackedVector2Array, romp_: Array, ver: float) -> bool:
	return romp_.any(func(r: PackedVector2Array) -> bool: return minf(minf(l[0].distance_to(r[0]), l[0].distance_to(r[-1])), minf(l[-1].distance_to(r[0]), l[-1].distance_to(r[-1]))) < ver)

## Hoe dicht komt een streek bij de romp?
static func _ver(l: PackedVector2Array, romp_: Array) -> float:
	var best := INF
	for r: PackedVector2Array in romp_: for i in range(1, r.size()): for p in l: best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, r[i - 1], r[i])))
	return best

## Een vlekje is een puntje; een streepje van drie keer zo lang als dik zijn er twee.
static func _tel(l: PackedVector2Array, dik: float) -> PackedVector2Array:
	var midden := Vector2.ZERO
	for p in l: midden += p / l.size()
	var a := l[0]                                                    # de twee punten die het verst uit elkaar liggen, vanaf het midden gezocht
	for p in l: if p.distance_to(midden) > a.distance_to(midden): a = p
	var b := a
	for p in l: if p.distance_to(a) > b.distance_to(a): b = p
	if a == b: return PackedVector2Array([midden])
	var breed := 0.0
	for p in l: breed += 2.0 * p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) / l.size()
	if a.distance_to(b) + dik < 3.0 * (breed + dik): return PackedVector2Array([midden])
	return PackedVector2Array([a, b] if a.x > b.x else [b, a])

## Staat p boven de romp? Binnenin, zoals bij Noen, is ook boven.
static func is_boven(p: Vector2, romp_: Array) -> bool:
	var k := kader(romp_)
	var x := clampf(p.x, k.position.x + k.size.x * 0.12, k.end.x - k.size.x * 0.12)
	var laag := -INF
	for l: PackedVector2Array in romp_: for q in verdeel(l, 40): if absf(q.x - x) <= k.size.x * 0.12 + 0.01: laag = maxf(laag, q.y)
	return p.y < laag

## Waar de lichtjes van `teken` in deze tekening horen.
static func horen(teken: String, romp_: Array) -> PackedVector2Array:
	var t := kader(zonder_arm(teken, romp(teken)) if vorm(teken) == "midden" else romp(teken))
	var k := kader(romp_)
	var maat := k.size.length() / t.size.length()
	var uit := puntjes(teken)
	for i in uit.size():
		var y := k.position.y + (uit[i].y - t.position.y) * maat if _van(teken)["boven"] > 0 else k.end.y + (uit[i].y - t.end.y) * maat
		uit[i] = Vector2(k.position.x + (uit[i].x - t.position.x) / t.size.x * k.size.x, y)
	return uit

# ------------------------------------------------------------------ de romp

static func kader(lijnen: Array) -> Rect2:
	var r := Rect2()
	var leeg := true
	for l: PackedVector2Array in lijnen:
		for p in l:
			r = Rect2(p, Vector2.ZERO) if leeg else r.expand(p)
			leeg = false
	return r

static func lengte(l: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(1, l.size()): s += l[i - 1].distance_to(l[i])
	return s

## Verdeelt N punten eerlijk over de lijnen, strijkt het gewiebel glad en zet alles op dezelfde maat. null = er staat (bijna) niets.
static func maak(lijnen: Array) -> Vorm:
	var totaal := 0.0
	for l: PackedVector2Array in lijnen: totaal += lengte(l)
	if totaal <= 0.0: return null
	var v := Vorm.new()
	v.lijnen = lijnen
	var stap := totaal / N
	for nr in lijnen.size():
		var lang := lengte(lijnen[nr])
		if lang <= 0.0: continue
		var n := maxi(3, roundi(lang / stap))
		var f := glad(verdeel(lijnen[nr], n * 3))
		for i in n:
			var k := i * 3 + 1
			v.punt.append(f[k])
			v.kant.append(Vector2.from_angle((f[mini(k + 2, f.size() - 1)] - f[maxi(k - 2, 0)]).angle() * 2.0))
			v.plek.append(Vector2(nr, (i + 0.5) / n))
	var m := Vector2.ZERO
	for p in v.punt: m += p / v.punt.size()
	var s := 0.0
	for p in v.punt: s += p.distance_squared_to(m) / v.punt.size()
	v.midden = m
	v.maat = maxf(sqrt(s), 0.001)
	var xx := 0.0
	for i in v.punt.size():
		v.punt[i] = (v.punt[i] - m) / v.maat
		xx += v.punt[i].x * v.punt[i].x / v.punt.size()
	v.breed = 0.5 * log(maxf(xx, 0.02) / maxf(1.0 - xx, 0.02))
	v.lang = totaal / v.maat
	return v

## n punten op gelijke afstand, van begin tot eind.
static func verdeel(l: PackedVector2Array, n: int) -> PackedVector2Array:
	var stap := lengte(l) / (n - 1)
	var uit := PackedVector2Array([l[0]])
	var over := stap
	for i in range(1, l.size()):
		var a := l[i - 1]
		var d := a.distance_to(l[i])
		while d >= over and d > 0.0 and uit.size() < n:
			a = a.move_toward(l[i], over)
			uit.append(a)
			d -= over
			over = stap
		over -= d
	while uit.size() < n: uit.append(l[-1])
	return uit

static func glad(l: PackedVector2Array) -> PackedVector2Array:
	for keer in 2:
		var uit := l.duplicate()
		for i in range(1, l.size() - 1): uit[i] = (l[i - 1] + l[i] * 2.0 + l[i + 1]) * 0.25
		l = uit
	return l

## Legt tekening d over romp t. Geeft {"gat": 0..1 (het langste stuk romp dat er niet is), "score" (0 = precies): hoe slecht de romp gedekt is, plus de lijn die er
## niet hoort, plus wat het rekken kostte}.
static func leg_op(t: Vorm, d: Vorm, rondes := 3) -> Dictionary:
	var nt := t.punt.size()
	var nd := d.punt.size()
	# smal of breed schrijven mag: eerst krijgt de tekening ongeveer de breedte van de letter. Een rechte streep heeft geen breedte: daar mag niets verdwijnen
	var scheel := t.breed - d.breed
	var rx := exp(clampf(scheel, -SMAL, SMAL) * 0.5) if absf(t.breed) < RECHT else 1.0
	var start := d.punt.duplicate()
	var kant := d.kant.duplicate()
	for j in nd:
		start[j] = Vector2(start[j].x * rx, start[j].y / rx)
		var c := sqrt(maxf(0.0, (1.0 + kant[j].x) * 0.5)) * rx            # terug naar de enkele hoek, rekken, en weer dubbel
		var s := (kant[j].y / (2.0 * c / rx) if c > 0.0001 else 1.0) / rx
		kant[j] = Vector2(c * c - s * s, 2.0 * c * s) / (c * c + s * s)
	var q := start.duplicate()
	var rek := PackedVector2Array()                # q = rek0 * x + rek1 * y + rek2 * xx + rek3 * yy + rek4 * xy + v
	rek.resize(5)
	var v := Vector2.ZERO
	var bt := PackedFloat32Array()                 # het beste per punt van de letter, en bij welk punt van de tekening
	var bd := PackedFloat32Array()
	var it := PackedInt32Array()
	var id := PackedInt32Array()
	bt.resize(nt)
	bd.resize(nd)
	it.resize(nt)
	id.resize(nd)
	for ronde in rondes + 1:
		bd.fill(INF)
		for i in nt:
			var p := t.punt[i]
			var r := t.kant[i] * HELLING * 0.5
			var best := INF
			var wie := 0
			for j in nd:
				var c := p.distance_squared_to(q[j]) * AFSTAND + HELLING * 0.5 - r.dot(kant[j])
				if c < best:
					best = c
					wie = j
				if c < bd[j]:
					bd[j] = c
					id[j] = i
			bt[i] = best
			it[i] = wie
		if ronde == rondes: break
		# de beste rek voor deze paren, met een veer naar "niet rekken"
		var w := 0.0
		var mp := Vector2.ZERO
		var mq := PackedFloat64Array([0, 0, 0, 0, 0])
		var som := PackedFloat64Array()            # som van f * f per paar vormen, en daarachter f * p
		som.resize(35)
		for k in nt + nd:
			var p := t.punt[k] if k < nt else t.punt[id[k - nt]]
			var s := start[it[k]] if k < nt else start[k - nt]
			var g := 1.0 / (1.0 + 2.0 * (bt[k] if k < nt else bd[k - nt]))
			var f := [s.x, s.y, s.x * s.x, s.y * s.y, s.x * s.y]
			w += g
			mp += p * g
			for i in 5:
				var h: float = f[i] * g
				mq[i] += h
				for j in range(i, 5): som[i * 7 + j] += h * f[j]
				som[i * 7 + 5] += h * p.x
				som[i * 7 + 6] += h * p.y
		mp /= w
		for i in 5:
			for j in range(i, 5): som[i * 7 + j] -= mq[i] * mq[j] / w
			som[i * 7 + 5] -= mq[i] * mp.x
			som[i * 7 + 6] -= mq[i] * mp.y
			som[i * 8] += (STIJF if i < 2 else BUIG) * w
			for j in i: som[i * 7 + j] = som[j * 7 + i]
		som[5] += STIJF * w
		som[13] += STIJF * w
		_los_op(som)
		for i in 5: rek[i] = Vector2(som[i * 7 + 5], som[i * 7 + 6])
		v = mp
		for i in 5: v -= rek[i] * (mq[i] / w)
		for j in nd:
			var s := start[j]
			q[j] = rek[0] * s.x + rek[1] * s.y + rek[2] * (s.x * s.x) + rek[3] * (s.y * s.y) + rek[4] * (s.x * s.y) + v
	var ax := rek[0]
	var ay := rek[1]
	var mist := 0.0
	var over := 0.0
	var gat := 0.0                                 # het langste stuk achter elkaar dat er niet is
	var nu := 0.0
	for i in nt:
		mist += minf(bt[i], KAP) / nt
		nu = 0.0 if bt[i] < LEEG else 1.0 + (nu if i > 0 and t.plek[i].x == t.plek[i - 1].x else 0.0)
		gat = maxf(gat, nu / nt)
	for j in nd: over += minf(bd[j], KAP) / nd
	var gem := maxf((ax.x + ay.y) * 0.5, 0.1)
	var krom := (pow(ax.x - ay.y, 2) * 0.5 + pow(ax.y + ay.x, 2) * 0.5 + pow(ax.y - ay.x, 2)) / (gem * gem) + SCHEEL * scheel * scheel + BOCHT * (rek[2].length_squared() + rek[3].length_squared() + rek[4].length_squared())
	return {"gat": gat, "score": mist + over + krom * KROM + EXTRA * maxf(0.0, log(d.lang / t.lang) - 0.22)}

## Vijf vergelijkingen met twee antwoorden (Gauss); de antwoorden komen in de laatste twee kolommen.
static func _los_op(m: PackedFloat64Array) -> void:
	for i in 5:
		var deel := 1.0 / m[i * 8]
		for k in range(i, 7): m[i * 7 + k] *= deel
		for j in 5:
			if j == i: continue
			var f := m[j * 7 + i]
			for k in range(i, 7): m[j * 7 + k] -= f * m[i * 7 + k]

## Welke stukken mist deze halve romp? Hij wordt op de letter gelegd waar hij het best ligt: schuiven en groter of kleiner mag, rekken niet, en wat er nog
## niet staat telt niet mee. Leeg = wat er staat hoort niet bij deze letter. Wat veel kleiner is dan het grootste stuk dat mist blijft weg.
static func _mist(t: Vorm, d: Vorm, plek: Transform2D, bijna: float) -> Array:
	if d == null: return []
	var terug := plek.affine_inverse()
	var p := PackedVector2Array()
	for x in t.punt: p.append(x * t.maat + t.midden)
	var q := PackedVector2Array()
	for x in d.punt: q.append(terug * (x * d.maat + d.midden))
	var hoek_p := kader(t.lijnen).position
	var beste := INF
	var ligt := Transform2D()
	for begin: Vector2 in [Vector2.ZERO, p[0] - q[0], hoek_p - kader([q]).position]:
		var s := 1.0
		var v := begin
		var som := 0.0
		for ronde in 7:
			som = 0.0
			var w := 0.0
			var mp := Vector2.ZERO
			var mq := Vector2.ZERO
			var pq := 0.0
			var qq := 0.0
			for j in q.size():
				var x := q[j] * s + v
				var best := INF
				var wie := 0
				for i in p.size():
					var c := p[i].distance_squared_to(x) / (NAAST * NAAST) + 0.3 * (1.0 - t.kant[i].dot(d.kant[j]))
					if c < best:
						best = c
						wie = i
				som += minf(best, 1.0)
				var g := 1.0 / (1.0 + best)
				w += g
				mp += p[wie] * g
				mq += q[j] * g
				pq += p[wie].dot(q[j]) * g
				qq += q[j].length_squared() * g
			mp /= w
			mq /= w
			var veer := 600.0 * w                          # de maat blijft liever wat hij was
			s = clampf((pq - w * mp.dot(mq) + veer) / (qq - w * mq.length_squared() + veer), 0.55, 1.8)
			v = mp - mq * s
		if som < beste:
			beste = som
			ligt = Transform2D(Vector2(s, 0), Vector2(0, s), v)
	if beste > bijna * q.size(): return []
	var hier := ligt.affine_inverse()
	var stukken := []
	var n := p.size()
	var i := 0
	while i < n:
		var j := i
		while j < n and t.plek[j].x == t.plek[i].x and not _bij(t, j, p[j], d, q, ligt): j += 1
		if j - i > 1:
			var l: PackedVector2Array = t.lijnen[int(t.plek[i].x)]
			var half := 0.5 * (t.plek[i + 1].y - t.plek[i].y)
			stukken.append([j - i, plek * (hier * l.slice(int(maxf(0.0, t.plek[i].y - half) * (l.size() - 1)), int(minf(1.0, t.plek[j - 1].y + half) * (l.size() - 1)) + 1))])
		i = maxi(j, i + 1)
	var grootste := 0
	for x: Array in stukken: grootste = maxi(grootste, x[0])
	return stukken.filter(func(x: Array) -> bool: return x[0] * 2 > grootste).map(func(x: Array) -> PackedVector2Array: return x[1])

## Loopt er iets getekends langs punt i, in dezelfde richting? Een lijn die er dwars overheen gaat telt niet.
static func _bij(t: Vorm, i: int, p: Vector2, d: Vorm, q: PackedVector2Array, ligt: Transform2D) -> bool:
	for j in q.size(): if (ligt * q[j]).distance_squared_to(p) / (NAAST * NAAST) + 0.7 * (1.0 - t.kant[i].dot(d.kant[j])) < 1.0: return true
	return false
