# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 31: de torendeur en het trapgat, van begin tot eind, met alles wat het verhaal daar vraagt (docs/VERHAAL-7.md, hoofdstukje 1), maar zonder de fijne kneepjes. Net als
## nep/hoofdstuk26.gd: loopt een kind hier doorheen, dan passen de borden, de letters, de plekken en de stemmen in elkaar, en wie het echte schrijft ziet hier hoe een aanroep eruitziet. Wat er nog
## niet is slaat het over: een zin zonder tekst, een plaatje van licht, een spelstuk; en voor de twee plekken staat er zolang iets anders (rotsplekken.gd).
##   gereedschap/spel/nepbouw.sh tmp/uit-nep31 31   &&   node gereedschap/spel/speel.mjs tmp/uit-nep31 --hoofdstuk 31
## Vijf dingen die ook voor het echte gelden:
## - De torendeur heeft geen hokjes: r.toon_bord("boerdj", ...), dan r.bord.zonder_hokjes(), dan r.lees("boerdj", false). Vraagt het kind om hulp, dan hangen ze er vanzelf weer.
## - Dun en dik klinken vlak na elkaar, maar het oor krijgt ze nooit vlak na elkaar gevraagd: eerst roept het kind *sien*, en pas een halve minuut later, na de snuiten, zegt het *saad* na.
##   Zegt het in stap 5 meteen *saad*, dan telt dat ook: `ook` bij r.roepen.
## - Er zijn hoogstens twee dieren naast jou en Stip: Baba blijft in de boot als de wachter en Nabil bij de deur staan.
## - Het lampje komt in de tas voor het kind naar binnen gaat (hoofdstukje 32 begint ermee), en er gaat pas een ruitje aan als Saad thuis is.
## - Op *sajf* staat geen volgorde: onderweg kan er niets naars staan. Een lichtje boven Saad is Daad, van later: "Jij hebt haast!"

const Rotsplekken := preload("rotsplekken.gd")
const ROTS := "rots"
const GAT := "trapgat"
const DEUR := ["tik:torendeur", "tik:torenbord"]                                  ## "Waar Stip op wijst": een tik op alles wat ze noemde telt
const SLAK := ["tik:slak", "tik:richel"]
const ZOMER := ["tik:zomerdeur", "tik:zomerbord"]
const SAAD := "saad"
const SIEN := "sien"

var r: Regie
var _wie := "wachter"                                        ## zolang hij niet getekend is staat de goudsmid er
var _doet := {}                                              ## plek -> wat ze zelf kan (plekken/rots/rots.gd); is dat er nog niet, dan staat ze er niet bij

static func vooruit() -> Array[Callable]:
	Rotsplekken.zet_klaar()
	return Reis.vooruit([ROTS, GAT], ["baba", "nabil", "wachter" if _is_getekend() else "goudsmid"])
static func _is_getekend() -> bool: return Platen.heeft("dieren", "wachter/rust/0")

func speel(regie: Regie) -> void:
	r = regie
	Rotsplekken.zet_klaar()
	if not _is_getekend(): _wie = "goudsmid"
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	for plek: String in [ROTS, GAT]:
		var pad := "res://plekken/%s/%s.gd" % [plek, plek]
		if ResourceLoader.exists(pad): _doet[plek] = load(pad)
	r.plekken = {ROTS: _rots, GAT: _trapgat}
	if r.van_voren(): _in_de_boot()
	await r.begin(ROTS, {"speler": "konijn@zwemvest", "maatje": "stip@zwemvest"} if _doet.has(ROTS) else {})
	if not r.is_af("mand"): r.sluit(GAT, "dicht_eerst_het_bord")      # door de deur kun je pas als de mand weg is; daarna mag je heen en weer, ook als je terugkomt in het verhaal
	await r.taken([
		r.taak("begin", ROTS, "vanzelf", _begin),
		r.taak("deur", ROTS, DEUR, _deur, _hints(["hint_het_bord_weet_het", "hint_tik_op_het_bord"])).na("begin"),
		r.taak("hij", ROTS, "vanzelf", _hij).na("deur"),
		r.taak("mand", ROTS, "vanzelf", _mand).na("hij"),
		r.taak("lampje", GAT, "vanzelf", _lampje).na("mand"),
		r.taak("dun", GAT, "vanzelf", _dun).na("lampje"),
		r.taak("slak", GAT, SLAK, _slak, _hints(["hint_langs_de_muur", "hint_het_kleine_huisje"])).na("dun"),
		r.taak("saad", GAT, "vanzelf", _saad).na("slak"),
		r.taak("zomer", GAT, ZOMER, _zomer, _hints(["hint_kijk_op_de_trap", "hint_bij_het_zand"])).na("saad").anders_vanzelf(),
	])
	await r.slot("regent_het_binnen" if _kent("regent_het_binnen") else "")

