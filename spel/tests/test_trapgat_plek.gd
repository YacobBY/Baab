# SPDX-License-Identifier: GPL-3.0-or-later
extends Torenproef
## De plek trapgat (hoofdstukje 31 tot en met 33): twee verdiepingen in een tekening. Kloppen de punten met het beeld, telt een tik op precies dat wat Stip noemt, is het overal helemaal in beeld, en blijft op elke
## verdieping staan wat er stond? (test_trapgat.gd is van het spelletje dat terugpraat.)
const STAAT := ["speler", "maatje", "baba", "baba_achter", "baba_luik", "baba_zomer", "baba_plas", "stip_slak", "stip_zomerdeur", "stip_zomerbord", "stip_trapgat", "stip_raam", "stip_raambord", "stip_trommel", "stip_luikje", "stip_luikbord", "stip_plas", "stip_glas", "stip_plank", "stip_trapop", "stip_trapaf"]
const GELUID := ["tik_glas", "tok_groot", "slak_kijkt", "ruit_tikt", "plets", "raam_klappert", "raam_klap", "golf_raam", "warm_puf", "warm_zoemt", "gat_galm", "plank_rijdt", "sfeer/trapgat", "sfeer/trapgat_regen", "zand_schuift_1", "deur_schuur", "veeg_1", "luikje_open", "luikje_dicht", "haak_tik", "stap_steen_1"]
## "Waar Stip op wijst" in VERHAAL-7.md: wat ze noemt, de platen die daarbij horen, en welke tik telt.
const ONDER := {
	"de slak, met zijn stukje richel": [[["slak", "slak"]], ["ding:slak"]],
	"de deur van de zomer en haar bord": [[["zomerdeur", "zomerdeur#dicht"], ["zomerbord", "zomerbord"]], ["ding:zomerdeur", "ding:zomerbord"]],
}
const HALF := {
	"het spoor op het raam": [[["raamlijst", "raamlijst#openspoor"]], ["ding:raam", "ding:raambord"]],
	"het raam en zijn bord": [[["raam", "raam#regen0"], ["raambord", "raambord"]], ["ding:raam", "ding:raambord"]],
	"de trommel, zijn stok, het krukje en de druppel": [[["trommel", "trommel#drup0"], ["trommel", "trommel#drup3"], ["trommelbord", "trommelbord"]], ["ding:trommel", "ding:trommelbord"]],
	"het luikje en zijn bord": [[["luikje", "luikje#dicht0"], ["luikbord", "luikbord"]], ["ding:luikje", "ding:luikbord"]],
	"Sabir": [[["slak", "slak"]], ["ding:slak", "ding:glas"]],      # het glas staat ook op de richel
}
func _init() -> void: plek_id = "trapgat"

func _hier(maat: Vector2i, hoog: String) -> Regie: return await regie(maat, 31 if hoog == "onder" else 32, func(r: Regie) -> void: Torentrap.zet(r, hoog))
func _nu(r: Regie, id: String) -> String: return r.wereld.ding(id)["naam"]

func test_alles_is_er() -> void:
	var p := Platen.plek(plek_id)
	for s: String in STAAT: waar(p["staan"].has(s), "staplek " + s)
	for k: String in ["gat", "slak", "zomer", "zomerbord", "raam", "raambord", "trommel", "luik"]: waar(punten()["zoom"].has(k), "zoom op " + k)
	for k: String in ["regenwolk", "kat"]: waar(Platen.heeft("licht", k), "plaatje van licht " + k)
	for g: String in GELUID: waar(ResourceLoader.exists("res://geluid/%s.ogg" % g), "geluid " + g)
	gelijk(p["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"]), ["wachterskamer", "lampdeur", "rots"], "omhoog en omlaag")

func test_tikken_onderin() -> void:
	for maat in MATEN:
		var r := await _hier(maat, "onder")
		ruim_genoeg(r.wereld, maat, ["trapgat", "slak", "raam", "zomerdeur", "zomerbord", "trapop", "trapaf"])
		for id: String in ["trommel", "luikje", "raambord", "plas"]: waar(not r.wereld.vlakken().has("ding:" + id), id + " is hier niet")
		await tik_overal(r.wereld, maat, ONDER)
		r.stop()
		ruim_op()

