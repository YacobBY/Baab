# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 27: op de steiger, met alles wat die plek kan (docs/BOUW.md, "De steiger"), eerst de dag van Qamar en daarna de dag van het touw (hoofdstukje 28). Wat er in het verhaal
## gebeurt staat in de goede volgorde, maar zonder de fijne kneepjes: wie het echte schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep28 28   &&   node gereedschap/spel/speel.mjs tmp/uit-nep28 --hoofdstuk 27

const PLEK := "steiger"
var r: Regie

static func vooruit() -> Array[Callable]: return Reis.vooruit([PLEK], ["nabil", "ooievaar"])

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.plekken = {PLEK: _steiger}
	r.sluit("zeepoort", "nog_niet_klaar")
	if r.van_voren(): r.zet("nabil", PLEK + "/nabil", {"houding": "schrijft"})
	await r.begin(PLEK)
	await r.taken([
		r.taak("bonk", PLEK, "vanzelf", _bonk),
		r.taak("honing", PLEK, "vanzelf", _honing).na("bonk"),
		r.taak("paal", PLEK, "vanzelf", _paal).na("honing"),
		r.taak("boot", PLEK, ["tik:boot"], _boot).na("paal").anders_vanzelf(),
		r.taak("mand", PLEK, ["tik:mand", "dier:hond"], _mand).na("boot").anders_vanzelf(),
		r.taak("kist", PLEK, "vanzelf", _kist).na("mand"),
		r.taak("touw", PLEK, "vanzelf", _touw).na("kist"),
		r.taak("weg", PLEK, ["tik:boot"], _weg).na("touw").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())
func _zeg(ids: Array) -> void: await r.zeg(_zinnen(ids))
## De dag van het touw: vanaf `kist`.
func _is_28() -> bool: return r.is_af("mand")

func _steiger() -> void:
	r.grapjes["schelpenmand"] = r.schelpen_vrij
	r.grapjes["water"] = func() -> void: await Steiger.dana(r)
	if _is_28():
		Steiger.dag_van_het_touw(r)
		Steiger.borden28(r, "kalb")
		if r.is_af("kist"): r.opschrift("kist", "habl", "alles")
		if r.is_af("touw"): r.opschrift("pet", "fataha", "alles")
		return
	r.opschrift("zeil28" if r.is_af("boot") else "zeil", "nahnoe_hoenaa", "alles")
	r.opschrift("boeg28" if r.is_af("boot") else "boeg", "qaarib", "alles" if r.is_af("boot") else [])
	if r.is_af("paal"): r.opschrift("paal", "laqlaq", "alles")
	if r.is_af("mand"): r.opschrift("mand", "kalb", "alles")

func _bonk() -> void:
	await Steiger.bonk(r)
	r.zet("ooievaar", PLEK + "/qamar", {"plaat": "ooievaar@lus"})
	await _zeg(["een_ooievaar_gaat_het", "kijk_eens_naar_haar_nek"])
	r.houding("ooievaar", "lus")
	await r.verschijn("qaaf", "qamar", true)
	await r.naar_het_vlak()
	if (await r.schrijf("qaaf", "los", "gleuf", _zinnen(["eerst_een_rondje_dan_een_kom"]))).is_empty(): return
	await _zeg(["qaaf_is_thuis"])
	await r.thuis("qaaf")

func _honing() -> void:
	Steiger.honing(r)
	if not await r.veeg("haa_dik", {"beeld": "ruit/honing"}): return
	r.weg_met_figuur()
	await Steiger.plop(r)
	r.beeld("honingpot", "niets")
	r.zet("ooievaar", PLEK + "/qamar_honing", {"plaat": "ooievaar", "houding": "honing"})
	await r.pauze(1.2)
	r.houding("ooievaar", "slik")
	Steiger.kaartje(r)
	if not await r.schrijf_bord("sjoekran", {"al": 5, "hulp": "pijlen"}): return
	if await r.lees("sjoekran", false) == "": return
	r.sluit_bord()
	Steiger.honing_weg(r)

func _paal() -> void:
	r.zet("ooievaar", PLEK + "/qamar_paal", {"plaat": "ooievaar", "houding": "een_poot"})
	r.beeld("nestkaart", "nestkaart")
	if not await r.schrijf_bord("laqlaq", {"wie": ["er", "kind", "er", "er"], "hulp": "pijlen"}): return
	if await r.lees("laqlaq", false) == "": return
	await _zeg(["laqlaq_zo_heet_een_ooievaar"])
	r.sluit_bord()
	r.opschrift("paal", "laqlaq", "alles")

func _boot() -> void:
	await Steiger.glijdt(r, func() -> void: r.zet("hond", PLEK + "/hond_rolt", {"plaat": "hondje", "houding": "zit"}))
	await r.pauze(1.0)
	r.zet("hond", PLEK + "/hond_mand", {"plaat": "hondje", "houding": "zit"})

func _mand() -> void:
	if not await r.schrijf_bord("kalb", {"wie": ["kind", "er", "er"], "hulp": "pijlen"}): return
	if await r.lees("kalb", false) == "": return
	await _zeg(["kalb_dat_is_een_hond"])
	r.sluit_bord()
	r.opschrift("mand", "kalb", "alles")
	Steiger.kist_erbij(r)
	await Steiger.rommelt(r)

## Vanaf hier hoofdstukje 28.
func _kist() -> void:
	for b: String in ["mand", "zeil", "boeg"]:               # in het echt begint hier een nieuw hoofdstukje, en hangen die er niet meer
		if is_instance_valid(r._opschriften.get(b)): r._opschriften[b].queue_free()
	Steiger.dag_van_het_touw(r)
	Steiger.borden28(r, "kalb")
	r.loop("speler", "speler28")
	await r.loop("maatje", "maatje28")
	r.zet("nabil", PLEK + "/nabil28", {"houding": "bang"})
	r.zet("hond", PLEK + "/hond_mand28", {"plaat": "hondje", "houding": "zit"})
	await Steiger.rommelt(r)
	if await r.vul_het_gat("habl", 0, {"hulp": "pijlen"}) == "": return
	if await r.lees("habl", false) == "": return
	await _zeg(["habl_dat_is_touw"])
	r.sluit_bord()
	r.opschrift("kist", "habl", "alles")

func _touw() -> void:
	r.houding("nabil", "sleutel")
	await Steiger.open(r)
	Steiger.petkaart(r)
	if not await r.schrijf_bord("fataha", {"wie": ["er", "er", "kind"], "hulp": "pijlen"}): return
	if await r.lees("fataha", false) == "": return
	r.sluit_bord()
	r.opschrift("pet", "fataha", "alles")
	await Steiger.touw(r)
	Steiger.aan_de_boeg(r)
	await Steiger.dana(r)

func _weg() -> void:
	r.zet("speler", PLEK + "/boot_speler", {"plaat": "konijn@zwemvest", "houding": "zit"})
	r.zet("maatje", PLEK + "/boot_maatje", {"plaat": "stip@zwemvest", "houding": "zit"})
	await Steiger.vaart_weg(r)
