# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Schrijft het kind een klinkerteken, dan blijven de lichtjes van die letter erbij te zien (ui/tekenbord.gd, _met_zijn_lichtjes()). En ligt er al een lichtje, dan wijst het vlak de plek aan
## die nog vrij is (ui/tekenvlak.gd, _vrij_gat()).

const SCHERMEN := [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(540, 720), Vector2i(768, 1024)]
const VERHALEN := [[1, ["baa", "alif", "noen", "raa"]], [9, ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]]]

## Een woord op het tekenvlak, zo groot als het op dit scherm is.
func _bordvlak(woord: Variant, maat: Vector2, hoe := {}) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(VERHALEN[1][1])
	_vp.add_child(v)
	v.leg_bord(woord, ["goud", "goud", "goud", "goud"], hoe)
	return v

## Waar de lichtjes van letter i op het bord liggen als het stilligt, met hun hele rand.
func _lichtjes_op(b: TekenBord, i: int) -> Array:
	var straal: float = b.schrift().straal_lichtje(b._maat) * PixelVak.PX * b._dicht_doel.z
	return Array(b.schrift().letters[i]["lichtjes"]).map(func(p: Vector2) -> Rect2: return Rect2(b._op_het_bord(p * b._maat), Vector2.ZERO).grow(straal))

## Op elk scherm, in elk bord van de verhalen: bij het streepje staan ook de lichtjes van die letter helemaal op het bord, en het streepje zelf is nog groot genoeg voor een vinger. Was er
## niets mis, dan blijft het bord waar het was; en bij de volgende letter is alles weer zo groot als eerst.
func test_bij_het_streepje_zie_je_de_lichtjes() -> void:
	var verder := {}
	for scherm: Vector2i in SCHERMEN:
		await hoofd(scherm)
		for q: Array in VERHALEN:
			Staat.nu = q[0]
			Staat.gegevens["thuis"] = q[1].duplicate()
			Staat.gegevens["tas"] = ["kwast", "briefje", "koffer"] if q[0] > 1 else []
			var maat: Vector2 = Regie.maten(Vector2(scherm))["vlak"].size.round()
			for w: String in Woorden.bron()["woorden"]:
				var ls: Array = Woorden.woord(w)["letters"]
				if not ls.all(func(l: Dictionary) -> bool: return l["wie"] in q[1] and Schrijver.bron().has("%s_%s" % [l["wie"], l["vorm"]])): continue
				var v := _bordvlak(w, maat)
				var b := v.bord
				var heel := Rect2(Vector2.ZERO, b.size)
				for i in ls.size():
					if not b.klinker(i) in ["streepje", "istreepje"]: continue
					var wat := "%s, letter %d, op %s (verhaal %d)" % [w, i, scherm, 1 if q[0] == 1 else 2]
					v.vraag_letter(i, "gleuf")
					var gewoon := b.schaal()
					v.vraag_streepje(i, "gleuf")
					for l: Rect2 in _lichtjes_op(b, i): waar(heel.encloses(l), "%s: dit lichtje staat er niet helemaal op: %s in %s" % [wat, l, b.size])
					var streep := Schrijver.kader([v._punt])
					waar(Rect2(b.position, b.size).encloses(streep.grow(v._dik * 0.8)), "%s: en het streepje ook: %s" % [wat, streep])
					waar(v._schaal >= 1.1 and streep.size.length() > 50.0, "%s: groot genoeg voor een vinger (%.2f, %.0f lang)" % [wat, v._schaal, streep.size.length()])
					if b.schrift().letters[i]["lichtjes"].is_empty(): gelijk(b._dicht_doel.z, 1.0, wat + ": zonder lichtjes blijft het bord waar het was")
					elif b._dicht_doel.z < 1.0: verder[scherm] = minf(verder.get(scherm, 1.0), b._dicht_doel.z)
					v.vraag_letter(i, "gleuf")
					gelijk(b.schaal(), gewoon, wat + ": en bij een letter is het bord weer gewoon")
				v.free()
		ruim_op()
	print("      naar achteren: %s" % verder)
	waar(verder.has(Vector2i(480, 640)), "op een kleine tablet was dat nodig: %s" % verder)

