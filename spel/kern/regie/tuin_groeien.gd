# SPDX-License-Identifier: GPL-3.0-or-later
class_name TuinGroeien
extends TuinBasis
## Wat je schrijft, groeit: een letter op het bordje van een stokje, water, en dan een plant. Een spelstuk van verhaal 2: zie tuin_basis.gd.

## Wat er op stok_1 tot en met stok_4 hoort te staan, voor wie hoofdstukje 7 oversloeg.
const ZAADJES := {"1": "noen", "2": "baa", "3": "taa", "4": "waaw"}

## In de functie van de plek, elke keer: de planten die er al zijn. `hoe`:  slaapt     blaadjes dicht, tot r.wek(["noen"]), of r.wakker("plant_los")
##                                                                        standaard  wat er op 1 tot en met 4 nog mist staat er meteen
func zet_planten(hoe := {}) -> void:
	if not r.op_plek(): return
	var slaapt := bool(hoe.get("slaapt", false))
	var al := _bewaard()
	for nr: String in r.kade.get("planten", {}):
		if not r.kade["planten"][nr] is Dictionary: continue
		var p: LetterPlant = null
		if al.has(nr): p = _zet_plant(nr, str(al[nr]["wie"]), Array(al[nr]["lijnen"]).map(EigenBord._lees))
		elif hoe.get("standaard", false) and ZAADJES.has(nr): p = _zet_plant(nr, ZAADJES[nr], LetterPlant.gewoon(ZAADJES[nr]))
		if p != null and slaapt and not _riep_hem_al(p.letter): p._zet([0], "dof", 0.0)

## Riep het kind hem in dit hoofdstukje al wakker? Dan is hij dat nog als het terugkomt.
func _riep_hem_al(letter: String) -> bool: return int(Staat.gegevens.get("wakker", {}).get(r.reis.plek, {}).get(letter, 0)) >= r.nummer

## Wat er van de planten bewaard is, alleen wat klopt.
func _bewaard() -> Dictionary:
	var uit := {}
	var al: Variant = Staat.gegevens.get("planten", {})
	if al is Dictionary: for nr: String in al: if al[nr] is Dictionary and Schrijver.bron().has(str(al[nr].get("wie", "")) + "_los") and al[nr].get("lijnen") is Array: uit[nr] = al[nr]
	return uit

func plant(nr: String) -> LetterPlant:
	var p: Variant = r._opschriften.get("plant_" + nr)
	return p if is_instance_valid(p) and not p.is_queued_for_deletion() else null

func _zet_plant(nr: String, letter: String, lijnen: Array) -> LetterPlant:
	var was := plant(nr)
	if was != null: was.queue_free()
	var p := LetterPlant.van(letter, lijnen, r.kade["planten"][nr])
	var stok: Dictionary = r.wereld.ding("stok_" + nr)
	p.z_index = stok["s"].z_index + 1 if not stok.is_empty() else r.wereld.laag(Vector2(r.kade["planten"][nr]["voet"][0], r.kade["planten"][nr]["voet"][1])) + 1      # wie ervoor staat, staat ervoor
	r.wereld.toneel().add_child(p)
	r._opschriften["plant_" + nr] = p
	p.bloeit.connect(func(waar: Vector2) -> void:
		if not r.op_plek(): return
		r.wereld.deeltjes().strooi("ster", waar, 7, 6.0)
		Geluid.toon("lichtje_land", TekenVlak.TOON[p._bloeide % TekenVlak.TOON.size()], -4.0))
	if not r.grapjes.has("stok_" + nr): r.grapjes["stok_" + nr] = _op_plant.bind(nr)
	return p

## Een tik op een plant: hij wiebelt, en als hij wakker is zegt hij zijn naam en zijn klank. Zo vaak als het kind wil.
func _op_plant(nr: String) -> void:
	var p := plant(nr)
	r._zei_bij.erase("stok_" + nr)
	if p == null: return
	if p.slaapt: p.wiebel()
	else: r._zeg_wie(p.letter, p.wiebel)