# ------------------------------------------------------------------ hulpjes: wat er nog niet is

func _kent(zin: String) -> bool: return not Zinnen.van(zin).is_empty()
func _hints(ids: Array) -> Array: return ids.filter(_kent)
func _zeg(ids: Array) -> void: await r.zeg(ids.filter(_kent))
## De plek doet iets moois, als ze dat al kan.
func _laat(plek: String, wat: String) -> void: if _doet.has(plek) and _doet[plek].has_method(wat): await _doet[plek].call(wat, r)

# ------------------------------------------------------------------ de plekken

func _rots() -> void:
	if _doet.has(ROTS): _doet[ROTS].zet(r)
	r.opschrift("deur", "boerdj", "alles" if r.is_af("begin") else [0, 1])
	if not r.is_af("deur"): r.grapjes["torendeur"] = ["dicht_eerst_het_bord"]

func _trapgat() -> void:
	if _doet.has(GAT): _doet[GAT].zet(r)
	r.opschrift("zomer", "sajf", "alles" if r.is_af("zomer") else [1])
	if r.is_af("saad") and r.has_method("trapgat_vrij"): r.grapjes["trapgat"] = Callable(r, "trapgat_vrij")

# ------------------------------------------------------------------ 1 en 2: in de mist, en een deur zonder nieuwe letters

## Baba zit in de boot. Zolang de rots er niet is staat hij gewoon bij de deur.
func _in_de_boot() -> void: r.zet("baba", ROTS + "/baba", {"plaat": "baba@zwemvest", "houding": "zit"} if _doet.has(ROTS) else {})
func _nabil(houding := "") -> void: r.zet("nabil", ROTS + "/nabil", {"plaat": "nabil@touw", "houding": houding} if _doet.has(ROTS) else {})

func _begin() -> void:
	await _laat(ROTS, "duw")
	await _zeg(["wat_een_mist", "baba_is_mee", "baba_zijn_we_er_al", "daar_zijn_twee_bootjes"])
	for nr in 2:
		var l: String = ["qaaf", "djiem"][nr]
		var b: Variant = _doet[ROTS].mistboot(r, l, nr) if _doet.has(ROTS) else null
		if await r.roepen(l) == "": return
		if _doet.has(ROTS): _doet[ROTS].zwaait(r, b)
		if nr == 0: _nabil("rolt")
		else: _laat(ROTS, "mand_erbij")
		await r.pauze(0.6)
	_laat(ROTS, "mistboten_weg")
	if _doet.has(ROTS): r.zet("hond", ROTS + "/hond", {"plaat": "hondje@touw", "houding": "trekt"})
	await r.wek_op("deur", [2])
	await r.groet("nabil", "sabaahoe_l_chajr")

func _deur() -> void:
	r.toon_bord("boerdj", ["goud", "goud", "goud"])
	r.bord.zonder_hokjes()
	await _zeg(["geen_nieuwe_letter"])
	if await r.lees("boerdj", false) == "": return
	await _zeg(["boerdj_dat_is_een_toren"])
	r.sluit_bord()
	if r.gestopt: return
	r.af("deur")
	r.grapjes.erase("torendeur")
	await _laat(ROTS, "open")

# ------------------------------------------------------------------ 3 en 4: de wachter, en de mand