## Het hele bordje van Yara, van Jaa met zijn twee lichtjes tot het streepje erboven: het bord gaat zacht naar achteren, zonder sprong, en het kind schrijft gewoon door.
func test_het_bord_gaat_zacht_naar_achteren() -> void:
	await hoofd(Vector2i(480, 640))
	Staat.nu = 9
	Staat.gegevens["thuis"] = VERHALEN[1][1].duplicate()
	var v := _bordvlak("jaaraa", Regie.maten(Vector2(480, 640))["vlak"].size.round())
	v.vraag_letter(0, "pijlen")
	_schrijf_af(v)
	gelijk([v.stand()["fase"], v.bord.letter_stand(0)], ["af", "kaal"], "Jaa staat er")
	Hoofd.rust = false
	v.vraag_streepje(0, "hoofd")
	waar(v.bord.schuift, "het bord schuift")
	var vorig: Vector3 = v.bord._dichtbij
	for i in 40:
		v.bord._process(0.02)
		var nu: Vector3 = v.bord._dichtbij
		waar(nu.z <= vorig.z + 0.001 and vorig.z - nu.z < 0.05, "steeds een beetje verder: %.2f, %.2f" % [vorig.z, nu.z])
		waar(Vector2(nu.x - vorig.x, nu.y - vorig.y).length() < 40.0, "zonder sprong: %s" % (nu - vorig))
		vorig = nu
	waar(not v.bord.schuift and vorig.is_equal_approx(v.bord._dicht_doel) and vorig.z < 1.0, "en dan ligt het stil: %s, %s" % [vorig, v.bord._dicht_doel])
	Hoofd.rust = true
	v._process(0.02)
	_schrijf_af(v)
	gelijk([v.stand()["fase"], v.bord.letter_stand(0)], ["af", "goud"], "en zijn streepje staat er ook")
	waar(v.bord._dicht_doel.z < 1.0, "het bord blijft zo liggen: de lichtjes blijven te zien")
	v.vraag_letter(1, "pijlen")
	gelijk(v.bord._dichtbij, Vector3(0.0, 0.0, 1.0), "bij de volgende letter ligt het weer gewoon")
	v.free()
	ruim_op()

func _schrijf_af(v: TekenVlak) -> void:
	for i in 400:
		if v._fase == "af": return
		_schrijf(v)
		v._process(0.05)

## Taa en Jaa hebben twee lichtjes. Zet het kind het eerste op de plek van het tweede, dan wijst het vlak de plek aan die nog vrij is, en is de letter daarna af. (De proefspeler tikte daar
## anders steeds op het lichtje dat er al lag.)
func test_het_vlak_wijst_de_vrije_plek_aan() -> void:
	await hoofd()
	for q: Array in [["taa", "los"], ["jaa", "los"], ["taa", "begin"], ["jaa", "begin"]]: for hulp: String in ["gleuf", "pijlen", "hoofd"]: for eerst: int in [0, 1]: for naast: Vector2 in [Vector2.ZERO, Vector2(5, -4)]:
		var wat := "%s %s, %s, eerst lichtje %d" % [q[0], q[1], hulp, eerst]
		var v := TekenVlak.new()
		v.size = Vector2(344, 352)
		v.kent = PackedStringArray(VERHALEN[1][1])
		_vp.add_child(v)
		v.vraag(q[0], q[1], hulp)
		for i in 60:
			if v._romp: break
			_schrijf(v)
			v._process(0.05)
		_pen_neer(v, v._gaten[eerst] + naast)
		_pen_op(v)
		v._process(0.05)
		gelijk(v.stand()["lichtjes"], 1, wat + ": er ligt er een")
		var wijst: Rect2 = v.vlakken().get("pen_van", Rect2())
		waar(wijst.get_center().distance_to(v._gaten[1 - eerst]) < 2.0, "%s: het vlak wijst naar %s, en de vrije plek is %s" % [wat, wijst.get_center(), v._gaten[1 - eerst]])
		_schrijf_af(v)
		gelijk([v.stand()["fase"], v.stand()["lichtjes"], v.stand()["keer"]], ["af", 2, 1], wat + ": en dan is hij af")
		v.free()
	ruim_op()
