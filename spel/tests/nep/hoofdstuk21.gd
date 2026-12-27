# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 21: voor de bakker, van begin tot eind, met alles wat het verhaal daar vraagt (docs/VERHAAL-5.md, hoofdstukje 1), maar zonder de fijne kneepjes. Net als
## nep/hoofdstuk16.gd: loopt een kind hier doorheen, dan passen de borden, de letters, de plek en de stemmen in elkaar, en wie het echte schrijft ziet hier hoe een aanroep eruitziet. Wat er nog
## niet is slaat het over: een zin zonder tekst, een beeld, een plaatje van licht; en voor de plek en de streken van Chaa staat er zolang iets anders (bakkerplekken.gd).
##   gereedschap/spel/nepbouw.sh tmp/uit-nep21 21   &&   node gereedschap/spel/speel.mjs tmp/uit-nep21 --hoofdstuk 21
## Drie dingen die ook voor het echte gelden:
## - Op het bord van de bakker wordt Chaa voor Zaaj goud. Baa en Zaaj samen, terwijl Chaa nog slaapt, is een grof woord: als Zaaj geroepen is blijft zijn lichtje dus zweven, en wordt hij niet gewekt.
## - Het bord zegt eerst *hibr* (`r.klank("woord_hibr")`): dat bord is dof, en alleen Baa kan er wakker op worden. De plank wisselt pas van *hibr* naar *choebz* als Baa en Zaaj geroepen zijn.
## - De groet van de bakker aan het eind zegt *chajr* nog eens: na `r.lees("chajr")`, en dan gloeit het vlaggetje.

const Bakkerplekken := preload("bakkerplekken.gd")
const PLEK := "bakker"
const LUIK := ["tik:luik", "tik:toonbank"]                                         ## "Waar Stip op wijst": een tik op alles wat ze noemde telt
const BORD := ["tik:bakkerbord", "tik:toonbank"]
const CHAA := "chaa"
const BAA := "baa"
const ZAAJ := "zaaj"

var r: Regie
var _wie := "bakker"                                         ## zolang ze niet getekend is staat de wasbeer er
var _doet: GDScript                                          ## wat de plek zelf kan (plekken/bakker/bakker.gd); null = nog niet

static func vooruit() -> Array[Callable]:
	Bakkerplekken.zet_klaar()
	var uit := Reis.vooruit([PLEK], ["bakker" if Platen.heeft("dieren", "bakker/rust/0") else "wasbeer", "nabil"])
	uit.append_array(load("res://kern/regie/puntwerk.gd").klaar(["chajr", "1", "choebz"]))
	return uit

func speel(regie: Regie) -> void:
	r = regie
	Bakkerplekken.zet_klaar()
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	var pad := "res://plekken/bakker/bakker.gd"
	if ResourceLoader.exists(pad): _doet = load(pad)
	if not Platen.heeft("dieren", "bakker/rust/0"): _wie = "wasbeer"
	r.plekken = {PLEK: _pleintje}
	if r.van_voren(): r.zet("nabil", PLEK + "/nabil")
	r.sluit("brug", "nog_niet_klaar")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("inkt", PLEK, LUIK, _inkt, _hints(["hint_kijk_bij_het_luik"])).na("begin").anders_vanzelf(),
		r.taak("wakker", PLEK, "vanzelf", _wakker).na("inkt"),
		r.taak("slaapt", PLEK, ["dier:" + _wie, "tik:luik", "tik:toonbank"], _slaapt, _hints(["hint_kijk_bij_het_luik", "hint_de_bakker_die_slaapt"])).na("wakker"),
		r.taak("chaa", PLEK, "vanzelf", _chaa).na("slaapt"),
		r.taak("brood", PLEK, BORD, _brood, _hints(["hint_het_bord_weet_het", "hint_tik_op_het_bord"])).na("chaa"),
		r.taak("vlaggetje", PLEK, "tik:brood", _vlaggetje, _hints(["hint_in_je_boekje", "hint_letters_met_lichtjes_onder"])).na("brood").anders_vanzelf(),
		r.taak("mand", PLEK, LUIK, _mand).na("vlaggetje").anders_vanzelf(),
	])
	await r.slot("wij_gaan_de_bel_luiden" if _kent("wij_gaan_de_bel_luiden") else "")

