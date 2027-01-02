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
##       stuk    er mist een stuk van de romp: `mist`, als lijnen op de plek waar ze in deze tekening horen. Staat er bij Kaaf alles behalve zijn krul (of zijn arm), dan is `krul` waar.
##               En kon het ook een letter zijn die wel klaar is (een Laam), dan zit die in `straks`: komt er geen krul, dan is het die
##               Bij de dikke Taa en Zaa net zo: de trommel zonder zijn stok geeft `krul`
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
const LANG_BUIK := 38.0                ## ... en bij een letter met een buik (BUIK) hoort er hoogstens een puntje: een streep zo lang is daar de rest van de lijn. Het kind liet boven aan de kop even los, en ging verderop verder
const VER := 75.0                      ## zo ver van de romp en de andere puntjes was het een hand op het glas ...
const HOOG_LICHTJE := 46.0             ## ... maar bij Faa en bij Zaaj achteraan hangt het lichtje zelf al hoger dan dit: dan mag het zoveel keer dat stuk verder
const HOGER := 2.0
const EIND := 24.0                     ## zo dicht bij een eind van de romp: een streek is dan een vervolg, en een tikje van ervoor was zoeken
const SAMEN := 10.0                    ## twee tikjes zo dicht op elkaar zijn er een
const DIK := 11.0                      ## zo dik is een puntje; een streepje dat drie keer zo lang is als dik, zijn er twee
## Drie puntjes schrijven volwassenen als een klein dakje. Horen er drie (Sjien, Thaa), dan telt dat ook zo: zo breed is het op zijn minst, en zo hoog steekt de nok uit, naast hoe breed het is.
const DAKJE_BREED := 12.0
const DAKJE_HOOG := 0.22
const DAKJE_LANG := 95.0                ## en zo groot mag het zijn: drie lichtjes liggen verder uit elkaar dan twee

## De arm waarmee een letter zijn buur vasthoudt, naast de hoogte van de letter.
const ARM := {"begin": 1.0, "eind": 0.5}      ## breder dan dit is het arm ...
const PLAT := 0.42                     ## ... als wat er dan nog uitsteekt niet hoger komt dan dit, van onderen af
const TWEE_ARMEN := 1.15               ## in het midden steekt er aan allebei de kanten een uit: zo ver naast het tandje telt nog mee
const PLATTE_KOP := 1.5                ## ... en naast het midden van de kop van Chaa, Djiem, de diepe Haa en Ajn zoveel
const SLAK := Vector2(1.45, 0.4)       ## ... en bij Saad en Daad begint het bij hun lus: links ervan hoort het tandje er nog bij, en rechts bijna niets
const TAND_GOED := 0.22                ## een net tandje op een lijn past zo goed; elke afwijking komt erbij
const TAND_LAAG := 0.15                ## lager dan dit deel van de breedte wordt het een lijn ...
const TAND_HOOG := 0.65                ## ... en hoger een punt
## Een brede letter is zelf al breder dan hoog: hier begint zijn arm pas daarna.
const BREDE_ARM := {"saad_begin": 2.5, "daad_begin": 2.5, "saad_eind": 1.9, "daad_eind": 1.9, "taa_dik_eind": 1.25, "dhaa_dik_eind": 1.25, "chaa_begin": 2.7, "djiem_begin": 2.7, "faa_eind": 2.55, "ajn_begin": 1.75, "ghajn_begin": 1.75, "qaaf_eind": 1.75, "haa_eind": 1.35, "marboeta_eind": 1.35, "miem_begin": 1.6, "sien_begin": 2.4, "sjien_begin": 2.4, "baa_eind": 2.75, "taa_eind": 2.75, "kaaf_eind": 1.35}

## Kaaf is de enige letter met een losse tweede streek die geen lichtje is: een krul in zijn buik, en vooraan een arm boven zijn rug. In dit deel van de hele letter ligt het midden daarvan (van links
## naar rechts, en van boven naar beneden, 0 tot 1). Wat daar staat is zijn krul, ook als het een c, een z of een klein golfje werd: niemand anders heeft er een.
const KRUL_VAN := {"kaaf_los": Rect2(0.06, 0.1, 0.72, 0.68), "kaaf_eind": Rect2(0.08, 0.08, 0.62, 0.7), "kaaf_begin": Rect2(0.15, -0.1, 1.0, 0.54)}
const KRUL_IS := 16.0                  ## letterhonderdsten: kleiner is het een puntje ...
const KRUL_HOOGST := 0.66              ## ... en groter dan zo'n deel van de hele letter is het een stuk van zijn romp
const KRUL_KROM := 1.12                ## een krul is langer dan een rechte streep van hoek tot hoek. Een arm hoeft niet krom te zijn ...
const ARM_IS := 0.45                   ## ... maar wel zo lang, naast de kar: anders is het een stukje van zijn rug ...
const ARM_ZEKER := 0.7                 ## ... en zo lang als er iets anders gevraagd was: twee lichtjes in een veeg boven een tandje zijn ook een streep

## De dikke Taa en Zaa zijn een trommel met een stok: ook twee streken, maar de stok staat tegen de trommel aan, en een lichtje is er een lichtje. Eerst de stok mag ook, en alles in een streek ook.
const STOK := ["taa_dik", "dhaa_dik"]
const TROMMEL_ARM := {"begin": 1.75, "eind": 2.6}      ## een trommel zonder stok is laag: zo breed is hij dan, naast zijn hoogte
const TROMMEL_ZEKER := 0.36            ## zo goed moet die op zijn minst passen
const STOK_IS := 45.0                  ## letterhonderdsten: langer is een losse streek de stok, en geen lichtje
const STOK_RECHT := 0.85               ## en zo recht, en zo steil, is een stok zonder trommel
const STOK_STEIL := 0.8

const SCHUIN_RECHT := 0.8              ## zo recht is Alif in de armen van Laam, van boven tot onder, naast hoe lang de lijn is ...
const SCHUIN_GOED := 0.15              ## ... en zo goed past hij dan

## Raa en Daal zijn met de hand bijna hetzelfde: allebei een bocht naar links. Waar begin, midden en eind liggen (vanaf het midden van de tekening, 1 = haar spreiding) zegt het meest: bij
## Daal steekt de bocht ver naar rechts, en ligt het eind bijna onder het begin; Raa is een ruime boog die ver naar links weggaat. Zo zwaar telt dat:
const TWEESTRIJD := ["raa_los", "daal_los"]
const HOEK_BEGIN := Vector2(-0.1, 0.25) ## zijn begin ...
const HOEK_MIDDEN := Vector2(0.47, 0.43) ## ... halverwege de streek ...
const HOEK_EIND := Vector2(0.06, 0.16) ## ... en zijn eind ...
const HOEK_NUL := 0.013                ## ... en dit komt erbij: op nul is het precies tussen de twee in
const HOEK_RUIM := 0.35                ## meer dan dit kan de hoek er nooit af halen

