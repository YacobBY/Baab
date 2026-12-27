# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 24, het vierde van verhaal 5. Olifant: Faa, en Taa die slaapt. Wat er gebeurt staat in docs/VERHAAL-5.md (hoofdstukje 4); de nummers hieronder zijn die van de stappen daar.
## Het speelt helemaal in de bakkerij, van het eind van de middag tot het donker is. Alles gaat na elkaar; na elke taak kan een kind stoppen.
## Strooien (r.bakplaat) is hier het nieuwe spelletje: in het verhaal een plaat, en daarna zo vaak het kind wil, ook tussendoor.

const Ovenlicht := preload("res://plekken/bakkerij/ovenlicht.gd")
const PLEK := "bakkerij"
const DHAAL := "dhaal"
const FAA := "faa"
const TAA := "taa"
const ROL_TAA := "marboeta"
const LEKKER := "ladhiedh"
const IN := "fie"
const OLIFANT := "fiel"
const GOED := "chajr"
const CHAIRA := "chajra"
## "Waar Stip op wijst": een tik op alles wat ze noemde telt.
const DE_KIST := ["tik:kist", "tik:kistbord"]
const DE_SLURF := ["dier:nabil", "tik:pet", "tik:kist"]
const HET_VLAGBROOD := ["tik:vlagbrood", "tik:deeglap"]      ## «Kijk eens op de tafel.»: daar ligt ook het deeg, en dat ging open als een lege lap terwijl het verhaal op het brood wachtte
## s: zo vaak gebeurt er iets waar je op wilt tikken, zolang het verhaal daarop wacht.
const LOKT := {"kist": 3.4, "slurf": 3.0, "bord": 2.6, "vlag": 3.0}
const SCHEMER := 0.35                  ## zo donker blijft het nadat Taa in slaap viel: buiten is het avond, en het vuur brandt weer
const VAN_NU := ["chaa", "djiem", "dhaal", "faa"]      ## de letters van dit verhaal: die willen de klanten op hun brood ...
const BAKT_S := 12.0                   ## s: na de laatste letter kijkt het kind alleen nog naar de oven. In een hele ronde bakt een brood er vijftien
const KLANTEN := 3                     ## ... en zoveel klanten komen er
const ZACHT := -7.0                    ## dB: de naam van wie slaapt
const HARD := 0.55                     ## Oor.sterkte: wie zo hard roept maakt hem half wakker
const OP_HAAR_KOP := Vector2(-1, -8)   ## de pet van Nabil op Stip, tussen haar oren: vanaf de bovenkant van haar gezicht

const VOL := Vector2(230, 274)         ## het midden van de volle kist, op de grond ...
const OP_ZIJN_KOP := Vector2(4, -76)   ## ... en op de kop van Nabil, vanaf zijn voeten

