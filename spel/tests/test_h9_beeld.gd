# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## Wat er in hoofdstukje 9 te zien is, op vier schermen: de pet achter het muurtje, de letters die het kind roept, en Yara met haar jojo's. Er staat niets voor, en er valt niets buiten beeld.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
const MAG := 0.17                      ## zoveel van een dier mag er achter de grote letter zitten: een voet. Op een telefoon van jou en Stip nog minder

func _beeld_van(r: Regie) -> Rect2: return Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
func _op_scherm(r: Regie, v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))

func test_de_pet_is_te_zien() -> void:
	for maat in MATEN:
		var r := await _na("nat", maat)
		await _wacht(func() -> bool: return r._wacht["wat"] == "muurtje", "daar wipt een pet")
		await _s(1.0)
		var pet: Kijkgat.Stuk = _losse(r, "nabil/pet")[0]
		var vak := Rect2(pet.position - Vector2(16, 13), Vector2(33, 14))
		waar(_beeld_van(r).encloses(_op_scherm(r, vak)), "%s: de pet is in beeld: %s" % [maat, _op_scherm(r, vak)])
		for id: String in r.wereld.dieren(): waar(not r.wereld.dier(id).vlak().intersects(vak), "%s: %s staat niet voor de pet" % [maat, id])
		waar(pet.z_index < r.wereld.ding("huis")["s"].z_index and pet.z_index < r.wereld.ding("muurtje")["s"].z_index, "%s: hij loopt achter het huis en het muurtje langs" % maat)
		var knop: Rect2 = r.wereld.vlakken()["ding:muurtje"]
		waar(knop.size.x >= 48.0 and knop.size.y >= 48.0, "%s: groot genoeg voor een vinger: %s" % [maat, knop.size])
		await _eind()

## Het kind roept Baa, Raa en Daal. De grote letter is helemaal te zien, onder ieders voeten, met de twee borden erboven.
func test_de_letters_om_te_roepen() -> void:
	for maat in MATEN:
		_oor = Oor.get_script()
		Oor.set_script(load("res://tests/kind_oor.gd"))
		var r := await _na("nabil", maat)
		var kijk := Letterproef.new()
		for l: String in ["baa", "raa", "daal"]:
			Oor.antwoorden = []
			Oor.daarna = "wacht"
			if not await _wacht(func() -> bool: return r._wacht["soort"] == "roep" and r.roep._groot == l and is_instance_valid(r.figuur) and r.figuur.visible, "%s: %s groot in beeld" % [maat, l]): break
			await _s(1.6)
			for id: String in r.wereld.dieren():
				var deel := kijk._achter_de_letter(r, id)
				waar(deel <= (0.1 if id in ["speler", "maatje"] and maat.x < 480 else MAG), "%s, %s: %d%% van %s zit achter de letter" % [maat, l, deel * 100, id])
			var om := Rect2(r.wereld.op_scherm(r.figuur.position) + r.figuur.vlak().position, r.figuur.vlak().size)
			var plek := Rect2(0.0, 0.0, r.wereld.size.x, minf(r.paneel.position.y, r.wereld.op_scherm(Vector2(0, 360)).y))
			waar(plek.grow(1.0).encloses(om), "%s: %s is helemaal te zien: %s in %s" % [maat, l, om, plek])
			for b: String in ["wegwijzer", "brievenbus"]: waar(_beeld_van(r).has_point(r.wereld.op_scherm(r._opschriften[b].position) - Vector2(0, 8)), "%s: het bord van de %s is te zien" % [maat, b])
			Oor.daarna = "goed"
			var straks := [0.0]
			await _wacht(func() -> bool:
				if tijd > straks[0]:
					straks[0] = tijd + 2.0
					Oor.stop()
				Oor.antwoorden.clear()
				return r.roep._groot != l, "hij wordt geroepen")
		await _eind()

## Yara zit op het bankje, en haar jojo's hangen vrij tussen haar en Noera in.
func test_de_jojos_zijn_te_zien() -> void:
	for maat in MATEN:
		var r := await _na("wekken", maat)
		await _wacht(func() -> bool: return r._wacht["wat"] == "dier:yara", "het verhaal wacht op Yara")
		await _s(1.0)
		var jojos := Rect2(r.wereld.dier("yara").voet() + Vector2(-28, -14), Vector2(12, 12))
		waar(_beeld_van(r).encloses(_op_scherm(r, jojos)), "%s: ze zijn in beeld" % maat)
		for id: String in ["noera", "nabil", "speler", "maatje"]: waar(not r.wereld.dier(id).vlak().grow(-3.0).intersects(jojos), "%s: %s zit er niet voor" % [maat, id])
		waar(_beeld_van(r).encloses(_op_scherm(r, r.wereld.dier("yara").vlak())), "%s: en Yara zelf ook, helemaal" % maat)
		await _eind()

## Staat het bankje er, dan gaat Nabil opzij: er vlak voor langs, en niet erachter.
func test_nabil_loopt_voor_het_bankje_langs() -> void:
	var r := await _na("nat")
	if await _tikt("muurtje") and await _wacht(func() -> bool: return r.wereld.dier("nabil") != null and r.wereld.dier("nabil").plaat == "nabil@pakje", "het bankje glijdt van zijn rug"):
		_vaart(2.0)
		var hoogst := [INF]
		await _wacht(func() -> bool:
			var n: Node2D = r.wereld.dier("nabil")
			if n != null: hoogst[0] = minf(hoogst[0], n.voet().y)
			return n != null and n.voxel.distance_to(r.wereld.staplek("nabil_naast")) < 0.6, "hij staat naast jullie")
		_vaart(SNEL)
		waar(hoogst[0] > r.wereld.ding_px("bankje").y, "zijn voeten bleven voor het bankje: hoogstens op rij %.0f, en het bankje staat op %.0f" % [hoogst[0], r.wereld.ding_px("bankje").y])
	await _eind()

## De hand is weg zodra Jaa loskomt: haar jojo's zijn dan zijn lichtjes.
func test_de_hand_gaat_weg() -> void:
	_met_microfoon("goed")
	var r := await _na("wekken")
	if await _tikt("dier:yara") and await _wacht(func() -> bool: return not _losse(r, "yara/hand").is_empty(), "haar hand"):
		await _wacht(func() -> bool: return r._spreekt == "yara_hoe_heet_jij", "Hoe heet jij?")
		gelijk(_losse(r, "yara/hand").size(), 0, "de hand is weg")
		waar(r.figuur != null and r.figuur.letter == "jaa" and r.figuur.lichtjes, "en Jaa is er, met zijn lichtjes")
	await _eind()

## Waar het verhaal ook wacht: er staat niemand voor een bord.
func test_niemand_voor_een_bord() -> void:
	for stuk: String in ["nat", "wekken", "wijzer", "pakje"]:
		var r := await _na(stuk)
		await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "het verhaal wacht na %s" % stuk)
		await _s(1.0)
		for b: String in ["huis", "noera", "yara", "wegwijzer", "brievenbus"]:
			var q: Dictionary = r.kade["borden"][b]
			var vak := Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"])
			for id: String in r.wereld.dieren(): waar(not r.wereld.dier(id).vlak().grow(-1.0).intersects(vak), "na %s staat %s voor het bord %s" % [stuk, id, b])
		await _eind()
