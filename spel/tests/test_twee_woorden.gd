# SPDX-License-Identifier: GPL-3.0-or-later
extends Roepproef
## Twee woorden op een bord (kern/regie/tweewoorden.gd en ui/bord.gd): de hokjes hangen onder het woord dat aan de beurt is, het bord leest ze een voor een en dan samen, en een kind mag
## ze ook een voor een lezen.

func _bord(woord := "man_anta") -> void: await r.toon_bord(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
func _hangt() -> Array: return range(r.bord._hokjes.size()).filter(r.bord._hangt).map(func(k: int) -> String: return r.bord._w["hokjes"][k]["tekst"])
func _zei(begin: String) -> Array: return stemmen.filter(func(s: String) -> bool: return s.begins_with(begin)).map(func(s: String) -> String: return s.trim_prefix("ar/"))

func test_de_hokjes_om_de_beurt() -> void:
	await _plek([])
	await _bord()
	gelijk([r.bord.woord, _hangt()], ["man_anta", ["ma", "n"]], "eerst die van het eerste woord")
	r.bord.wijs_letter(3)
	gelijk(_hangt(), ["a", "n", "ta"], "wijst iemand een letter van het tweede aan, dan die van het tweede")
	r.bord.wijs_letter(1)
	gelijk(_hangt(), ["ma", "n"], "en terug")
	for woord: String in ["man_anta", "man_anti", "man_antoem", "anaa_arnab"]:
		r.sluit_bord()
		await _bord(woord)
		var gat: float = r.bord._vlak(r.bord.woorden()[0]["letters"][-1]).position.x - r.bord._vlak(r.bord.woorden()[1]["letters"][0]).end.x
		waar(gat > r.bord._maat * Bord.PX * 0.1, "%s: tussen de twee woorden zit een gat: %.0f" % [woord, gat])
		for n in 2:
			r.bord.zet_welk(n)
			for k: int in r.bord.woorden()[n]["hokjes"]:
				var v: Rect2 = r.bord._vakken[k]
				waar(v.position.x >= Bord.LIJST and v.end.x <= r.bord.size.x / Bord.PX - Bord.LIJST, "%s: hokje %d hangt op het hout: %s" % [woord, k, v])
				var ls: Array = r.bord._w["hokjes"][k]["letters"]
				var midden: float = (r.bord._vlak(ls[0]).end.x + r.bord._vlak(ls[-1]).position.x) * 0.5 / Bord.PX
				waar(absf(v.get_center().x - midden) < 22.0, "%s: hokje %d hangt bij zijn letter: %.0f ernaast" % [woord, k, v.get_center().x - midden])
	await _eind()

func test_het_bord_leest_ze_voor() -> void:
	await _plek([])
	await _bord()
	var ballon: Array = []
	r.bord.zegt.connect(func(t: String) -> void: if t != "" and (ballon.is_empty() or ballon[-1] != t): ballon.append(t))
	await _doe(r.bord.lees_voor.bind(PackedStringArray(["woord"])))
	gelijk(ballon, ["man?", "anta", "man anta?"], "eerst het ene, dan het andere, en dan samen")
	ballon.clear()
	await _doe(r.bord.lees_voor.bind(PackedStringArray(["namen", "stukjes"]), 1))
	gelijk(ballon, ["alif", "noen", "taa", "a", "n", "ta"], "of alleen het tweede")
	await _eind()

## Wat het oor hoort, wat eruit komt, en hoeveel beurten daarvoor nodig waren.
func test_een_kind_leest_ze() -> void:
	for q: Array in [
			[["goed"], "goed", 1, "allebei in een keer"],
			[["goed:woord_man", "goed"], "goed", 2, "eerst het ene, en dan het andere"],
			[["goed:woord_man", "stil"], "goed", 2, "alleen het eerste: dan zegt het bord de rest"],
			[["stem", "stem"], "stem", 2, "twee keer een stem"],
			[["stil", "stil", "stil"], "hand", 3, "stil: dan schrijft het de eerste letter"]]:
		await _plek(q[0].duplicate(), "stil")
		await _bord()
		var hoe: Variant = await _doe(r.lees_twee.bind("man_anta", -1))
		gelijk([hoe, Oor.gevraagd.size()], [q[1], q[2]], q[3])
		gelijk(Oor.gevraagd[0], ["woord_man_anta", "woord_man"], q[3] + ": het oor let op allebei, en op alleen het eerste")
		if q[0][0] == "goed:woord_man": gelijk(Oor.gevraagd[1], ["woord_anta", "woord_man_anta"], q[3] + ": en daarna op het tweede")
		gelijk("miem" in Staat.gegevens["geschreven"], q[1] == "hand", q[3] + ": schrijven hoeft alleen wie stil bleef")
		await _eind()

func test_zonder_microfoon() -> void:
	await _plek([], "", false)
	await _bord()
	gelijk(await _doe(r.lees_twee.bind("man_anta", 1)), "hand", "het kind schrijft de eerste letter")
	waar(Staat.gegevens["geschreven"].has("miem"), "de Miem")
	await _eind()

## Vanaf verhaal 3: las het stille kind dit bord in dit hoofdstukje al, of schreef het er net een letter op, dan schrijft het niet nog eens. In de verhalen ervoor wel.
func test_wie_stil_blijft_schrijft_niet_twee_keer() -> void:
	for nr: int in [8, 12]:
		await _plek([], "stil")
		r.nummer = nr
		await _bord("naab")
		await _doe(r.lees.bind("naab", false))
		var keer: int = Staat.keer_zonder_gleuf("noen")
		waar(keer > 0, "%d: de eerste keer schrijft het de eerste letter" % nr)
		gelijk(await _doe(r.lees.bind("naab", false)), "hand", "%d: en het blijft stil" % nr)
		gelijk(Staat.keer_zonder_gleuf("noen") - keer, 0 if nr > 10 else keer, "%d: de tweede keer %s" % [nr, "niet meer" if nr > 10 else "weer"])
		await _eind()

## Een kind dat antwoordt mag alles zeggen. Er is niets goed of fout, en stil is ook een antwoord.
func test_antwoorden() -> void:
	for q: Array in [[["goed"], true, true], [["stem"], true, true], [["stil"], true, false], [[], false, false]]:
		await _plek(q[0].duplicate(), "stil", q[1])
		var geteld: Dictionary = Staat.gegevens["geteld"].duplicate()
		gelijk(await _doe(r.antwoorden), q[2], "%s, microfoon %s" % [q[0], q[1]])
		if q[1]: gelijk([Oor.gevraagd, Oor.seconden], [[[]], [Regie.ANTWOORD_S]], "het oor let alleen op een stem, zes tellen lang")
		gelijk(Staat.gegevens["geteld"], geteld, "en er wordt niets van geteld")
		await _eind()

## Alles wat een stil kind in een hoofdstukje van verhaal 3 wakker roept is samen een rijtje: het schrijft een letter, en niet een per keer.
func test_wakker_roepen_is_een_rijtje() -> void:
	for nr: int in [8, 12]:
		await _plek([], "stil")
		r.nummer = nr
		for l: String in ["baa", "alif", "noen"]: Staat.thuis(l)
		await _doe(r.roepen.bind("baa"))
		await _doe(r.roepen.bind("alif"))
		gelijk(["baa" in Staat.gegevens["geschreven"], "alif" in Staat.gegevens["geschreven"]], [true, nr < 11], "%d: %s" % [nr, "elk zijn eigen letter" if nr < 11 else "alleen de eerste"])
		await _eind()
