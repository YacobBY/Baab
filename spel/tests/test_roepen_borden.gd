# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De letters op een bord dat in de plek hangt (ui/opschrift.gd): letter voor letter wakker, leesbaar als het bord klein is, en nooit buiten het hout.

const MATEN := [[38, 15], [40, 17], [44, 20], [60, 26]]

func _bord(woord: String, maat: Array, helling := 0.0) -> Opschrift:
	Hoofd.rust = true
	return Opschrift.maak(woord, {"midden": [100, 100], "breed": maat[0], "hoog": maat[1], "helling": helling})

func _beeld(o: Opschrift) -> Image: return Opschrift._beeld(o.woord, int(o.gegevens["breed"]), int(o.gegevens["hoog"]), float(o.gegevens["helling"]), o.standen).get_image()

func _tel(b: Image, kleur: Color) -> int:
	var n := 0
	for y in b.get_height(): for x in b.get_width(): n += int(b.get_pixel(x, y).to_rgba32() == kleur.to_rgba32())
	return n

## Een woord van een latere deur (docs/REEKS.md) hangt nergens in de stad: daar staan alleen de woorden van Baab.
func _in_de_stad() -> Array: return Woorden.bron()["woorden"].keys().filter(func(w: String) -> bool: return not Woorden.bron()["woorden"][w].has("verhaal"))

func test_letter_voor_letter() -> void:
	for woord: String in _in_de_stad():
		var o := _bord(woord, [44, 20])
		gelijk(o.letters, Woorden.woord(woord)["letters"].map(func(l: Dictionary) -> String: return l["wie"]), woord)
		waar(_tel(_beeld(o), Schrift.LICHT) == 0, woord + ": wie slaapt heeft geen lichtje")
		for l: String in ["baa", "alif", "noen", "raa"]:
			for i: int in o.waar(l, true): o.wek(i)
			waar(range(o.letters.size()).all(func(i: int) -> bool: return o.is_wakker(i) == (o.letters[i] == l or o.letters[i] in ["baa", "alif", "noen", "raa"].slice(0, ["baa", "alif", "noen", "raa"].find(l)))), "%s: alleen wie geroepen is wordt wakker" % woord)
		var goud := 0
		for i in o.letters.size(): if o.is_wakker(i): goud += o.lichtjes(i).size()
		var h := o._hoe()
		var breed := 2 if h["klein"] else Opschrift.stip(h["maat"])
		if woord != "manaara": gelijk(_tel(_beeld(o), Schrift.LICHT), goud * breed * breed, "%s: elk puntje van een wakkere letter is een lichtje van %d bij %d" % [woord, breed, breed])
		o.dof()
		waar(not o.is_wakker() and o.waar("alif", true).size() == o.waar("alif").size(), woord + " slaapt weer")
		o.free()

## Op elk bord past het woord, ook met zijn lichtjes, en ze staan waar `lichtjes` zegt.
func test_het_past() -> void:
	for woord: String in _in_de_stad():
		for maat: Array in MATEN:
			for helling: float in [0.0, -0.5]:
				var o := _bord(woord, maat, helling)
				o.wakker(true)
				var b := _beeld(o)
				var hout := Vector2(maat[0], maat[1] + absf(helling) * maat[0]) + Vector2(6, 8)
				waar(b.get_width() <= hout.x and b.get_height() <= hout.y, "%s past op %s: %s" % [woord, maat, b.get_size()])
				for p in o.lichtjes():
					var q := Vector2i((p - o.position + Vector2(b.get_size()) * 0.5).floor())
					waar(Rect2i(Vector2i.ZERO, b.get_size()).has_point(q) and _tel(b.get_region(Rect2i(q - Vector2i(2, 2), Vector2i(5, 5)).intersection(Rect2i(Vector2i.ZERO, b.get_size()))), Schrift.LICHT) > 0, "%s %s: op %s zit een lichtje" % [woord, maat, q])
				o.free()

