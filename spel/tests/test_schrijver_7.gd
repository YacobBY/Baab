# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De streken en het oordeel van verhaal 7 (kern/schrijver.gd): Saad en Daad op een romp, de dikke Taa en Zaa (dhaa_dik) op een trommel met een stok, en Jaa zonder lichtjes (jaa_kaal). Wat de
## nagemaakte kinderhand ervan maakt staat in test_schrijver_7_hand.gd, en het tekenvlak in test_tekens_7.gd.

const VORMEN := ["los", "begin", "midden", "eind"]

func test_ze_zijn_er_allemaal() -> void:
	for q: Array in [["saad", 0, 1], ["daad", 1, 1], ["taa_dik", 0, 2], ["dhaa_dik", 1, 2]]: for vorm: String in VORMEN:
		var t := "%s_%s" % [q[0], vorm]
		waar(Schrijver.bron().has(t), "geen streken voor " + t)
		gelijk([Schrijver.puntjes(t).size(), Schrijver.romp(t).size(), Schrijver.letter(t), Schrijver.vorm(t)], [q[1], q[2], q[0], vorm], t)
		for p in Schrijver.puntjes(t): waar(Schrijver.is_boven(p, Schrijver.romp(t)), t + ": zijn lichtje staat erboven")
	for vorm: String in VORMEN:
		gelijk(Schrijver.familie("daad_" + vorm), Schrijver.familie("saad_" + vorm), "Daad staat op de romp van Saad, " + vorm)
		gelijk(Schrijver.familie("dhaa_dik_" + vorm), Schrijver.familie("taa_dik_" + vorm), "Zaa op die van de dikke Taa, " + vorm)
	for vorm: String in ["los", "eind"]:
		gelijk([Schrijver.familie("jaa_kaal_" + vorm), Schrijver.puntjes("jaa_kaal_" + vorm).size()], [Schrijver.familie("jaa_" + vorm), 0], "Jaa zonder lichtjes is de romp van Jaa, " + vorm)

## De lus van Saad en van de trommel begint op de lijn, gaat omhoog en naar rechts, en komt over de lijn terug. De stok is de tweede streek, van boven naar beneden, en staat op de trommel.
func test_waar_elke_streek_begint() -> void:
	for t: String in ["saad_los", "saad_begin", "taa_dik_los", "taa_dik_begin"]:
		var l := Schrijver.romp(t)[0]
		var k := Schrijver.kader([l])
		waar(l[0].y > -30.0 and l[0].y < 0.0, t + ": begint op de lijn")
		var kwart := l[l.size() / 6]
		waar(kwart.y < l[0].y - 15.0 and kwart.x > l[0].x + 10.0, t + ": eerst omhoog, en naar rechts")
		waar(l[-1].x < k.position.x + 0.25 * k.size.x, t + ": en hij eindigt links")
	for vorm: String in ["midden", "eind"]: for letter: String in ["saad_", "taa_dik_"]:
		var l := Schrijver.romp(letter + vorm)[0]
		waar(l[0].x > Schrijver.kader([l]).end.x - 40.0 and absf(l[0].y - l[8].y) < 6.0, letter + vorm + ": komt van zijn buur, over de lijn")
	waar(Schrijver.romp("saad_los")[0][Schrijver.romp("saad_los")[0].size() * 4 / 5].y > 30.0, "het lijf van Saad hangt onder de lijn")
	for vorm: String in VORMEN:
		var stok := Schrijver.romp("taa_dik_" + vorm)[1]
		waar(stok[0].y < -135.0 and stok[-1].y > -40.0 and absf(stok[0].x - stok[-1].x) < 15.0, "de stok, van boven naar beneden, " + vorm)
		waar(TekenLicht.dichtst(stok[-1], Schrijver.romp("taa_dik_" + vorm)[0]).distance_to(stok[-1]) < 10.0, "hij staat op de trommel, " + vorm)

func test_de_streken_liggen_over_het_lettertype() -> void:
	for q: Array in [["saad", "\u0635"], ["daad", "\u0636"], ["taa_dik", "\u0637"], ["dhaa_dik", "\u0638"]]: for rij: Array in [["los"], ["begin", "midden", "eind"]]:
		_ligt_erop(q[1].repeat(rij.size()), rij.map(func(v: String) -> String: return "%s_%s" % [q[0], v]))
	_ligt_erop("\u0649", ["jaa_kaal_los"])
	_ligt_erop("\u0644\u0649", ["", "jaa_kaal_eind"])
