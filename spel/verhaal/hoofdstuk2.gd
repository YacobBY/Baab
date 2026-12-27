# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 2. Het plein: Noen en de deur van Baba. Wat er gebeurt staat in docs/VERHAAL.md; de nummers hieronder zijn die van de stappen daar.
## Het begint op de kade, en speelt daarna op het plein. Zolang het verhaal op iets wacht mag het kind heen en weer lopen (kern/regie/reis.gd).

const BAA := "baa"
const ALIF := "alif"
const NOEN := "noen"
const GOUD := ["goud", "goud", "goud"]
const BORDEN := {"raam": "naafidha", "bakker": "choebz", "fontein": "maa_hamza"}      ## de donkere borden van het plein: hier slapen de letters
## Van dichtbij: [x in het midden, zoveel kunstpixels boven uit beeld op een telefoon, en op een tablet, en hoe dichtbij (anders 2)].
const BIJ_ALLEMAAL := [102.0, 62.0, 98.0, 1.5]      ## Nabil voor de deur, Baba in zijn raam, en jij en Stip ernaast, met haar staart: wie er praat is te zien
const BIJ_DE_DEUR := [77.0, 88.0, 108.0]      ## de deur met zijn bord, en wie ervoor staat
const BIJ_HET_LEZEN := [102.0, 0.0, 0.0]      ## boven het grote bord is dan alleen lucht: daar komt het plaatje van licht
const NAAST_BABA := [178.0, 0.0, 0.0]         ## net zo, en Baba in zijn raam valt erbuiten: anders hupt Stip op haar plank voor zijn gezicht langs
const BIJ_NABIL := [112.0, 88.0, 112.0]       ## Nabil naast de deur, met jou en Stip voor hem
const BIJ_ZIJN_POOT := [86.0, 88.0, 108.0]    ## Baba met de kwast, en jullie ernaast
const OP_DE_SCHOORSTEEN := {"hoog": 74.0, "letter": [64, 56]}      ## daar wordt het nest een letter: even groot, en op dezelfde plek
const NAAST_NABIL := {"speler": Vector2(46, 38), "maatje": Vector2(56.5, 36.5)}         ## zo staat er niemand voor hem
const VOOR_DE_DEUR := {"speler": Vector2(29.25, 46.25), "maatje": Vector2(38.25, 36.25)}      ## en zo passen jullie met Baba in een beeld, ook de staart van Stip. Zij staat een halve stap achter je: dan valt haar oor niet voor je gezicht
const NABIL_STAAT_OPZIJ := {"speler": Vector2(41.25, 41.25), "maatje": Vector2(29.5, 46)}      ## andersom: jullie kijken dan allebei naar hem, en zo komt de staart van Stip niet voor jouw gezicht
const BIJ_DE_KWAST := {"speler": Vector2(33.5, 42.5), "maatje": Vector2(44.5, 38.5)}      ## een stapje opzij: dan is de kwast die hij je voorhoudt helemaal te zien
const BIJ_ZIJN_PET := {"maatje": Vector2(52.25, 33.75)}      ## naast jou, voor de voeten van Nabil, en helemaal in beeld, ook op een tablet
const BIJ_DE_STEEG := {"speler": Vector2(18.75, 13.25), "maatje": Vector2(32, 8)}      ## en zo staat de grote letter van je tas voor niemand, ook niet op een tablet
const ACHTER_DE_FONTEIN := [Vector2(40, 12), Vector2(54, 9.5), Vector2(66, 6)]      ## zo loopt Nabil naar de poort: niet achter Stip of het bord van de fontein, met zijn pet goed te zien
var r: Regie
var baba: Kijkgat.Stuk                 ## Baba in zijn raam; null = daar is hij niet

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"kade": _kade, "plein": _plein}
	if r.van_voren():
		r.zet("nabil", "plein/nabil_deur", {"plaat": "nabil@kaal", "houding": "leest"})
		r.sluit("werkplaats", "dicht_eerst_het_bord")
	await r.begin("kade")
	await r.taken([
		r.taak("roep_1", "kade", "vanzelf", _roep_eerst).los().tenzij(r.is_af.bind("nabil")),
		r.taak("roep_2", "kade", "vanzelf", _roep).na("roep_1").los().tenzij(r.is_af.bind("nabil")),
		_vaart(BAA), _vaart(ALIF), _zeil(BAA), _zeil(ALIF),
		r.taak("dag_nabil", "plein", "vanzelf", _dag_nabil).los().tenzij(r.is_af.bind("nabil")),
		r.taak("nabil", "plein", ["dier:nabil", "tik:deurbord"], _nabil, ["hint_bij_de_deur", "hint_grijze_rug"]).zegt("nabil_de_bootjes"),
		r.taak("raam", "plein", "tik:raam", _raam, ["hint_bij_de_deur"]).na("nabil").zegt("zie_je_dat_raam").gloeit().anders_vanzelf(),
		r.taak("fluister", "plein", "vanzelf", _fluister).na("raam").los().tenzij(r.is_af.bind("nest")),
		r.taak("nest", "plein", "tik:nest", _nest, ["hint_omhoog", "hint_schoorsteen"]).na("raam").zegt("wie_heeft_er_een_boven").gloeit(),
		r.taak("wek", "plein", "vanzelf", _wek).na("nest"),
		r.taak("muur", "plein", "vanzelf", _muur).na("wek"),
		r.taak("deur", "plein", "vanzelf", _deur).na("muur"),
		r.taak("pet_vinden", "kade", "tik:kruk", _pak_de_pet, ["hint_lege_kruk"]).na("deur").zegt("hint_lege_kruk").tenzij(func() -> bool: return Staat.heeft("pet") or r.is_af("pet")),
		r.taak("pet", "plein", "geef:pet>nabil", _pet, ["hint_bij_de_deur", "hint_bij_nabil"]).na("deur").zegt("nabil_waar_is_mijn_pet"),
		r.taak("baba", "plein", "tik:deur", _baba, ["hint_bij_de_deur"]).na("pet").zegt("wie_staat_daar").gloeit().anders_vanzelf(),
		r.taak("kwast", "plein", "dier:baba", _kwast, ["hint_bij_de_deur", "hint_bij_baba"]).na("baba").zegt("baba_jouw_kwast").anders_vanzelf().tenzij(Staat.heeft.bind("kwast")),
		r.taak("verf", "plein", "vanzelf", _verf).na("kwast"),
	])
	await r.slot()

