# SPDX-License-Identifier: GPL-3.0-or-later
extends Broodproef
## De kleine stukken met borden van verhaal 5 (kern/regie/bordjes5.gd): een streepje te veel, een woord dat groeit, twee halve borden, gouden verf, en voor wie iets is.

const Bordjes := preload("res://kern/regie/bordjes5.gd")

func test_een_streepje_te_veel() -> void:
	for hoe: String in ["tik", "niets"]:
		var r := await _op("winkeltje")
		var af := _start(r.veeg_streepje_weg.bind("dhahaba", "dhahab", {}))
		await _tot(func() -> bool: return r._wacht["wat"] == "streepje" and r.groot != null, "het wacht")
		var v: Control = r.groot
		var p: Rect2 = v.vlakken()["ding:streepje"]
		waar(p.size.x >= 48.0 and Rect2(Vector2.ZERO, r.wereld.size).encloses(p), "ruim genoeg: %s" % p)
		if hoe == "tik":
			_tik(v, v._teken(0))
			await beelden(2)
			gelijk([v.geveegd, "stuk_dha" in _gezegd or r._spreekt == "stuk_dha" or Geluid.laatste_klank == "stuk_dha"], [false, true], "de eerste zit vast, en zegt zijn stukje")
			_tik(v, v._teken(2))
		await _tot(func() -> bool: return af[1], hoe)
		gelijk([af[0], r.bord.woord, r.groot, r._wacht["soort"]], [true, "dhahab", null, ""], "nu staat er dhahab")
		await _weg()

func test_twee_halve_borden() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(768, 1024)]: for hoe: String in ["slepen", "tik", "niets"]:
		var r := await _op("winkeltje", maat)
		var af := _start(r.halve_borden.bind("maadhaa", {"na": 2}))
		await _tot(func() -> bool: return r._wacht["wat"] == "helften" and r.groot != null, "ze hangen er")
		var v: Control = r.groot
		waar(v._stuk[0].scheur > 40.0 and v._stuk[0].scheur == v._stuk[1].scheur, "dezelfde scheur")
		var m: Vector2 = v._m
		if hoe == "slepen":
			_duw(v, m + Vector2(90, 0))
			_sleep_naar(v, m + Vector2(60, 0))
			waar(v._af < v.UIT_ELKAAR, "ze komen dichterbij")
			_sleep_naar(v, m + Vector2(-10, 0))
		elif hoe == "tik": _tik(v, m)
		await _tot(func() -> bool: return af[1], hoe)
		gelijk([af[0], r.bord.woord, r.groot], [true, "maadhaa", null], "een bord")
		await _weg()

func test_een_woord_dat_groeit() -> void:
	var r := await _op("winkeltje")
	gelijk(await _kind(r, r.woord_groeit.bind("fie", "fiel")), true, "er komt plaats")
	gelijk([r.bord.woord, r.bord.letter_stand(1), r.bord.letter_stand(2)], ["fiel", "goud", "dof"], "Laam slaapt nog")
	gelijk(await _kind(r, r.schrijf_bord.bind("fiel", {"al": 2, "hulp": "hoofd"})), true, "en het kind schrijft hem")
	r.sluit_bord()
	gelijk(await _kind(r, r.woord_groeit.bind("chajr", "chajra", {"rolt": true})), true, "Taa rolt achteraan")
	gelijk(range(4).map(r.bord.letter_stand), ["goud", "goud", "goud", "goud"], "en Raa kreeg zijn streepje")
	await _weg()

## De naam van de stad: vier letters staan er al, en het kind schrijft de laatste in goud.
func test_gouden_verf() -> void:
	var r := await _op("winkeltje")
	var kwast := [{}]
	gelijk(await _kind(r, r.schrijf_bord.bind("manaara", {"al": 4, "hulp": "pijlen", "verf": "goud"}), func(_r: Regie, v: TekenVlak) -> bool:
		kwast[0] = v.kwast
		return false), true, "geschreven")
	gelijk(kwast[0], TekenLicht.GOUD, "met gouden verf")
	gelijk(range(5).map(r.bord.letter_stand), ["goud", "goud", "goud", "goud", "goud"], "en alles is goud")
	await _weg()

func test_voor_wie() -> void:
	const KEUS := {"toren": "tik:ijskar", "rana": "tik:kruk", "nabil": "tik:emmer"}
	for q: Array in [["kruk", "rana"], ["emmer", "nabil"], ["", "toren"]]:
		var r := await _op("winkeltje")
		Staat.vlag("belletje_nabil" if q[1] != "nabil" else "belletje_rana")      # de vorige keer koos het iemand anders
		var af := _start(r.voor_wie.bind(KEUS, {}))
		await _tot(func() -> bool: return r._wacht["soort"] == "tik", "drie lantaarns")
		if q[0] != "": r.wereld.getikt.emit(q[0])
		else: for i in 6:                                    # het kind doet niets: een voor een de hints, en dan gebeurt het vanzelf
			r._stil = 99.0
			await beelden(12)
		await _tot(func() -> bool: return af[1], "gekozen")
		gelijk(af[0], q[1], "voor " + q[1])
		gelijk(KEUS.keys().filter(func(w: String) -> bool: return Staat.heeft("belletje_" + w)), [q[1]], "en alleen die heeft voortaan een belletje")
		await _weg()
