# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 26: de zeepoort, van begin tot eind, met alles wat het verhaal daar vraagt (docs/VERHAAL-6.md, hoofdstukje 1), maar zonder de fijne kneepjes. Net als
## nep/hoofdstuk21.gd: loopt een kind hier doorheen, dan passen de borden, de letters, de plek en de stemmen in elkaar, en wie het echte schrijft ziet hier hoe een aanroep eruitziet. Wat er nog
## niet is slaat het over: een zin zonder tekst, een plaatje van licht, een spelstuk; en voor de plek staat er zolang iets anders (zeeplekken.gd).
##   gereedschap/spel/nepbouw.sh tmp/uit-nep26 26   &&   node gereedschap/spel/speel.mjs tmp/uit-nep26 --hoofdstuk 26
## Vier dingen die ook voor het echte gelden:
## - Op *bahr* wordt Baa voor Raa goud, en de diepe Haa schrijft het kind pas als die twee wakker zijn. De diepe Haa en Raa samen, terwijl Baa nog slaapt, mag niet (grof.txt).
## - De twee Haa's klinken na elkaar in de snuit (`naar`), maar het oor krijgt ze nooit vlak na elkaar gevraagd: alleen de diepe wordt nagezegd.
## - Op de pot past Djiem niet: die komt alleen kijken. Na de tweede keer *nachl* staat de diepe Haa naast het bordje.
## - Het zeil zijn twee woorden: r.schrijf_bord("nahnoe_hoenaa", ...), met zes letters in `wie`, en r.lees("nahnoe_hoenaa").

const Zeeplekken := preload("zeeplekken.gd")
const PLEK := "zeepoort"
const POORT := ["tik:zeepoort", "tik:poortbord"]                                  ## "Waar Stip op wijst": een tik op alles wat ze noemde telt
const HAAK := ["tik:haak", "tik:zeepoort"]
const POT := ["tik:honingpot", "tik:kar"]
const HAA := "haa_dik"
const LICHTE := "haa"
const BAA := "baa"
const RAA := "raa"
const ZEIL := "nahnoe_hoenaa"

var r: Regie
var _doet: GDScript                                          ## wat de plek zelf kan (plekken/zeepoort/zeepoort.gd); null = nog niet

static func vooruit() -> Array[Callable]:
	Zeeplekken.zet_klaar()
	return Reis.vooruit([PLEK], ["baba", "nabil", "rana"])

func speel(regie: Regie) -> void:
	r = regie
	Zeeplekken.zet_klaar()
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	var pad := "res://plekken/zeepoort/zeepoort.gd"
	if ResourceLoader.exists(pad): _doet = load(pad)
	r.plekken = {PLEK: _kade}
	if r.van_voren(): r.zet("baba", PLEK + "/baba")          # na de poort gaat hij naar huis: er staan hoogstens twee dieren naast jou en Stip, en straks komen Nabil en Rana
	r.sluit("steiger", "dicht_eerst_het_bord")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("wakker", PLEK, "vanzelf", _wakker).na("begin"),
		r.taak("haak", PLEK, HAAK, _haak, _hints(["hint_kijk_bij_baba", "hint_bij_de_haak_van_koper"])).na("wakker"),
		r.taak("haa", PLEK, "vanzelf", _haa).na("haak"),
		r.taak("schelpen", PLEK, "vanzelf", _schelpen).na("haa"),
		r.taak("poort", PLEK, POORT, _poort, _hints(["hint_het_bord_weet_het", "hint_tik_op_het_bord"])).na("schelpen").anders_vanzelf(),
		r.taak("palm", PLEK, "vanzelf", _palm).na("poort"),
		r.taak("honing", PLEK, POT, _honing, _hints(["hint_kijk_bij_nabil", "hint_bij_het_kleine_potje"])).na("palm"),
		r.taak("zeil", PLEK, "vanzelf", _zeil).na("honing"),
	])
	await r.slot("wie_klappert_daar_zo" if _kent("wie_klappert_daar_zo") else "")

# ------------------------------------------------------------------ hulpjes: wat er nog niet is

func _kent(zin: String) -> bool: return not Zinnen.van(zin).is_empty()
func _hints(ids: Array) -> Array: return ids.filter(_kent)
func _zeg(ids: Array) -> void: await r.zeg(ids.filter(_kent))
## De plek doet iets moois, als ze dat al kan.
func _laat(wat: String) -> void: if _doet != null and _doet.has_method(wat): await _doet.call(wat, r)

# ------------------------------------------------------------------ de plek

func _kade() -> void:
	if _doet != null: _doet.zet(r)
	if not r.is_af("poort"): r.opschrift("poort", "bahr", [0, 2] if r.is_af("wakker") else [])
	if r.is_af("palm"): r.opschrift("pot", "nahl" if r.is_af("honing") else "nachl", "alles")
	if r.is_af("zeil"): r.opschrift("zeil", ZEIL, "alles")
	if not r.is_af("wakker"): r.grapjes["poortbord"] = ["die_slapen_nog"]
	if not r.is_af("poort"): r.grapjes["zeepoort"] = ["dicht_eerst_het_bord"]
	if r.is_af("zeil"): r.grapjes["boot"] = r.lees_bord.bind(ZEIL)

# ------------------------------------------------------------------ 1 en 2: naar de toren, en wat er al is

func _begin() -> void:
	await _zeg(["weet_je_nog_hoe_de_stad_heet", "vuurtoren_de_lamp_is_nog_uit", "wij_gaan_naar_de_toren"])
	await r.groet("baba", "sabaahoe_l_chajr")
	await _zeg(["baba_ik_zwaai_wel"])