var r: Regie
var _taa: LetterFiguur                 ## hij slaapt op de tafel, naast het ronde broodje

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {PLEK: _bakkerij}
	r.sluit("bakker", "nog_niet_klaar")
	if r.van_voren(): r.zet("bakker", PLEK + "/bakker")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("dhaal", PLEK, "vanzelf", _dhaal).na("begin"),
		r.taak("lekker", PLEK, "vanzelf", _lekker).na("dhaal"),
		r.taak("strooien", PLEK, "vanzelf", _strooien).na("lekker"),
		r.taak("fff", PLEK, "vanzelf", _fff).na("strooien"),
		r.taak("kist", PLEK, DE_KIST, _kist, ["hint_bij_de_deur", "hint_de_grote_houten_kist"]).na("fff").zegt("wie_blaast_daar").anders_vanzelf(),
		r.taak("pet", PLEK, "vanzelf", _pet_zweeft).na("kist"),
		r.taak("slurf", PLEK, DE_SLURF, _slurf, ["hint_kijk_bij_de_kist", "hint_de_slurf_van_nabil"]).na("pet").zegt("kijk_goed_naar_zijn_slurf").anders_vanzelf(),
		r.taak("faa", PLEK, "vanzelf", _faa).na("slurf"),
		r.taak("bord", PLEK, ["tik:kistbord", "tik:kist"], _bord, ["hint_kijk_bij_de_kist", "hint_er_hangt_een_bord_aan"]).na("faa").gloeit().anders_vanzelf(),
		r.taak("fie", PLEK, "vanzelf", _fie).na("bord"),
		r.taak("fiel", PLEK, "vanzelf", _fiel).na("fie"),
		r.taak("moe", PLEK, "vanzelf", _moe).na("fiel"),
		r.taak("slaapt", PLEK, "vanzelf", _slaapt).na("moe"),
		r.taak("vraag", PLEK, "vanzelf", _vraag).na("slaapt"),
		r.taak("vlag", PLEK, HET_VLAGBROOD, _vlag, ["hint_kijk_op_de_tafel", "hint_het_brood_met_het_vlaggetje"]).na("vraag").zegt("bakker_alleen_mijn_brood").anders_vanzelf(),
		r.taak("naam", PLEK, "vanzelf", _naam).na("vlag"),
		r.taak("winkel", PLEK, "vanzelf", _winkel).na("naam"),
		r.taak("avond", PLEK, "vanzelf", _avond).na("winkel"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plek: wat er klaarligt als het kind binnenkomt

func _bakkerij() -> void:
	Ovenlicht.zet(r.wereld, SCHEMER if r.is_af("slaapt") else 1.0 if r.is_af("moe") else 0.0)
	r.opschrift("raam", LEKKER, "alles" if r.is_af("lekker") else [0, 2])
	r.opschrift("kist", OLIFANT if r.is_af("fie") else IN, "alles" if r.is_af("fiel") else [0, 1] if r.is_af("fie") else [1])
	if not r.is_af("naam"): r.opschrift("vlag", CHAIRA if r.is_af("vlag") else GOED, "alles")
	r.zet_broden()
	if not r.is_af("kist"): _pet_op_stip()
	if r.is_af("moe") and not r.is_af("vlag"): _leg_taa()
	_leg_grapjes()
	_lokt()

## Wat een tik nu doet, buiten het verhaal om ("Waar je op kunt tikken").
func _leg_grapjes() -> void:
	r.grapjes = {"meelzak": _pof, "rolbrood": _snurkt}
	r.grapjes["raambord"] = r.lees_bord.bind(LEKKER) if r.is_af("lekker") else _slapen_nog
	if r.is_af("lekker"): r.grapjes["deeglap"] = r.bak_vrij
	if r.is_af("strooien"): r.grapjes["bakplaat"] = r.bakplaat_vrij
	if 24 in Staat.gegevens["klaar"]: r.grapjes["oven"] = r.bakken_vrij      # was dit hoofdstukje al eens uit: letterbroden bakken, met klanten (kern/regie/bakken.gd)
	Ovenwenk.zet(r, r.grapjes.has("oven"))
	if not r.is_af("kist"): r.grapjes["kist"] = r.hoor.bind("slurf_fff")
	if not r.is_af("fie"): r.grapjes["kistbord"] = _fluistert_nog
	elif r.is_af("fiel"): r.grapjes["kistbord"] = r.lees_bord.bind(OLIFANT)
	if not r.is_af("vlag"): r.grapjes["vlagbrood"] = _kies_nog_eens
	elif not r.is_af("naam"): r.grapjes["vlagbrood"] = r.lees_bord.bind(CHAIRA)

# ------------------------------------------------------------------ waar je op kunt tikken

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null
func _doe(wie: String, wat: String, ms := 900) -> void: if _dier(wie) != null: _dier(wie).doe(wat, ms)
func _houd(wie: String, wat: String) -> void: if _dier(wie) != null: _dier(wie).houding = wat
func _hier(w: Variant) -> bool: return r.op_plek() and is_instance_valid(w) and r.wereld == w
## Speelde dit stuk net nog? Anders komt het kind hier terug in het spel, en dan hoort het eerst waar het verhaal was.
func _net(stuk: String) -> bool: return stuk in r.stappen
## Kan er nu iets leuks tussendoor? Alleen als het verhaal op het kind wacht en niemand praat.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._raak == null

func _slapen_nog() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

## Het halve bord fluistert, en de eerste letter bromt: straks.
func _fluistert_nog() -> void:
	r.brom()
	r.tussendoor(["fluister:%s:kistbord" % IN])

func _snurkt() -> void:
	if not is_instance_valid(_taa): return
	_taa.doe("wiebel")                                       # hij snurkt al: dat hoort bij de tik
	r.tussendoor(["ssst_hij_slaapt"])

## Het lichtje springt los, en het kind kiest nog eens: brood, of goed.
func _kies_nog_eens() -> void: await r.kies_puntjes(GOED, 1, {"vast": 1, "elders": {2: {"zaaj": "choebz"}}, "helpt": "jaa", "vrij": true})

## Pof! Stip is weer wit. Ze niest, en schudt het eraf.
var _wit := false
func _pof() -> void:
	r._zei_bij.erase("meelzak")
	if _wit or not _kan_nu() or Hoofd.rust: return
	_wit = true
	_stip_wordt("stip@meel")
	await r.pauze(0.5)
	_doe("maatje", "niest", 900)
	await r.pauze(1.3)
	_doe("maatje", "schud", 700)
	await r.pauze(0.7)
	if r.op_plek():
		if _dier("maatje") != null: r.wereld.deeltjes().strooi("stof", _dier("maatje").vlak().get_center(), 8, 12.0)
		_stip_wordt(Stipje.PLAAT)
	_wit = false

## Zij blijft staan waar ze staat, met een ander vel.
func _stip_wordt(plaat: String) -> void:
	var m := _dier("maatje")
	if m == null or m.loopt(): return
	var zie: bool = m.visible
	var nu: Node2D = r.wereld.zet_dier({"id": "maatje", "plaat": plaat, "x": m.voxel.x, "z": m.voxel.y, "kijkt": m.kijkt})
	nu.visible = zie

# ------------------------------------------------------------------ lokken: er gebeurt iets waar je op wilt tikken

## Op welke taak het verhaal nu wacht ("" = op geen). Zolang het wacht is `_stap` nog de vorige.
func _wacht_op() -> String: return r.wachten._hoofd.naam if r.op_plek() and r.wachten.wacht_nu and r.wachten._hoofd != null else ""

func _lokt() -> void:
	var w := r.wereld
	var tel := 0.0
	while true:
		await r.get_tree().process_frame
		if not _hier(w): return
		var op := _wacht_op()
		if not LOKT.has(op) or not _kan_nu() or Hoofd.nu.blad() != null:
			tel = 0.0
			continue
		tel += r.get_process_delta_time()
		if tel < LOKT[op]: continue
		tel = 0.0
		match op:
			"kist": Bakkerij.fff(r)
			"slurf": _blaast()
			"bord": _glinstert("kistbord")
			"vlag":
				r.grapje("vlagbrood")
				_glinstert("vlagbrood")

func _glinstert(ding: String) -> void:
	if not r.op_plek(): return
	var v: Rect2 = r.wereld.ding_vlak(ding)
	for i in 5: r.wereld.deeltjes().glans((v.get_center() + Vector2(randf_range(-0.4, 0.4), randf_range(-0.4, 0.4)) * v.size).round(), i * 0.12)

# ------------------------------------------------------------------ hulpjes

## Praten, en iedereen kijkt naar wie er praat.
func _zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		await r.tot(r._vrij)
		if r.gestopt: return
		_kijk_naar(str(Zinnen.van(id)["wie"]).replace("stip", "maatje"))
		await r.zeg(id)

## Alleen jij en Stip draaien zich om: de bakker en Nabil staan achter iets, en die zie je van voren.
func _kijk_naar(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null: return
	for id: String in ["speler", "maatje"]:
		var d := _dier(id)
		if d == null or d.loopt() or d.houding != "": continue
		if id == wie and id == "maatje": d.draai(0)
		elif id != wie: d.kijk_naar(hij.voet())

## Jij en Stip gaan weer op jullie eigen plek staan: na een tik staan jullie soms ergens anders. Niemand wacht erop.
func _op_je_plek() -> void: for id: String in ["speler", "maatje"]: if _dier(id) != null: r.loop(id, id)

func _punt(naam: String) -> Vector2: return Vector2(r.kade[naam]["letter"][0], r.kade[naam]["letter"][1])
func _goud(woord: String) -> Array: return Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud")
func _schaal() -> float: return 270.0 / r.wereld.size.x

## Een plaatje dat met een boog van hier naar daar vliegt (kunstpixels).
func _vliegt(plaat: Texture2D, van: Vector2, naar: Vector2, s := 0.6, boog := 30.0) -> void:
	if not r.op_plek() or Hoofd.rust or plaat == null: return
	var hij := Sprite2D.new()
	hij.texture = plaat
	hij.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hij.z_index = 4030
	hij.position = van
	r.wereld.toneel().add_child(hij)
	var t := hij.create_tween()
	t.tween_method(func(q: float) -> void: hij.position = (van.lerp(naar, q) - Vector2(0.0, sin(q * PI) * boog)).round(), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), s + 1.5)
	if is_instance_valid(hij): hij.queue_free()

# ------------------------------------------------------------------ 1: het brood dat nog mist

## De pet van Nabil viel aan het eind van het vorige hoofdstukje op haar kop. Daar blijft hij, tot Nabil hem terugkrijgt.
class Pet extends Sprite2D:
	var r: Regie
	func _process(_dt: float) -> void:
		var m: Node2D = r.wereld.dier("maatje") if is_instance_valid(r) and r.op_plek() else null
		visible = m != null and m.visible
		if not visible: return
		var g: Rect2 = m.gezicht()
		position = (Vector2(g.get_center().x, g.position.y) + OP_HAAR_KOP if g.has_area() else m.voet() + Vector2(0, -36)).round()      # van achteren heeft ze geen gezicht
		z_index = m.z_index + 1

var _pet: Pet
func _pet_op_stip() -> void:
	_pet = Pet.new()
	_pet.r = r
	_pet.texture = Platen.ding(PLEK, "pet#0").tex
	_pet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.wereld.toneel().add_child(_pet)

func _begin() -> void:
	await r.pauze(0.4)
	_doe("bakker", "blij", 900)
	await r.groet("bakker", "marhaban")
	await _zeg("bakker_daar_is_mijn_schrijver")

func _dhaal() -> void:
	r.kijk_naar("raambord")
	await _zeg("bakker_er_mist_nog_een_brood")
	if r.gestopt: return
	if await r.bak(DHAAL, "pijlen", {"zinnen": ["dana_schrijf_hem_maar"], "weer": ["bakker_er_mist_nog_een_brood", "dana_schrijf_hem_maar"]}) == "": return
	r.af("dhaal")                                            # zijn brood staat er nu: wie weggaat hoeft hem niet nog eens te bakken
	await r.meeroepen(DHAAL)
	_doe("bakker", "schrik", 700)
	await _zeg("bakker_deze_is_om_te_lezen")

## Dhaal zit er twee keer in, en dan zegt het bordje het zelf.
func _lekker() -> void:
	r.zoom("raam")
	await r.pauze(0.3)
	await r.wek_op("raam", [1, 3])
	if r.gestopt: return
	r.beeld("raambord", "raambord#licht")
	r.wakker("raam")
	await r.pauze(0.3)
	r.toon_bord(LEKKER, _goud(LEKKER))
	await r.zeg_woord()
	if r.gestopt: return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("mond")      # dat blijft hangen tot Stip zegt wat het is
	await r.zeg("ladhiedh_dat_is_lekker")
	if r.gestopt: return
	r.sluit_bord()
	r.zoom("")
	r.af("lekker")
	_leg_grapjes()

# ------------------------------------------------------------------ 2: strooien

func _strooien() -> void:
	r.beeld("bakplaat", "bakplaat#0")
	r.hoor("bakplaat")
	await _zeg("bakker_strooi_jij_de_lichtjes")
	if r.gestopt: return
	r.zoom("bakplaat")                                       # zo kijkt de bakker over de rand van de bakplaat mee
	if not await r.bakplaat({"zinnen": ["boven_onder_of_in_zijn_buik"], "bij": _uit_de_oven, "bakker_strooit": _bakker_strooit, "lokt": r.hoor.bind("slurf_fff", -5.0)}): return
	r.zoom("")
	r.af("strooien")
	_leg_grapjes()

## Er sprong er een uit de oven. Bij een grappig broodje lacht Stip.
func _uit_de_oven(nr: int, wie: String) -> void:
	_doe("bakker", "klapt", 900)
	if wie in DeegBrood.GRAPPEN:
		r.paneel.hoofd.hop()
		r.hoor("giechel")
	if nr == 2: await r.zeg("bakker_wie_is_dat_nou")

func _bakker_strooit() -> void:
	_doe("bakker", "strooit", 1200)
	r.hoor("potje_rrrt")
	await r.pauze(0.5)

# ------------------------------------------------------------------ 3: wie blaast daar?

func _fff() -> void:
	_op_je_plek()
	await r.pauze(0.3)
	Bakkerij.fff(r)
	r.kijk_naar("kist")
	await r.pauze(0.6)
	r.zeg("wie_blaast_daar")                                 # het kind mag al tikken

func _kist() -> void:
	r.grapjes.erase("kist")
	_op_je_plek()
	Bakkerij.kist_open(r)
	r.zet("nabil", PLEK + "/nabil_kist", {"plaat": "nabil@broodkist"})
	_komt_omhoog("nabil")
	_doe("nabil", "schrik", 500)
	_doe("maatje", "schrik", 500)
	r.zoom("slurf")
	await r.pauze(0.5)
	await _zeg(["nabil_wat_doe_jij_daarin", "nabil_een_nieuw_bord", "nabil_maar_er_staat_iets"])
	if r.gestopt: return
	r.houding("nabil", "broodje")
	await _zeg("nabil_heet_dit_brood")
	if r.gestopt: return
	r.houding("nabil", "blaast")
	r.hoor("slurf_fff")
	await r.pauze(0.8)
	r.houding("nabil", "")
	r.zoom("")
	await _pet_terug()

func _pet_zweeft() -> void:
	if not await r.lok("tik:pet", _blaast, 1.8, 4.0): return
	await _pet_weer_omhoog()
	if r.gestopt: return
	r.kijk_naar("kist")
	r.zeg("kijk_goed_naar_zijn_slurf")                       # het kind mag al tikken

func _komt_omhoog(wie: String) -> void:
	var hij := _dier(wie)
	if hij == null or Hoofd.rust: return
	hij.lijf().position.y = 14.0
	hij.create_tween().tween_method(func(q: float) -> void: hij.offset_lucht = Vector2(0.0, 14.0 * (1.0 - q)), 0.0, 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Stip zet hem op zijn kop, en hij blaast hem er meteen weer af: daar blijft hij zweven.
func _pet_terug() -> void:
	if not r.op_plek(): return
	var van: Vector2 = _pet.position if is_instance_valid(_pet) and _pet.visible else Vector2(104, 270)
	if is_instance_valid(_pet): _pet.queue_free()
	_doe("maatje", "juich", 600)
	r.hoor("zwiep", -6.0)
	await _vliegt(Platen.ding(PLEK, "pet#0").tex, van, _pet_plek() + Vector2(0, 14))
	if r.gestopt: return
	r.hoor("plof", -6.0)
	r.houding("nabil", "pet_rust")
	await r.pauze(0.6)
	r.houding("nabil", "")
	Bakkerij.pet_zweeft(r)

func _pet_plek() -> Vector2: return r.wereld.vlak_van("pet").get_center() if r.wereld.ding("pet").get("naam", "niets") != "niets" else Vector2(r.kade["pet"][0], r.kade["pet"][1] - 8.0)

## Jij duwt hem op zijn kop. Fff: daar gaat hij weer.
func _pet_weer_omhoog() -> void:
	r.hoor("plof", -6.0)
	Bakkerij.pet_zweeft(r, false)
	_houd("nabil", "pet_rust")
	await r.pauze(0.45)
	_houd("nabil", "")
	Bakkerij.pet_zweeft(r)
	_blaast()
	await r.pauze(0.5)

func _blaast() -> void:
	r.hoor("slurf_fff", -3.0)
	_doe("nabil", "blaast", 900)
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", _pet_plek() + Vector2(0, 10), 3, 8.0)

# ------------------------------------------------------------------ 4: Faa

func _slurf() -> void:
	_op_je_plek()
	r.zoom("slurf")
	await r.pauze(0.4)
	Bakkerij.pet_zweeft(r, false)                            # de pet is zijn lichtje: anders zie je er twee
	await r.verschijn(FAA, "slurf", true)
	await r.zeg(["hij_heet_faa", "hij_zegt_f"])
	await r.klank("klank_faa")
	r.hoor("slurf_fff", -4.0)
	await r.zeg(["blaas_maar_mee", "roep_zijn_naam"])
	await r.nazeggen(FAA)
	if r.gestopt: return
	r.af("slurf")
	await r.naar_het_vlak()

func _faa() -> void:
	if not _net("slurf"): await r.zeg(["kijk_goed_naar_zijn_slurf", "hij_heet_faa"])
	if (await r.schrijf(FAA, "los", "gleuf", ["eerst_zijn_kop_dan_zijn_slurf"], ["lichtje_een_boven"])).is_empty(): return
	r.zoom("")
	r.eigen_geluid(FAA)                                      # zijn geluid begint pas op de klinker: anders hoor je de f van zijn naam niet
	await r.zeg("faa_is_thuis")
	await r.meeroepen(FAA)
	await r.thuis(FAA)
	if r.gestopt: return
	Bakkerij.pet_zweeft(r)
	r.af("faa")
	_op_je_plek()
	r.kijk_naar("kistbord")

func _bord() -> void:
	r.hoor("klop")                                           # zo doet een tik meteen iets
	await r.fluister(IN, "kistbord")

func _fie() -> void:
	if not _net("bord"): await r.fluister(IN, "kistbord")
	if not await r.schrijf_bord(IN, {"wie": ["kind", "er"], "hulp": "pijlen", "al": 2 if r.is_af("fie_0") else 0, "na": func(i: int) -> void: r.af("fie_%d" % i)}): return
	r._deed[IN] = true
	if await r.lees(IN, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("doosin")
	await r.zeg("fie_dat_is_in")
	if r.gestopt: return
	r.sluit_bord()
	r.wakker("kist")
	r.praten.fluisteraars.erase("kistbord")
	r.grapjes.erase("kistbord")
	await _zeg("nabil_dus_ging_ik_ergens_in")
	_doe("bakker", "schrik", 700)
	await _zeg("bakker_in_mijn_kist")

## Er komt een letter bij, en dan is het een olifant. Elke letter die er staat is bewaard: wie wegging gaat daar verder.
func _fiel() -> void:
	r.kijk_naar("kistbord")
	await r.zeg("dit_bord_is_nog_niet_af")
	if r.gestopt: return
	var al := r.is_af("fiel_2")
	if not al:
		await r.zeg("fluister:%s:kistbord" % OLIFANT)
		if not await r.woord_groeit(IN, OLIFANT): return
	if not await r.schrijf_bord(OLIFANT, {"al": 3 if al else 2, "hulp": "hoofd", "na": func(i: int) -> void: r.af("fiel_%d" % i)}): return
	r._deed[OLIFANT] = true
	r.opschrift("kist", OLIFANT, "alles")                    # op de kist staat het nu ook
	r.beeld("kistbord", "kistbord#heel")
	if await r.lees(OLIFANT, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("olifant")
	await r.zeg("fiel_dat_is_een_olifant")
	if r.gestopt: return
	r.sluit_bord()
	r.beeld("kistbord", "kistbord#heellicht")
	await r.pauze(0.25)
	await _kurk()
	await _zeg("nabil_ik_heb_drie_borden")
	if r.gestopt: return
	r.af("fiel")                                             # hier kan een kind ook stoppen
	_leg_grapjes()

## Plop! Nabil schiet uit de kist, en staat ineens recht.
func _kurk() -> void:
	Bakkerij.plop(r)
	if r.op_plek(): r.wereld.deeltjes().strooi("stof", Vector2(r.wereld.vlak_van("kist").get_center().x, 262), 10, 20.0)
	r.zet("nabil", PLEK + "/nabil", {"plaat": "nabil"})
	_doe("maatje", "schrik", 400)
	await r.springt("nabil", "kist", "nabil")
	_doe("nabil", "blij", 800)

# ------------------------------------------------------------------ 5: Taa gaat slapen

func _moe() -> void:
	r.kijk_naar_ons()
	r.paneel.boekje_open(TAA)
	await r.pauze(0.5)
	if not await _taa_stapt_uit(): return
	await r.zeg("wie_is_dat_roep_hem")
	if await r.roepen(TAA) == "": return
	r.zoom("taa")
	r.hoor("gaap")
	if is_instance_valid(r.figuur): r.figuur.doe("rek")
	_houd("bakker", "rolt")
	await r.pauze(0.5)
	r.zeg("taa_is_moe")                                      # terwijl het deeg rolt: anders kijkt het kind hier lang alleen maar toe
	await Bakkerij.rolt_op(r)
	_houd("bakker", "")
	if r.gestopt: return
	Bakkerij.wordt_donker(r)                                 # niemand wacht erop
	await _rolt_zich_op()
	await r.tot(r._vrij)
	r.hoor("marboeta_snurkt")
	await r.pauze(0.7)
	await r.zeg("nu_slaapt_hij")
	await r.klank("naam_" + ROL_TAA, false, ZACHT)
	await r.zeg(["zo_heet_hij_als_hij_slaapt", "zeg_het_heel_zachtjes"])
	await _heel_zachtjes()
	if r.gestopt: return
	r.af("moe")

## Uit het boekje, met een boog naar de tafel.
func _taa_stapt_uit() -> bool:
	if not r.op_plek(): return false
	var van: Control = r.paneel.vakje("speld/" + TAA)
	var hij := LetterFiguur.maak(TAA, float(r.kade["taa"]["hoog"]))
	hij.scale = Vector2.ONE * _schaal()
	hij.z_index = 4050
	hij.position = r.wereld.van_scherm(van.get_global_rect().get_center()) if van != null else _punt("taa")
	r.wereld.toneel().add_child(hij)
	r.figuur = hij
	r.hoor("zwiep")
	await hij.vlieg(_punt("taa"), 0.7)
	if not r.op_plek() or not is_instance_valid(hij): return false
	r.boekje_dicht()
	hij.doe("stuiter")
	r.hoor("letter_" + TAA)
	return true

## Zijn schaal krult om tot hij rond is, en zijn twee lichtjes blijven erboven hangen.
func _rolt_zich_op() -> void:
	var was := r.figuur
	if not r.op_plek() or not is_instance_valid(was): return
	r.figuur = null
	_leg_taa()
	if Hoofd.rust:
		was.queue_free()
		return
	was._straks = 30.0
	_taa.modulate.a = 0.0
	r.hoor("deeg_rolt", -8.0)
	var s := _taa.scale
	var t := _taa.create_tween()
	t.tween_property(was, "scale", s * Vector2(0.62, 1.1), 0.7).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(was, "rotation", -0.5, 0.7)
	t.tween_property(was, "modulate:a", 0.0, 0.25)
	t.parallel().tween_property(_taa, "modulate:a", 1.0, 0.2)
	t.parallel().tween_property(_taa, "scale", s, 0.5).from(s * Vector2(1.25, 0.75)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(was.queue_free)
	await r.tot(func() -> bool: return not t.is_running(), 2.5)

func _leg_taa() -> void:
	if is_instance_valid(_taa): _taa.queue_free()
	_taa = LetterFiguur.maak(ROL_TAA, float(r.kade["taa"]["hoog"]))
	_taa.slaapt = true
	_taa.scale = Vector2.ONE * _schaal()
	_taa.position = _punt("taa")
	_taa.z_index = 4000
	r.wereld.toneel().add_child(_taa)

## Het oor is open, en keurt alles goed: hij wordt nooit geroepen. Hoort het niets, dan gaat het verhaal gewoon verder. Roept het kind hard, dan doet hij een oog open, en slaapt verder.
func _heel_zachtjes() -> void:
	var klaar := [false, 0.0]
	var luister := func() -> void:
		while not klaar[0] and r.op_plek():
			klaar[1] = maxf(klaar[1], Oor.sterkte)
			await r.get_tree().process_frame
	luister.call()
	var zei := await r.antwoorden(5.0)
	klaar[0] = true
	if r.gestopt or not is_instance_valid(_taa): return
	if zei:
		_taa.doe("wiebel")
		r.paneel.hoofd.hop()
	if klaar[1] > HARD:
		_taa.gluurt = true
		await r.pauze(1.1)
		if is_instance_valid(_taa): _taa.gluurt = false
	await r.klank("naam_" + ROL_TAA, false, ZACHT)
	r.hoor("marboeta_snurkt", -4.0)
	await r.pauze(0.5)

func _slaapt() -> void:
	if not _net("moe"): await r.zeg(["nu_slaapt_hij", "zo_heet_hij_als_hij_slaapt"])
	if (await r.schrijf(ROL_TAA, "los", "gleuf", ["een_rondje_twee_lichtjes"], ["nog_twee_lichtjes_erboven"])).is_empty(): return
	if is_instance_valid(r.vlak) and is_instance_valid(_taa): await r.vlak.spring(Rect2(r.wereld.op_scherm(_taa.position) + _taa.vlak().position, _taa.vlak().size))
	r.sluit_vlak()
	await r.tot(r._vrij)
	r.hoor("marboeta_snurkt")
	if is_instance_valid(_taa): _taa.doe("wiebel")
	await r.pauze(0.8)
	r.zoom("")
	if r.gestopt: return
	Bakkerij.wordt_licht(r)
	r.af("slaapt")

# ------------------------------------------------------------------ 6: hoe heet jij?

func _vraag() -> void:
	_op_je_plek()
	await _zeg("nabil_waar_is_jouw_bord")
	r.zeg("bakker_alleen_mijn_brood")                        # het kind mag al tikken
	r.kijk_naar("vlagbrood")

func _vlag() -> void:
	r.grapjes.erase("vlagbrood")
	r.hoor("klop")
	if is_instance_valid(_taa): _taa.queue_free()            # hij rolt over de tafel, naar het vlaggetje
	r.toon_bord(GOED, _goud(GOED))
	if not await r.woord_groeit(GOED, CHAIRA, {"rolt": true}): return
	await r.zeg("hij_slaapt_altijd_achteraan")
	if await r.lees(CHAIRA, false) == "": return
	if is_instance_valid(r.bord): r.bord.toon_plaatje("gansmuts")
	await r.zeg("chajra_wie_is_dat")
	if r.gestopt: return
	r.sluit_bord()
	r.opschrift("vlag", CHAIRA, "alles")
	r.beeld("vlagbrood", "vlagbrood#licht")
	r.beeld("rolbrood", "niets")
	r.beeld("bakplaat", "bakplaat#0")                        # er is weer plaats, en nu ligt het rondje er ook wel eens op
	r.af("vlag")
	_leg_grapjes()

func _naam() -> void:
	_doe("bakker", "juich", 900)
	r.hoor("brood_gans", -4.0)
	await _zeg(["bakker_chaira_zo_heet_ik", "bakker_bijna_vergeten"])
	if not await r.lok("tik:vlagbrood", _glinstert.bind("vlagbrood")): return
	await _in_haar_muts()
	await _zeg("chaa_de_eerste_van_jouw_naam")

## Jij prikt het vlaggetje in haar muts.
func _in_haar_muts() -> void:
	r.grapjes.erase("vlagbrood")
	var van: Vector2 = r.wereld.vlak_van("vlagbrood").get_center() - Vector2(0, 14)
	if is_instance_valid(r._opschriften.get("vlag")): (r._opschriften["vlag"] as Node).queue_free()
	r.beeld("vlagbrood", "vlagbrood#kaal")
	r.hoor("plop_los")
	var haar := _dier("bakker")
	if haar != null: await _vliegt(Platen.ding(PLEK, "vlagbrood#doek").tex, van, haar.voet() + Vector2(10, -62))
	if r.gestopt: return
	r.hoor("plop")
	r.zet("bakker", PLEK + "/bakker", {"plaat": "bakker@vlag"})
	if r.op_plek() and _dier("bakker") != null: r.wereld.deeltjes().strooi("ster", _dier("bakker").voet() + Vector2(0, -58), 10, 16.0)
	_doe("bakker", "trots", 1400)

# ------------------------------------------------------------------ 7: jij past op de winkel

## De bakker is moe, en gaat even liggen. Er komen drie klanten, en ze willen de letters van dit verhaal: letterbroden bakken (kern/regie/bakken.gd), kort. Doet het kind niets, dan helpt Stip, en met
## het vinkje kan het er altijd uit: het verhaal gaat hoe dan ook verder.
func _winkel() -> void:
	r.kijk_naar_ons()
	_doe("bakker", "gaapt", 1200)
	r.hoor("gaap", -6.0)
	await r.pauze(0.7)
	if r.gestopt: return
	await r.bakken({"bestellingen": Bakken.kort(KLANTEN, VAN_NU), "vakken": 1, "rondes": 1, "avond": true, "baktijd": BAKT_S})
	if r.op_plek(): _doe("bakker", "trots", 900)

# ------------------------------------------------------------------ 8: vanavond, op de kade

func _avond() -> void:
	_doe("bakker", "veegt", 1300)
	await _zeg("bakker_vanavond_op_de_kade")
	if r.gestopt: return
	await _tilt_op()
	if not await r.lok("tik:tafel", _glinstert.bind("tafel")): return
	await _broodje()
	await _zeg(["op_de_kade_hangt_nog_een_bord", "weet_je_het_nog_dat_grote"])
	if r.gestopt: return
	r.paneel.gloei(["goudverf"])
	r.paneel.hup("tas/goudverf")
	r.hoor("glinster")
	await r.pauze(0.9)

## De kist zit nu vol brood, en Nabil neemt hem op zijn kop. Zijn bord gaat mee.
class Draagt extends Sprite2D:
	var r: Regie
	var af := 1.0                                            ## 1 = op de grond, 0 = op zijn kop
	func _process(_dt: float) -> void:
		var hij: Node2D = r.wereld.dier("nabil") if is_instance_valid(r) and r.op_plek() else null
		if hij == null: return
		var wip := roundf(absf(sin(Time.get_ticks_msec() * 0.004)) * 2.0) if af <= 0.0 and not Hoofd.rust else 0.0
		position = (VOL.lerp(hij.voet() + OP_ZIJN_KOP, 1.0 - af) - Vector2(0.0, wip)).round()

func _tilt_op() -> void:
	Bakkerij.kist_vol(r)
	r.hoor("kist_open")
	if is_instance_valid(r._opschriften.get("kist")): (r._opschriften["kist"] as Node).queue_free()
	await r.pauze(0.5)
	if not r.op_plek(): return
	var plaat := Platen.ding(PLEK, "kist#vol")
	var kist := Draagt.new()
	kist.r = r
	kist.texture = plaat.tex
	kist.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	kist.z_index = 2980                                      # onder het donker (Ovenlicht), zoals alles wat er staat
	kist.position = VOL
	r.wereld.toneel().add_child(kist)
	Bakkerij.kist_weg(r)
	r.hoor("zwiep", -4.0)
	_doe("nabil", "juich", 700)
	if Hoofd.rust: kist.af = 0.0
	else:
		var t := kist.create_tween()
		t.tween_property(kist, "af", 0.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await r.tot(func() -> bool: return not t.is_running(), 2.0)
	r.hoor("plof", -8.0)

## Jij pakt een broodje, en Stip neemt het bolletje dat eraf rolt.
func _broodje() -> void:
	if _dier("speler") == null or _dier("maatje") == null: return
	r.kijk_naar_ons()
	var ik: Vector2 = _dier("speler").voet() + Vector2(0, -24)
	var zij: Vector2 = _dier("maatje").voet() + Vector2(0, -20)
	r.hoor("plop_los", -4.0)
	await _vliegt(StrooiVlak.rond_brood(7), Vector2(166, 232), ik, 0.5)
	r.hoor("hap_korst")
	_doe("speler", "blij", 900)
	r.hoor("pit_rolt", -8.0)
	await _vliegt(StrooiVlak.rond_brood(3), ik, zij, 0.45, 12.0)
	r.hoor("hap", -6.0)
	_doe("maatje", "juich", 800)
	if r.op_plek(): r.wereld.deeltjes().strooi("kruimel", ik, 5, 6.0)
	await r.pauze(0.5)

# ------------------------------------------------------------------ klaarzetten

## Wat er in dit hoofdstukje in beeld komt, in stukjes van een beeld (Hoofd.laad_vooruit).
static func vooruit() -> Array[Callable]:
	var hier := Platen.punten(PLEK)
	var uit := Reis.vooruit([PLEK], ["bakker", "bakker@vlag", "nabil", "nabil@broodkist"])
	uit.append_array(load("res://kern/regie/strooien.gd").klaar())
	uit.append_array(load("res://kern/regie/bakken.gd").klaar())
	uit.append_array(Roepen.vooruit([], hier, [["raam", LEKKER], ["kist", IN], ["kist", OLIFANT], ["vlag", GOED]]))
	for q: Array in [[FAA, "slurf"], [TAA, "taa"], [ROL_TAA, "taa"]]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(q[0], float(hier[q[1]]["hoog"]))))
	for l: String in [FAA, ROL_TAA]:
		uit.append(func(bij: Control) -> void:
			var v := TekenVlak.new()
			v.size = Regie.maten(bij.size)["vlak"].size.round()
			bij.add_child(v)
			v.vraag(l, "los", "gleuf"))
	uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(FAA + "_los", hoog))
	uit.append_array(load("res://kern/regie/bordwerk.gd").vooruit([IN, OLIFANT]))
	for woord: String in [LEKKER, IN, OLIFANT, CHAIRA]: for stand: String in ["dof", "goud"]: uit.append(func(bij: Control) -> void:
		var b := Bord.new()
		b.size = Regie.maten(bij.size)["bord"]
		bij.add_child(b)
		b.zet(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return stand)))
	for plaatje: String in ["mond", "doosin", "olifant", "gansmuts"]: uit.append(func(bij: Control) -> void:
		var t := TextureRect.new()
		t.texture = Platen.plaat("licht", plaatje).tex
		bij.add_child(t))
	for namen: Array in [["oven_gloeit", "ovendeur_open", "deeg_tik", "potje_rrrt", "schep_over"], ["brood_plof", "bakplaat", "slurf_fff", "kist_wipt"], ["kist_open", "kurk", "letter_faa", "deeg_rolt"], ["gaap", "marboeta_snurkt", "hap_korst", "einde"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	return uit