## Letters met een romp die verder niemand heeft. Kent het kind zo'n letter nog niet, dan ziet het oordeel hem ook niet (`negeer`): een Raa met een hoekje is dan gewoon een Raa.
## (Djiem deelt zijn romp met Chaa, en die leert het kind eerst: dus staat alleen Chaa ervoor in de weg.)
const EIGEN_ROMP := ["waaw", "daal", "jaa", "kaaf", "laam", "laamalif", "miem", "sien", "haa", "chaa", "faa", "marboeta", "haa_dik", "qaaf", "ajn", "hamza", "saad", "taa_dik", "jaa_kaal"]
## Deze letters hebben de romp van een letter die het kind al kende, met andere lichtjes. Zolang het ze niet kent zegt niemand dat ze bestaan: twee lichtjes op Haa zoeken dan gewoon een plekje.
const STIL := ["marboeta", "haa_dik", "jaa_kaal"]
## De kop met de buik (Chaa en Djiem, en zonder lichtje de diepe Haa; en Ajn en Ghajn): boven is hier boven zijn kop, en alles eronder is in zijn buik, ook als de buik zelf thuis bleef. (Bij Noen is binnenin juist boven.) Alleen daaraan zie je wie het is.
const BUIK := ["chaa", "djiem", "haa_dik", "ajn", "ghajn"]
## Los is de slurf van Faa langer en vlakker dan de kom van Qaaf, maar een kind ziet dat verschil niet: met zoveel lichtjes is het de ander.
const TWEELINGEN := {"faa_los": [2, "qaaf"]}
const BUIK_RUIM := 24.0                ## letterhonderdsten: is er maar een van de twee gevraagd, dan mag zijn lichtje zover aan de verkeerde kant van de streep liggen
## Een oude letter met nieuwe lichtjes is een nieuwe (verhaal 4 tot en met 7). Schrijft het kind alleen de oude, dan is dat iemand die het kent: hij blijft staan, en zijn lichtjes kunnen er nog op.
const OUD := {"sjien": "sien", "thaa": "taa", "zaaj": "raa", "dhaal": "daal", "marboeta": "haa", "ghajn": "ajn", "daad": "saad", "dhaa_dik": "taa_dik"}
## Deze letters zijn af zonder lichtje. Zet het kind er toch een bij, dan zweeft dat weer op, en de letter blijft staan (Daad en Zaa kijken alleen om de hoek; de lichtjes van Jaa gaan weer slapen).
const BLIJFT := ["saad", "taa_dik", "jaa_kaal"]
## De letters van verhaal 3 hebben nooit een lichtje. Zette het kind er een, dan is het dus geen van die vier. En hoort er bij wat gevraagd is een lichtje dat er nog niet staat (een Noen lijkt op een
## korte Laam, het tandje van Baa ook), dan moet zo'n kale letter zoveel beter passen: dat lichtje komt nog.
const KAAL := ["kaaf", "laam", "laamalif", "miem", "sien", "haa", "ajn", "hamza"]
const KAAL_RUIM := 0.12
const MET_KAAF := ["baa_eind", "taa_eind", "noen_eind"]      ## deze vormen kwamen er met Kaaf bij (verhaal 3). Kent het kind die nog niet, dan tellen ze ook niet mee: zo blijft voor verhaal 1 en 2 alles gelijk

const MET_CHAA := ["dhaal_eind", "zaaj_eind"]                ## en deze met Chaa (verhaal 5): kent het kind die nog niet, dan zoekt een lichtje op Daal of Raa achteraan gewoon een plekje, zoals het altijd deed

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

## Het rondje: elke lus is er een als er een rondje gevraagd is, ook klein, met een staartje, een paar keer rond, of nog een stukje open.
const ROND_KLEIN := 10.0
const ROND_LANG := 9.0
const ROND_OPEN := 0.55                ## zo'n gat mag erin zitten, naast zijn diagonaal ...
const ROND_ROND := 3.7                 ## ... als hij ver genoeg rondgaat
## Het vogeltje: een haakje, en dan een streepje eronder. Een kind maakt er een 2, een z of een s van, of zet het haakje en het streepje los neer: als het maar meer is dan een streep, en geen rondje.
const VOGEL_KROM := 1.45               ## zoveel keer zo lang als van hoek tot hoek
const VOGEL_LANG := 4.5
## Het dubbel-teken: elke streek met twee kuiltjes, rond of hoekig, in een keer of als twee losse bakjes.
const KUIL_VAAG := 0.12                 ## als erom gevraagd is mag de tand ertussen ook bijna glad zijn: een vlugge hand strijkt hem weg
const KUIL_DIEP := 0.24                ## zo diep is een kuiltje aan allebei de kanten, naast hoe hoog de streek is ...
const KUIL_PLAT := 0.2                ## ... en zo hoog is die op zijn minst, naast hoe breed: anders is het een streepje dat wiebelt
const KUIL_LANG := 3.4                 ## zo lang als van hoek tot hoek: meer is gekras
const KUIL_VAST := 0.22                ## liet het kind even los, en ging het zo dichtbij verder (naast hoe groot het is), dan is het een streek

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

## De klinkertekens, en het rondje, het vogeltje, het dubbel-teken en het kleine Alifje (dat het kind nooit schrijft: het springt mee met Haa): zo heten ze overal in het spel, en zo in letters.json. (Met opzet geen _ in hun naam: letter() knipt daarop.)
const KLINKERS := {"streepje": "streepje_boven", "krul": "krul_boven", "istreepje": "istreepje_onder", "rondje": "rondje_boven", "vogeltje": "vogeltje_boven", "dubbel": "dubbel_boven", "alifje": "alifje_boven", "anstreepjes": "anstreepjes_boven", "oenkrullen": "oenkrullen_boven"}

static var _bron := {}
static var _boek := {}                     ## sleutel -> wat we van deze letter weten

