# SPDX-License-Identifier: GPL-3.0-or-later
extends H5proef
## Midden in hoofdstukje 5 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: de lichtjes in de stad, de bootjes, wie er slaapt,
## en de pot verf die het koos.

const H5 := preload("res://verhaal/hoofdstuk5.gd")
const VIER := ["baa", "noen", "raa", "alif"]

## Wat er te zien is: welke letters in de stad aan zijn, welke bootjes al een zeil hebben en welke binnen liggen, het laken, de potten, wie er staat, en of Nabil over het muurtje kijkt.
func _zie(r: Regie) -> Dictionary:
	var stad: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Stadslichtjes)
	var gaten: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Kijkgat and n.get_child_count() > 0)
	var lantaarns: int = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Lantaarn and not n.is_queued_for_deletion()).size()
	var lig: Array = r.kade["boot"]["lig"]
	var boten := VIER.filter(func(l: String) -> bool: return r.bootjes.any(func(b: Bootje) -> bool: return b.letter == l and b.wakker))
	gelijk(boten.size() + lantaarns, 4, "vier bootjes, met een zeil of nog als lantaarn")
	return {"stad": VIER.filter(func(l: String) -> bool: return stad[0].is_aan(l)), "zeilen": boten,
		"binnen": VIER.filter(func(l: String) -> bool: return r.bootjes.any(func(b: Bootje) -> bool: return b.letter == l and lig.any(func(p: Array) -> bool: return b.position.is_equal_approx(Vector2(p[0], p[1]))))),
		"hut": str(r.wereld.ding("hut")["naam"]).trim_suffix("0").trim_suffix("1"), "potten": H5.POTTEN.filter(func(p: String) -> bool: return r.wereld.ding(p)["naam"] == p and r.wereld.ding(p)["s"].visible),
		"wie": r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"]), "nabil": not gaten.is_empty()}

func test_alles_staat_er_nog() -> void:
	for q: Array in [
			["lucht_baa", ["baa"], ["baa"], [], "hut#vast", 0, ["baba", "rana"], false],
			["lucht_raa", ["baa", "noen", "raa"], ["baa", "noen", "raa"], [], "hut#vast", 0, ["baba", "rana"], false],
			["lucht", VIER, VIER, [], "hut#vast", 0, ["baba", "rana"], false],
			["boot_raa", VIER, VIER, ["raa", "alif"], "hut#vast", 0, ["baba", "rana"], false],
			["boten", VIER, VIER, VIER, "hut#vast", 0, ["baba", "rana"], false],
			["rana_slaapt", VIER, VIER, VIER, "hut#slaapt", 0, ["baba"], false],
			["plof", VIER, VIER, VIER, "hut#slaapt", 0, ["baba"], true],      # zijn pet wipt boven het muurtje uit
			["nabil", VIER, VIER, VIER, "hut#slaapt", null, ["baba"], true],      # Baba zet net de potten neer
			["verf", VIER, VIER, VIER, "hut#slaapt", 1, ["baba"], true],
			["bord", VIER, VIER, VIER, "hut#slaapt", 1, ["baba"], true],
			["dank", VIER, VIER, VIER, "hut#slaapt", 0, ["baba"], false],
			["papiertje", VIER, VIER, VIER, "hut#slaapt", 0, ["baba"], false]]:
		var r := await _na(q[0])
		var z := _zie(r)
		gelijk([z["stad"], z["zeilen"], z["binnen"], z["hut"], z["potten"].size() if q[5] != null else null, z["wie"], z["nabil"]], q.slice(1), "na %s" % q[0])
		gelijk(r.reis.plek, "dak", "op het dak")
		await _eind()

## Het pijltje terug, het spel dicht, en later de deur weer door.
func _weg_en_terug() -> Regie:
	for i in 2:
		_tik_midden(h.regie.paneel._deur)
		await _s(0.4)
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	zinnen.clear()
	_tik_midden(h.scherm.get_node("deur"))
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	return h.regie

## Het verhaal wacht op een tik, en het kind gaat weg. Terug wipt de pet nog boven het muurtje, en ligt het briefje er nog, van dichtbij. Een tik, en het gaat verder.
func test_weg_bij_een_tik() -> void:
	for q: Array in [["rana_slaapt", "rand", "nabil"], ["dank", "theeblad", "briefje"]]:
		var r := await _na(q[0])
		var wacht := func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": q[1]} and h.regie._spreekt == ""
		if await _wacht(wacht, "het verhaal wacht op %s" % q[1]):
			r = await _weg_en_terug()
			await _wacht(wacht, "en dat doet het nog")
			var papiertjes: int = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is H5.Papier).size()
			gelijk([r.wereld._zoom.z, _zie(r)["nabil"], papiertjes], [2.0, q[1] == "rand", int(q[1] == "theeblad")], "%s: van dichtbij, met wat er te zien was" % q[1])
			await _tikt(q[1])
			await _wacht(func() -> bool: return r.is_af(q[2]), "en het verhaal gaat verder")
		await _eind()

