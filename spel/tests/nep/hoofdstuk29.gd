# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 29: op zee, met alles wat die plek kan (docs/BOUW.md, "Op zee"), in de volgorde van het verhaal maar zonder de fijne kneepjes. Zo zie je de wolken, het schuivende water
## en de borden in een echte browser voor het echte hoofdstukje er is, en wie dat schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep28 28   &&   node gereedschap/spel/speel.mjs tmp/uit-nep28 --hoofdstuk 29
## Drie dingen die ook voor het echte gelden:
## - De walvis is een dier: het verhaal wacht op "dier:walvis", en niet op "tik:walvis".
## - De wolken, het schuiven en de letters op een bord horen bij het beeld van nu: `_zee` zet ze na weggaan en terugkomen weer goed.
## - Aan de rots ligt de walvis laag (houding `bult`), anders zit hij voor de trap.

const PLEK := "zee"
var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["ooievaar", "walvis"])
	uit.append_array(load("res://kern/regie/sleep.gd").klaar())
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.plekken = {PLEK: _zee}
	if r.van_voren():
		r.zet("ooievaar", PLEK + "/qamar_rand")
		r.zet("walvis", PLEK + "/walvis", {"plaat": "walvis"})
	await r.begin(PLEK, {"speler": "konijn@zwemvest", "maatje": "stip@zwemvest"})
	_zit()
	await r.taken([
		r.taak("varen", PLEK, "vanzelf", _varen),
		r.taak("grijs", PLEK, "vanzelf", _grijs).na("varen"),
		r.taak("ghajn", PLEK, "dier:walvis", _ghajn, _zinnen(["hint_kijk_naar_het_touw", "hint_bij_wie_er_gorgelt"])).na("grijs").anders_vanzelf(),
		r.taak("wolk", PLEK, "vanzelf", _wolk).na("ghajn"),
		r.taak("schaap", PLEK, "vanzelf", _schaap).na("wolk"),
		r.taak("lucht", PLEK, "vanzelf", _lucht).na("schaap"),
		r.taak("nest", PLEK, "vanzelf", _nest).na("lucht"),
		r.taak("spelen", PLEK, "tik:zeil", _zeil, []).na("nest").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())
func _zeg(ids: Array) -> void: await r.zeg(_zinnen(ids))

func _zit() -> void:
	for id: String in ["speler", "maatje"]:
		var d: Variant = r.wereld.dier(id)
		if d != null: d.doe("zit")

func _zee() -> void:
	if not r.is_af("varen"): Zee.open_zee(r)
	elif not r.is_af("ghajn"): Zee.in_de_wolken(r)
	elif not r.is_af("schaap"): Zee.in_de_wolken(r, "paal")
	else: Zee.bij_de_rots(r)
	if r.is_af("wolk"): r.opschrift("rots", "ghanam" if r.is_af("schaap") else "ghajm", "alles")
	if r.is_af("lucht"):
		Zee.vlag_blauw(r)
		r.opschrift("vlag", "samaa", "alles")
	if r.is_af("schaap"): r.grapjes["water"] = r.sleep_vrij
	_zit()

func _varen() -> void:
	r.beeld("zee/haven", "haven#zwaait", true)
	await Zee.uitvaren(r)
	Zee.touw(r, "strak")
	Zee.vaart(r)
	await r.pauze(3.0)
	await Zee.wolken_komen(r)
	Zee.vaart(r, 0.0)

func _grijs() -> void:
	Zee.in_de_wolken(r)
	await _zeg(["alles_is_grijs", "en_waar_is_de_lucht", "daar_twee_bootjes"])
	for i in 2:
		var letter: String = ["faa", "qaaf"][i]
		var b: Variant = Zee.mistboot(r, letter, i)
		if await r.roepen(letter) == "": return
		Zee.zwaait(r, b)
	Zee.mistboten_weg(r)                                     # de sleep tekent zijn eigen twee lantaarns
	await r.sleep({"mist": true, "lantaarns": ["faa", "qaaf"], "letters": ["noen"], "zinnen": _zinnen(["vaar_er_maar_naartoe"])})
	Zee.touw(r, "kaal")
	Zee.gorgel(r)

func _ghajn() -> void:
	Zee.gorgel(r)
	if Platen.heeft("spul", "snuit/keel_ghajn_rust"):
		await r.snuit("keel_ghajn", {"tong": _zinnen(["doe_maar_of_je_gorgelt"]), "klank": "klank_ghajn"})
		await r.pauze(1.0)
		r.snuit_weg()
	Zee.gorgel(r, "stip")
	await r.naar_het_vlak()
	if (await r.schrijf("ghajn", "los", "gleuf", _zinnen(["eerst_ajn_dan_een_druppel"]))).is_empty(): return
	await _zeg(["stip_ghajn_is_thuis"])
	await r.thuis("ghajn")
	await Zee.paal(r)

func _wolk() -> void:
	r.opschrift("rots", "ghajm", [1, 2])
	r.zoom("bord")
	if not await r.schrijf_bord("ghajm", {"wie": ["kind", "er", "er"], "hulp": "pijlen"}): return
	if await r.lees("ghajm", false) == "": return
	await _zeg(["ghajm_dat_zijn_wolken"])
	r.sluit_bord()
	r.zoom("")
	r.opschrift("rots", "ghajm", "alles")
	await Zee.weer_wolken(r)

func _schaap() -> void:
	await Zee.schapen(r)
	r.opschrift("rots", "ghanam", "alles")
	await _zeg(["ghanam_dat_zijn_schapen"])
	await Zee.weg_vegen(r)
	r.zet("walvis", PLEK + "/walvis", {"plaat": "walvis", "houding": "bult"})

func _lucht() -> void:
	Zee.vaart(r)                                             # de vlag waait: alleen dan zie je haar letters
	await r.pauze(1.0)
	Zee.vaart(r, 0.0)
	await Zee.meeuw_vliegt(r)
	if not await r.schrijf_bord("samaa", {"al": 3, "hulp": "pijlen"}): return
	if await r.lees("samaa", false) == "": return
	await _zeg(["samaa_dat_is_de_lucht"])
	r.sluit_bord()
	Zee.vlag_blauw(r)
	r.opschrift("vlag", "samaa", "alles")
	await Zee.meeuw_zit(r)

func _nest() -> void:
	Zee.kaartje(r)
	r.opschrift("nest", "oessj", [1])
	if not await r.schrijf_bord("oessj", {"wie": ["kind", "er"], "hulp": "pijlen"}): return
	if await r.lees("oessj", false) == "": return
	r.sluit_bord()
	Zee.kaartje(r, true)
	Zee.nestlicht(r)
	await _zeg(["oessj_dat_is_een_nest"])
	Zee.kaartje(r, null)
	var o: Variant = r._opschriften.get("nest")
	if is_instance_valid(o): o.queue_free()
	r.zet("ooievaar", PLEK + "/qamar_nest", {"plaat": "ooievaar@nest"})

func _zeil() -> void:
	await Zee.zeil_bol(r)
	await Zee.schildpad(r)