static func bron() -> Dictionary:
	if _bron.is_empty():
		_bron = JSON.parse_string(FileAccess.get_file_as_string(BESTAND))["letters"]
		var samen := str(_bron["laamalif_los"]).split(" / ")      # op een bord schrijft het kind ze na elkaar: eerst Laam, en dan Alif, schuin in zijn armen
		_bron["laam_knuffel"] = samen[0]
		_bron["alif_knuffel"] = samen[1]
	return _bron

static func tekens() -> Array: return bron().keys()
## "baa" en "los" uit "baa_los", en "taa_dik" en "los" uit "taa_dik_los": de vorm staat achter het laatste streepje.
static func letter(teken: String) -> String: return teken.left(teken.rfind("_")) if "_" in teken else teken
static func vorm(teken: String) -> String: return teken.get_slice("_", teken.get_slice_count("_") - 1) if "_" in teken else ""
## Kaaf, de dikke Taa en Zaa: na de eerste streek komt er nog een, die geen lichtje is.
static func in_twee(teken: String) -> bool: return KRUL_VAN.has(teken) or letter(teken) in STOK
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
		var boven := punt.size() > 0 and (is_boven(punt[0], romp_) if not letter(teken) in BUIK else _boven_de_kop(punt[0], romp_))
		var kaal: Array = zonder_arm(teken, romp_) if vorm(teken) == "midden" else romp_
		_boek[teken] = {"romp": romp_, "puntjes": punt, "boven": punt.size() if boven else 0, "onder": 0 if boven else punt.size(), "familie": " / ".join((bron()[teken] as String).split(" / ").slice(0, romp_.size())) + vorm(teken), "vorm": maak(kaal), "groot": kader(kaal).size.length()}
		if KRUL_VAN.has(teken): _boek[teken]["zonder_krul"] = maak([romp_[0]])
		if letter(teken) in STOK: _boek[teken]["trommel"] = maak(zonder_arm(teken, [romp_[0]], TROMMEL_ARM.get(vorm(teken), 0.0)))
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
	var tel := _tel_puntjes(teken, s["puntjes"], s["romp"], ook, negeer)
	var er: int = s["puntjes"].size()
	var romp_ := zonder_arm(teken, s["romp"])
	var d := maak(romp_)
	var wie := _welke(teken, d, tel, negeer, s["romp"])
	var goed_zo := wie != "" and familie(wie) == familie(teken)
	var kaaf := {} if goed_zo and (KRUL_VAN.has(teken) or letter(teken) in ["haa", "marboeta"] + STOK or _wie_is(teken, tel) == letter(teken) and er == 3 or not KRUL_VAN.has(teken) and _loopt_door(s["romp"], EIND * plek.get_scale().x, vorm(teken) == "los")) else _is_een_kaaf(teken, lijnen, plek.get_scale().x, ook, negeer)
	if letter(teken) in STOK and not goed_zo:
		var half := _halve_trommel(teken, s["romp"], wie, ook)
		if not half.is_empty():
			uit.merge({"soort": "stuk"}.merged(half), true)
			return uit
	if not kaaf.is_empty() and kaaf["mist"].is_empty():
		if familie(kaaf["teken"]) == familie(teken): wie = teken
		else:
			var mag: bool = kaaf["teken"] in ook
			uit.merge({"soort": "goed" if mag else "ander", "letter": "kaaf", "romp": mag, "puntjes": PackedVector2Array()}, true)
			if mag: uit["teken"] = kaaf["teken"]
			return uit
	elif not kaaf.is_empty():                                # de kar staat er, zonder krul. Is het toch iets anders dat ook goed is (Laam, of een kom waar het lichtje nog bij komt)? Alleen als dat duidelijk beter past is het dat meteen
		var heel := maak(s["romp"])
		var een_ := teken if goed_zo and (_wie_is(teken, tel) == letter(teken) or er == 0) else _een_van(ook.filter(func(t: String) -> bool: return letter(t) != "kaaf"), heel, tel)
		var x := INF if een_ == "" else _past(een_, d if een_ == teken else heel)
		var gevraagd := letter(teken) == "kaaf"
		if x > float(kaaf["past"]) + (-MARGE if gevraagd else MARGE):
			uit.merge({"soort": "stuk", "mist": kaaf["mist"], "krul": true}, true)
			if x < (float(kaaf["past"]) if gevraagd else INF): uit["straks"] = {"soort": "goed", "teken": een_, "letter": letter(een_), "romp": true, "horen": horen(een_, romp_ if een_ == teken else s["romp"]), "puntjes": s["puntjes"], "mist": []}
			return uit
	uit["letter"] = _wie_is(wie, tel)
	if wie != "" and familie(wie) == familie(teken):
		uit["romp"] = true
		uit["horen"] = horen(teken, romp_)
		uit["soort"] = "goed" if uit["letter"] == letter(teken) else "ander" if uit["letter"] != "" else "wacht" if er == 0 else "zoekt"
		if uit["soort"] in ["goed", "wacht"]: return uit
	var een := _een_van(ook, maak(s["romp"]), tel) if not ook.is_empty() else ""
	if een != "" and er == 0: for i in 2:               # was alleen Daal ook goed, en is dit een Raa (of andersom)? Dan is het die
		var t: String = TWEESTRIJD[i]
		if familie(een) == familie(TWEESTRIJD[1 - i]) and not letter(t) in negeer and not ook.any(func(q: String) -> bool: return letter(q) == letter(t)) and _past(t, d) + _strijd(een, t, d) + MARGE < _past(een, d):
			uit["letter"] = letter(t)
			een = ""
			break
	if een != "" and letter(een) in KAAL and not uit["letter"] in ["", letter(teken), letter(een)] and _past(wie, d) + MARGE < _past(een, d): een = ""      # een mooie Waaw is geen Laam zoals hij vooraan staat, ook al mag die hier: dan is het gewoon Waaw
	if een != "" and letter(een) in ["saad", "daad"] and not uit["letter"] in ["", letter(teken), letter(een)] and wie != "" and _past(wie, d) + MARGE < minf(_past(een, d), _past(een, maak(s["romp"]))): een = ""      # drie hobbels zijn geen lus met een tandje: een nette Sien is Sien, ook al mag Saad hier zoals hij vooraan staat
	if een != "":
		uit.merge({"teken": een, "letter": letter(een), "romp": true, "horen": horen(een, s["romp"]), "soort": "goed" if _wie_is(een, tel) == letter(een) else "wacht"}, true)
		if er == 0: uit["mist"] = _mist(_van(teken)["vorm"], d, plek, PRECIES)      # of is het toch een begin van wat er gevraagd was?
		return uit
	if uit["romp"]: return uit
	if uit["letter"] == "" or er == 0:                   # een halve Baa lijkt op een Raa: is het precies een stuk van deze letter, dan gaat dat voor
		uit["mist"] = _mist(_van(teken)["vorm"], d, plek, BIJNA if uit["letter"] == "" else PRECIES)
	uit["soort"] = "stuk" if not uit["mist"].is_empty() else "anders" if uit["letter"] in ["", letter(teken)] else "ander"      # dezelfde letter in een andere vorm is het ook niet
	return uit