func _ligt_erop(ar: String, sleutels: Array, maat := 218) -> void:
	var s := Schrift.new(ar, range(ar.length()).map(func(i: int) -> Dictionary: return {"van": i, "tot": i}))
	for i in ar.length(): if sleutels[i] != "":
		var inkt := {}
		for r in s.strepen(i, maat, "romp"): for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
		for streek: PackedVector2Array in Schrijver.romp(sleutels[i]):
			var l: PackedVector2Array = Transform2D(0.0, s.nul(i) * Schrift.HONDERD) * streek
			var ernaast := 0
			for p in l: ernaast += int(not inkt.has(Vector2i((p * maat / Schrift.HONDERD).floor())))
			waar(ernaast <= 3, "%s: %d van %d punten naast de letter" % [sleutels[i], ernaast, l.size()])

# ------------------------------------------------------------------ het lichtje zegt wie het is

## De tabel van "Zo gaat een andere letter, nu ze er allemaal zijn" (VERHAAL-7).
func test_de_tabel() -> void:
	for vorm: String in VORMEN: for q: Array in [["saad_", "saad", "daad"], ["daad_", "saad", "daad"], ["taa_dik_", "taa_dik", "dhaa_dik"], ["dhaa_dik_", "taa_dik", "dhaa_dik"]]:
		gelijk(range(4).map(func(n: int) -> String: return Schrijver.letter_van(q[0] + vorm, n, 0)), [q[1], q[2], "", ""], q[0] + vorm + ", boven")
		gelijk(range(1, 4).map(func(n: int) -> String: return Schrijver.letter_van(q[0] + vorm, 0, n)), ["", "", ""], q[0] + vorm + ", eronder")
	for vorm: String in ["los", "eind"]: for l: String in ["jaa_", "jaa_kaal_"]:
		gelijk([Schrijver.letter_van(l + vorm, 0, 0), Schrijver.letter_van(l + vorm, 1, 0), Schrijver.letter_van(l + vorm, 0, 1), Schrijver.letter_van(l + vorm, 0, 2)], ["jaa_kaal", "", "", "jaa"], l + vorm)
	gelijk(Schrijver.letter_van("jaa_los", 0, 0, ["jaa_kaal"]), "", "wie Jaa zonder lichtjes niet kent krijgt hem ook niet te zien")

## Voor verhaal 1 tot en met 6 verandert er niets: een kind dat deze letters niet kent krijgt overal hetzelfde oordeel als met een tabel waar ze niet in staan.
func test_wie_ze_niet_kent_merkt_niets() -> void:
	var nieuw := func(l: String) -> bool: return l in ["saad", "daad", "taa_dik", "dhaa_dik", "jaa_kaal"]
	var negeer := ["saad", "taa_dik", "jaa_kaal"]
	var alle := Schrijver.tekens().filter(func(t: String) -> bool: return not nieuw.call(Schrijver.letter(t)) and Schrijver.vorm(t) in VORMEN)
	var was := []
	for keer in 2:
		if keer == 1:                                    # nog eens, zonder de nieuwe
			for t: String in Schrijver.tekens(): if nieuw.call(Schrijver.letter(t)): Schrijver._bron.erase(t)
			Schrijver._boek.clear()
		var nr := 0
		for i in alle.size():
			var t: String = alle[i]
			var b: String = alle[(i * 7 + 3) % alle.size()]
			for wat: String in [t, b]:
				seed(i)                                      # de hand husselt zijn streken met het gewone toeval
				var u := Schrijver.oordeel(t, KinderHand.new(i * 5 + 1).teken(wat), Transform2D(), [], negeer)
				var zegt := [u["soort"], u["letter"], u["puntjes"].size(), u["mist"].size()]
				if keer == 0: was.append(zegt)
				else: gelijk(zegt, was[nr], "%s, geschreven %s" % [t, wat])
				nr += 1
	Schrijver._bron = {}
	Schrijver._boek.clear()

## In de laatste nacht mag op het glas elk van de vier, los of zoals hij vooraan staat. Een nette Sien is dan nog steeds Sien (hij komt kijken), en geen Saad zoals die vooraan staat.
func test_sien_op_het_glas() -> void:
	const VIER := ["saad", "taa_dik", "dhaa_dik", "daad"]
	for wie: String in VIER:
		var ook := Bordwerk._ook_goed([wie] + VIER.filter(func(l: String) -> bool: return l != wie))
		gelijk(Schrijver.oordeel(wie + "_los", Schrijver.romp("sien_los"), Transform2D(), ook)["letter"], "sien", "Sien waar %s gevraagd is" % wie)
		gelijk(Schrijver.oordeel(wie + "_los", Schrijver.romp("saad_los"), Transform2D(), ook)["letter"], "saad", "en Saad blijft Saad bij %s" % wie)