# ------------------------------------------------------------------ hulpjes: wat er nog niet is

func _kent(zin: String) -> bool: return not Zinnen.van(zin).is_empty()
func _hints(ids: Array) -> Array: return ids.filter(_kent)
func _zeg(ids: Array) -> void: await r.zeg(ids.filter(_kent))
func _beeld(ding: String, naam: String, lus := false) -> void: if [naam, naam + "0"].any(func(n: String) -> bool: return Platen.heeft_ding(PLEK, n)): r.beeld(ding, naam, lus)
## De plek doet iets moois, als ze dat al kan.
func _laat(wat: String) -> void: if _doet != null and _doet.has_method(wat): await _doet.call(wat, r)

# ------------------------------------------------------------------ de plek

func _pleintje() -> void:
	Bakkersluik.licht(r)                                     # hoe laat het is ziet hij aan wat er al gebeurd is
	if r.is_af("brood"): r.opschrift("haak", "choebz", "alles")
	elif r.is_af("wakker"): r.opschrift("bakker", "choebz", [1])      # voor die tijd staat het bord er nog niet
	if r.is_af("vlaggetje"): r.opschrift("vlaggetje", "chajr", "alles")
	r.grapjes = {"bakkerbord": ["die_slapen_nog"], "schoorsteen": Bakkersluik.ring.bind(r)}
	if r.is_af("brood"): r.grapjes["haak"] = r.lees_bord.bind("choebz")
	if r.is_af("vlaggetje"): r.grapjes["brood"] = r.lees_bord.bind("chajr")
	if not r.is_af("brood"): r.grapjes["deur"] = ["dicht_eerst_het_bord"]
	if not r.is_af("brood") and _kent("hier_hoort_een_bord"): r.grapjes["haak"] = ["hier_hoort_een_bord"]

# ------------------------------------------------------------------ 1 en 2: het ruikt naar verf, en wat er al is

func _begin() -> void:
	await _zeg(["ruik_jij_dat_ook", "het_ruikt_naar_verf", "nabil_ik_ben_de_eerste"])

func _inkt() -> void:
	await _laat("open")
	r.zet(_wie, PLEK + "/bakker")
	await r.groet(_wie, "sabaahoe_l_chajr")
	await _zeg(["bakker_vers_brood"])
	await _laat("zwart")
	await _laat("hap")
	Bakkersluik.vinger(r)
	await _zeg(["nabil_dit_schrijft"])

func _wakker() -> void:
	await _laat("zet_bord")
	r.opschrift("bakker", "hibr")
	r.zoom("bakkerbord")
	await _zeg(["bakker_ik_bak_wat_er_staat"])
	await r.klank("woord_hibr")                              # het bord zegt het zelf: het kind leest dit nog niet
	await _zeg(["hibr_dat_is_inkt", "bakker_legde_het_binnen", "lichtjes_konden_het_niet_vinden", "een_ken_je_roep_hem"])
	if await r.roepen(BAA) == "": return
	await r.wek_op("bakker", [1])
	await _zeg(["wie_hoort_bij_zayn"])
	if await r.roepen(ZAAJ) == "": return
	await _laat("lichtje_zweeft")                            # hij wordt niet goud: zijn lichtje blijft boven het bord hangen
	r.zoom("")

# ------------------------------------------------------------------ 3: Chaa

func _slaapt() -> void:
	var slaapt := _wie == "bakker" and Platen.heeft("dieren", "bakker@slaap/bol/0")
	if slaapt: r.zet("bakker", PLEK + "/bakker_slaapt", {"plaat": "bakker@slaap"})
	await Bakkersluik.plop(r, func() -> void: if slaapt and r.op_plek(): r.wereld.dier("bakker").houding = "bol")
	await _zeg(["bakker_ach", "er_ligt_iets_op_haar_kop"])
	await r.verschijn(CHAA, "gans")
	await _zeg(["hij_heet_chaa", "hij_zegt_ch"])
	await r.klank("klank_chaa")
	if Platen.heeft("spul", "snuit/ch_rust"): await r.snuit("ch", {"tong": _hints(["achter_in_je_keel"]), "klank": "klank_chaa"})
	else: await _zeg(["achter_in_je_keel"])
	await _zeg(["roep_zijn_naam"])
	await r.nazeggen(CHAA)
	r.snuit_weg()