## Staat hier de kar van Kaaf? {} = nee. Anders: hoe slecht die past (`past`), en wat er nog mist: zijn krul (of zijn arm), op de plek waar die in deze tekening hoort; [] = die is er al.
## Welke streek van wie is zie je aan waar hij ligt (KRUL_VAN). Aan de krul zelf zijn we niet streng: een c of een z is ook een krul, een rechte streep of een stip niet.
static func _met_krul(teken: String, lijnen: Array, arm := ARM_IS) -> Dictionary:
	var k := kader(lijnen)
	if k.size.x <= 0.0 or k.size.y <= 0.0: return {}
	var hier: Rect2 = KRUL_VAN[teken]
	var kar := []
	var krul := []
	for l: PackedVector2Array in lijnen:
		var q := kader([l])
		(krul if hier.has_point((q.get_center() - k.position) / k.size) and q.size.length() < KRUL_HOOGST * k.size.length() else kar).append(l)
	if kar.is_empty(): return {}
	var kaal := zonder_arm(teken, kar)
	var past := _past_op(_van(teken)["zonder_krul"], maak(kaal))
	if past >= ZEKER: return {}
	var van := kader(zonder_arm(teken, [_van(teken)["romp"][0]]))
	var naar := kader(kaal)
	var maat := naar.size.length() / van.size.length()
	var lang := 0.0
	for l: PackedVector2Array in krul: lang += lengte(l)
	var groot := kader(krul).size.length()
	if groot > (KRUL_IS * maat if vorm(teken) != "begin" else arm * naar.size.length()) and (vorm(teken) == "begin" or lang > KRUL_KROM * groot): return {"past": past, "mist": [], "teken": teken}
	var rek := naar.size / van.size
	return {"past": past, "mist": [Transform2D(0.0, rek, 0.0, naar.position - van.position * rek) * (_van(teken)["romp"][1] as PackedVector2Array)], "teken": teken}

## Gevraagd is de dikke Taa of Zaa, en die staat er niet. Staat er wel een trommel zonder stok ("krul": dan vraagt Stip naar zijn stok), of een stok zonder trommel? Geeft wat er nog mist, op de plek waar
## het in deze tekening hoort. {} = geen van twee.
static func _halve_trommel(teken: String, romp_: Array, wie: String, ook: Array) -> Dictionary:
	var hele := romp(teken)
	if romp_.size() == 1:                                    # een stok is een Alif. Is die hier ook goed, dan is het die
		var l: PackedVector2Array = romp_[0]
		var recht := l[0].distance_to(l[-1])
		if recht > STOK_RECHT * lengte(l) and absf(l[-1].y - l[0].y) > STOK_STEIL * recht and not ook.any(func(t: String) -> bool: return letter(t) == "alif"):
			var stok := kader([hele[1]])
			var hier := kader(romp_)
			var maat := hier.size.y / stok.size.y
			var voet := l[0] if l[0].y > l[-1].y else l[-1]
			return {"mist": [Transform2D(0.0, Vector2.ONE * maat, 0.0, voet - Vector2(stok.get_center().x, stok.end.y) * maat) * hele[0]]}
	var kaal := zonder_arm(teken, romp_, TROMMEL_ARM.get(vorm(teken), 0.0))
	var d := maak(kaal)
	if d == null: return {}
	var past := _past_op(_van(teken)["trommel"], d)
	if past > TROMMEL_ZEKER or wie != "" and _past(wie, maak(zonder_arm(wie, romp_))) + MARGE < past: return {}
	var van := kader(zonder_arm(teken, [hele[0]], TROMMEL_ARM.get(vorm(teken), 0.0)))
	var naar := kader(kaal)
	var rek := naar.size / van.size
	return {"mist": [Transform2D(0.0, rek, 0.0, naar.position - van.position * rek) * hele[1]], "krul": true}

## Zijn dit stukken van een streek, elk verder waar de vorige ophield? Dan liet het kind alleen even los, of trok het na wat er gloeide: het tweede stuk is dan geen krul van Kaaf. Een krul
## ligt los in de kar, en de arm van een Kaaf vooraan begint waar de kar begint.
static func _loopt_door(romp_: Array, ver: float, los: bool) -> bool:
	for i in range(1, romp_.size()):
		var a: PackedVector2Array = romp_[i - 1]
		var b: PackedVector2Array = romp_[i]
		if minf(minf(a[-1].distance_to(b[0]), a[-1].distance_to(b[-1])), a[0].distance_to(b[-1])) > ver and (not los or a[0].distance_to(b[0]) > ver): return false
	return romp_.size() > 1

## Schreef het kind een Kaaf? Als _met_krul(). Was er iets anders gevraagd, dan kijken we naar de losse Kaaf, en naar die van deze plek. {} = nee, of het kent Kaaf nog niet.
static func _is_een_kaaf(teken: String, lijnen: Array, schaal: float, ook: Array, negeer: Array) -> Dictionary:
	if "kaaf" in negeer or vorm(teken) in ["boven", "onder"]: return {}
	var best := {}
	for t: String in [teken] if KRUL_VAN.has(teken) else ["kaaf_los"] if vorm(teken) == "los" else ["kaaf_los", "kaaf_" + vorm(teken)]:
		if not KRUL_VAN.has(t): continue
		var l: Array = splits(t, lijnen, schaal)["romp"]
		if l.size() < 2 and t != teken and not t in ook: continue          # zonder losse streek heeft hij geen krul
		var k := _met_krul(t, l, ARM_IS if t == teken else ARM_ZEKER)
		if not k.is_empty() and not k["mist"].is_empty() and t != teken and not t in ook: continue      # een kar zonder krul is alleen iets als er een Kaaf mag komen
		if not k.is_empty() and (best.is_empty() or k["mist"].is_empty() and not best["mist"].is_empty() or float(k["past"]) < float(best["past"])): best = k
	return best