## Het kind schrijft een letter op het bordje van stok_<nr>, en die groeit. `hoe`:  zinnen   wat Stip zegt terwijl het kind al mag beginnen
##   voor     func(): na het schrijven, als het vlak dicht is, en voor het water        giet     wie er giet ("tuinman"); staat hij er niet, dan is de aarde nog nat
##   water    func(): in plaats van `giet`: het water komt anders (een kikker die spat, een glas thee)
##   dichtbij  false = het beeld zoomt niet in als hij groeit
## Schrijft het een andere letter die het kent, dan groeit die ook. Dan waait het bordje leeg, en vraagt het vlak het nog eens. Geeft de letter, en bewaart hem; "" = gestopt.
func groei(nr: String, letter: String, hulp := "hoofd", hoe := {}) -> String:
	if r.gestopt or not r.kade.get("planten", {}).has(nr): return ""
	var ken: Array = _kent().filter(func(l: String) -> bool: return l != letter)
	var zinnen: Array = hoe.get("zinnen", [])
	while not r.gestopt:
		r.paneel.hup("speld/" + letter)                      # en hij zegt niets: zijn naam komt van het kind
		var u := await _schrijf_op_het_bordje(nr, letter, hulp, ken, zinnen)
		if u.is_empty(): return ""
		var wie := str(u["letter"])
		if wie == letter:
			if hoe.has("voor"): await hoe["voor"].call()
			await r.meeroepen(letter)
			if hoe.has("water"): await hoe["water"].call()
			else: await _giet(str(hoe.get("giet", "")), nr)
		if r.gestopt or not await _groeit(nr, wie, u["lijnen"], bool(hoe.get("dichtbij", true))): return ""
		if wie == letter:
			_bewaar(nr, wie, u["lijnen"])
			return letter
		await r.klank("naam_" + wie)
		await r.pauze(0.7)
		if r.gestopt: return ""
		await _waait_leeg(nr)
		zinnen = []
	return ""

func _kent() -> Array: return Staat.gegevens["thuis"].filter(func(l: String) -> bool: return Schrijver.bron().has(l + "_los"))

## Het lege bordje vult het tekenvlak. Is de letter af, dan springt hij naar het echte bordje, en gaat het vlak dicht. {} = gestopt.
func _schrijf_op_het_bordje(nr: String, letter: String, hulp: String, ook: Array, zinnen: Array) -> Dictionary:
	var b := r.bordwerk()
	var v: TekenVlak = b._maak_vlak("bordje")
	r._leg_vlak()
	if not await _beeld_later(v, true): return {}            # het vlak, de letter en de zin elk in hun eigen beeld: samen is het voor een trage telefoon te veel
	v.vraag(letter, "los", hulp)
	v.ook = ook.map(func(l: String) -> String: return l + "_los")
	b._gevraagd = zinnen
	r._kom_op(v)
	if not await _beeld_later(v): return {}
	r.zeg(zinnen)
	var u: Dictionary = await b._tot_klaar(v, letter, func() -> void: r.paneel.hup("speld/" + letter))
	if u.is_empty(): return {}
	Staat.schreef(str(u["letter"]), str(u["hulp"]))
	r.hoor("letter_" + str(u["letter"]))
	await _naar_het_bordje(v, nr, str(u["letter"]), u["lijnen"])
	return u if not r.gestopt else {}

func _naar_het_bordje(v: TekenVlak, nr: String, letter: String, lijnen: Array) -> void:
	if not r.op_plek(): return
	var g: Dictionary = r.kade["planten"][nr]["bordje"]
	var half := Vector2(g["breed"], g["hoog"]) * 0.5
	var m := Vector2(g["midden"][0], g["midden"][1])
	await v.spring(Rect2(r.wereld.op_scherm(m - half), Vector2.ZERO).expand(r.wereld.op_scherm(m + half)))
	if not r.op_plek(): return
	_zet_plant(nr, letter, lijnen).staat = false
	if r.vlak == v: r.sluit_vlak()

## Wie giet draait zich naar de plant toe, en er gaat een boog water naar de aarde.
func _giet(wie: String, nr: String) -> void:
	var d: Node2D = r.wereld.dier(wie) if r.op_plek() and wie != "" else null
	if d == null: return
	var voet := Vector2(r.kade["planten"][nr]["voet"][0], r.kade["planten"][nr]["voet"][1])
	d.kijk_naar(voet, true)
	d.doe("giet", 1500)
	await r.pauze(0.25)
	if not r.op_plek(): return
	r.hoor("gieten")
	var kant := 1.0 if voet.x > d.voet().x else -1.0
	await Druppels.boog(r.wereld, d.voet() + Vector2(kant * d.vlak().size.x * 0.5, -2.0), voet)      # de tuit van zijn gieter

const DICHTBIJ := 2.0                  ## zoveel groter is het beeld als er een plant groeit

## Hij groeit, van zijn bordje tot zijn bloem. false = gestopt.
func _groeit(nr: String, letter: String, lijnen: Array, dichtbij: bool) -> bool:
	if not r.op_plek(): return false
	var p := plant(nr)
	if p == null or p.letter != letter: p = _zet_plant(nr, letter, lijnen)      # liep het kind intussen weg en kwam het terug, dan is de plek opnieuw opgebouwd
	p.staat = false
	if dichtbij:
		_kom_dichtbij(p.vlak().get_center())
		await r.pauze(0.5)
	r.hoor("groeit")
	if is_instance_valid(p): await _wacht_op(p)
	if r.gestopt: return false
	for id: String in ["speler", "maatje"]: if r.op_plek() and r.wereld.dier(id) != null: r.wereld.dier(id).doe("juich", 700)
	if dichtbij:
		await r.pauze(0.6)
		r.zoom("")
	return not r.gestopt