# ------------------------------------------------------------------ wie er kijkt, en waarnaar

func _dier(wie: String) -> Node2D: return r.wereld.dier(wie) if r.op_plek() else null

func _doe(wie: String, wat: String, ms := 900) -> void:
	var d := _dier(wie)
	if d != null: d.doe(wat, ms)

## Alleen voor nu: komt het kind later terug, dan staat hij er weer zoals r.zet en r.houding zeiden. `kant` 0 = naar ons toe, 2 = met zijn rug naar ons.
func _sta(wie: String, houding: String, kant: int) -> void:
	var d := _dier(wie)
	if d == null: return
	d.draai(kant)
	d.houding = houding

## Waar iemand is, in kunstpixels: een dier, Baba in zijn raam, of een ding.
func _punt(wie: String) -> Vector2:
	var d := _dier("maatje" if wie == "stip" else wie)
	if d != null: return d.voet()
	if wie == "baba" and is_instance_valid(baba): return baba.position + Vector2(0.0, -20.0)
	return r.wereld.vlak_van(wie).get_center() if r.op_plek() else Vector2.INF

func _kijk(wie: Array, naar: String) -> void:
	var p := _punt(naar)
	for id: String in wie: if p != Vector2.INF and _dier(id) != null and not _dier(id).loopt(): _dier(id).kijk_naar(p, true)

var _horen := {}                       ## waar jij en Stip staan zolang het beeld dichtbij is; leeg = maakt niet uit
const TE_VER := 14.0                   ## voxels
## Jij en Stip lopen erheen. `naar`: daar kijken jullie naar als jullie er zijn; "ons" = naar het kind.
func _ga_staan(waar: Dictionary, naar := "") -> void:
	_horen = waar
	if r.op_plek(): for wie: String in waar: _loop_en_kijk(wie, waar[wie], naar)

func _loop_en_kijk(wie: String, waar: Vector2, naar: String) -> void:
	if not await r.wereld.loop(wie, waar) or naar == "" or r.gestopt or _dier(wie) == null or _horen.get(wie) != waar: return
	if naar == "ons": r.naar_ons(wie)
	else: _kijk([wie], naar)

## Dit gebeurt over zoveel tellen, terwijl het verhaal doorgaat.
func _straks(s: float, wat: Callable) -> void:
	await r.pauze(s)
	if not r.gestopt and r.op_plek(): wat.call()

## Tikt het kind ergens anders terwijl er iemand praat, dan loopt het konijn erheen, met Stip erachteraan, en van dichtbij staan ze dan zo buiten beeld. Bij de volgende zin
## komen ze terug: anders praat Baba tegen niemand.
func _blijf_in_beeld() -> void:
	if not r.op_plek() or r.wereld._zoom.z <= 1.0: return
	for wie: String in _horen: if _dier(wie) != null and _dier(wie).voxel.distance_to(_horen[wie]) > TE_VER: r.wereld.loop(wie, _horen[wie])

## Zegt deze zinnen, een voor een. Jij en Stip kijken steeds naar wie er praat.
func _zeg(ids: Array) -> void:
	for id: String in ids:
		if r.gestopt: return
		_blijf_in_beeld()
		var wie := id.get_slice(":", 1) if ":" in id else str(Zinnen.van(id)["wie"])
		_kijk(["speler"] if wie == "stip" else ["speler", "maatje"], wie)
		await r.zeg(id)

## Van dichtbij. Staat het beeld dat al, dan schuift het erheen.
func _dichtbij(waar: Array) -> void:
	if not r.op_plek(): return
	var w := r.wereld
	var was: float = w._zoom_op
	var keer: float = waar[3] if waar.size() > 3 else 2.0
	var op: float = (waar[2] if w.ruim() else waar[1]) / (keer - 1.0)      # de wereld schuift bij 2 keer alles, en bij minder dichtbij een deel ervan
	var dicht: bool = w._zoom.z > 1.0
	w.van_dichtbij(keer, waar[0], op)
	if not dicht or Hoofd.rust or was == op: return
	w.create_tween().tween_method(func(q: float) -> void:
		w._zoom_op = q
		w._zet_camera(), was, op, 0.5).set_trans(Tween.TRANS_SINE)

# ------------------------------------------------------------------ de kade

func _kade() -> void:
	r.grapjes = {
		"kruk": _kruk, "pet": _kruk, "sloep": _sloep,
		"stadsbord": ["zo_heet_de_stad", "lees_jij_later_voor"],
		"toren": ["de_lamp_is_uit"],
		"poortbord": _lees_bord.bind("baab"),
	}
	if Staat.heeft("pet") or r.is_af("pet"): _kale_kruk()
	r.beeld("poort", "poort#open")
	r.geen_grapje("poort")                               # die rammelde alleen toen ze dicht was
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", "manaara")
	r.zet_bootje(BAA, "bananen", 0)
	r.zet_bootje(ALIF, "kist", 1)

## 1. Waar het verhaal was, en wat er al is. Was het kind al even op het plein, dan alleen het tweede.
func _roep_eerst() -> void:
	if not r.is_af("op_het_plein"):
		r.kijk_naar("poort")
		await r.zeg("poort_is_open")
		if r.gestopt: return
		r.kijk_naar_ons()
	r.zoom("zee")
	await r.zeg("roep_eerst_de_bootjes")
	await _roep()

## 2 en 3. Het kind roept, en het bootje dat het oor hoorde mag komen.
func _roep() -> void:
	var over: Array = [BAA, ALIF].filter(func(l: String) -> bool: return not r.is_af("riep_" + l))
	if over.is_empty(): return
	r.zoom("zee")
	if over.size() == 1: await r.zeg("daar_wacht_er_nog_een")
	var l := await r.roep_bootjes(over)
	if l != "": r.af("riep_" + l)

## Het bootje dat net geroepen is komt vanzelf.
func _vaart(l: String) -> Wachten.Taak: return r.taak("boot_" + l, "kade", "vanzelf", _boot.bind(l)).hoeft_niet().tenzij(func() -> bool: return not r.is_af("riep_" + l))

## Is het verhaal al verder, dan vraagt Stip niet meer om de bootjes. Tikt het kind op een zeil, dan mag het dat nog roepen.
func _zeil(l: String) -> Wachten.Taak: return r.taak("zeil_" + l, "kade", "bootje:" + l, _roep_dit.bind(l)).hoeft_niet().tenzij(func() -> bool: return r.is_af("riep_" + l) or not r.is_af("nabil"))