## Welke van deze sleutels past het best? "" = geen.
static func _een_van(ook: Array, d: Vorm, tel: Dictionary) -> String:
	var beste := ZEKER
	var wie := ""
	if d == null: return wie
	for t: String in ook:
		var klopt := _wie_is(t, tel) == letter(t)
		if not klopt and (tel["er"] > 0 or vorm(t) != "los"): continue
		var x := _past(t, d) + (0.0 if klopt else MARGE)
		if x < beste:
			beste = x
			wie = t
	return wie

## De romp zonder de arm naar zijn buur: vooraan gaat die naar links, en achteraan komt hij van rechts. In het midden heeft hij er twee: dan telt alleen het tandje, met aan elke kant een
## stukje arm.
## `breed` = zo breed is de letter zelf, naast zijn hoogte; 0 = zoals in BREDE_ARM.
static func zonder_arm(teken: String, romp_: Array, breed := 0.0) -> Array:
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
		if letter(teken) in BUIK:                         # zijn kop is plat en breed: het hoogste punt ligt bij elk kind ergens anders, en het midden van de kop niet
			var kop := Vector2(INF, -INF)
			for l: PackedVector2Array in romp_: for p in l: if hoog.call(p) > 0.6 * top: kop = Vector2(minf(kop.x, p.x), maxf(kop.y, p.x))
			waar = (kop.x + kop.y) * 0.5
			arm = PLATTE_KOP * top
		links = waar - arm
		rechts = waar + arm
		if letter(teken) in ["saad", "daad"]:                 # zijn lus is breed, en het tandje erna is van hem
			var lus := Vector2(INF, -INF)
			for l: PackedVector2Array in romp_: for p in l: if hoog.call(p) > 0.6 * top: lus = Vector2(minf(lus.x, p.x), maxf(lus.y, p.x))
			links = lus.x - SLAK.x * top
			rechts = lus.y + SLAK.y * top
		for l: PackedVector2Array in romp_: for p in l: if (p.x < links or p.x > rechts) and hoog.call(p) > 0.75 * top: return romp_      # daar steekt nog een tandje uit: dat is geen arm
	elif not ARM.has(v): return romp_
	else:
		if breed == 0.0: breed = BREDE_ARM.get(teken, ARM[v])
		if k.size.x <= breed * k.size.y: return romp_
		if v == "eind": rechts = k.position.x + breed * k.size.y
		else: links = k.end.x - breed * k.size.y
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
## `gevraagd`: dit teken hoort er ("" = het kind kiest zelf). Is dat het rondje, dan is elke lus er een; is het het vogeltje, dan elk haakje; en is het het dubbel-teken, dan alles met twee kuiltjes (met een kuiltje is het "kuiltje": nog niet af), en bij de an-streepjes (verhaal 6) twee streepjes boven elkaar (met een is het "een_streepje"). `ken` = de tekens die het kind al kent. Kent het
## het rondje, en is er niet om een krul of een rondje gevraagd, dan is het pas een krul als zijn staart langer is dan de lus breed is.
static func klinker(lijnen: Array, vak: Rect2, schaal := 1.0, gevraagd := "", ken: Array = []) -> String:
	var groot := kader(lijnen).size.length() / schaal
	if gevraagd == "anstreepjes" or gevraagd == "" and "anstreepjes" in ken:
		var n := lijnen.filter(func(l: PackedVector2Array) -> bool: return streepje([l], vak, schaal) == "goed").size()
		if n > 1: return "anstreepjes"
		if n == 1 and gevraagd != "": return "een_streepje"
	if gevraagd == "oenkrullen":                              # de twee krullen van -oen (de tweede deur): twee keer een krul, naast elkaar. Met een is het "een_krul": nog niet af
		var krullen := lijnen.filter(func(l: PackedVector2Array) -> bool:
			var g := kader([l]).size.length() / schaal
			return g > KRUL_KLEIN and g < KRUL_GROOT and _is_een_lus([l])).size()
		var streken := lijnen.filter(func(l: PackedVector2Array) -> bool: return lengte(l) / schaal > STREEP_KORT).size()
		if krullen > 1 or krullen == 1 and streken > 1: return "oenkrullen"
		if krullen == 1: return "een_krul"
	if gevraagd == "dubbel":
		var n := kuiltjes(lijnen, KUIL_VAAG) if groot > KRUL_KLEIN and groot < KRUL_GROOT * 1.3 else 0
		if n > 0: return "dubbel" if n > 1 else "kuiltje"
	if groot > KRUL_KLEIN and groot < KRUL_GROOT and _is_een_lus(lijnen):
		if gevraagd == "vogeltje" and _staart(lijnen) > 1.0: return "vogeltje"      # zijn haakje ging dicht
		return gevraagd if gevraagd in ["krul", "rondje"] else "krul" if not "rondje" in ken or _staart(lijnen) > 1.0 else "rondje"
	if gevraagd == "rondje" and groot > ROND_KLEIN and groot < KRUL_GROOT and _is_een_rondje(lijnen): return "rondje"
	if gevraagd == "" and "dubbel" in ken and groot > KRUL_KLEIN and groot < KRUL_GROOT and kuiltjes(lijnen) > 1: return "dubbel"
	if gevraagd == "vogeltje" or "vogeltje" in ken:
		var lang := 0.0
		for l: PackedVector2Array in lijnen: lang += lengte(l) / schaal
		if groot > KRUL_KLEIN and groot < KRUL_GROOT and lang > VOGEL_KROM * groot and lang < VOGEL_LANG * groot and (gevraagd == "vogeltje" or _past_op(_van("vogeltje_boven")["vorm"], maak(lijnen)) < ZEKER): return "vogeltje"
	var s := streepje(lijnen, vak, schaal)
	return {"goed": "streepje", "onder": "istreepje"}.get(s, s)