## Het beeld komt dichterbij, met dit punt van de plek in het midden van wat er boven de balk te zien is.
func _kom_dichtbij(m: Vector2, keer := DICHTBIJ) -> void:
	var w := r.wereld
	var boven: float = w._meer - (w._zak + r.paneel.position.y * 0.5) / w._f      # zoveel kunstpixels schuift er dan nog boven uit beeld (wereld.gd, _zet_camera)
	w.van_dichtbij(keer, m.x, maxf(m.y + boven / keer, -(w._zak / w._f + w._meer * (keer - 1.0)) / keer))

## Tot hij volgroeid is, of het verhaal ophoudt.
func _wacht_op(p: LetterPlant) -> void:
	p.groei()
	var hij := [p]                                               # in een rij: is hij weg, dan houdt het wachten op
	await r.tot(func() -> bool: return not is_instance_valid(hij[0]) or not hij[0].groeit(), 12.0)

func _waait_leeg(nr: String) -> void:
	var p := plant(nr)
	if p == null: return
	r.hoor("blaadjes")
	r.wereld.deeltjes().strooi("blad", p.position, 8, 14.0)
	await p.verwelk()
	r._opschriften.erase("plant_" + nr)

func _bewaar(nr: String, letter: String, lijnen: Array) -> void:
	Staat.gegevens.get_or_add("planten", {})[nr] = {"wie": letter, "lijnen": lijnen.map(func(l: PackedVector2Array) -> String: return EigenBord._schrijf(l, l.size() > 2))}
	Staat.bewaar()

## Elke letter die het kind kent mag hier groeien; een nieuwe komt in de plaats van de vorige.
func groei_vrij(nr := "los") -> void:
	r._zei_bij.erase("stok_" + nr)                               # hij mag meteen nog eens
	if not r.op_plek() or not r.kade.get("planten", {}).has(nr) or _kent().is_empty() or not _mag_spelen(): return
	if plant(nr) != null: plant(nr).wiebel()
	var ken := _kent()
	var v: TekenVlak = r.bordwerk()._maak_vlak("bordje")
	v.rustig = true
	r._leg_vlak()
	v.vraag(ken[0], "los", "hoofd")
	v.ook = ken.slice(1).map(func(l: String) -> String: return l + "_los")
	r.bordwerk()._gevraagd = []
	r._kom_op(v)
	var klaar := [{}]
	v.klaar.connect(func(d: Dictionary) -> void: klaar[0] = d, CONNECT_ONE_SHOT)
	if not await _speelt_tot(v, func() -> bool: return not klaar[0].is_empty()): return _speelt_niet_meer(v)
	var u: Dictionary = klaar[0]
	var wie := str(u["letter"])
	Staat.schreef(wie, "hoofd")
	r.hoor("letter_" + wie)
	_speelt_niet_meer(null)
	await _naar_het_bordje(v, nr, wie, u["lijnen"])
	if not r.op_plek(): return
	_bewaar(nr, wie, u["lijnen"])
	r.hoor("groeit")
	var p := plant(nr)
	await _wacht_op(p)
	if r.op_plek() and is_instance_valid(p) and not r.les(): r._zeg_wie(wie, p.wiebel)

# ------------------------------------------------------------------ water

## Er liggen zoveel tellen druppels op het glas van het scherm.
func nat_scherm(s := 4.0) -> void: if r.op_plek() and not Hoofd.rust: r._boven.add_child(Druppels.op_het_glas(r.wereld.size, s))

## Er druipt zoveel tellen water van dit dier. Bij "zusjes" ook van Rana, als ze erbij staat.
func druipt(wie: String, s := 8.0) -> void:
	if not r.op_plek() or Hoofd.rust: return
	for id: String in (Reis.SAMEN[wie] + ["rana"] if Reis.SAMEN.has(wie) else [wie]):
		var d: Node2D = r.wereld.dier(id)
		if d != null and not d.has_node("druipt"): d.add_child(Druppels.van_een_dier(d, s))

# ------------------------------------------------------------------ vast klaarzetten

## "planten:noen,baa,taa,waaw"
static func klaar(hoe: Array) -> Array[Callable]:
	var uit: Array[Callable] = []
	for l: String in str(hoe[0]).split(","): uit.append(func(bij: Control) -> void: bij.add_child(LetterPlant.van(l, LetterPlant.gewoon(l), {"voet": [80, 80], "hoog": 24, "bordje": {"midden": [70, 90], "breed": 19, "hoog": 10}})))
	return uit