func _hij() -> void:
	r.weg("baba")                                            # in het echt blijft hij in de boot, en staat het beeld dicht bij de deur: er zijn hoogstens twee dieren naast jou en Stip
	r.zet(_wie, ROTS + "/wachter", {"plaat": "wachter", "houding": "poot"} if _doet.has(ROTS) and _wie == "wachter" else {})
	await r.groet(_wie, "marhaban")
	await _zeg(["wachter_ik_kwam_hulp_halen", "jij_zwaaide_naar_ons", "wachter_jij_riep_wie_ben_jij", "wachter_nu_weet_ik_het_antwoord"])
	await r.groet(_wie, "anaa_haaris")
	await _zeg(["hij_is_de_wachter"])

func _mand() -> void:
	await _zeg(["waarom_is_de_lamp_uit", "wachter_dat_moet_je_boven_zien"])
	if _doet.has(ROTS): r.wereld.dier(_wie).houding = "tree"
	await r.pauze(1.4)
	_nabil()
	await _laat(ROTS, "touw")
	await _zeg(["nabil_dit_duurt_te_lang"])
	await _laat(ROTS, "mand_omhoog")
	await _zeg(["wachter_neem_mijn_lampje_mee"])
	await r.krijg("lampje", "lampje" if _doet.has(ROTS) else "mand")
	await _laat(ROTS, "lampje_weg")
	await _laat(ROTS, "mand_weg")
	if r.gestopt: return
	r.weg(_wie)
	r.zet("baba", GAT + "/baba")
	r.af("mand")
	r.open(GAT)
	await r.naar(GAT)

# ------------------------------------------------------------------ 5: het lampje, en het trapgat dat terugpraat

func _lampje() -> void:
	if r.has_method("lampje"): await r.call("lampje", {"zinnen": _hints(["hint_een_rondje_met_je_vinger"])})      # kern/regie/lampje.gd
	await _zeg(["het_liedje_is_nog_niet_af", "nog_vier_ruitjes_donker"])

func _dun() -> void:
	await _zeg(["hallo_in_de_toren", "de_toren_praat_terug", "roep_sien_naar_boven"])
	if r.has_method("trapgat"): await r.call("trapgat", SIEN)      # kern/regie/trapgat.gd: het kind roept, en een tel later komt zijn dikke broer terug
	else:
		if await r.roepen(SIEN, null, [SAAD]) == "": return
		await r.pauze(1.0)
		await r.klank("naam_" + SAAD)
	await _zeg(["dat_klonk_niet_als_sien"])

# ------------------------------------------------------------------ 6: Saad

func _slak() -> void:
	await r.verschijn(SAAD, "slak")
	await _zeg(["hij_heet_saad", "hij_zegt_ook_s"])
	await r.klank("klank_" + SAAD)
	await _zeg(["een_ei_in_je_mond"])
	if r.has_method("snuiten"): await r.call("snuiten", SAAD)      # kern/regie/torenwerk.gd: twee snuiten naast elkaar, dun en dik
	else: for l: String in [SIEN, SAAD]: await r.klank("klank_" + l)
	await _zeg(["roep_zijn_naam"])
	await r.nazeggen(SAAD)

func _saad() -> void:
	await r.naar_het_vlak()
	if (await r.schrijf(SAAD, "los", "gleuf", _hints(["eerst_zijn_huisje"]))).is_empty(): return
	r.hoor("letter_" + SAAD)
	await _zeg(["geen_lichtjes_saad_is_thuis"])
	await r.meeroepen(SAAD)
	await r.thuis(SAAD)
	if r.has_method("ruitje_aan"): await r.call("ruitje_aan", SAAD)
	await _zeg(["dat_is_sabir"])                             # hier kan een kind ook stoppen

# ------------------------------------------------------------------ 7: de zomer

func _zomer() -> void:
	await r.klank("naam_daad")                               # hij kijkt om de hoek: de laatste van allemaal
	await _zeg(["hij_is_de_laatste"])
	await r.fluister("sajf", "zomerbord")
	if not await r.schrijf_bord("sajf", {"wie": ["kind", "er", "kind"], "hulp": "pijlen"}): return
	if await r.lees("sajf", false) == "": return
	await _zeg(["sajf_dat_is_de_zomer"])
	r.sluit_bord()
	r.opschrift("zomer", "sajf", "alles")
	await _laat(GAT, "zomer_open")
	await _zeg(["baba_lekker_warm", "wachter_mijn_zomerkamer"])
