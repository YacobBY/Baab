# SPDX-License-Identifier: GPL-3.0-or-later
extends Torenproef
## De plek lampdeur (hoofdstukje 34 en 35): de laatste trap in het donker, en de koperen deur. Kloppen de punten met het beeld, telt een tik op precies dat wat Stip noemt, zie je in het donker waar je kunt tikken,
## zijn de bordjes te lezen, en staat er op de muur vol krijt nergens iets anders dan dat ene woord?
const TRAP := ["speler_trap", "maatje_trap", "baba_trap", "stip_pijl", "stip_lijn", "stip_lijnbord", "stip_treden"]
const DEUR := ["speler", "maatje", "baba", "wachter", "wachter_krijt", "wachter_deur", "stip_letter", "stip_lampdeur", "stip_lampbord", "stip_krijtmuur", "stip_haak_0", "stip_haak_1", "stip_haak_2", "stip_slak", "stip_rondraam"]
const GELUID := ["koper_bonk", "koper_open", "krijt", "krijt_brokkelt", "krijt_glimt", "lijn_glim", "lijn_loopt", "bord_schijnt", "hommel_ver", "bord_hangt", "haak_tik", "sfeer/lampdeur", "ruit_tikt", "slak_kijkt", "zwiep"]
const BIJ_DE_TRAP := {
	"de lijn op de muur": [[["lijn", "lijn#0"]], ["ding:lijn", "ding:lijnbord", "ding:pijl", "ding:treden"]],
	"het bord van de lijn": [[["lijnbord", "lijnbord"]], ["ding:lijnbord"]],
	"de pijl en zijn bordje": [[["pijl", "pijl"]], ["ding:pijl"]],
}
const BIJ_DE_DEUR := {
	"de deur en haar bord": [[["lampdeur", "lampdeur#dicht"], ["lampbord", "lampbord"]], ["ding:lampdeur", "ding:lampbord", "ding:slak"]],
	"het laatste haakje en het lege bordje": [[["haak_2", "haak_2#bord"]], ["ding:haak_2"]],
	"de haakjes": [[["haak_0", "haak_0#licht"], ["haak_1", "haak_1#licht"], ["haak_2", "haak_2#leeg"]], ["ding:haak_0", "ding:haak_1", "ding:haak_2"]],
	"Sabir": [[["slak", "slak"]], ["ding:slak"]],
	"de muur vol krijt": [[["krijtmuur", "krijtmuur"]], ["ding:krijtmuur"]],
	"het ronde raam": [[["rondraam", "rondraam#avond0"]], ["ding:rondraam", "ding:lampbord"]],
}
func _init() -> void: plek_id = "lampdeur"

func _hier(maat: Vector2i, beeld: String) -> Regie:
	return await regie(maat, 34, func(r: Regie) -> void: Lampdeur.zet(r, beeld), {"staplek": "speler_trap"} if beeld == "trap" else {})
func _nu(r: Regie, id: String) -> String: return r.wereld.ding(id)["naam"]

func test_alles_is_er() -> void:
	var p := Platen.plek(plek_id)
	for s: String in TRAP + DEUR: waar(p["staan"].has(s), "staplek " + s)
	for k: String in ["lijn", "pijlomhoog", "goudenpuntje"]: waar(Platen.heeft("licht", k), "plaatje van licht " + k)
	for g: String in GELUID: waar(ResourceLoader.exists("res://geluid/%s.ogg" % g), "geluid " + g)
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"]), ["trapgat"], "terug de trap af; door de deur brengt het verhaal je")

func test_tikken_bij_de_trap() -> void:
	for maat in MATEN:
		var r := await _hier(maat, "trap")
		ruim_genoeg(r.wereld, maat, ["lijn", "lijnbord", "pijl", "treden"])
		for id: String in ["lampdeur", "slak", "haak_0", "krijtmuur"]: waar(not r.wereld.vlakken().has("ding:" + id), id + " is hier niet")
		var alleen := BIJ_DE_TRAP.duplicate()
		if maat.x >= 480: alleen.erase("de lijn op de muur")      # die loopt boven uit beeld: dat moet
		await tik_overal(r.wereld, maat, alleen)
		r.stop()
		ruim_op()