func _roep_dit(l: String) -> void:
	r.zoom("zee")
	await r.zeg("roep_zijn_naam")
	if await r.roep_bootjes([l]) == l: r.af("riep_" + l)

func _boot(l: String) -> void:
	var b := await r.vaart_binnen(l, 0 if l == BAA else 1)
	if r.gestopt or b == null: return
	var gezegd := [false]
	var zin := func() -> void:
		await r.zeg("bananen_voor_nabil" if l == BAA else "kist_met_niks")
		gezegd[0] = true
	zin.call()
	if l == BAA:
		await r.pauze(0.7)
		await r.uitladen(b)
	else: await _krab(b)
	await r.tot(func() -> bool: return gezegd[0], 9.0)
	if r.is_af("riep_baa") and r.is_af("riep_alif") and not r.is_af("nabil"): r._wijs_aan("uitgang:plein")      # daar gaat het verder

const KRAB_LOOPT := [[-13, 1], [-13, 1], [-13, 1], [-13, 1], [0, -15], [0, -15], [0, -15], [0, -15], [0, -15]]
## Er staat een lege kist aan dek. De krab van de kade ziet dat wel zitten: hij klimt uit de zijne, schuifelt tussen jou en Stip door, en springt erin.
func _krab(b: Bootje) -> void:
	await r.pauze(0.3)
	if r.gestopt: return
	var stappen: Array = [{"beeld": "krab#staat", "schuif": [0, -12], "ms": 150}, {"geluid": "plop"}, {"beeld": "krab#loopt0", "schuif": [-22, 20], "ms": 150}, {"geluid": "klik"}]
	for i in KRAB_LOOPT.size(): stappen.append({"beeld": "krab#loopt%d" % (i % 2), "schuif": KRAB_LOOPT[i], "ms": 85})
	stappen.append_array([{"geluid": "zwiep"}, {"beeld": "krab#staat", "schuif": [-19, -58], "ms": 260}])
	for wie: String in ["speler", "maatje"]: _doe(wie, "schrik", 500)
	await r.toon("krab", stappen)
	if r.gestopt or not is_instance_valid(b): return
	r.toon_ding("krab", false)
	b.lading = "krab"
	r.reis.haven.binnen["kade/alif"]["lading"] = "krab"
	b.hop()
	r.hoor("klik")
	for wie: String in ["speler", "maatje"]: if _dier(wie) != null: _dier(wie).kijk_naar(b.dek(), true)

## De pet ligt op de kruk; wie hem ziet neemt hem mee, ook als er nog niemand om vroeg.
var _pakt_pet := false
func _kruk() -> void:
	if Staat.heeft("pet") or r.is_af("pet") or _pakt_pet: return r.tussendoor(["kruk_van_nabil"])
	r.tussendoor(["kruk_van_nabil", "he_zijn_pet"])
	await r.pauze(1.2)
	await _neem_pet()

func _neem_pet() -> void:
	if not r.op_plek() or r.reis.plek != "kade" or _pakt_pet or Staat.heeft("pet"): return      # het kind kan alweer weggelopen zijn
	_pakt_pet = true
	var van: Vector2 = r.wereld.vlak_van("pet").get_center()
	_kale_kruk()
	await r.krijg("pet", van)
	_pakt_pet = false

## Alleen de pet is weg: op de kruk tikken kan nog steeds. Zijn grapje is er een met de pet, en die kwam daarna gewoon weer terug: dat doet hij dus niet meer.
func _kale_kruk() -> void:
	r.wereld.ding("pet")["s"].hide()
	r.geen_grapje("kruk")

func _pak_de_pet() -> void:
	r.zeg("he_zijn_pet")
	await r.pauze(0.1)
	await r.tot(func() -> bool: return not r.wereld.ding("pet").get("bezig", false), 1.5)      # hij maakt eerst zijn hupje af
	await _neem_pet()

## De sloep laat even zien welke letter ze is.
func _sloep() -> void:
	if not _kan_nu(): return
	var baa: LetterFiguur = await r.verschijn(BAA, "sloep", true)
	if baa == null or r.figuur != baa: return
	await r.naam_en_klank(BAA, true)
	if r.figuur == baa: r.weg_met_figuur()

# ------------------------------------------------------------------ het plein

func _plein() -> void:
	r.grapjes = {"nabil": _tik_nabil, "nest": _tik_nest, "bankje": _bankje, "raam": _tik_raam, "deurbord": func() -> void: _lees_bord("baab" if r.is_af("puntje") else "naab")}
	for b: String in BORDEN:
		r.opschrift(b, BORDEN[b])
		r.grapjes[b + "bord"] = _slapend_bord
	r.opschrift("deur", "baab" if r.is_af("puntje") else "naab", "alles")
	for d: String in ["nest", "deurbord", "raam"]: r.wereld.sta_bij(d, r.wereld.staplek("nest"))      # naast Nabil: van daar zie je ze alle drie
	r.wereld.sta_bij("deur", VOOR_DE_DEUR["speler"])
	for q: Array in [["stip_deur", VOOR_DE_DEUR], ["stip_baba", BIJ_DE_KWAST]]: r.wereld.plek["staan"][q[0]] = [q[1]["maatje"].x, q[1]["maatje"].y, 3]      # wijst Stip de deur of Baba aan, dan van waar ze al staat: ergens anders valt ze van dichtbij half buiten beeld
	r.wereld.uitgang.connect(func(u: String) -> void: if u == "werkplaats": r.wachten.getikt("tik", "deur"))      # wie naast de deur tikt bedoelt haar ook
	r.kade = r.kade.merged({"nest": r.kade["nest"].merged(OP_DE_SCHOORSTEEN, true)}, true)
	baba = null
	_klopt = ""
	if r.is_af("nabil"): r.geen_grapje("raam")
	if r.is_af("nabil") and not r.is_af("raam"): _laat_kloppen("raam")
	if r.is_af("raam") and not r.is_af("pet"): _zet_baba()
	if r.is_af("pet") and not r.is_af("baba"): _laat_kloppen("deur")
	if r.is_af("baba") and not r.is_af("kwast") and not Staat.heeft("kwast"): _houdt_voor()
	r.praten.laatste.merge({"baba": "baba_jouw_kwast" if r.is_af("baba") else "baba_kan_er_niet_uit", "nabil": "nabil_waar_is_mijn_pet" if r.is_af("deur") else "nabil_maar_het_staat_er" if r.is_af("raam") else "nabil_kan_niet_weg"})      # was het spel even dicht, dan weten ze nog wat ze zeiden
	if r.is_af("muur"): r.geen_grapje("bakkerluik")
	if r.is_af("deur") and not r.is_af("pet"):               # wie hier binnenkomt hoort eerst wat er mist, en dan pas waar het is
		r.wachten.hervat = false
		r.tussendoor(["nabil_waar_is_mijn_pet"])
	if not r.is_af("op_het_plein"): r.af("op_het_plein")
	_nabil_lokt()

