# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Uitladen: wat er aan dek ligt gaat in de tas, of naar een ding op de plek dat er tot dan nog niet was (het bankje van de zusjes).

func test_naar_de_kade() -> void:
	var r := await _toneel()
	r.zet_bootje("raa", "bankje", 2)
	Staat.gegevens["tas"] = []
	var b := await r.vaart_binnen("raa", 2)
	waar(not b.doek and b.lading == "bankje", "het doek is eraf, en er ligt een bankje aan dek")
	gelijk(r.wereld.ding("bankje")["naam"], "niets", "op de kade staat er nog geen")
	await r.uitladen(b, "bankje")
	gelijk([r.wereld.ding("bankje")["naam"], b.lading, Staat.tas], ["bankje", "leeg", []], "het staat op de kade, het bootje is leeg, en er zit niets in de tas")
	await r.uitladen(b, "bankje")
	r.reis.plek = "kade"
	await r.reis.ga("plein")
	await r.reis.ga("kade")
	gelijk(r.wereld.ding("bankje")["naam"], "bankje", "wie terugkomt ziet het er weer staan")
	gelijk(r.zet_bootje("raa", "bankje", 2).lading, "leeg", "en het bootje is nog steeds leeg")
	await _weg()

func test_in_de_tas() -> void:
	var r := await _toneel()
	Staat.gegevens["tas"] = []
	r.zet_bootje("noen", "koffer", 3)
	var b := await r.vaart_binnen("noen", 3)
	await r.uitladen(b)
	gelijk([Staat.tas, b.lading], [["koffer"], "leeg"], "zonder tweede woord gaat het in de tas")
	await _weg()

## In echte tijd: het vliegt van het dek naar zijn plek, en is nergens twee keer te zien.
func test_het_vliegt() -> void:
	var r := await _toneel()
	r.zet_bootje("raa", "bankje", 2)
	var b := await r.vaart_binnen("raa", 2)
	Hoofd.rust = false
	Engine.time_scale = 4.0
	r.uitladen(b, "bankje")
	await beelden(2)
	var vliegt: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Sprite2D and n.texture == Platen.ding("kade", "bankje").tex)
	gelijk([vliegt.size(), b.lading, r.wereld.ding("bankje")["naam"]], [1, "leeg", "niets"], "onderweg is het er een keer")
	for i in 400:
		if r.wereld.ding("bankje")["naam"] == "bankje": break
		await beelden()
	await beelden(2)
	gelijk(r.wereld.ding("bankje")["naam"], "bankje", "het komt aan")
	waar(not is_instance_valid(vliegt[0]), "en wat er vloog is weg")
	Engine.time_scale = 1.0
	Hoofd.rust = true
	await _weg()

## Vanaf verhaal 2 heeft de tas twee rijen, en schuift de kade op een tablet verder omhoog. Van wie er op zee wacht blijft de hele letter in beeld, ook het lichtje van Noen; en in
## verhaal 1 kijkt het kind zoals altijd.
func test_de_letters_op_zee() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		for nu: int in [2, 6]:
			var r := await _toneel(maat)
			Staat.begin_van(nu)
			r.paneel.leg()
			r._leg()
			var op_zee: Array[Bootje] = [r.zet_bootje("raa", "bankje", 2), r.zet_bootje("noen", "zusjes", 3, false)]
			if nu == 2: gelijk(r.kade["zoom"]["zee"][2], 22.0, "in verhaal 1 verandert er niets")
			r.zoom("zee")
			r.wereld._zoom.x = r.wereld._zoom.z
			r.wereld._zet_camera()
			for b in op_zee:
				for hoek: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, 0.5)]:
					var p: Vector2 = r.wereld.op_scherm(b.zeil() + (b.zeil_maat() + Vector2(0.0, 2.0)) * hoek)
					waar(Rect2(0, 0, maat.x, r.paneel.position.y).has_point(p), "de letter %s op zee, hoofdstukje %d op %s: %s" % [b.letter, nu, maat, p])
			await _weg()
	gelijk(Platen.punten("kade")["zoom"]["zee"][2], 22.0, "en ook daarna niet")