func test_tikken_bij_de_deur() -> void:
	for maat in MATEN:
		var r := await _hier(maat, "deur")
		ruim_genoeg(r.wereld, maat, ["lampdeur", "lampbord", "rondraam", "krijtmuur", "slak", "haak_0", "haak_1", "haak_2"])
		for id: String in ["lijn", "pijl", "treden"]: waar(not r.wereld.vlakken().has("ding:" + id), id + " is hier niet")
		await tik_overal(r.wereld, maat, BIJ_DE_DEUR)
		r.stop()
		ruim_op()

func test_staplekken() -> void:
	var r := await _hier(MATEN[0], "deur")
	var b: Dictionary = punten()["borden"]
	await staan_vrij(r.wereld, DEUR.filter(func(s: String) -> bool: return not s.begins_with("wachter")), [om(b["lamp"]), om(b["haak_0"]), om(b["haak_1"]), om(b["haak_2"]), vier(punten()["slak"]["vak"])])
	Lampdeur.toon(r, "trap")
	await staan_vrij(r.wereld, TRAP, [om(b["lijn"]), om(b["pijl"])])
	r.stop()
	ruim_op()

func test_de_borden() -> void:
	bord_klopt("lamp", "lampbord", ["lampbord", "lampbord#licht", "lampbord#schijnt0", "lampbord#schijnt1"], ["daw"], 20)
	for q: Array in [[0, "arnab"], [1, "qitt"], [2, "noeqta"]]: bord_klopt("haak_%d" % q[0], "haak_%d" % q[0], ["haak_%d#bord" % q[0], "haak_%d#licht" % q[0]], [q[1]], 18)
	bord_klopt("lijn", "lijnbord", ["lijnbord", "lijnbord#licht"], ["chatt"], 20)
	bord_klopt("pijl", "pijl", ["pijl", "pijl#licht"], ["ilaa"], 20)

func test_de_letter_past() -> void:
	letter_past("saad", "slak", "slak", "slak")
	letter_past("daad", "slak_daad", "slak", "slak")

## In het donker zie je nog wat je kunt aantikken: het bord, de pijl en de onderste treden zijn lichter dan het donkerste, en met Zafir erbij is het bord helemaal licht.
func test_in_het_donker() -> void:
	var r := await _hier(MATEN[0], "trap")
	var l := Torenlicht.hier(r.wereld)
	waar(l != null and l.visible and l.hoe == 1.0 and l.z_index < 3000, "het is donker, en de letters liggen erboven")
	waar(minf(minf(Torenlicht.DONKER.r, Torenlicht.DONKER.g), Torenlicht.DONKER.b) >= 0.3, "maar nergens zwart")
	for naam: String in ["hand", "voet", "bord", "pijl"]: waar(l.lampen.has(naam) and l.lampen[naam][3] >= 0.25, naam + " krijgt een beetje licht")
	var z := await Lampdeur.zafir(r)
	waar(z != null and z.licht and l.lampen["bord"][3] == 1.0 and _nu(r, "lijnbord") == "lijnbord#licht", "Zafir licht bij")
	await Lampdeur.lijn_brandt(r)
	Lampdeur.pijl_gloeit(r)
	gelijk([_nu(r, "lijn"), _nu(r, "pijl")], ["lijn#4", "pijl#licht"], "de streep loopt naar boven, en de pijl gloeit")
	waar(l.lampen.size() <= Torenlicht.MEEST - 4, "er blijft licht over voor wie er staat: %d" % l.lampen.size())
	await Lampdeur.naar_boven(r)
	gelijk([Lampdeur.waar(r), r.wereld.ding("lampdeur")["s"].visible, r.wereld.ding("laatstetrap")["s"].visible], ["deur", true, false], "boven")
	waar(Torenlicht.hier(r.wereld).hoe < 0.5 and Krijtmuur.hier(r).visible, "daar is het avond, met een muur vol krijt")
	r.stop()
	ruim_op()