func test_tikken_halverwege() -> void:
	for maat in MATEN:
		var r := await _hier(maat, "half")
		ruim_genoeg(r.wereld, maat, ["trapgat", "slak", "raam", "raambord", "trommel", "trommelbord", "glas", "luikje", "luikbord", "plank", "plas", "trapop", "trapaf"])
		for id: String in ["zomerdeur", "zomerbord"]: waar(not r.wereld.vlakken().has("ding:" + id), id + " is hier niet")
		await tik_overal(r.wereld, maat, HALF)
		r.stop()
		ruim_op()

func test_staplekken() -> void:
	var r := await _hier(MATEN[0], "half")
	var b: Dictionary = punten()["borden"]
	await staan_vrij(r.wereld, STAAT.filter(func(s: String) -> bool: return s.begins_with("stip_") or s in ["speler", "maatje", "baba"]), [om(b["raam"]), om(b["luik"]), om(b["trommel"]), om(b["zomer"]), vier(punten()["slak"]["vak"]), Rect2(112, 180, 52, 48)])
	for naam: String in ["stip_raam", "maatje", "speler"]: waar(await r.wereld.loop("speler", naam), naam + " is te belopen")
	r.stop()
	ruim_op()

func test_de_borden() -> void:
	bord_klopt("zomer", "zomerbord", ["zomerbord", "zomerbord#licht"], ["sajf", "dajf"], 20)
	bord_klopt("raam", "raambord", ["raambord", "raambord#licht"], ["matar"], 20)
	bord_klopt("luik", "luikbord", ["luikbord", "luikbord#licht"], ["qitt"], 20)
	bord_klopt("trommel", "trommelbord", ["trommelbord", "trommelbord#licht"], ["tabl"])
	bord_klopt("sabir", "sabirbord", ["sabirbord"], ["saabir"])

func test_de_letters_passen() -> void:
	letter_past("saad", "slak", "slak", "slak")
	letter_past("taa_dik", "trommel", "trommel", "trommel#stil")
	for q: Array in [["slak", Vector2i(118, 168)], ["trommel", Vector2i(137, 228)]]:      # hetzelfde vak als in het vel van het dier
		var l: Array = JSON.parse_string(FileAccess.get_file_as_string("res://beeld/dieren/%s.json" % q[0]))["rollen"][q[0]]["letter"]
		waar(vier(punten()[q[0]]["vak"]).position.distance_to(Vector2(q[1]) + Vector2(l[0], l[1])) < 0.2, "het vak van %s komt uit zijn eigen vel" % q[0])

func test_in_beeld() -> void:
	for maat in MATEN:
		var r := await _hier(maat, "half")
		for s: String in ["speler", "maatje", "baba", "baba_luik", "stip_gat"]:
			var p: Vector2 = r.wereld.staplek(s)
			waar(r.wereld.op_scherm(Platen.op_plek(r.wereld.plek, p.x, p.y)).y + 4.0 * maat.x / 270.0 < r.wereld._vrij_tot, "%s staat boven de balk op %s" % [s, maat])
		van_dichtbij_klopt(r.wereld, maat, [["gat", Rect2(82, 62, 106, 46)], ["slak", Rect2(90, 149, 56, 38)], ["zomer", Rect2(4, 138, 82, 112)], ["zomerbord", Rect2(9, 100, 72, 35)], ["raam", Rect2(182, 134, 74, 90)], ["raambord", Rect2(181, 89, 76, 41)], ["trommel", Rect2(110, 180, 56, 86)], ["luik", Rect2(10, 142, 68, 106)]])
		r.stop()
		ruim_op()

func test_grapjes() -> void:
	for hoog: String in ["onder", "half"]:
		var r := await _hier(MATEN[0], hoog)
		await grapjes_kloppen(r.wereld, ["trapgat", "slak", "raam", "trapop", "trapaf"] + (["zomerdeur", "zomerbord"] if hoog == "onder" else ["raambord", "trommel", "trommelbord", "glas", "luikje", "luikbord", "plank", "plas"]))
		r.stop()
		ruim_op()