## Is er plaats voor iets leuks? Praat er iemand, of vertelt Stip net iets, dan niet.
func _kan_nu() -> bool: return r.op_plek() and not r.bezig() and r.wachten.wacht_nu and r.wachten._los == null

## Een tik op een bord dat al licht geeft: het komt naar je toe en leest zichzelf voor, eerst de namen, dan de stukjes, dan het woord. Loopt het kind intussen weg, of gaat het verhaal
## verder, dan is het bord meteen weg.
func _lees_bord(woord: String) -> void:
	if not _kan_nu(): return
	var w := r.wereld
	r.toon_bord(woord, GOUD)
	var hier := [r.bord, false]                          # het bord, en of het uitgelezen is
	var lees := func() -> void:
		await r.pauze(0.4)
		if is_instance_valid(hier[0]): await hier[0].lees_voor(["namen", "stukjes", "woord"])
		await r.pauze(1.2)
		hier[1] = true
	lees.call()
	while not hier[1] and not r.gestopt and is_instance_valid(w) and w == r.wereld and r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == "": await r.get_tree().process_frame
	if not is_instance_valid(hier[0]) or r.bord != hier[0]: return
	r.bord.stop_voorlezen()
	r.sluit_bord()

## Een donker bord: de letters die nog slapen brommen.
func _slapend_bord() -> void:
	r.brom()
	r.tussendoor(["die_slapen_nog"])

## Stip gaat er even op zitten, en veert meteen weer op.
func _bankje() -> void:
	if not _kan_nu(): return
	var w := r.wereld
	w._nieuw("")                                         # anders loopt ze eerst met jou mee
	if not await w.loop("maatje", "stip_bankje") or not is_instance_valid(w): return
	await r.pauze(0.45)
	if not is_instance_valid(w) or w != r.wereld or _dier("maatje") == null or _dier("maatje").loopt(): return
	r.hoor("boing")
	r.loop("maatje", "maatje")

## Noen is wakker: hij neuriet zijn naam.
func _tik_nest() -> void:
	if not Staat.is_thuis(NOEN): return
	r.hoor("letter_noen")
	r.klank("naam_" + NOEN, true)

## Zolang het bord fout is roept hij het nog eens; daarna wipt hij alleen.
func _tik_raam() -> void:
	if not is_instance_valid(baba): return
	if r.is_af("puntje"): _baba_wipt(1)                  # nu staat er deur: hij kan er zo uit
	else: r.praten.getikt("baba")

## Wacht het verhaal op een tik op Nabil, dan licht hij zacht op: een dier kan niet gloeien zoals een ding. Vraagt hij om zijn pet en zit die in de tas, dan hupt hij daar.
## En staat hij voor de deur en keek hij even naar iets anders, dan gaat hij daarna weer verder met lezen.
const HUP_S := 2.5
func _nabil_lokt() -> void:
	var w := r.wereld
	var s := 0.0
	var om := 0.0                                        # zo lang kijkt hij al ergens anders naar
	while is_instance_valid(r) and not r._uit and is_instance_valid(w):
		var n: Node2D = w.dier("nabil")
		var wacht: bool = n != null and r._wacht["soort"] == "tik" and r._wacht["wat"] == "dier:nabil" and r._spreekt == ""
		if wacht and r.is_af("deur") and (s == 0.0 or int(s / HUP_S) != int((s - w.get_process_delta_time()) / HUP_S)): r.paneel.hup("tas/pet")
		if n != null and (wacht or s > 0.0): n.licht = 0.3 - 0.3 * cos(s * 3.4) if wacht else 0.0
		s = s + w.get_process_delta_time() if wacht else 0.0
		om = om + w.get_process_delta_time() if n != null and n.houding == "leest" and n.kijkt != 2 and not n.loopt() else 0.0
		if om > HUP_S: n.draai(2)
		await w.get_tree().process_frame

# ------------------------------------------------------------------ Baba in zijn raam

const ROEPT := ["baba_mijn_deur", "baba_kan_er_niet_uit"]      ## dit roept hij, met grote ogen, en hij trilt ervan
var _tril: Tween
var _raam_plek := Vector2.ZERO         ## daar hangt hij. Niet uit r.kade: is het kind net op de kade, dan staan daar de punten van de kade in
func _baba_praat(ja: bool) -> void:
	if not is_instance_valid(baba) or not r.kade.has("raam"): return      # het kind liep net door de poort: hij maakt zijn zin af, maar zijn raam is er niet meer
	var roept: bool = r._spreekt in ROEPT
	baba.wissel(("baba/raam#schrik" if roept else "baba/raam_praat") if ja else "baba/raam#0")
	_baba_wipt(0 if ja and roept else -1)

## Zoveel keer op en neer; 0 = tot hij uitgepraat is, en -1 = niet meer.
func _baba_wipt(keer: int) -> void:
	if _tril != null: _tril.kill()
	_tril = null
	baba.position = _raam_plek
	if Hoofd.rust or keer < 0: return
	_tril = baba.create_tween().set_loops(keer)
	for y: float in [-2.0, 0.0]:
		_tril.tween_property(baba, "position", _raam_plek + Vector2(0.0, y), 0.03)
		_tril.tween_interval(0.07)

## Hij leunt over zijn bloembak. `springt`: hij schiet er ineens uit, met grote ogen.
func _zet_baba(springt := false) -> void:
	var punt: Array = r.kade["raam"]["wie"]
	_raam_plek = Vector2(punt[0], punt[1])
	r.laat_praten("baba", _baba_praat)
	if not springt or Hoofd.rust:
		baba = Kijkgat.los(r.wereld, "baba/raam#0", punt)
		return
	var gat := Kijkgat.maak(r.wereld, punt[1])
	baba = gat.hang("baba/raam#schrik", punt)
	await gat.omhoog(baba, 0.0, 0.18)
	if is_instance_valid(gat) and is_instance_valid(baba): gat.laat_los(baba)