func test_weg_terwijl_de_stad_aangaat() -> void:
	var r := await _na("")
	if await _tot("lucht_baa", "schrijf") and await _wacht(func() -> bool:
			if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("lucht_baa") and r.bootjes.size() == 1, "de lantaarn draait bij"):
		r = await _weg_en_terug()
		var z := _zie(r)
		gelijk([z["stad"], z["zeilen"]], [["baa"], ["baa"]], "Baa is thuis, en zijn bootje is er")
		await _tot("lucht_noen", "schrijf")
		waar("nu_noen" in zinnen and not "het_is_donker" in zinnen, "Stip gaat verder met Noen: %s" % [zinnen])
	await _eind()

func test_weg_terwijl_er_een_bootje_vaart() -> void:
	_met_microfoon("goed")
	var r := await _na("lucht")
	if await _wacht(func() -> bool: return r.is_af("boot_raa"), "twee bootjes geroepen"):
		r = await _weg_en_terug()
		gelijk(_zie(r)["binnen"], ["raa", "alif"], "die twee liggen er")
		await _wacht(func() -> bool: return r.is_af("boten"), "en de andere twee komen ook")
		gelijk([zinnen[0], "naam_raa" in zinnen, "naam_alif" in zinnen], ["daar_komen_ze", false, false], "wie er al was roept het kind niet nog eens")
	await _eind()

## Het schilderen begint opnieuw, met dezelfde kleur; en er hangt nergens een half bord.
func test_weg_terwijl_het_schildert() -> void:
	var r := await _na("nabil")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "een kleur"):
		_tik_op("verfpot_2")
		await _wacht(func() -> bool: return r.is_af("verf"), "gekozen")
		if await _tot("bord", "schrijf") and await _wacht(func() -> bool:
				if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht["wat"] == "alif", "Noen staat er"):
			r = await _weg_en_terug()
			gelijk([_zie(r)["potten"], EigenBord.is_er("nabil")], [["verfpot_2"], false], "de gele pot staat er nog, en het bord is nog leeg")
			await _tot("bord", "schrijf")
			gelijk([r._wacht["wat"], r.vlak.kwast], ["noen", EigenBord.KLEUR["geel"]], "het begint weer bij Noen, met geel")
	await _eind()

func test_weg_op_de_kade() -> void:
	_met_microfoon()
	Oor.set_script(load("res://tests/kind_oor.gd"))          # dit kind denkt lang na
	Oor.daarna = "wacht"
	var r := await _na("briefje")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "roep", "het bord van de poort"):
		r = await _weg_en_terug()
		Oor.antwoorden.clear()
		Oor.daarna = "goed"
		gelijk([r.reis.plek, r.wereld.ding("poort")["naam"], r.wereld.dieren().keys().filter(func(id: String) -> bool: return id in ["baba", "nabil"]).size()], ["kade", "poort#open", 2], "op de kade, met Baba en Nabil, en de poort staat nog open")
		await _tot("klaar")
		waar("lees_jij_hem_nog" in zinnen, "en het kind leest hem alsnog")
	await _eind()