## 31: de deur van de zomer, en een bordje naast Sabir.
func test_de_zomer() -> void:
	var r := await _hier(MATEN[0], "onder")
	await Torentrap.zomer_open(r)
	Torentrap.sabirbord(r)
	gelijk([_nu(r, "zomerdeur"), _nu(r, "sabirbord")], ["zomerdeur#open", "sabirbord"], "open, en een bordje")
	r.stop()
	ruim_op()

## 32: alles van het raam, de trommel en het luikje; dan een keer naar beneden en weer terug: het staat er nog net zo bij.
func test_het_lek_en_heen_en_weer() -> void:
	var r := await _hier(MATEN[0], "half")
	waar(_nu(r, "raam").begins_with("raam#regen") and _nu(r, "raamlijst") == "raamlijst#openspoor" and r.wereld.ding("regent")["s"].visible, "het regent, en het raam staat open")
	await Torentrap.golf(r)
	await Torentrap.spoor_weg(r)
	gelijk(_nu(r, "raamlijst"), "raamlijst#open", "het spoor is weg")
	Torentrap.spoor(r)
	await Torentrap.klappert(r)
	gelijk(_nu(r, "raamlijst"), "raamlijst#openspoor", "en het klappert, en waait weer open")
	await Torentrap.tik(r)
	await Torentrap.tok(r)
	gelijk([_nu(r, "glas"), _nu(r, "trommel").get_slice("#", 0)], ["glas", "trommel"], "tik en tok zijn klaar")
	await Torentrap.loop(r, "onder")
	gelijk([Torentrap.waar(r), r.wereld.ding("zomerdeur")["s"].visible, r.wereld.ding("trommel")["s"].visible], ["onder", true, false], "een draai naar beneden")
	await Torentrap.loop(r, "half")
	gelijk([_nu(r, "raamlijst"), r.wereld.ding("trommel")["s"].visible], ["raamlijst#openspoor", true], "en weer terug")
	await Torentrap.raam_dicht(r)
	waar(not r.wereld.ding("regent")["s"].visible and _nu(r, "trommel") == "trommel#stil", "dicht, en het is stil")
	await Torentrap.klappert(r)
	gelijk(_nu(r, "raamlijst"), "raamlijst#dicht", "een dicht raam klappert niet")
	await Torentrap.luik_open(r)
	Torentrap.bord_mee(r)
	await Torentrap.zon(r)
	Torentrap.zonder_trommel(r)
	await Torentrap.loop(r, "onder")
	await Torentrap.loop(r, "half")
	gelijk([_nu(r, "raamlijst"), _nu(r, "raam"), _nu(r, "luikbord"), _nu(r, "zonstreep"), _nu(r, "trommel"), r.wereld.ding("regent")["s"].visible], ["raamlijst#dicht", "raam#zon", "luikbord#weg", "zonstreep", "niets", false], "en dat blijft zo")
	waar(_nu(r, "luikje").begins_with("luikje#open"), "het luikje staat nog open")
	r.stop()
	ruim_op()

## De mand komt achter de lijst en het glas langs, en voor wat je buiten ziet.
func test_de_mand_achter_het_raam() -> void:
	var r := await _hier(MATEN[0], "half")
	var vak: Rect2 = r.wereld.vlak_van("raam")
	r.wereld.toon_ding("raam", true)
	r.mand_voorbij("raam", {"blijft": true})
	await beelden(4)
	var mand: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Control and (n as Control).clip_contents)
	gelijk(mand.size(), 1, "er hangt een mand")
	if not mand.is_empty(): waar(mand[0].z_index > r.wereld.ding("raam")["s"].z_index and mand[0].z_index < r.wereld.ding("raamlijst")["s"].z_index, "tussen buiten en de lijst")
	waar(vak.size.x >= 60 and vak.size.y >= 60, "en hij past erdoor: %s" % vak)
	r.stop()
	ruim_op()

func test_erboven() -> void: boven_past()