## Op de muur staat overal hetzelfde woord: van elkaar los, helemaal op het gladde stuk, soms met een lichtje en soms zonder.
func test_de_muur_vol_krijt() -> void:
	var r := await _hier(MATEN[0], "deur")
	var m := Krijtmuur.hier(r)
	waar(m.woorden.size() >= 16, "een hele muur: %d" % m.woorden.size())
	var met := m.woorden.filter(func(q: Array) -> bool: return q[1]).size()
	waar(met >= 5 and m.woorden.size() - met >= 5, "met en zonder, door elkaar: %d met" % met)
	for i in m.woorden.size():
		waar(Rect2(3, 90, 88, 156).encloses(m.vlak(i)), "woord %d staat op de gladde muur: %s" % [i, m.vlak(i)])
		for j in i: waar(not m.vlak(i).grow_individual(1, 0, 1, 0).intersects(m.vlak(j)), "woord %d en %d raken elkaar niet" % [i, j])
	await Lampdeur.rijen(r)
	gelijk(m.licht, "", "de rijen zijn weer gewoon")
	await Lampdeur.brokkelt(r)
	r.stop()
	ruim_op()

## 34 en 35: de haakjes, het bord dat schijnt, en de deur. Weggaan en terugkomen verandert er niets aan.
func test_haakjes_en_de_deur() -> void:
	var r := await _hier(MATEN[0], "deur")
	Lampdeur.hang_op(r, 0, "arnab")
	Lampdeur.hang_op(r, 1, "qitt")
	Lampdeur.hang_op(r, 2)
	gelijk([_nu(r, "haak_0"), _nu(r, "haak_1"), _nu(r, "haak_2")], ["haak_0#licht", "haak_1#licht", "haak_2#bord"], "twee bordjes, en een leeg")
	Lampdeur.haal_af(r, 2)
	gelijk(_nu(r, "haak_2"), "haak_2#leeg", "zij hangt het om haar hals")
	await Lampdeur.kijk_uit(r)
	await Lampdeur.schijnt(r)
	await Lampdeur.deur_open(r)
	Lampdeur.lamp_aan(r)
	await r.reis.ga(plek_id)
	gelijk([_nu(r, "haak_0"), _nu(r, "lampdeur"), _nu(r, "lampbord").left(16)], ["haak_0#licht", "lampdeur#openlicht", "lampbord#schijnt"], "en dat blijft zo")
	r.stop()
	ruim_op()

func test_in_beeld() -> void:
	for maat in MATEN:
		var r := await _hier(maat, "deur")
		for s: String in DEUR + TRAP:
			var p: Vector2 = r.wereld.staplek(s)
			waar(r.wereld.op_scherm(Platen.op_plek(r.wereld.plek, p.x, p.y)).y < r.wereld._vrij_tot, "%s staat boven de balk op %s" % [s, maat])
		van_dichtbij_klopt(r.wereld, maat, [["deur", Rect2(90, 112, 94, 142)], ["lampbord", Rect2(98, 112, 78, 39)], ["raam", Rect2(118, 77, 38, 35)], ["muur", Rect2(4, 92, 86, 138)], ["haken", Rect2(200, 84, 66, 146)], ["haak_2", Rect2(200, 182, 66, 50)], ["slak", Rect2(134, 184, 56, 40)], ["lijn", Rect2(178, 100, 80, 60)], ["pijl", Rect2(217, 164, 50, 74)]])
		r.stop()
		ruim_op()

func test_grapjes() -> void:
	var r := await _hier(MATEN[0], "deur")
	await grapjes_kloppen(r.wereld, ["lampdeur", "lampbord", "rondraam", "krijtmuur", "slak", "haak_0"])
	Lampdeur.toon(r, "trap")
	await grapjes_kloppen(r.wereld, ["lijn", "lijnbord", "pijl", "treden"])
	r.stop()
	ruim_op()

func test_erboven() -> void: boven_past()