## En hij duikt weer naar binnen.
func _baba_duikt() -> void:
	r.laat_praten("baba")
	if not is_instance_valid(baba): return
	if _tril != null: _tril.kill()
	var gat := Kijkgat.maak(r.wereld, _raam_plek.y)
	r.hoor("zwiep", -6.0)
	await gat.omlaag(baba, 0.0, 0.25)
	if is_instance_valid(gat): gat.queue_free()
	baba = null

# ------------------------------------------------------------------ 1 tot 4: Nabil

func _dag_nabil() -> void:
	_kijk(["speler", "maatje"], "nabil")
	await r.zeg("dat_is_nabil")
	if r.gestopt: return
	_kijk(["speler", "maatje"], "nabil")                 # daarnet liepen ze nog
	_doe("maatje", "wuif", 1200)
	await r.zeg("nabil_de_bootjes")

func _nabil() -> void:
	_sta("nabil", "leest", 2)                            # met zijn rug naar ons; hij draait alleen zijn hoofd om
	await r.groet("nabil", "marhaban")
	_doe("maatje", "wuif", 1000)
	await _zeg(["hallo_nabil", "nabil_kan_niet_weg"])
	_ga_staan(NAAST_NABIL, "nabil")                      # van dichtbij staat Stip anders half buiten beeld
	_dichtbij(BIJ_ALLEMAAL)
	await _zeg(["nabil_kijk_wat_hier_staat"])
	await _bord_leest("naab")
	await r.zeg("nabil_slagtand_twee")
	if r.gestopt: return
	_sta("nabil", "blij", 0)                             # kijk maar: twee
	_dichtbij(BIJ_ALLEMAAL)
	r.sluit_bord()
	r.hoor("slurf")
	await _zeg(["nabil_ze_bedoelen_mij"])
	if r.gestopt: return
	# en dan klopt er iemand op het glas. Het kind doet het raam open
	r.geen_grapje("raam")
	_laat_kloppen("raam")
	await r.pauze(0.6)
	_sta("nabil", "", 0)
	_kijk(["nabil", "speler", "maatje"], "raam")
	_doe("maatje", "wijs", 1600)
	await r.zeg("zie_je_dat_raam")

## Het bord van de plek komt groot naar je toe, en leest zichzelf voor.
func _bord_leest(woord: String) -> void:
	if r.gestopt: return
	_dichtbij(BIJ_HET_LEZEN)
	r.toon_bord(woord, GOUD)
	await r.pauze(0.5)
	if r.gestopt or r.bord == null: return
	await r.bord.lees_voor(["namen", "stukjes", "woord"])
	await r.pauze(0.3)
	_licht_blijft()

## Het plaatje van licht blijft boven het bord hangen zolang iemand het er nog over heeft.
func _licht_blijft() -> void: if r.bord != null and is_instance_valid(r.bord): r.bord.toon_plaatje(str(Woorden.woord(r.bord.woord)["plaatje"]))

## Er klopt iemand, van binnen: op het glas, met een staart die heen en weer zwiept, of op de deur. Dat blijft hij doen tot het kind opendoet; praat er iemand, dan wacht hij even.
const KLOP_S := 1.8
const STAART := ["raam#staart0", "raam#staart1", "raam#staart0", "raam#staart1", "raam#dicht"]
var _klopt := ""                       ## daar klopt hij nu op
func _laat_kloppen(ding: String) -> void:
	_klopt = ding
	var hier: int = r.wereld.get_instance_id()
	var nog := func() -> bool: return _klopt == ding and r.op_plek() and r.wereld.get_instance_id() == hier
	while nog.call():
		for i in STAART.size():
			if i < 2:                                        # klop klop
				r.hoor("klop")
				r.wereld._schok(r.wereld.ding(ding))
			if ding == "raam": r.wereld.zet_beeld(ding, STAART[i])
			await r.pauze(0.24)
			if not nog.call(): return
		await r.pauze(KLOP_S)
		await r.tot(func() -> bool: return r._spreekt == "" or not nog.call())

## Het raam vliegt open.
func _raam() -> void:
	_klopt = ""
	_ga_staan(NAAST_NABIL)
	_dichtbij(BIJ_ALLEMAAL)
	r.hoor("luik_open")
	r.beeld("raam", "raam#open")
	_sta("nabil", "", 0)
	for wie: String in ["nabil", "speler", "maatje"]: _doe(wie, "schrik", 900)
	_straks(1.0, func() -> void: if _dier("nabil") != null and _dier("nabil").houding == "": _kijk(["nabil"], "baba"))      # en dan kijkt hij wie daar roept
	await _zet_baba(true)
	await _zeg(["baba_mijn_deur", "baba_kan_er_niet_uit"])
	_sta("nabil", "verlegen", 0)                         # hij verstopt zich achter zijn oren
	await _zeg(["groet:nabil:aasif", "sorry_zegt_hij"])
	_sta("nabil", "leest", 2)
	r.hoor("slurf")
	await _zeg(["nabil_maar_het_staat_er"])
	_sta("nabil", "leest", 2)
	r.zoom("")

# ------------------------------------------------------------------ 5 en 6: Noen

## Stip komt vlak naast je staan, en zegt het alleen tegen jou.
func _fluister() -> void:
	var l := _dier("speler")
	var m := _dier("maatje")
	if l != null and m != null:
		await r.wereld.loop("maatje", r.wereld._plek_naast(l.voet(), 40.0, [m, l], m.voet(), 32.0))
		if r.gestopt: return
		_kijk(["speler"], "stip")
		_kijk(["maatje"], "speler")
	_glinster(r.kade["borden"]["deur"]["midden"], 5)
	await r.zeg("lichtjes_al_terug")
	if r.gestopt: return
	for o: Opschrift in r.borden(): if o.woord == "naab": _glinster([o.lichtjes(0)[0].x, o.lichtjes(0)[0].y], 2)
	await r.zeg(["een_landde_boven", "wie_heeft_er_een_boven"])

func _glinster(punt: Array, keer: int) -> void:
	for i in keer: r.wereld.deeltjes().glans((Vector2(punt[0], punt[1]) + Vector2(randf_range(-3, 3), randf_range(-2, 2)) * (keer - 1)).round(), i * 0.16)