## Hoeveel kuiltjes staan er: omlaag en weer omhoog. Welke kant de streek op gaat maakt niet uit. 0 = geen, of het is gekras.
static func kuiltjes(lijnen: Array, diepte := KUIL_DIEP) -> int:
	var n := 0
	var lang := 0.0
	var groot := kader(lijnen).size.length()
	var streken: Array[PackedVector2Array] = []
	for x: PackedVector2Array in lijnen:
		if x.size() < 2: continue
		if not streken.is_empty() and streken[-1][-1].distance_to(x[0]) < KUIL_VAST * groot: streken[-1].append_array(x)
		else: streken.append(x.duplicate())
	for x in streken:
		lang += lengte(x)
		var breed := kader([x]).size.x
		if x.size() < 3 or breed <= 0.0: continue
		var l := glad(verdeel(x, 60))
		var schuin := (l[-1].y - l[0].y) / (l[-1].x - l[0].x) if absf(l[-1].x - l[0].x) > 0.4 * breed else 0.0
		for i in l.size(): l[i].y -= schuin * (l[i].x - l[0].x)      # het loopt schuin omlaag, en een kind schrijft scheef: we kijken vanaf de lijn van begin tot eind
		var diep := diepte * kader([l]).size.y
		if kader([l]).size.y < KUIL_PLAT * breed: continue
		var omlaag := false                                  # gaat de lijn nu een kuiltje in?
		var hoogst := INF
		var laagst := -INF
		for p in l:
			hoogst = minf(hoogst, p.y)
			laagst = maxf(laagst, p.y)
			if not omlaag and p.y > hoogst + diep:
				omlaag = true
				laagst = p.y
			elif omlaag and p.y < laagst - diep:
				omlaag = false
				hoogst = p.y
				n += 1
	return n if n < 4 and lang < KUIL_LANG * groot else 0

## Er staat een kuiltje. Waar hoort het andere? Links ervan, want daarheen gaat de streek; is daar op het vlak geen plaats, dan rechts.
static func nog_een_kuiltje(lijnen: Array, op: Rect2) -> PackedVector2Array:
	var heel := romp(KLINKERS["dubbel"])[0]
	var midden := 0
	for i in range(heel.size() / 4, heel.size() * 3 / 4): if midden == 0 or heel[i].y < heel[midden].y: midden = i      # de tand ertussen
	var l := _aan_elkaar(lijnen)
	var a := l[0] if l[0].x < l[-1].x else l[-1]
	var b := l[-1] if l[0].x < l[-1].x else l[0]
	var keer := kader([l]).size.y / kader([heel.slice(0, midden + 1)]).size.y
	var links := heel.slice(midden)
	var uit := Transform2D(0.0, Vector2.ONE * keer, 0.0, a - links[0] * keer) * links
	if op.encloses(kader([uit])): return uit
	var rechts := heel.slice(0, midden + 1)
	return Transform2D(0.0, Vector2.ONE * keer, 0.0, b - rechts[-1] * keer) * rechts

## Er staat een van de twee an-streepjes. Waar hoort het andere? Erboven, en is daar geen plaats, dan eronder.
static func nog_een_streepje(lijnen: Array, op: Rect2) -> PackedVector2Array:
	var l := PackedVector2Array()
	for x: PackedVector2Array in lijnen: if lengte(x) > lengte(l): l = x
	var hoger := Vector2(0.0, -0.55 * lengte(l))
	var uit := Transform2D(0.0, hoger) * l
	return uit if op.encloses(kader([uit])) else Transform2D(0.0, -hoger) * l

## Er staat een van de twee krullen van -oen. Waar hoort de andere? Links ernaast (je schrijft van rechts naar links), en is daar geen plaats, dan rechts.
static func nog_een_krul(lijnen: Array, op: Rect2) -> PackedVector2Array:
	var l := PackedVector2Array()
	for x: PackedVector2Array in lijnen: if lengte(x) > lengte(l): l = x
	var opzij := Vector2(-1.15 * maxf(kader([l]).size.x, 0.6 * kader([l]).size.y), 0.0)
	var uit := Transform2D(0.0, opzij) * l
	return uit if op.encloses(kader([uit])) else Transform2D(0.0, -opzij) * l

## Alle lijnen achter elkaar, als een.
static func _aan_elkaar(lijnen: Array) -> PackedVector2Array:
	var l := PackedVector2Array()
	for x: PackedVector2Array in lijnen: if x.size() > 1: l.append_array(x)
	return l

## Een rondje mag klein zijn, nog een stukje open, en een paar keer rond.
static func _is_een_rondje(lijnen: Array) -> bool:
	var l := _aan_elkaar(lijnen)
	var groot := kader([l]).size.length()
	if l.size() < 3 or lengte(l) > ROND_LANG * groot: return false
	l = glad(verdeel(l, 40))
	return _draait(l) > ROND_ROND and l[0].distance_to(l[-1]) < ROND_OPEN * groot

## Hoe lang is de staart van deze lus, naast hoe breed de lus zelf is? 0 = een rondje.
static func _staart(lijnen: Array) -> float:
	var l := verdeel(_aan_elkaar(lijnen), 40)
	var best := [INF, 0, 39]
	for i in 30: for j in range(i + 9, 40):              # hier komt de lijn weer bij zichzelf
		var ver := l[i].distance_to(l[j]) + 0.02 * lengte(l) * float(i + 39 - j) / 39.0
		if ver < best[0]: best = [ver, i, j]
	var lus := kader([l.slice(best[1], best[2] + 1)])
	return maxf(lengte(l.slice(0, best[1] + 1)), lengte(l.slice(best[2]))) / maxf(maxf(lus.size.x, lus.size.y), 0.001)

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
	return _draait(l) > KRUL_ROND

## Hoe ver draait deze lijn, van de ene kant naar de andere? Een halve slag is 3,14.
static func _draait(l: PackedVector2Array) -> float:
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
	return hoogst - laagst

## Wat Stip vraagt als de romp er staat, en er nog een lichtje bij hoort, of een krul. Vooraan in een woord laat Kaaf zijn krul thuis, en hoort er een arm bij: dan vraagt ze niets.
## `zonder_stok` = de trommel van de dikke Taa of van Zaa staat er, en zijn stok nog niet: dan gaat het daar eerst om.
static func vraag_om_lichtjes(teken: String, zonder_stok := false) -> Array: return ["en_zijn_stok"] if zonder_stok and letter(teken) in STOK else [] if KRUL_VAN.has(teken) and vorm(teken) in ["begin", "midden"] else ["en_zijn_krul" if KRUL_VAN.has(teken) else "en_zijn_lichtjes" if puntjes(teken).size() > 1 else "en_zijn_lichtje"]

## Wat Stip zegt als het tekenvlak meldt dat er nog iets mist (TekenVlak.nog): een stukje van de letter, een kuiltje, de lichtjes op een oude letter, of zoveel lichtjes.
const NOG := {"stukje": ["nog_een_stukje_kijk_daar"], "kuiltje": ["nog_een_kuiltje"], "sien": ["hoi_sien_nog_drie_lichtjes"], "taa": ["hoi_taa_nog_een_lichtje"], "raa": ["hoi_raa_nog_een_lichtje"], "daal": ["hoi_daal_nog_een_lichtje"], "haa": ["nog_twee_lichtjes_erboven"], "ajn": ["hoi_ajn_nog_een_lichtje"], "saad": ["hoi_saad_nog_een_lichtje"], "taa_dik": ["hoi_taa_dik_nog_een_lichtje"], "slapen": ["die_slapen_laat_ze_maar"], "streepje": ["nog_een_streepje_erbij"], "krul": ["nog_een_krul_erbij"]}
static func wat_nog(wat: String, hoeveel: int) -> Array: return NOG.get(wat, [["nog_een_lichtje"], ["nog_twee_lichtjes"]][clampi(hoeveel, 1, 2) - 1])