func _chaa() -> void:
	await r.naar_het_vlak()
	if (await r.schrijf(CHAA, "los", "gleuf", _hints(["eerst_zijn_kop_dan_zijn_buik"]), _hints(["en_zijn_lichtje", "lichtje_een_boven"]))).is_empty(): return
	if ResourceLoader.exists("res://geluid/letter_chaa.ogg"): r.hoor("letter_chaa")
	await _zeg(["stip", "chaa_is_thuis"])
	await r.meeroepen(CHAA)
	await r.thuis(CHAA)
	r.zet(_wie, PLEK + "/bakker", {"plaat": _wie})                  # ze schrikt wakker: weer van voren
	r.opschrift("bakker", "choebz", [1])
	await _zeg(["nu_het_bord_het_fluistert"])

# ------------------------------------------------------------------ 4: het bord

func _brood() -> void:
	await r.fluister("choebz", "bakkerbord")
	if not await r.schrijf_bord("choebz", {"wie": ["kind", "er", "kind"], "hulp": ["gleuf", "pijlen", "pijlen"], "zinnen": [_hints(["zijn_buik_blijft_lichtje_gaat_mee"])]}): return
	if await r.lees("choebz", false) == "": return
	await _zeg(["choebz_dat_is_brood"])
	r.sluit_bord()
	Bakkersluik.lichtje_weg(r)
	await _laat("hang_op")
	r.grapjes["haak"] = r.lees_bord.bind("choebz")
	if r.gestopt: return
	r.af("brood")                                            # hier kan een kind ook stoppen
	r.grapjes.erase("deur")
	await _laat("deur_open")
	await _laat("nieuw_brood")
	await _zeg(["nabil_eerst_lezen_dan_happen", "bakker_er_hoort_een_vlaggetje_in"])

# ------------------------------------------------------------------ 5 en 6: het vlaggetje

## Het tandje heeft al een lichtje dat vastzit, en er zweeft er nog een: onder het tandje wordt het Jaa (*chajr*), boven de laatste letter Zaaj (*choebz*).
func _vlaggetje() -> void:
	Bakkersluik.prik(r)
	r.opschrift("vlaggetje", "chajr", [0])
	if await r.kies_puntjes("chajr", 1, {"vast": 1, "elders": {2: {"zaaj": "choebz"}}, "helpt": "jaa", "zinnen": _hints(["waar_hoort_dit_lichtje"]), "zeg": _brood_op_een_brood}) == "": return
	if await r.lees("chajr", false) == "": return
	await _zeg(["chajr_dat_is_goed", "dat_zit_ook_in_goedemorgen"])
	r.sluit_bord()
	r.wakker("vlaggetje")
	r.grapjes["brood"] = r.lees_bord.bind("chajr")
	await r.groet(_wie, "sabaahoe_l_chajr")
	await _zeg(["nabil_dan_is_het_goed"])
	Bakkersluik.hap_goed(r)
	await r.groet("nabil", "ladhiedh")
	await _zeg(["lekker_zegt_hij"])

func _brood_op_een_brood(_wie: String, keer: int) -> void:
	if keer == 1: await _zeg(["bakker_brood_op_een_brood"])
	elif keer == 2: await _zeg(["kijk_eens_naar_jaa"])       # die staat er dan net naast (`helpt`)
	else: await r.pauze(0.6)

# ------------------------------------------------------------------ 7: niemand is wakker

func _mand() -> void:
	await _laat("dag")
	await _zeg(["bakker_zoveel_brood", "bakker_vroeger_luidde_de_bel", "bakker_ik_hoor_hem_niet_meer"])
	await r.krijg("broodmand", "mand")