func _nest() -> void:
	_sta("nabil", "leest", 2)
	_ga_staan(NAAST_NABIL)                               # wees Stip het nest aan, dan staat ze nog in de steeg
	_nest_is_noen()
	await r.verschijn(NOEN, "nest")
	_kijk(["speler", "maatje"], "nest")
	await r.zeg(["hij_heet_noen", "hij_zegt_n", "roep_zijn_naam"])
	await r.nazeggen(NOEN)
	if r.figuur != null and is_instance_valid(r.figuur): r.figuur.doe("wiebel")
	r.hoor("letter_noen")                                # hij neuriet
	await r.pauze(0.7)
	await r.naar_het_vlak()
	_toon_nest(true)
	await r.schrijf_een_van([NOEN], "gleuf", "hout", ["giet_hem_vol_nest"], ["en_zijn_ei"])
	await r.zeg("noen_is_thuis")
	await r.thuis(NOEN)

## Zolang het nest een letter is zie je het nest niet. Alleen zijn plaatje is weg: is het hele ding weg, dan schuift het beeld op een tablet omhoog, en is Noen niet te zien.
func _nest_is_noen() -> void:
	await r.pauze(0.35)                                  # zo lang duurt het voor Noen er helemaal is, en het nest wiebelt nog even
	while r.op_plek() and is_instance_valid(r.figuur):
		if not r.wereld.ding("nest")["bezig"]: _toon_nest(false)
		await r.get_tree().process_frame

func _toon_nest(ja: bool) -> void: if r.op_plek(): r.wereld.ding("nest")["s"].visible = ja

# ------------------------------------------------------------------ 7: de letters wekken

func _wek() -> void:
	_ga_staan(BIJ_DE_STEEG, "ons")
	r.brom()
	await r.zeg(["overal_slapen_letters", "roep_ze_wakker"])
	await r.wek([BAA, ALIF])

func _muur() -> void:
	_ga_staan(BIJ_DE_STEEG, "ons")
	await r.schrijf_een_van([NOEN], "pijlen", "muur", ["noen_schrijf_je_groot"])
	await r.tot(r._vrij)                                 # "Stip!"
	r.zeg("roep_zijn_naam")                              # dat vraagt ze terwijl hij van de muur springt: anders weet het kind niet dat het mag roepen
	await r.wek([NOEN], true)
	if r.gestopt: return
	r.paneel.stil()
	_ga_staan(NAAST_NABIL, "bakkerluik")                 # opzij: anders staan jullie voor wie er zwaait
	r.hoor("luik_open")
	r.geen_grapje("bakkerluik")
	r.beeld("bakkerluik", "bakkerluik#zwaai", true)
	await r.pauze(0.9)
	r.kijk_naar("bakkerluik")
	await r.pauze(1.5)

# ------------------------------------------------------------------ 8 tot 11: de deur

func _deur() -> void:
	_ga_staan(NAAST_NABIL, "deurbord")
	_sta("nabil", "leest", 2)
	r.hoor("slurf")
	_dichtbij(BIJ_ALLEMAAL)
	await r.pauze(0.9)
	if r.gestopt: return
	if not r.is_af("puntje"):
		r.toon_bord("naab", GOUD)
		var bezig := [true]
		_wijs_op_de_tas(bezig)
		await r.kies_puntje("baab", 0, {"anders": {NOEN: "naab"}, "zinnen": ["hier_hoort_baa", "even_smal", "kijk_naar_het_lichtje"], "zeg": func(_wie: String, keer: int) -> void:
			await r.zeg(["nabil_ja_slagtand", "hoi_noen", "waar_zit_lichtje_van_baa"] if keer == 1 else ["hoi_noen", "kijk_eens_naar_baa"])})
		bezig[0] = false
		r.af("puntje")
	else: r.toon_bord("baab", GOUD)
	if r.gestopt: return
	r.opschrift("deur", "baab", "alles")
	_dichtbij(NAAST_BABA)
	await r.lees("baab", false)
	_licht_blijft()
	await r.zeg("nabil_baab_een_deur")
	if r.gestopt: return
	_sta("nabil", "sip", 0)
	_dichtbij(BIJ_ALLEMAAL)
	r.sluit_bord()
	await _zeg(["nabil_niet_mij"])
	_sta("nabil", "verlegen", 0)
	await _zeg(["groet:nabil:aasif"])
	r.zoom("")
	_straks(1.0, _ga_staan.bind(NABIL_STAAT_OPZIJ, "nabil"))      # eerst hij, dan jullie: anders loopt er iemand voor hem langs
	await _sjokt("nabil_opzij")
	if r.gestopt: return
	r.houding("nabil", "sip")
	r.sluit("werkplaats", "nabil_waar_is_mijn_pet")
	await _zeg(["nabil_waar_is_mijn_pet"])

## Met hangende oren.
func _sjokt(waarheen: String) -> void:
	var n := _dier("nabil")
	if n == null: return
	_dreunt(n)
	r.loopt("nabil", waarheen)
	n.houding = "sip"                                    # loopt hij zo, dan sjokt hij
	n.tempo(0.7)
	await r.tot(func() -> bool: return not is_instance_valid(n) or not n.loopt(), 8.0)

## Bij elke stap van Nabil dreunt het een beetje.
func _dreunt(n: Node2D) -> void: if not n.stapt.has_connections(): n.stapt.connect(func() -> void: r.hoor("plof", -12.0))

## Weet het kind niet waar het lichtje van Baa hoort, dan wijst Stip op de tas, daar zit hij; dan zegt ze dat je op hem mag tikken, en dan springt hij eruit. Dat komt als
## het kind op Stip tikt, en vanzelf als het stil blijft.
const TAS_HINTS := ["hint_op_je_tas", "hint_tik_op_baa"]
const TAS_NA := [12.0, 27.0, 41.0]     ## s stil; daartussen zegt het vak de naam van zijn letter, en Stip haar zin nog eens (bordwerk.gd)
func _wijs_op_de_tas(bezig: Array) -> void:
	var nr := [0]
	var wacht := func() -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak.stand()["fase"] == "schrijft" and r.vlak.stand()["romp"]
	var hint := func() -> void:
		if nr[0] < TAS_HINTS.size(): r.tussendoor([TAS_HINTS[nr[0]]])
		elif r.bordwerk()._erbij == null: r.bordwerk().komt_kijken(BAA)
		if nr[0] < 2: r.paneel.hup("speld/" + BAA)
		nr[0] += 1
	var op_stip := func(wat: String) -> void: if wat == "ballon" and wacht.call() and r._spreekt == "": hint.call()
	r.paneel.getikt.connect(op_stip)
	while bezig[0] and not r.gestopt:
		if nr[0] < TAS_NA.size() and wacht.call() and r._spreekt == "" and r.vlak.stilte() > TAS_NA[nr[0]]: hint.call()
		await r.get_tree().process_frame
	if is_instance_valid(r.paneel): r.paneel.getikt.disconnect(op_stip)