## Welke romp staat er? Goed is goed, tenzij een andere duidelijk beter past. "" = geen.
## (`heel` = de romp met zijn armen er nog aan. Saad en de dikke Taa zijn in een woord veel breder dan de andere: naast hen kijken we met hun eigen armen.)
static func _welke(teken: String, d: Vorm, tel: Dictionary, negeer: Array = [], heel: Array = []) -> String:
	if d == null: return ""
	var eigen := _past(teken, d)
	var strijd := not TWEESTRIJD.any(func(t: String) -> bool: return letter(t) in negeer)      # kent het kind er maar een van de twee, dan valt er niets te kiezen
	var zeker := eigen < ZEKER * 0.25                    # dan is hij het. Alleen bij Raa en Daal kijken we nog of het de ander van de twee is
	if zeker and not (strijd and familie(teken) in TWEESTRIJD.map(familie)): return teken
	var klopt := _wie_is(teken, tel) == letter(teken)
	var beste := INF
	var wie := ""
	for t: String in TWEESTRIJD if zeker else _anderen(teken):
		if letter(t) in negeer or familie(t) == familie(teken) or t in MET_KAAF and "kaaf" in negeer or t == "haa_eind" and "marboeta" in negeer: continue
		if letter(t) in KAAL and tel["er"] > 0 and _wie_is(t, tel) == "": continue      # (de drie hobbels met drie lichtjes zijn Sjien)
		var hij := d if vorm(teken) == "los" or heel.is_empty() or not letter(t) in ["saad", "taa_dik"] else maak(zonder_arm(t, heel))
		if _minstens(t, hij) >= minf(beste, eigen - MARGE if eigen < ZEKER else ZEKER * 0.7) + (HOEK_RUIM if familie(t) in TWEESTRIJD.map(familie) else 0.0): continue      # veel te smal, te breed of te kort: dat kan hem niet zijn
		var x := _past(t, hij) + (MARGE if klopt and _wie_is(t, tel) == "" else 0.0)      # de puntjes kloppen, en met die andere romp zijn ze geen letter: dan is er meer voor nodig
		if letter(t) in KAAL and not _van(teken)["puntjes"].is_empty() and not (letter(t) in BUIK and tel["er"] > 0): x += KAAL_RUIM      # (Ajn met zijn lichtje erbij is gewoon Ghajn)
		if letter(t) == "haa" and letter(teken) in ["saad", "daad"]: x += KAAL_RUIM      # twee lussen naast een lus met een tandje: vlug geschreven lijkt dat op elkaar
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
	var past := _past_op(_van(teken)["vorm"], d)
	if teken == "alif_knuffel": return minf(past, _schuin(d))
	return past if familie(teken) != familie("baa_midden") else minf(past, _tandje(d))

## Zo slecht past hij op zijn minst: dat zie je al aan hoe breed en hoe lang hij is. Past een ander dan al beter, dan hoeft hij er niet precies op gelegd te worden; aan de uitkomst verandert dat niets.
static func _minstens(teken: String, d: Vorm) -> float:
	var t: Vorm = _van(teken)["vorm"]
	return 0.0 if familie(teken) == familie("baa_midden") or teken == "alif_knuffel" else pow(t.breed - d.breed, 2) * SCHEEL * KROM + EXTRA * maxf(0.0, log(d.lang / t.lang) - 0.22)

static func _past_op(t: Vorm, d: Vorm) -> float:
	if d == null or d.lang >= t.lang * VEEL: return INF
	var u := leg_op(t, d)
	return float(u["score"]) if u["gat"] < GAT else INF

## Alif in de armen van Laam: in het lettertype loopt hij onderaan nog een stukje de hoek om, maar van boven schuin omlaag is genoeg. Geeft hoe slecht dat klopt, net als _past().
static func _schuin(d: Vorm) -> float:
	var van := Vector2(0.0, INF)
	var tot := Vector2(0.0, -INF)
	var lang := 0.0
	for l: PackedVector2Array in d.lijnen:
		lang += lengte(l)
		for p in l:
			if p.y < van.y: van = p
			if p.y > tot.y: tot = p
	var ver := tot - van
	if ver.length() < SCHUIN_RECHT * lang or ver.x < 0.12 * ver.length() or ver.x > 2.0 * ver.y: return INF
	return SCHUIN_GOED + 1.0 - ver.length() / lang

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

## Wie is dit, met zoveel puntjes boven en onder? "" = zo'n letter bestaat niet, of het kind kent hem nog niet en niemand zegt er iets van (`negeer`, en STIL).
static func letter_van(teken: String, boven: int, onder: int, negeer: Array = []) -> String:
	if teken != "": for t: String in tekens(): if familie(t) == familie(teken) and _van(t)["boven"] == boven and _van(t)["onder"] == onder and not (letter(t) in STIL and letter(t) in negeer or t in MET_CHAA and "chaa" in negeer): return letter(t)
	return TWEELINGEN[teken][1] if TWEELINGEN.has(teken) and TWEELINGEN[teken][0] == boven and onder == 0 else ""

## Deze puntjes, twee keer geteld: zoals bij de meeste letters, en zoals bij de kop met de buik. x = boven, y = eronder; `er` = hoeveel het er zijn.
static func _tel_puntjes(teken: String, punten: PackedVector2Array, romp_: Array, ook: Array, negeer: Array) -> Dictionary:
	var gewoon := 0
	var kop := 0
	for p in punten:
		gewoon += int(is_boven(p, romp_))
		kop += int(staat_boven(teken if letter(teken) in BUIK else "chaa_los", p, romp_, ook if letter(teken) in BUIK else ["djiem_los"]))
	return {"gewoon": Vector2i(gewoon, punten.size() - gewoon), "buik": Vector2i(kop, punten.size() - kop), "er": punten.size(), "negeer": negeer}