## De letters die het kind moet herkennen zijn nergens dunner dan twee kunstpixels: Alif is een echt streepje, geen haar.
func test_leesbaar_op_een_klein_bord() -> void:
	for woord: String in ["naab", "naar", "ranaa", "baabaa", "baab"]:
		var o := _bord(woord, [42, 14])
		waar(Opschrift._past(woord, 42, 14)["klein"], woord + " is met de hand getekend")
		waar(not Opschrift._past(woord, 90, 60)["klein"], woord + " komt op een groot bord uit het lettertype")
		o.free()
	for woord: String in ["maa_hamza", "kitaab", "naafidha", "qaarib", "doekkaan", "sarier", "bahr", "nahr", "choebz"]:
		waar(Opschrift._past(woord, 44, 20, true)["maat"] >= 18, "%s is op een bord van 44 bij 20 groot genoeg: %s" % [woord, Opschrift._past(woord, 44, 20, true)])

## Alle borden met een woord die in een plek hangen: [plek, bord, woord].
func _alle_borden() -> Array:
	var wand: Dictionary = Platen.punten("werkplaats")["borden"]
	return [["plein", "raam", "naafidha"], ["plein", "bakker", "choebz"], ["plein", "fontein", "maa_hamza"], ["dak", "roepbord", "baabaa"]] + wand.keys().map(func(k: String) -> Array: return ["werkplaats", k, wand[k]["woord"]])

## Op elk bord dat in een plek hangt is elke letter een geheel: er ligt nergens een los stukje naast. Een los stipje lijkt hier een lichtje.
func test_geen_letter_valt_uit_elkaar() -> void:
	var n := 0
	for q: Array in _alle_borden():
		var o := Opschrift.maak(q[2], Platen.punten(q[0])["borden"][q[1]])
		var h := o._hoe()
		for i in o.letters.size():
			n += 1
			var l: Array[Rect2i] = Opschrift._romp(Opschrift.KLEIN[q[2]]["letters"][i]) if h["klein"] else Opschrift._heel(Schrift.woord(q[2]), i, h["maat"])
			gelijk(Opschrift._stukken(l), 1, "%s, %s: letter %d (%s) is een stuk" % [q[1], q[2], i, o.letters[i]])
		o.free()
	waar(n > 40, "alle borden: %d letters" % n)
	gelijk([Opschrift._stukken([Rect2i(0, 0, 3, 1), Rect2i(3, 1, 2, 1)]), Opschrift._stukken([Rect2i(0, 0, 3, 1), Rect2i(0, 2, 2, 1)]), Opschrift._stukken([Rect2i(0, 0, 3, 1), Rect2i(5, 0, 2, 1), Rect2i(2, 1, 4, 1)])], [1, 2, 1], "wat een stuk is")

## En elke letter houdt zijn tanden. Een Taa die slaapt heeft geen puntjes: zonder zijn tandje staat er op het bord van het boek een letter minder. Letters die elkaar een hand geven raken elkaar.
func test_geen_letter_verliest_een_tand() -> void:
	for q: Array in _alle_borden():
		var bord: Dictionary = Platen.punten(q[0])["borden"][q[1]]
		var h := Opschrift._past(q[2], int(bord["breed"]), int(bord["hoog"]), bord.get("wek", false))
		if h["klein"]: continue
		var s := Schrift.woord(q[2])
		var ls: Array = Woorden.woord(q[2])["letters"]
		for i in ls.size():
			var l := Opschrift._heel(s, i, h["maat"])
			var hoort := Opschrift._toppen(s.strepen(i, 160), 8)
			waar(Opschrift._toppen(l, 1) >= hoort, "%s, %s: letter %d (%s) heeft er %d, en hoort er %d te hebben" % [q[1], q[2], i, ls[i]["wie"], Opschrift._toppen(l, 1), hoort])
			if ls[i]["vorm"] in ["begin", "midden"]: gelijk(Opschrift._stukken(l + Opschrift._heel(s, i + 1, h["maat"])), 1, "%s, %s: letter %d raakt de volgende" % [q[1], q[2], i])
	gelijk([Opschrift._toppen(Schrift.woord("sarier").strepen(0, 160), 8), Opschrift._toppen(Schrift.woord("kitaab").strepen(1, 160), 8), Opschrift._toppen([Rect2i(0, 0, 8, 2)], 1)], [3, 1, 0], "Sien heeft drie tanden, Taa een, een streep geen")