## Wie Nabil aantikt hoort zijn laatste zin nog eens. Is het bord goed, dan mag hij de bananen hebben.
func _tik_nabil() -> void:
	if r.is_af("deur") and Staat.heeft("bananen"): await _eet()
	else: r.praten.getikt("nabil")

## De hele tros in een hap, met schil.
var _kauwt := false
func _eet() -> void:
	if _kauwt or not Staat.heeft("bananen"): return
	_kauwt = true
	_doe("nabil", "pakt", 900)
	r.hoor("slurf")
	await r.geef("bananen", _bij_nabil(Vector2(35, 4)))
	_kauwt = false
	if _dier("nabil") == null: return
	r.hoor("hap")
	_doe("nabil", "hap", 1700)
	_doe("maatje", "schrik", 700)
	await r.pauze(1.7)

## Een punt van zijn lijf, vanaf zijn voet: het puntje van zijn slurf, of zijn kop. `kunst` = als hij naar deze kant kijkt; anders in spiegelbeeld.
func _bij_nabil(kunst: Vector2) -> Vector2:
	var n := _dier("nabil")
	return n.voet() + (kunst if n.kijkt in [0, 1] else Vector2(-kunst.x, kunst.y)) if n != null else Vector2.ZERO

func _pet() -> void:
	_horen = {}
	r.praten.laatste.erase("nabil")                      # hij krijgt hem nu: tikt het kind op hem, dan vraagt hij er niet nog eens om
	r.sluit("werkplaats")
	_dichtbij(BIJ_NABIL)
	_ga_staan(BIJ_ZIJN_PET, "ons")
	_sta("nabil", "", _dier("nabil").kijkt if _dier("nabil") != null else 3)      # zijn oren gaan alvast omhoog
	await r.pauze(0.4)
	var kop := _bij_nabil(Vector2(15, -38))
	await r.geef("pet", kop)
	if r.gestopt: return
	var kant: int = _dier("nabil").kijkt
	r.zet("nabil", "", {"plaat": "nabil", "houding": ""})
	_sta("nabil", "", kant)
	r.wereld.deeltjes().strooi("ster", kop, 8, 14.0)
	r.hoor("ster")
	_doe("nabil", "juich", 800)
	await r.pauze(0.7)
	await _zeg(["groet:nabil:sjoekran", "dank_je_zegt_hij"])
	await _eet()
	if r.gestopt: return
	r.zoom("")
	for wie: String in ["speler", "maatje"]: _doe(wie, "wuif", 1200)
	_dreunt(_dier("nabil"))
	await _dier("nabil").ga(PackedVector2Array(ACHTER_DE_FONTEIN))
	await r.loopt("nabil", "kade")
	r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@kruk"})
	r.af("pet")                                          # hij heeft hem. Wie nu weggaat hoort straks alleen het kloppen nog
	_dichtbij(BIJ_DE_DEUR)
	_ga_staan(VOOR_DE_DEUR, "deur")
	await _baba_duikt()
	await r.pauze(0.4)
	if r.gestopt: return
	_laat_kloppen("deur")
	await r.pauze(0.7)
	_kijk(["speler", "maatje"], "deur")
	_doe("maatje", "wijs", 1600)
	await r.zeg("wie_staat_daar")

# ------------------------------------------------------------------ 12 en 13: Baba

## Het kind doet de deur open, en daar is hij.
func _baba() -> void:
	_klopt = ""
	_dichtbij(BIJ_DE_DEUR)
	_ga_staan(VOOR_DE_DEUR, "deur")
	r.hoor("deur_schuur")
	r.beeld("deur", "deur#kier")
	await r.pauze(0.35)
	r.beeld("deur", "deur#open")
	r.zet("baba", "plein/baba_binnen")
	await r.loopt("baba", "baba_deur")
	_doe("baba", "juich", 700)                           # eindelijk
	await r.pauze(0.6)
	await _zeg(["groet:baba:marhaban"])
	_kijk(["maatje"], "baba")
	_doe("maatje", "wuif", 1200)
	await _zeg(["hallo_baba"])
	_sta("baba", "staartwijs", 0)                        # naar het bord boven zijn deur
	await _zeg(["baba_wie_schreef_die_baa"])
	_sta("baba", "", 0)
	_kijk(["maatje"], "speler")
	_doe("maatje", "wijs", 1800)
	await _zeg(["die_daar_is_nieuw"])
	if r.gestopt: return
	_lichtjes_om_jou()
	await _zeg(["baba_nieuw", "baba_mij_kennen_ze"])
	_doe("speler", "juich", 1200)
	await _zeg(["baba_mijn_leerling"])
	if r.gestopt: return
	_dichtbij(BIJ_ZIJN_POOT)
	_ga_staan(BIJ_DE_KWAST, "baba")
	_houdt_voor()
	r.hoor("glinster")
	await _zeg(["baba_jouw_kwast"])

## Baba steekt zijn poot uit, met jouw kwast erop. Die gloeit tot het kind hem pakt. Hij hangt zo dicht bij hem dat een tik op de kwast een tik op Baba is.
const OP_ZIJN_POOT := Vector2(34, -39)      ## het midden van de kwast, in kunstpixels vanaf Baba's voet
var _kwast_voor: Voorgehouden
func _houdt_voor() -> void:
	var b := _dier("baba")
	if b == null: return
	_sta("baba", "wijs", 0)
	_kwast_voor = Voorgehouden.new()
	_kwast_voor.texture = Platen.plaat("spul", "tas/kwast").tex
	_kwast_voor.thuis = b.voet() + OP_ZIJN_POOT
	_kwast_voor.deeltjes = r.wereld.deeltjes()
	r.wereld.toneel().add_child(_kwast_voor)