static func _wie_is(teken: String, tel: Dictionary) -> String:
	var n: Vector2i = tel["buik" if letter(teken) in BUIK else "gewoon"]
	return letter_van(teken, n.x, n.y, tel["negeer"])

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
	var drie: bool = _van(teken)["puntjes"].size() == 3
	var buik := letter(teken) in BUIK
	var k := 1
	while k < rij.size():
		var l: PackedVector2Array = lijnen[rij[k]]
		var g: float = groot[rij[k]]
		var nok := drie and g < DAKJE_LANG * maat and not dakje(l, maat).is_empty()
		if g > (KRUL_IS if KRUL_VAN.has(teken) else STOK_IS if letter(teken) in STOK else LANG) * maat and not nok or buik and g > LANG_BUIK * maat and _tel(l, DIK * maat).size() == 2 or _ver(l, romp_) < VRIJ * maat or g > 1.5 * DIK * maat and not nok and _bij_eind(l, romp_, EIND * minf(maat, _maat(teken, romp_))):
			if g > 4.0 * maat: romp_.append(l)                       # een tik op de lijn zelf zie je niet
			rij.remove_at(k)
			k = 1
		else: k += 1
	maat = _maat(teken, romp_)
	var los := rij.slice(1).filter(func(i: int) -> bool: return i > begin and not KRUL_VAN.has(teken) or groot[i] > 4.0 * maat or not _bij_eind(lijnen[i], romp_, EIND * maat)).map(func(i: int) -> PackedVector2Array: return lijnen[i])      # eerst even op de pijl tikken is geen puntje
	var vak := kader(romp_)
	los.sort_custom(func(a: PackedVector2Array, b: PackedVector2Array) -> bool: return _naast(vak, a[0]) < _naast(vak, b[0]))
	var uit := PackedVector2Array()
	for l: PackedVector2Array in los: for p in dakje(l, maat) if drie and not dakje(l, maat).is_empty() else _tel(l, DIK * maat):
		if _naast(vak, p) > _hoe_ver(teken) * maxf(maat, schaal) or range(uit.size()).any(func(i: int) -> bool: return uit[i].distance_to(p) < SAMEN * maat): continue
		uit.append(p)
		vak = vak.expand(p)
	return {"romp": romp_, "puntjes": uit}

## Zo groot is wat er staat, naast de romp van `teken`. Horen er twee puntjes bij, of steken er twee armen uit, dan tellen die armen niet mee: met lange armen leek de letter zo groot dat twee
## puntjes er een werden.
static func _maat(teken: String, lijnen: Array) -> float:
	var kort: bool = vorm(teken) == "midden" or vorm(teken) == "begin" and _van(teken)["puntjes"].size() > 1
	return clampf(kader(zonder_arm(teken, lijnen) if kort else lijnen).size.length() / _van(teken)["groot"], 0.4, 2.0)

## Zo ver van de romp van `teken` telt een puntje nog mee.
static func _hoe_ver(teken: String) -> float:
	var van := _van(teken)
	if not van.has("ver"):
		var eigen := 0.0
		for p: Vector2 in van["puntjes"]: eigen = maxf(eigen, _naast(kader(van["romp"]), p))
		van["ver"] = VER + HOGER * maxf(0.0, eigen - HOOG_LICHTJE)
	return van["ver"]

static func _naast(vak: Rect2, p: Vector2) -> float: return p.distance_to(p.clamp(vak.position, vak.end))

static func _bij_eind(l: PackedVector2Array, romp_: Array, ver: float) -> bool:
	return romp_.any(func(r: PackedVector2Array) -> bool: return minf(minf(l[0].distance_to(r[0]), l[0].distance_to(r[-1])), minf(l[-1].distance_to(r[0]), l[-1].distance_to(r[-1]))) < ver)

## Hoe dicht komt een streek bij de romp?
static func _ver(l: PackedVector2Array, romp_: Array) -> float:
	var best := INF
	for r: PackedVector2Array in romp_: for i in range(1, r.size()): for p in l: best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, r[i - 1], r[i])))
	return best

## Is dit een klein dakje? Dan zijn het drie puntjes: de twee onderste, van rechts naar links, en de nok. [] = nee.
static func dakje(l: PackedVector2Array, maat: float) -> PackedVector2Array:
	var a := l[0]
	var b := l[-1]
	var breed := a.distance_to(b)
	if breed < DAKJE_BREED * maat or absf(a.y - b.y) > 0.6 * breed: return []
	var omhoog := (b - a).orthogonal() * (1.0 if a.x < b.x else -1.0) / breed      # ook als het scheef staat
	var nok := a
	for p in l: if omhoog.dot(p - a) > omhoog.dot(nok - a): nok = p
	if omhoog.dot(nok - a) < DAKJE_HOOG * breed or (nok - a).dot(b - a) <= 0.0 or (nok - b).dot(a - b) <= 0.0: return []
	if lengte(l) > 1.35 * (a.distance_to(nok) + nok.distance_to(b)): return []      # gekriebel is een puntje
	return [a, b, nok] if a.x > b.x else [b, a, nok]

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

## Staat p boven deze romp, als dit `teken` is? Bij de kop met de buik is dat boven zijn kop. Is er alleen naar Chaa gevraagd (of alleen naar Djiem), dan telt een lichtje dat net aan de verkeerde kant van de
## streep ligt nog mee. Is de ander ook goed (`ook`: in de lucht), dan telt gewoon wat er staat.
static func staat_boven(teken: String, p: Vector2, romp_: Array, ook: Array = []) -> bool:
	if not letter(teken) in BUIK: return is_boven(p, romp_)
	var ruim := 0.0
	if not ook.any(func(t: String) -> bool: return letter(t) != letter(teken) and letter(t) in BUIK):
		ruim = BUIK_RUIM * clampf(kader(romp_).size.length() / _van(teken)["groot"], 0.4, 2.0) * (1.0 if _van(teken)["boven"] > 0 else -1.0 if _van(teken)["onder"] > 0 else 0.0)
	return _boven_de_kop(p, romp_, ruim)

## Boven de bovenste lijn die daar loopt? `ruim`: zoveel lager mag ook (en onder nul: zoveel hoger moet het zijn).
static func _boven_de_kop(p: Vector2, romp_: Array, ruim := 0.0) -> bool:
	var k := kader(romp_)
	var x := clampf(p.x, k.position.x + k.size.x * 0.12, k.end.x - k.size.x * 0.12)
	var hoog := INF
	for l: PackedVector2Array in romp_: for q in verdeel(l, 60): if absf(q.x - x) <= k.size.x * 0.12 + 0.01: hoog = minf(hoog, q.y)
	return p.y < hoog + ruim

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