## Hoofdstukje 1 staat online: de poort en het stadsbord zien er precies zo uit als toen.
func test_de_kade_blijft_zoals_hij_was() -> void:
	var borden: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))["borden"]
	for q: Array in [["baab", "poort", "dof", BAAB_DOF], ["baab", "poort", "goud", BAAB_GOUD], ["manaara", "stad", "dof", STAD_DOF], ["manaara", "stad", "goud", STAD_GOUD]]:
		var o := Opschrift.maak(q[0], borden[q[1]])
		Hoofd.rust = true
		if q[2] == "goud": o.wakker()
		gelijk(hash(_beeld(o).get_data()), q[3], "%s, %s" % [q[0], q[2]])
		o.free()
const BAAB_DOF := 284784794
const BAAB_GOUD := 1460993575
const STAD_DOF := 3996604335
const STAD_GOUD := 3860003307

## Het boek en het bed op de wand van Baba leest het kind pas in verhaal 3, en daar op een ander bord; de rivier en het winkeltje pas in verhaal 4, het kopje in verhaal 5, en de zee, de boot en de fontein in verhaal 6, en de lamp en de toren in verhaal 7. De wand zelf blijft zoals hij was, ook nu dat leeswoorden zijn.
func test_de_wand_blijft_zoals_hij_was() -> void:
	for wand: String in ["wand_1", "wand_2", "wand_3", "wand_4", "wand_5", "wand_6", "wand_7", "wand_8", "bakker", "stad", "fontein", "toren"]:      # en het bord van de bakker op het plein, en dat van de stad op de kade: ook die leest het in verhaal 5 van dichtbij
		var bord: Dictionary = {"woord": {"bakker": "choebz", "stad": "manaara", "fontein": "maa_hamza", "toren": "boerdj"}.get(wand, "")}.merged(Platen.punten({"bakker": "plein", "stad": "kade", "fontein": "plein", "toren": "zee"}.get(wand, "werkplaats"))["borden"][wand if wand != "toren" else "deur"], true)
		var w := Woorden.woord(bord["woord"])
		waar(w["leesbaar"], "%s is een leeswoord geworden" % bord["woord"])
		var hoe := []
		for lees: bool in [true, false]:
			w["leesbaar"] = lees
			for stand: String in ["dof", "goud"]:
				Opschrift._kas.clear()
				var o := Opschrift.maak(bord["woord"], bord if lees else bord.merged({"wek": false}, true))
				hoe.append(Opschrift._beeld(o.woord, bord["breed"], bord["hoog"], bord["helling"], o.letters.map(func(_l: String) -> String: return stand), lees and bord.get("wek", false)).get_image().get_data())
				hoe.append(o.lichtjes())
				o.free()
		w["leesbaar"] = true
		Opschrift._kas.clear()
		gelijk(hoe.slice(0, 4), hoe.slice(4), "%s ziet er precies zo uit als toen het nog geen leeswoord was" % wand)

func test_een_losse_letter() -> void:
	var o := _bord("raa", [24, 24])
	gelijk([o.letters, o.standen], [["raa"], ["dof"]], "een leitje met een letter")
	o.wek(0)
	waar(o.is_wakker() and _beeld(o).get_height() > 12, "wakker")
	o.free()

## Alleen wie slaapt bromt.
func test_brommen() -> void:
	var o := _bord("baab", [42, 14])
	o.brom()
	waar(o._bromt > 0.0, "slapende letters brommen")
	o._bromt = 0.0
	o.wakker()
	o.brom()
	gelijk(o._bromt, 0.0, "wakkere niet")
	o.free()