func _kwast() -> void:
	_dichtbij(BIJ_ZIJN_POOT)
	_ga_staan(VOOR_DE_DEUR, "baba")                      # een stapje naar hem toe
	var van: Vector2 = _kwast_voor.thuis if is_instance_valid(_kwast_voor) else _punt("baba")
	if is_instance_valid(_kwast_voor): _kwast_voor.queue_free()
	_sta("baba", "", 0)
	_doe("baba", "blij", 900)
	_doe("speler", "juich", 1200)
	r.hoor("ster")
	await r.krijg("kwast", van)
	await r.pauze(0.3)                                   # even horen dat hij in je tas zit

## Wat iemand je voorhoudt gaat zacht op en neer, met licht eromheen, en glinstert.
class Voorgehouden extends Sprite2D:
	var thuis := Vector2.ZERO
	var deeltjes: Node2D
	var _t := 0.0
	var _licht := Node2D.new()
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 3500
		_licht.show_behind_parent = true
		_licht.draw.connect(func() -> void: for k in 3: _licht.draw_texture(Schrift.rondje(20 - k * 4, Color(1.0, 0.9, 0.55, 0.2)), Vector2.ONE * -(20 - k * 4)))
		add_child(_licht)
	func _ready() -> void: _process(0.0)
	func _process(delta: float) -> void:
		var was := _t
		_t += delta
		var k := 0.5 - 0.5 * cos(_t * 3.4) if not Hoofd.rust else 0.6
		position = (thuis - Vector2(0.0, 2.0 * k)).round()
		self_modulate = Color(1.0 + 0.34 * k, 1.0 + 0.28 * k, 1.0 + 0.1 * k)
		_licht.modulate.a = 0.55 + 0.45 * k
		if is_instance_valid(deeltjes) and int(was / 0.55) != int(_t / 0.55): deeltjes.glans((thuis + Vector2(randf_range(-13, 13), randf_range(-13, 13))).round())

## Zijn gesprek is lang. Wie wegging toen het zijn kwast al had, hoort alleen het laatste stuk.
func _verf() -> void:
	_dichtbij(BIJ_DE_DEUR)
	_ga_staan(VOOR_DE_DEUR, "baba")
	r.zeg("baba_en_verf")
	await r.pauze(0.8)
	await r.geef("verf", "baba")
	_doe("baba", "blij", 900)
	await r.pauze(0.5)
	# en dan een klein stemmetje, uit het huis
	r.hoor("giechel")
	_kijk(["baba", "speler", "maatje"], "deur")
	await r.groet("rana@weg", "anaa_hoenaa")
	var uit := [false]
	var zin := func() -> void:
		await r.zeg("baba_rana_waar")
		uit[0] = true
	zin.call()
	_sta("baba", "", 2)                                  # hij roept naar binnen
	await r.tot(func() -> bool: return uit[0], 9.0)
	r.open("werkplaats")
	await r.pauze(0.4)

## Een paar lichtjes van de toren komen even kijken wie er nieuw is.
func _lichtjes_om_jou() -> void:
	if Hoofd.rust or _dier("speler") == null: return
	var lucht := Roepen.Lichtjes.new()
	lucht.z_index = 4040
	r.wereld.toneel().add_child(lucht)
	var van: Vector2 = r.roep._toren()
	for i in 6:
		var naar: Vector2 = _punt("speler") + Vector2(-2, -34) + Vector2.from_angle(i * TAU / 6.0) * Vector2(24, 16)
		lucht.stuur(van, naar.round(), i * 0.16, func() -> void:
			if not r.op_plek(): return
			r.wereld.deeltjes().strooi("ster", naar, 4, 5.0)
			Geluid.toon("tinkel", [0, 4, 7, 12, 7, 12][i], -4.0)
			if i == 0: _doe("speler", "blij", 1200))

# ------------------------------------------------------------------ voor het begint

## Wat er in dit hoofdstukje in beeld komt, in stukjes (Hoofd.laad_vooruit). Wat hier niet staat wordt pas gemaakt als het nodig is, en dan blijft het beeld daar even op hangen.
static func vooruit() -> Array[Callable]:
	var plein := Platen.punten("plein")
	var kade := Platen.punten("kade")
	var uit := Reis.vooruit(["kade", "plein"], ["nabil@kaal", "nabil", "baba"])
	uit.append_array(Roepen.vooruit([BAA, ALIF, NOEN], plein, BORDEN.keys().map(func(b: String) -> Array: return [b, BORDEN[b]])))
	uit.append(func(bij: Control) -> void:
		for q: Array in [["naab", plein["borden"]["deur"]], ["baab", plein["borden"]["deur"]], ["baab", kade["borden"]["poort"]], ["manaara", kade["borden"]["stad"]]]:
			var o := Opschrift.maak(q[0], q[1])
			bij.add_child(o)
			if q[0] != "manaara": o.wakker(true))
	uit.append(func(bij: Control) -> void:
		for l: String in [BAA, ALIF]:
			var b := Bootje.maak(l, kade["boot"])
			b.wakker = true
			bij.add_child(b))
	for naam: String in ["baba/raam#0", "baba/raam_praat#0"]: uit.append(func(_bij: Control) -> void: Platen.plaat("figuren", naam))
	for woord: String in ["naab", "baab"]: uit.append(func(bij: Control) -> void: (_erbij(bij, Bord.new(), Regie.maten(bij.size)["bord"]) as Bord).zet(woord, GOUD))
	for q: Array in [["hout", "gleuf"], ["muur", "pijlen"]]: uit.append(func(bij: Control) -> void:
		var v := TekenVlak.new()
		v.stijl = q[0]
		_erbij(bij, v, Regie.maten(bij.size)["vlak"].size.round())
		v.vraag(NOEN, "los", q[1]))
	uit.append(func(bij: Control) -> void:
		bij.add_child(LetterFiguur.maak(NOEN, OP_DE_SCHOORSTEEN["hoog"]))
		for hoog: float in [110.0, 34.0, 17.0]: TekenVlak.plaat(NOEN + "_los", hoog))
	for namen: Array in [["bootje_vaart", "slurf"], ["luik_open", "deur_schuur", "hap"]]: uit.append(func(_bij: Control) -> void: Geluid.haal_vast(namen))
	uit.append_array(Bordwerk.vooruit(["baab"]))
	return uit

static func _erbij(bij: Control, c: Control, maat: Vector2) -> Control:
	c.size = maat
	bij.add_child(c)
	return c