func _wakker() -> void:
	r.zoom("bord")
	await _zeg(["eerst_het_bord_twee_ken_je_al"])
	if await r.roepen(BAA) == "": return
	await r.wek_op("poort", [0])                             # eerst Baa: zie bovenaan
	if await r.roepen(RAA) == "": return
	await r.wek_op("poort", [2])
	await _zeg(["en_die_in_het_midden"])
	r.zoom("")
	await _laat("poetst")
	await _zeg(["baba_deze_haak_zit_vast", "hij_glimt_al_een_beetje"])

# ------------------------------------------------------------------ 3 en 4: de diepe Haa

func _haak() -> void:
	await r.verschijn(HAA, "haak")
	await _zeg(["dit_is_ook_een_haa"])
	await _keel(LICHTE, ["eerst_de_haa_van_de_hut"])
	await _keel(HAA, ["en_nu_de_diepe_haa", "je_keel_wordt_smal"])
	await _zeg(["adem_maar_op_de_haak", "roep_zijn_naam"])
	await r.nazeggen(HAA)
	r.snuit_weg()
	await _laat("ademt")

## Het plaatje van de keel, van opzij (snuit/keel_<letter>_*). Is het er nog niet, dan alleen de zinnen en de klank.
func _keel(letter: String, zinnen: Array) -> void:
	if Platen.heeft("spul", "snuit/keel_%s_rust" % letter): await r.snuit("keel_" + letter, {"tong": _hints(zinnen), "klank": "klank_" + letter})
	else:
		await _zeg(zinnen)
		await r.klank("klank_" + letter)

func _haa() -> void:
	await r.naar_het_vlak()
	if (await r.schrijf(HAA, "los", "gleuf", _hints(["een_streep_en_een_ronde_bocht"]))).is_empty(): return
	r.hoor("letter_" + HAA)
	await _zeg(["geen_lichtje_nodig", "haa_dik_is_thuis"])
	await r.meeroepen(HAA)
	await r.thuis(HAA)

func _schelpen() -> void:
	await _laat("schelpen")
	if r.has_method("schelpen"): await r.call("schelpen", {"zinnen": _hints(["schelpen_er_zit_een_klank_in", "twee_dezelfde_schelpen"])})      # kern/regie/schelpen.gd
	else: await _zeg(["schelpen_er_zit_een_klank_in"])

# ------------------------------------------------------------------ 5: de poort

func _poort() -> void:
	await r.fluister("bahr", "poortbord")
	if not await r.schrijf_bord("bahr", {"wie": ["er", "kind", "er"], "hulp": "gleuf"}): return
	if await r.lees("bahr", false) == "": return
	await _zeg(["bahr_dat_is_de_zee"])
	r.sluit_bord()
	r.wakker("poort")
	if r.gestopt: return
	r.af("poort")                                            # hier kan een kind ook stoppen
	r.grapjes.erase("poortbord")
	r.grapjes.erase("zeepoort")
	if _doet != null: await _doet.open(r)
	r.weg("baba")

# ------------------------------------------------------------------ 6 en 7: een palmboom, en honing

func _palm() -> void:
	r.weg("baba")                                            # ging het kind weg terwijl de poort openzwaaide, dan stond hij er nog
	r.zet("nabil", PLEK + "/nabil")
	await _laat("kar_komt")
	await _zeg(["nabil_ik_breng_eten"])
	r.opschrift("pot", "nachl", "alles")
	r.zoom("pot")
	r.toon_bord("nachl", ["goud", "goud", "goud"])
	await _zeg(["die_letters_ken_je_allemaal"])
	if await r.lees("nachl", false) == "": return
	await _zeg(["nachl_dat_zijn_palmbomen"])
	r.sluit_bord()
	r.zoom("")
	await _zeg(["nabil_eentje_meer_kon_niet", "hier_zit_honing_in"])

## In het echt pakt het kind het lichtje op en laat het los naast de letter (een spelstuk van v6-spelletjes). Tot dat er is schrijft het hier de letter: de diepe Haa, of weer Chaa.
func _honing() -> void:
	if _doet != null: _doet.zayn(r)
	await _zeg(["dat_lichtje_zit_los"])
	for keer in 4:
		var wie := await r.vul_het_gat("nahl", 1, {"ook": {"chaa": "nachl"}, "hulp": "pijlen"})
		if wie == "" or r.gestopt: return
		if wie == HAA: break
		await r.zeg_woord()
		await _laat("tweede_palm")
		await _zeg(["nabil_nog_eentje"] + (["kijk_eens_naar_de_diepe_haa"] if keer > 0 else []))
	if await r.lees("nahl", false) == "": return
	await _zeg(["nahl_dat_zijn_bijen"])
	r.sluit_bord()
	r.opschrift("pot", "nahl", "alles")
	await _laat("bijen")
	await _zeg(["nabil_bijen_passen_beter"])
	await r.krijg("honingpot", "honingpot")

# ------------------------------------------------------------------ 8 en 9: wij

func _zeil() -> void:
	await r.loop("nabil", "nabil_opzij")                     # anders staat hij voor Rana
	r.zet("rana", PLEK + "/rana")
	await _laat("doek_eraf")
	await _zeg(["rana_hier_een_zeil", "rana_ik_schreef_wie_er_vaart"])
	await _laat("hijst")
	if not await r.schrijf_bord(ZEIL, {"wie": ["er", "kind", "er", "er", "er", "er"], "hulp": "pijlen"}): return
	if await r.lees(ZEIL, false) == "": return
	await _zeg(["nahnoe_hoenaa_wij_zijn_hier"])
	r.sluit_bord()
	r.opschrift("zeil", ZEIL, "alles")
	await _zeg(["rana_ik_blijf_droog"])
	await _laat("schaduw")
