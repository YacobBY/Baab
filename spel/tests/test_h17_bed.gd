# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Op het tandje van het bed kunnen vier woorden staan, en ze gebeuren allemaal (docs/VERHAAL-4.md, hoofdstukje 2, stap 5): uilen, dag, knoflook en slaap. Na elke keer is alles weer zoals het was.
## Na de tweede keer staat Noen naast het bord. En als de beer slaapt is het bord van het kind.

const TOT_HET_BED := ["begin", "wek", "boem", "uilen", "sjien", "lik", "ijsje", "thaa", "thoem_0", "thoem", "knoflook"]
const IN_BED := {"beerhut/deken": ["deken#overeind"], "beerhut/kussen": ["kussen#0"], "beerhut/ijsje": ["ijsje#gelikt"], "beerhut/bedbord": ["bedbord#licht"]}
const SLAAPT := {"beerhut/deken": ["deken#slaapt", true], "beerhut/kussen": ["kussen#0"], "beerhut/ijsje": ["ijsje#leeg"], "beerhut/bedbord": ["bedbord#licht"]}
const GEWOON := ["raampje#dicht", "knoflook", "sloffen", "niets", "niets"]

func _dingen(r: Regie) -> Array: return ["raampje", "knoflook", "sloffen", "zonlicht", "knoflook_bed"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"])

func _mag(r: Regie) -> bool: return is_instance_valid(r.vlak) and r.vlak is Puntwerk.Puntjesvlak and r.vlak._lichtjes.is_empty() and r._wacht["soort"] in ["schrijf", "vrij", "tik"] and not r.vlak.hangen.is_empty() or is_instance_valid(r.vlak) and r.vlak is Puntwerk.Puntjesvlak and r.vlak._zwever != null and r.vlak._lichtjes.is_empty()

func _zet(v: TekenVlak, boven: int, onder: int) -> void:
	var k := Schrijver.kader([v._punt])
	for i in boven:
		_pen_neer(v, Vector2(k.get_center().x + (i - 1) * 9.0, k.position.y - 2.2 * v._dik))
		_pen_op(v)
	for i in onder:
		_pen_neer(v, Vector2(k.get_center().x + (i - 0.5) * 9.0, k.end.y + 2.2 * v._dik))
		_pen_op(v)

func test_vier_woorden() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		_met_microfoon("goed")
		await _in(17, {"af": TOT_HET_BED, "plek": "beerhut", "thuis": Staat.BEGIN[18]["thuis"], "beelden": IN_BED, "dieren": {"beer": {"plek": "beerhut", "staplek": "beer_overeind", "plaat": "beer@overeind"}}}, maat)
		var r: Regie = h.regie
		for q: Array in [[0, 1, "beer_daar_zijn_ze_weer", "boem", "beer_overeind", 0, "raampje#uilen"], [0, 2, "beer_is_het_dag", "jawm", "beer_op", 0, "raampje#open"], [3, 0, "beer_nog_meer_knoflook", "thoem", "deur", 1, "knoflook#weg"]]:
			if not await _wacht(_mag.bind(r), "%s: het kind mag kiezen" % maat): break
			await _s(1.5)
			_zet(r.vlak, q[0], q[1])
			if await _wacht(func() -> bool: return r._spreekt == q[2], "%s: %s" % [maat, q[2]]):
				gelijk([r._opschriften["bed"].woord, r.reis.dieren["beer"]["staplek"], _dingen(r)[q[5]], r.bord], [q[3], q[4], q[6], null], "%s: %s gebeurt" % [maat, q[3]])
			await _wacht(func() -> bool: return is_instance_valid(r.bord), "het bord is er weer")
			gelijk([_dingen(r), r.reis.dieren["beer"]["staplek"], r.wereld.ding("deken")["naam"]], [GEWOON, "beer_overeind", "deken#overeind"], "en na %s is alles weer zoals het was" % q[3])
		if await _wacht(_mag.bind(r), "en nog eens"):
			waar(is_instance_valid(r.bordwerk()._erbij) and r.bordwerk()._erbij.visible and r.bordwerk()._erbij.letter == "noen", "Noen staat naast het bord")
			waar(r.vlak.wenk, "en er gloeit een zacht plekje")
			await _s(1.5)
			_zet(r.vlak, 1, 0)
		await _tot("klaar")
		gelijk(zinnen.count("kijk_eens_naar_noen"), 1, "Stip zegt een keer dat je naar Noen moet kijken")
		gelijk(zinnen.count("luister_naar_het_bed"), 1, "en een keer dat je moet luisteren")
		waar("nawm" in Staat.woorden(), "en dan staat er slaap")
		await _eind()

## Slaapt de beer, dan zegt Stip een keer dat het kind op het bord kan tikken; daarna glimt het lege bakje, en gaat het verhaal vanzelf verder.
func test_stip_wijst_op_het_bord() -> void:
	_met_microfoon("goed")
	await _in(17, {"af": TOT_HET_BED + ["bed", "slaap", "smelt"], "plek": "beerhut", "thuis": Staat.BEGIN[18]["thuis"], "beelden": SLAAPT, "dieren": {"beer": {"plek": "beerhut", "staplek": "beer_bed", "plaat": "beer@bed", "houding": "snurk"}}})
	var r: Regie = h.regie
	var keer := [0, ""]
	await _wacht(func() -> bool:
		if r._spreekt != keer[1] and r._spreekt == "hint_tik_op_het_bord": keer[0] += 1
		keer[1] = r._spreekt
		return r.is_af("bakje") or r._stap == "klaar", "het verhaal gaat vanzelf verder")
	gelijk(keer[0], 1, "Stip wijst er een keer op")
	await _tot("klaar")
	await _eind()

## Het lichtje van Noen meteen goed: dan heeft het kind de dag nog niet gezien, en dat geeft niet. Als de beer slaapt kiest het zelf, zo vaak als het wil, en slaapt hij daarna gewoon weer.
func test_het_bord_is_van_het_kind() -> void:
	_met_microfoon("goed")
	await _in(17, {"af": TOT_HET_BED + ["bed", "slaap", "smelt"], "plek": "beerhut", "thuis": Staat.BEGIN[18]["thuis"], "beelden": SLAAPT, "dieren": {"beer": {"plek": "beerhut", "staplek": "beer_bed", "plaat": "beer@bed", "houding": "snurk"}}})
	var r: Regie = h.regie
	for q: Array in [[0, 2, "jawm", "beer_op"], [0, 1, "boem", "beer_bed"], [3, 0, "thoem", "beer_overeind"], [1, 0, "nawm", "beer_bed"]]:
		if not await _wacht(func() -> bool: return r.wachten.wacht_nu and r._spreekt == "" and not is_instance_valid(r.bord), "het verhaal wacht"): break
		_tik(r.wereld.get_global_transform() * (r.wereld.vlakken()["ding:bedbord"] as Rect2).get_center())
		if not await _wacht(_mag.bind(r), "het kind mag kiezen voor %s" % q[2]): break
		await _s(1.0)
		_zet(r.vlak, q[0], q[1])
		if await _wacht(func() -> bool: return r._opschriften["bed"].woord == q[2] and not is_instance_valid(r.bord) and r.reis.dieren["beer"]["staplek"] == q[3], "%s gebeurt" % q[2]):
			await _wacht(func() -> bool: return r._opschriften["bed"].woord == "nawm" and r.reis.dieren["beer"]["plaat"] == "beer@bed", "en dan slaapt hij weer")
			gelijk(_dingen(r), GEWOON, "na %s hangt alles weer waar het hing" % q[2])
		waar(not r.is_af("bakje"), "en het bakje wacht zolang op het kind")
	await _tot("klaar")
	await _eind()
