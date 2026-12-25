# SPDX-License-Identifier: GPL-3.0-or-later
class_name Tuinwerk
extends RefCounted
## De spelstukken van verhaal 2 (docs/VERHAAL-2.md): vegen op een beslagen ruit, letters die groeien, lichtjes ruilen, een gat waar twee letters passen, en letters die in een woord
## stappen. De regie geeft het door; hoe je het aanroept staat in docs/BOUW.md. Het schrijven zelf doet het tekenvlak (ui/tekenvlak.gd), zoals bij bordwerk.gd.
##   await r.veeg("taa", {"beeld": "ruit/theeblad", "zinnen": ["begin_groene_pijl"], "romp": ["een_theeblad"], "af": ["stip_stip_twee_glazen"]})
##   var wie := await r.groei("1", "noen", "hoofd", {"giet": "tuinman"})
## Elke functie houdt meteen op als het verhaal gestopt is.

var r: Regie

func _init(regie: Regie) -> void: r = regie

# ------------------------------------------------------------------ vegen

## `hoe`:  beeld    wat er achter het glas staat, uit beeld/spul: "ruit/theeblad"
##         zinnen   wat Stip zegt terwijl het kind al mag beginnen
##         romp     wat ze zegt als het spoor open is
##         af       en als zijn lichtjes er zijn
## Daarna staat de letter er met ogen (r.figuur), en blijft het raam open tot r.weg_met_figuur() of r.thuis(letter). false = gestopt.
func veeg(letter: String, hoe := {}) -> bool:
	if r.gestopt: return false
	var v := Damp.new()
	v.beeld = str(hoe.get("beeld", v.beeld))
	_hang(v)
	v.vraag(letter, "los", "gleuf")
	v.romp_af.connect(func() -> void: r.zeg_nu(hoe.get("romp", [])))
	r._kom_op(v)
	await r.get_tree().process_frame                         # de zin begint een beeld later: samen is het voor een trage telefoon te veel
	if r.gestopt or not is_instance_valid(v): return false
	r.zeg(hoe.get("zinnen", []))
	var u: Dictionary = await r.bordwerk()._tot_klaar(v, letter, r.herhaal)      # blijft het stil, dan zegt Stip haar zin nog eens: hoe hij heet weet nog niemand
	if u.is_empty(): return false
	Staat.schreef(letter, str(u["hulp"]))
	r.eigen_geluid(letter)
	await r.zeg_nu(hoe.get("af", []))
	if r.gestopt or not is_instance_valid(v): return false
	var hij := await v.word_wakker()
	if r.gestopt or hij == null: return false
	r.weg_met_figuur()
	r.figuur = hij
	hij.tree_exiting.connect(func() -> void: if is_instance_valid(r) and r.vlak == v: r.sluit_vlak())      # gaat hij weg, dan gaat het raam ook dicht
	v.figuur_getikt.connect(func() -> void: if r.figuur == hij: r._zeg_wie(letter, hij.doe.bind("stuiter")))
	await r.pauze(0.5)
	return not r.gestopt

## Achter het glas pakt een poot een glas thee weg, en schuift het andere naar voren.
func ruit_poot() -> void: if not r.gestopt and is_instance_valid(r.vlak) and r.vlak is Damp: await (r.vlak as Damp).poot()

## Het kind tekent op het raam, zo lang het wil.
func veeg_vrij() -> void:
	if not _mag_spelen(): return
	var v := Damp.new()
	_hang(v)
	v.begin_vrij()
	r._kom_op(v)
	await _speelt_tot(v, func() -> bool: return false)
	_speelt_niet_meer(v)

## Dit tekenvlak ligt nu voor het kind.
func _hang(v: TekenVlak) -> void:
	r.sluit_vlak()
	v.kent = PackedStringArray(Staat.gegevens["thuis"])
	v.eigen_hulp = true
	r.vlak = v
	r._boven.add_child(v)
	r._leg_vlak()

# ------------------------------------------------------------------ zomaar spelen

## Het kind speelt met iets dat vrij is: de ruit, het lege stokje, het bord van het bloembed. Het verhaal houdt dat niet op, en andersom ook niet: tikt het kind op het vinkje, loopt
## het weg, gaat het verhaal verder, of doet het een tijdje niets, dan is het klaar.
const UITGESPEELD_S := 20.0
var _speelt := false
var _hier := 0                         ## op deze plek
var _ding := ""                        ## met dit ding
var _wachtte := false                  ## het verhaal wachtte op het kind toen het begon te spelen
var _niets_s := 0.0

func _mag_spelen() -> bool:
	if r.gestopt or _speelt or r.les() or r._wacht["soort"] in ["roep", "zelf", "schrijf"]: return false
	_speelt = true
	_hier = r.wereld.get_instance_id()
	_wachtte = r.wachten.wacht_nu
	_niets_s = 0.0
	_ding = ""                                                   # hierop tikte het kind net
	for id: String in r._zei_bij: if _ding == "" or r._zei_bij[id] > r._zei_bij[_ding]: _ding = id
	if not _wachtte: r._zet_wacht("tik", "toeter_klaar")     # niemand wacht: dan lijkt het voor de proefspeler alsof er niets meer gebeurt
	return true

func _speelt_nog(v: Variant) -> bool: return _nog_vrij() and is_instance_valid(v) and not v.is_queued_for_deletion() and r.vlak == v

## Ging het verhaal intussen verder, dan zijn het bord en het tekenvlak nu van het verhaal: vraag dit na elke await, voor je er iets mee doet.
func _nog_vrij() -> bool:
	if not _speelt or r.gestopt or not is_instance_valid(r.wereld) or r.wereld.get_instance_id() != _hier: return false
	return not _wachtte or r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == ""

## Wacht tot `klaar` waar is. false = het kind is uitgespeeld, of er gebeurt nu iets anders.
func _speelt_tot(v: TekenVlak, klaar: Callable) -> bool:
	_zet_vinkje(v)
	var hij := [v]                                               # in een rij: is het vlak weg, dan houdt het wachten op
	await r.tot(func() -> bool:
		if klaar.call() or not _speelt_nog(hij[0]): return true
		r._stil = 0.0                                            # zolang het speelt komen er geen hints van het verhaal
		var bezig: bool = hij[0].stilte() < 0.5 or r._spreekt != "" or Hoofd.nu.blad() != null
		_niets_s = 0.0 if bezig else _niets_s + minf(r.get_process_delta_time(), 0.5)
		return _niets_s > UITGESPEELD_S)
	return klaar.call() and _speelt_nog(hij[0])

## Een vinkje op de hoek, net als bij de toeter. Het heet ook zo: dan weet de proefspeler wat het is.
func _zet_vinkje(v: TekenVlak) -> void:
	if v.has_node("toeter_klaar"): return
	var k := Paneel.Knopje.maak("toeter_klaar", "sluit")
	k.position = Vector2(-4.0, -16.0)
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_speelt = false)
	v.add_child(k)

func _speelt_niet_meer(v: Variant) -> void:
	_speelt = false
	r._zei_bij.erase(_ding)                                      # het mag meteen nog eens, zo vaak als het kind wil
	if not _wachtte and not r.gestopt and r._wacht["wat"] == "toeter_klaar": r._zet_wacht("")
	if is_instance_valid(v) and r.vlak == v: r.sluit_vlak()

# ------------------------------------------------------------------ groeien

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
			await _giet(str(hoe.get("giet", "")), nr)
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
	var b: Bordwerk = r.bordwerk()
	var v: TekenVlak = b._maak_vlak("bordje")
	r._leg_vlak()
	v.vraag(letter, "los", hulp)
	v.ook = ook.map(func(l: String) -> String: return l + "_los")
	b._gevraagd = zinnen
	r._kom_op(v)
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
func _kom_dichtbij(m: Vector2) -> void:
	var w := r.wereld
	var boven: float = w._meer - (w._zak + r.paneel.position.y * 0.5) / w._f      # zoveel kunstpixels schuift er dan nog boven uit beeld (wereld.gd, _zet_camera)
	w.van_dichtbij(DICHTBIJ, m.x, maxf(m.y + boven / DICHTBIJ, -(w._zak / w._f + w._meer * (DICHTBIJ - 1.0)) / DICHTBIJ))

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

# ------------------------------------------------------------------ lichtjes ruilen

## Twee kale tandjes, en boven het bord zweven twee lichtjes: een voor boven en een voor onder. Het kind zet er een bij het eerste tandje, en het andere vliegt zelf naar het tweede,
## aan de andere kant. `woord` = wat het moet worden, `anders` = wat er ook kan staan. `hoe`:
##   zinnen   wat Stip zegt terwijl het kind al mag kiezen
##   zeg      func(keer): het bord zei het andere woord, voor de zoveelste keer. Het bord mag daarin dicht
##   helpt    "noen": na twee keer komt deze letter naast het bord staan; na drie gloeit er een zacht plekje
##   vrij     true = het kind speelt ermee: het kiest een keer, en het is klaar
## Geeft hoe vaak het eerst het andere woord werd, en het bord staat er groot; -1 = gestopt. Met `vrij`: 1 = het andere woord, 0 = het eerste, en het bord is weer weg.
func ruil_lichtjes(woord: String, anders: String, hoe := {}) -> int:
	var vrij := bool(hoe.get("vrij", false))
	if r.gestopt or vrij and not _mag_spelen(): return -1
	var w := Woorden.woord(woord)
	var a := Woorden.woord(anders)
	var paar := _paar(w, a)
	var b: Bordwerk = r.bordwerk()
	var keer := 0
	var uit := -1
	while not r.gestopt:
		if r.bord == null or not is_instance_valid(r.bord) or not r.bord.woord in [woord, anders]:
			_toon(anders)
			await r.pauze(0.7)
			if vrij and not _nog_vrij(): break
		await _lichtjes_eraf(w, paar)
		if vrij and not _nog_vrij(): break
		var wie := await _kies_lichtje(w, a, paar, keer, hoe)
		if wie == "" or vrij and not _nog_vrij(): break
		var werd := woord if wie == w["letters"][paar[0]]["wie"] else anders
		_zet_bord(Woorden.woord(werd), Schrift.woord(werd), _allemaal("goud", w))
		r.sluit_vlak()
		await r.bord_klein(false)
		if vrij and not _nog_vrij(): break
		await r.zeg_woord()
		if r.gestopt: break
		if werd == woord:
			uit = keer
			break
		keer += 1
		Staat.tel("andere_puntje")
		if vrij:
			uit = 1
			break
		if keer == 2 and hoe.has("helpt"): b.komt_kijken(str(hoe["helpt"]))      # eerst staat hij er, dan zegt Stip dat je naar hem moet kijken
		if hoe.has("zeg"): await hoe["zeg"].call(keer)
	b.niemand_kijkt()
	_ruim_los()
	if not vrij: return uit if not r.gestopt else -1
	_speelt_niet_meer(null)
	if r.op_plek() and is_instance_valid(r.vlak) and r.vlak is Ruilvlak: r.sluit_vlak()      # ging het verhaal al verder, dan ligt er een ander, en dat blijft
	if r.op_plek() and is_instance_valid(r.bord) and r.bord.woord in [woord, anders]: r.sluit_bord()
	return uit if not r.gestopt else -1

## Andere letters op het grote bord. Het bordwerk weet dan ook welk woord het is.
func _zet_bord(w: Dictionary, s: Schrift, standen: Array) -> void:
	r.bordwerk()._woord = w
	r.bordwerk()._zet(r.bord, s, standen)

static func _allemaal(stand: String, w: Dictionary) -> Array: return w["letters"].map(func(_l: Dictionary) -> String: return stand)

## Wat hier los in beeld hangt: lichtjes, plaatjes, letters op de rand. Gaat weg als het stuk klaar is.
var _los: Array[Node] = []
func _hang_los(n: Node) -> Node:
	_los.append(n)
	r._boven.add_child(n)
	return n
func _ruim_los() -> void:
	for n: Variant in _los:
		if not is_instance_valid(n): continue
		if n is TekenLicht.Zwever: n.ga_weg()
		else: _dooft(n)
	_los.clear()

static func _dooft(n: CanvasItem) -> void:
	if Hoofd.rust or not n.is_inside_tree(): return n.queue_free()
	var t := n.create_tween()
	t.tween_property(n, "modulate:a", 0.0, 0.25)
	t.tween_callback(n.queue_free)

## Een woord onthoudt hoe zijn letters eruitzien, want dat uitrekenen duurt op een trage telefoon een tiende tel per letter. Ook een woord dat hier wat anders ligt wordt dus maar een keer gemaakt.
static var _gemaakt := {}
static func _een_keer(sleutel: Array, maak: Callable) -> Schrift:
	if not _gemaakt.has(sleutel): _gemaakt[sleutel] = maak.call()
	return _gemaakt[sleutel]

## Dit woord, maar deze letters zijn hun lichtjes kwijt.
static func _kaal_schrift(w: Dictionary, wie: Array) -> Schrift: return _een_keer(["kaal", w["latijn"], wie], func() -> Schrift:
	var s := Schrift.new(w["teken"], w["letters"])
	for i: int in wie: s.letters[i]["lichtjes"] = PackedVector2Array()
	return s)

static func _kale_streken(w: Dictionary, wie: Array) -> Streken: return _een_keer(["streken", w["latijn"], wie], func() -> Streken:
	var goed := Streken.van_woord(w) as Streken
	if goed == null: return null
	var s := Streken.new(w)
	for i in goed.lijnen.size():
		s.zet(i, goed.lijnen[i], PackedVector2Array() if i in wie else Transform2D(0.0, Vector2.ONE * Schrift.HONDERD, 0.0, Vector2.ZERO) * (goed.letters[i]["lichtjes"] as PackedVector2Array))
		s.zet_streepje(i, goed.tekens[i])
	return s) as Streken

## In welke letters deze twee woorden verschillen, en welke daarvan nog kaal zijn als het kind kiest.
static func _paar(w: Dictionary, a: Dictionary) -> Array: return range(w["letters"].size()).filter(func(i: int) -> bool: return w["letters"][i]["wie"] != a["letters"][i]["wie"])
static func _nog_kaal(w: Dictionary, paar: Array) -> Array: return range(w["letters"].size()).map(func(i: int) -> String: return "kaal" if i in paar else "goud")

## Op het grote bord springen de twee lichtjes van hun tandje, en blijven erboven hangen. De streepjes zijn ook weg.
func _lichtjes_eraf(w: Dictionary, paar: Array) -> void:
	if r.gestopt: return
	var b := r.bord
	var van: Array = paar.map(func(i: int) -> Vector2: return b.lichtje_plek(i)[0] if not b.lichtje_plek(i).is_empty() else b.vak(i).get_center())
	_ruim_los()
	r.hoor("lichtje_op")
	_zet_bord(w, _kaal_schrift(w, paar), _nog_kaal(w, paar))
	var top := b.get_global_rect().position.y - 18.0
	for k in paar.size():
		var z: TekenLicht.Zwever = _hang_los(TekenLicht.Zwever.new())
		z.kom(van[k], Vector2(b.vak(paar[k]).get_center().x + (14.0 if k == 0 else -14.0), top))
	await r.pauze(0.95)

## Een tekenvlak met twee lichtjes erin. Het kind mag ze allebei oppakken: het zijn dezelfde.
class Ruilvlak extends TekenVlak:
	var tweede: TekenLicht.Lichtje         ## dat andere, dat straks zelf naar het tweede tandje vliegt

	## Het hele woord staat erop, dus de letters zijn klein: dan is het tandje van licht dat ook.
	func _leg_letter() -> void:
		super()
		_dik = minf(_schaal * TekenLicht.DIK * 1.12, _dik)
		_maak_veld(Vector2i((size / PX).ceil()).maxi(1))

	func leg_ruil(w: Dictionary, paar: Array) -> void:
		leg_bord(w, Tuinwerk._nog_kaal(w, paar), {"heel": true, "letters": Tuinwerk._kale_streken(w, paar)})
		gaatje = false
		vraag_letter(paar[0], "gleuf", true)

	func hang_op(p1: Vector2, p2: Vector2) -> void:
		for q: Array in [[_zwever, p1], [tweede, p2]]:
			if q[0] == null: continue
			q[0].position = q[1]
			q[0].zweef()

	func _neer(p: Vector2, vinger: int) -> void:
		if _zwever != null and tweede != null and tweede.position.distance_to(p) < _zwever.position.distance_to(p):
			var t := _zwever
			_zwever = tweede
			tweede = t
		super(p, vinger)

## Het bord vult het tekenvlak. Geeft welke letter het eerste tandje werd, en dan staat het hele woord er al; "" = gestopt.
func _kies_lichtje(w: Dictionary, a: Dictionary, paar: Array, keer: int, hoe: Dictionary) -> String:
	var b: Bordwerk = r.bordwerk()
	var een: int = paar[0]
	var twee: int = paar[1]
	var wie := str(w["letters"][een]["wie"])
	b._woord = w
	await r.bord_klein(true)
	if r.gestopt or hoe.get("vrij", false) and not _nog_vrij(): return ""
	var v := Ruilvlak.new()
	v.stijl = "hout"
	_hang(v)
	if not Hoofd.rust: r._dekking(v, 0.0)                       # hij komt straks pas op
	b._luister_naar(v)
	await r.get_tree().process_frame                         # het woord en de lichtjes een beeld later: samen is het voor een trage telefoon te veel
	if r.gestopt or not is_instance_valid(v) or hoe.get("vrij", false) and not _nog_vrij(): return ""
	var ook := "%s_%s" % [a["letters"][een]["wie"], a["letters"][een]["vorm"]]
	v.wenk = keer >= 3
	v.leg_ruil(w, paar)
	v.ook = [ook]
	r.bord.licht_vak(een)
	for n: Variant in _los: if is_instance_valid(n): n.queue_free()      # ze hangen nu in het tekenvlak
	_los.clear()
	v.tweede = v._nieuw_lichtje(Vector2.ZERO)
	v.laat_zweven(v.global_position)
	var hang := func() -> void:
		var m := v.bord.position.x + v.bord.vlak_van(een).get_center().x
		v.hang_op(Vector2(m - 26.0, 40.0), Vector2(m - 86.0, 44.0))
	hang.call()
	v.resized.connect(hang)
	r._kom_op(v)
	b._bord_fluistert(true)
	var eerste := _hokje_van(w, een)
	var fluister := func() -> void: await b._klinkt(str(eerste["klank"]), str(eerste["tekst"]), Praten.ZACHT)
	var begin := func() -> void:
		await fluister.call()
		if keer == 0: await r.zeg(hoe.get("zinnen", []))
	begin.call()
	v.lichtje_geland.connect(func(_nr: int) -> void:            # het ene ligt: dan weet het andere waar het hoort
		if v.tweede == null: return
		if r._spreekt != "stip": r.zeg_nu([])                    # het kind koos al: wat Stip nog wilde vragen hoeft niet meer
		var boven: bool = v._boven(v._lichtjes[-1].naar)
		var t := "%s_%s" % [(w if boven == _staat_boven(w, een) else a)["letters"][twee]["wie"], w["letters"][twee]["vorm"]]
		Geluid.speel("lichtje_vlieg")
		v.tweede.vlieg(v.bord.past(twee) * Schrijver.puntjes(t)[0], 0.6, func(_l: TekenLicht.Lichtje) -> void: Geluid.toon("lichtje_land", 4, 0.0)))
	var u: Dictionary
	if hoe.get("vrij", false):
		var klaar := [{}]
		v.klaar.connect(func(q: Dictionary) -> void: klaar[0] = q, CONNECT_ONE_SHOT)
		u = klaar[0] if await _speelt_tot(v, func() -> bool: return not klaar[0].is_empty()) else {}
		u = klaar[0]
	else: u = await b._tot_klaar(v, wie, fluister)
	b._bord_fluistert(false)
	if u.is_empty() or r.gestopt or not is_instance_valid(v): return ""
	var werd: Dictionary = w if u["letter"] == wie else a
	r.hoor("letter_" + str(u["letter"]))
	await r.pauze(0.15)
	if r.gestopt or not is_instance_valid(v): return ""
	v.bord.zet_los(werd, Streken.van_woord(werd), _nog_kaal(w, paar))
	v._licht.hide()
	for l: TekenLicht.Lichtje in v._lichtjes + [v.tweede]: if is_instance_valid(l): l.hide()
	_zet_bord(werd, Schrift.woord(str(werd["latijn"])), _nog_kaal(w, paar))
	for i: int in paar:
		if r.gestopt or not is_instance_valid(v): return ""
		r.bord.zet_letter(i, "goud")
		await v.streepje_erbij(i)
	return str(u["letter"]) if not r.gestopt else ""

static func _staat_boven(w: Dictionary, i: int) -> bool:
	var t := "%s_%s" % [w["letters"][i]["wie"], w["letters"][i]["vorm"]]
	return Schrijver.is_boven(Schrijver.puntjes(t)[0], Schrijver.romp(t))

static func _hokje_van(w: Dictionary, i: int) -> Dictionary:
	for h: Dictionary in w["hokjes"]: if i in h["letters"]: return h
	return {}

# ------------------------------------------------------------------ een gat waar twee letters passen

const LETTERS_NA := 6.0                ## s stil: de letters die erin passen springen van je tas, en gaan onder hun plaatje zitten ...
const PIJLEN_NA := 12.0                ## ... en dan komen de pijlen van de letter die het verhaal wil
const OP_DE_RAND := 28.0               ## zo groot is een letter die op de rand van het tekenvlak zit ...
const UIT_HET_BORD := 40.0             ## ... en een die uit het grote bord springt

## Een bord met een gat op plek `i`. `woord` = het woord met de letter waar de pijlen straks van zijn. `hoe`:
##   ook        {"alif": "naar"}: wie er nog meer in past, en welk woord het dan is
##   hulp       "hoofd"          zinnen   wat Stip zegt terwijl het kind al mag beginnen
##   plaatjes   {"waaw": "lantaarn", "alif": "vlam"}: deze plaatjes van licht zweven erboven, het eerste vooraan; een tik, en het fluistert dat woord
##   rand       "alif": die was er al. Hij zit op de rand, aan het eind van het woord, en telt niet meer
##   anders     "bord_wacht_op_vuur_of_licht": wat Stip zegt als er een heel andere letter kwam kijken
## Geeft wie het werd. Zijn klinkerteken staat er dan bij, en het bord hangt er groot; "" = gestopt.
func vul_het_gat(woord: String, i: int, hoe := {}) -> String:
	if r.gestopt: return ""
	var w := Woorden.woord(woord)
	var b: Bordwerk = r.bordwerk()
	var vraag := str(w["letters"][i]["wie"])
	var woorden: Dictionary = {vraag: woord}.merged(hoe.get("ook", {}))      # letter -> het woord dat er dan staat
	var rand := str(hoe.get("rand", ""))
	var standen := _met_gat(w, i)
	if r.bord != null and is_instance_valid(r.bord) and r.bord.woord in woorden.values() and r.bord.letter_stand(i) == "goud": await _springt_eraf(w, i, standen, rand)
	else:
		r.sluit_bord()
		r.toon_bord(woord, standen)
		r.bord.zet_letter(i, "weg", true)                    # niet de vorm van Waaw: die verklapt wat erin past
		await r.pauze(0.35)
	if r.gestopt: return ""
	b._woord = w
	await r.bord_klein(true)
	if r.gestopt: return ""
	var v := Gatvlak.new()
	v.stijl = "hout"
	_hang(v)
	b._luister_naar(v)
	v.woorden = woorden
	v.leg_gat(w, i)
	v.vraag_letter(i, str(hoe.get("hulp", "hoofd")))
	r._kom_op(v)
	var past: Array = woorden.keys().filter(func(l: String) -> bool: return l != rand)
	v.ook = _vormen(past, str(w["letters"][i]["vorm"])).filter(func(t: String) -> bool: return t != v.teken)
	r.bord.zet_letter(i, "weg", true)
	r.bord.licht_vak(i)
	if v.andere.is_connected(b._andere): v.andere.disconnect(b._andere)
	v.andere.connect(_komt_kijken_bij_het_gat.bind(str(hoe.get("anders", ""))))
	await r.get_tree().process_frame                         # de rest een beeld later: samen is het voor een trage telefoon te veel
	if r.gestopt or not is_instance_valid(v): return ""
	_zet_plaatjes(hoe.get("plaatjes", {}), past, woorden, i)
	if rand != "": _op_de_rand(rand)
	r.zeg(hoe.get("zinnen", []))
	_help_bij_het_gat(v, past, woorden, i)
	var u: Dictionary = await b._tot_klaar(v, vraag, r.herhaal)
	if u.is_empty() or r.gestopt or not is_instance_valid(v): return ""
	var wie := str(u["letter"])
	var werd := Woorden.woord(str(woorden[wie]))
	Staat.schreef(wie, str(u["hulp"]))
	_plaatjes_weg(wie)
	var kaal: Array = _met_gat(werd, i).map(func(s: String) -> String: return s if s != "gat" else "goud")      # alleen het klinkerteken mist nog
	_zet_bord(werd, Schrift.woord(str(werd["latijn"])), kaal.duplicate())
	r.bord.zet_letter(i, "weg", true)
	await b._landt(v, i, "goud")
	r.hoor("letter_" + wie)
	if is_instance_valid(v): v.glas_naast_zijn_kop(i)
	b._geef_thee(i)
	for k in kaal.size(): if kaal[k] == "kaal" and not r.gestopt and is_instance_valid(v):
		r.bord.zet_letter(k, "goud")
		await v.streepje_erbij(k)
	await r.pauze(0.2)
	if r.gestopt: return ""
	r.sluit_vlak()
	_ruim_los()
	await r.bord_klein(false)
	return wie if not r.gestopt else ""

## Een tekenvlak met een gat waar meer letters passen, en voor allemaal is er plaats. Wordt het een andere dan die van het woord dat er lag, dan ligt daarna zijn woord er.
class Gatvlak extends TekenVlak:
	var woorden := {}                      ## letter -> het woord dat er dan staat

	func _init() -> void:
		super()
		rustig = true

	## In het gat heeft een letter meer plaats dan hij zelf groot is, en het bord hangt een glas thee links van die plaats. Hier rekent het uit waar dat is met de letter zelf, en onthoudt het.
	func glas_naast_zijn_kop(i: int) -> void:
		if bord == null: return
		var hier: Dictionary = bord._s.letters[i]
		var ruim: Rect2 = hier["vlak"]
		hier["vlak"] = Streken.van_woord(Woorden.woord(bord.woord)).letters[i]["vlak"]
		bord._glas_plek(i)
		hier["vlak"] = ruim

	func leg_gat(w: Dictionary, i: int) -> void: leg_bord(w, _open_gat(w, i), {"schrijft": [i], "letters": _ruim_genoeg(w, i, woorden)})

	static func _open_gat(w: Dictionary, i: int) -> Array: return Tuinwerk._met_gat(w, i).map(func(s: String) -> String: return s if s != "gat" else "weg")

	## De streken van dit woord, met in het gat zo veel plaats als de hoogste en de laagste letter nodig heeft, en als zijn buren.
	static func _ruim_genoeg(w: Dictionary, i: int, past: Dictionary) -> Streken: return Tuinwerk._een_keer(["gat", w["latijn"], i, past.keys()], func() -> Streken:
		var goed := Streken.van_woord(w) as Streken
		var s := Streken.new(w)
		for k in goed.lijnen.size():
			s.zet(k, goed.lijnen[k], Transform2D(0.0, Vector2.ONE * Schrift.HONDERD, 0.0, Vector2.ZERO) * (goed.letters[k]["lichtjes"] as PackedVector2Array))
			s.zet_streepje(k, goed.tekens[k])
		var vlak_: Rect2 = s.letters[i]["vlak"]
		for l: String in past:
			var t := "%s_%s" % [l, w["letters"][i]["vorm"]]
			if not Schrijver.bron().has(t): continue
			var k := Schrijver.kader(Schrijver.romp(t)).grow(TekenLicht.DIK)
			vlak_ = vlak_.merge(Rect2(vlak_.get_center().x, k.position.y / Schrift.HONDERD, 0.0, k.size.y / Schrift.HONDERD))
		if i > 0: vlak_ = vlak_.merge(s.letters[i - 1]["vlak"])      # wie ervoor staat is er helemaal, met zijn lichtje, en van wie erna komt het begin: anders zie je niet waar het gat tussen zit
		if i + 1 < s.letters.size():
			var erna: Rect2 = s.letters[i + 1]["vlak"]
			vlak_ = vlak_.merge(Rect2(erna.end.x - erna.size.x * 0.6, vlak_.get_center().y, erna.size.x * 0.6, 0.0))
		s.letters[i]["vlak"] = vlak_
		return s) as Streken

	## Het vlak licht niet uit zichzelf op als een van de twee: hulp komt van _help_bij_het_gat. Vraagt het kind er zelf om, dan mag het wel.
	func licht_op() -> void: if hulp != "hoofd" or not is_equal_approx(_stil, LOKT_NA * 0.4): super()

	func _word(teken_: String) -> void:
		var w := Woorden.woord(str(woorden.get(Schrijver.letter(teken_), "")))
		if not w.is_empty() and bord != null and bord.woord != w["latijn"]:
			bord.zet_los(w, _ruim_genoeg(w, _i, woorden), _open_gat(w, _i))
			bord.kijk_naar(_i, false, true)
		super(teken_)

## Een gat op plek i. Wie bij het zelfde stukje hoort weet nog niet welk klinkerteken hij krijgt: dat hangt van de letter in het gat af.
static func _met_gat(w: Dictionary, i: int) -> Array:
	var samen: Array = _hokje_van(w, i).get("letters", [])
	return range(w["letters"].size()).map(func(k: int) -> String: return "gat" if k == i else "kaal" if k in samen and Schrift.klinker(w, k) != "" else "goud")

static func _vormen(letters: Array, vorm: String) -> Array:
	var uit := []
	for l: String in letters: for f: String in [vorm, "los"]: if Schrijver.bron().has("%s_%s" % [l, f]): uit.append("%s_%s" % [l, f])
	return uit

## Een andere letter komt even kijken. Er passen er hier twee, dus Stip zegt niet op wie het bord wacht.
func _komt_kijken_bij_het_gat(soort: String, letter: String, zin: String) -> void:
	Staat.tel("andere_" + soort)
	if soort == "zoekt":
		await r.zeg_nu("lichtje_zoekt")                      # `return r.zeg_nu(...)` zonder await is een motorfout
		return
	r._gluur(letter)
	await r.zeg_nu([])
	await r.klank("naam_" + letter)
	if not r.gestopt: await r.zeg((["die_komt_later"] if soort == "later" else ["hoi_%s_kijken" % letter]) + ([zin] if zin != "" else []))

## Blijft het stil, dan komen eerst de letters, en dan pas de pijlen. Lukt het twee keer niet, dan ook.
func _help_bij_het_gat(v: TekenVlak, past: Array, woorden: Dictionary, i: int) -> void:
	var stil := 0.0
	var kwamen := false
	var hij := [v]
	while not r.gestopt and is_instance_valid(hij[0]) and r.vlak == hij[0] and hij[0]._fase in ["schuift", "schrijft"]:
		await r.get_tree().process_frame
		if not is_instance_valid(hij[0]): return
		var rust: bool = hij[0]._lijnen.is_empty() and not hij[0]._pen and Hoofd.nu.blad() == null
		stil = stil + minf(r.get_process_delta_time(), 0.1) if rust else 0.0
		if stil > LETTERS_NA and not kwamen and r._spreekt == "":
			kwamen = true
			_letters_onder_hun_plaatje(past, woorden, i)
		if hij[0]._mis >= 2 or stil > PIJLEN_NA:
			if is_instance_valid(hij[0]): hij[0]._help()
			return

# ------------------------------------------------------------------ plaatjes, en letters op de rand

## Een plaatje van licht om op te tikken.
class Plaatje extends Control:
	signal getikt()
	var beeld: Texture2D
	var _t := randf() * TAU
	var _hup := 0.0

	static func maak(naam: String, zo: String) -> Plaatje:
		var p := Plaatje.new()
		p.name = zo
		p.beeld = Platen.plaat("licht", naam).tex
		p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		p.add_to_group("tikbaar")
		return p

	func _gui_input(e: InputEvent) -> void:
		if not Scherm.is_tik(e): return
		accept_event()
		_hup = 0.5
		getikt.emit()

	func _process(delta: float) -> void:
		if Hoofd.rust: return
		_t += delta
		_hup = maxf(0.0, _hup - delta)
		queue_redraw()

	func _draw() -> void:
		var op := sin(_t * 1.7) * 2.0 - absf(sin(_hup / 0.5 * PI)) * 9.0
		var s := minf(size.x, size.y)
		draw_texture_rect(beeld, Rect2((size.x - s) * 0.5, (size.y - s) * 0.5 + op, s, s), false)

var _plaatjes := {}                    ## letter -> zijn plaatje
var _bij_het_gat := {}                 ## letter -> de letter zelf, op de rand

## Boven het tekenvlak, naast het kleine bord: het eerste rechts, het tweede links.
func _zet_plaatjes(wat: Dictionary, past: Array, woorden: Dictionary, _i: int) -> void:
	_plaatjes.clear()
	_bij_het_gat.clear()
	var nr := 0
	for l: String in wat:
		if l in past and Platen.heeft("licht", str(wat[l])):
			var p: Plaatje = _hang_los(Plaatje.maak(str(wat[l]), "plaatje_" + l))
			p.set_meta("nr", nr)
			_plaatjes[l] = p
			p.getikt.connect(func() -> void: _fluister_woord(str(woorden[l])))
			if not Hoofd.rust:
				p.modulate.a = 0.0
				p.create_tween().tween_property(p, "modulate:a", 1.0, 0.4)
		nr += 1
	_leg_plaatjes()
	r.wereld.resized.connect(_leg_plaatjes_straks)

func _leg_plaatjes_straks() -> void:
	await r.get_tree().process_frame
	if not r.gestopt: _leg_plaatjes()

func _naast(nr: int) -> Rect2:
	var v: Rect2 = r.wereld.veilig()
	var tot := r._vlak_top()
	var p := r._bord_plek(true)
	var half: float = r.bord.size.x * 0.5 * p.z if r.bord != null and is_instance_valid(r.bord) else 60.0
	var m := v.get_center().x
	var vak := Rect2(m + half, v.position.y, v.end.x - m - half, tot - v.position.y) if nr == 0 else Rect2(v.position.x, v.position.y, m - half - v.position.x, tot - v.position.y)
	var s := clampf(minf(vak.size.x - 8.0, vak.size.y - 4.0), 52.0, 100.0)
	return Rect2(vak.get_center() - Vector2(s, s) * 0.5, Vector2(s, s))

func _leg_plaatjes() -> void:
	if r.bord == null or not is_instance_valid(r.bord) or r.vlak == null or not is_instance_valid(r.vlak): return
	for l: String in _plaatjes: if is_instance_valid(_plaatjes[l]):
		var hier := _naast(int(_plaatjes[l].get_meta("nr")))
		_plaatjes[l].position = hier.position
		_plaatjes[l].size = hier.size
	for l: String in _bij_het_gat: if is_instance_valid(_bij_het_gat[l]): _bij_het_gat[l].position = _rand_plek(l)

func _plaatjes_weg(_wie: String) -> void:
	if is_instance_valid(r.wereld) and r.wereld.resized.is_connected(_leg_plaatjes_straks): r.wereld.resized.disconnect(_leg_plaatjes_straks)
	_plaatjes.clear()
	_ruim_los()

## Zacht, in stukjes: "naa... r".
func _fluister_woord(woord: String) -> void:
	r._stil = 0.0
	for h: Dictionary in Woorden.woord(woord)["hokjes"]:
		if not await r.bordwerk()._klinkt(str(h["klank"]), str(h["tekst"]), Praten.ZACHT): return
		await r.pauze(0.2)

## Waar een letter zit: op de bovenrand van het tekenvlak, onder zijn plaatje. Heeft hij er geen meer, dan links: aan het eind van het woord, nooit ervoor.
func _rand_plek(l: String) -> Vector2:
	var f: LetterFiguur = _bij_het_gat[l]
	var x: float = _plaatjes[l].position.x + _plaatjes[l].size.x * 0.5 if _plaatjes.has(l) and is_instance_valid(_plaatjes[l]) else r.vlak.position.x + 40.0
	return Vector2(x, r.vlak.position.y + 5.0 - f.vlak().end.y)

func _op_de_rand(l: String) -> LetterFiguur:
	var f := LetterFiguur.maak(l, OP_DE_RAND)
	_hang_los(f)
	_bij_het_gat[l] = f
	f.position = _rand_plek(l)
	return f

## De letters die erin passen springen van je tas, gaan onder hun plaatje zitten, en zeggen wat ze hier zeggen: "aa", "oe".
func _letters_onder_hun_plaatje(past: Array, woorden: Dictionary, i: int) -> void:
	for l: String in past:
		if r.gestopt or r.vlak == null or not is_instance_valid(r.vlak): return
		var f := _op_de_rand(l)
		var hier := f.position
		var tas := r.paneel.vakje("speld/" + l)
		if tas != null: f.position = tas.get_global_rect().get_center()
		r.paneel.hup("speld/" + l)
		r.hoor("zwiep")
		await f.vlieg(hier, 0.55)
		if r.gestopt or not is_instance_valid(f): return
		var hij: Dictionary = Woorden.woord(str(woorden[l]))["letters"][i]
		f.praat = true
		await r.bordwerk()._klinkt(str(hij["zegt"]), Schrift.zegt_hier(Woorden.woord(str(woorden[l])), i))
		if is_instance_valid(f): f.praat = false

## Op het grote bord springt letter i eraf, en het gat is weer open. Gaat hij op de rand zitten (`rand`), dan vliegt hij daar straks heen; anders terug naar je tas.
func _springt_eraf(w: Dictionary, i: int, standen: Array, rand := "") -> void:
	var b := r.bord
	var wie := str(Woorden.woord(b.woord)["letters"][i]["wie"])
	var van := b.vak(i).get_center()
	r.hoor("zwiep")
	_zet_bord(w, Schrift.woord(str(w["latijn"])), standen)
	if Hoofd.rust: return
	var f := LetterFiguur.maak(wie, UIT_HET_BORD)
	r._boven.add_child(f)
	f.position = van
	var tas := r.paneel.vakje("speld/" + wie)
	var naar := tas.get_global_rect().get_center() if tas != null and rand == "" else Vector2(b.global_position.x + 34.0, b.global_position.y - 8.0)
	await f.vlieg(naar, 0.55)
	if is_instance_valid(f): f.queue_free()

## Op het grote bord springt de letter van een ander woord op plek `i`, met zijn klinkerteken, en het bord zegt wat er nu staat. Terug gaat net zo.
func wissel_letter(woord: String, i: int) -> void:
	if r.gestopt: return
	var w := Woorden.woord(woord)
	var standen := _met_gat(w, i)
	if r.bord == null or not is_instance_valid(r.bord):
		r.toon_bord(woord, standen)
		await r.pauze(0.35)
	elif r.bord.woord == woord and r.bord.letter_stand(i) == "goud": return
	else: await _springt_eraf(w, i, standen)
	if r.gestopt or r.bord == null: return
	await _springt_erop(str(w["letters"][i]["wie"]), i)
	if r.gestopt or r.bord == null: return
	for k in standen.size(): if standen[k] == "kaal": r.bord.zet_letter(k, "goud")
	r.hoor("tik")
	await r.pauze(0.45)
	await r.zeg_woord()

## Een letter springt van zijn speldje naar zijn plek op het grote bord.
func _springt_erop(l: String, i: int) -> void:
	var tas := r.paneel.vakje("speld/" + l)
	if tas != null and not Hoofd.rust:
		r.paneel.hup("speld/" + l)
		await _vlieg_plaat(l + "_los", 34.0, tas.get_global_rect().get_center(), r.bord.vak(i).get_center())
	if r.gestopt or r.bord == null or not is_instance_valid(r.bord): return
	r.bord.zet_letter(i, "goud")
	r.hoor("letter_" + l)
	r.bordwerk()._geef_thee(i)

## De gouden letter vliegt met een boog van hier naar daar.
func _vlieg_plaat(teken: String, hoog: float, van: Vector2, naar: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = TekenVlak.plaat(teken, hoog)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * PixelVak.PX
	s.position = van
	r._boven.add_child(s)
	r.hoor("zwiep")
	var top := Vector2((van.x + naar.x) * 0.5, minf(van.y, naar.y) - 70.0)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = van.lerp(top, d).lerp(top.lerp(naar, d), d), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 1.2)
	if is_instance_valid(s): s.queue_free()

# ------------------------------------------------------------------ eerst los, dan in het woord

## De letters staan eerst los op het bord, zoals het kind ze leerde. Dan stappen ze een voor een in het woord: hun vorm verandert, en hun lichtjes blijven. `hoe`:
##   wie      per letter: "tas" = hij springt van de tas, "er" = hij staat er al
##   zinnen   een rij bij elke letter die instapt
## Daarna staat het bord klaar voor r.lees(). false = gestopt.
func stap_in_het_woord(woord: String, hoe := {}) -> bool:
	if r.gestopt: return false
	var w := Woorden.woord(woord)
	var n: int = w["letters"].size()
	var wie: Array = hoe.get("wie", [])
	r.sluit_bord()
	var stap := Instap.new()
	r.toon_bord(woord, _allemaal("weg", w), func() -> Array:      # bij elke losse letter komt Stip even staan
		stap.zet(r.bord, w)
		r.bord.add_child(stap)
		return range(n).map(func(i: int) -> float: return stap.plek(i).x))
	r.bordwerk()._woord = w
	r.bord._pijl.position.x = -400.0                          # de losse letters nemen het hele bord: de pijl komt terug als ze erin staan
	for i in n: if i >= wie.size() or wie[i] != "tas": stap.toon(i)
	await r.pauze(0.5)
	for i in n:
		if r.gestopt or not is_instance_valid(stap): return false
		if i >= wie.size() or wie[i] != "tas": continue
		var l := str(w["letters"][i]["wie"])
		var tas := r.paneel.vakje("speld/" + l)
		if tas != null and not Hoofd.rust:
			r.paneel.hup("speld/" + l)
			await _vlieg_plaat(l + "_los", 60.0, tas.get_global_rect().get_center(), stap.plek(i))
		if r.gestopt or not is_instance_valid(stap): return false
		stap.toon(i)
		r.hoor("letter_" + l)
		await r.pauze(0.4)
	await r.pauze(0.5)
	for i in n:
		if r.gestopt or not is_instance_valid(stap): return false
		if is_instance_valid(r.stip): r.stip.hup_naar(r._op_de_plank(stap.plek(i).x))
		r.hoor("zwiep", -4.0)
		stap.ga(i)
		await r.zeg(hoe["zinnen"][i] if i < hoe.get("zinnen", []).size() else [])
		var hij := [stap]
		await r.tot(func() -> bool: return not is_instance_valid(hij[0]) or hij[0].is_er(i), 4.0)
		r.hoor("klik", -4.0)
	if r.gestopt or not is_instance_valid(stap) or r.bord == null: return false
	r.bord._leg()
	for i in n: r.bord.zet_letter(i, "kaal" if Schrift.klinker(w, i) != "" else "goud", true)
	stap.queue_free()
	for i in n: r.bordwerk()._geef_thee(i)
	for i in n: if Schrift.klinker(w, i) != "": r.bord.zet_letter(i, "goud")
	r.hoor("tik")
	await r.pauze(0.7)
	return not r.gestopt

## Letters die van los naar hun vorm in het woord gaan, op een groot bord: elk punt van de streek schuift naar zijn nieuwe plek.
class Instap extends Node2D:
	const N := 64                          ## punten per streek
	const STAP_S := 0.9
	var _l: Array = []                     ## per letter: {van, naar (punten), lvan, lnaar (lichtjes), er, d}
	var _bord: Bord
	var _t := 0.0

	func zet(b: Bord, w: Dictionary) -> void:
		_bord = b
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var ls: Array = w["letters"]
		var s := b.schrift()
		var los: Array = ls.map(func(l: Dictionary) -> Dictionary: return {"romp": Schrijver.romp(str(l["wie"]) + "_los")[0], "licht": Schrijver.puntjes(str(l["wie"]) + "_los")})
		var om: Array = los.map(func(q: Dictionary) -> Rect2: return Schrijver.kader([q["romp"], q["licht"]] if not q["licht"].is_empty() else [q["romp"]]).grow(TekenLicht.DIK * 1.3))
		var breed := 26.0 * (ls.size() - 1)
		var hoog := 0.0
		var laag := 0.0
		for q: Rect2 in om:
			breed += q.size.x
			hoog = minf(hoog, q.position.y)
			laag = maxf(laag, q.end.y)
		var binnen := Rect2(Vector2.ZERO, (b.size / PixelVak.PX).floor()).grow(-Bord.LIJST - 8.0)
		var maat := minf(binnen.size.x / breed, binnen.size.y / (laag - hoog))
		var x := binnen.get_center().x + breed * maat * 0.5
		var y := binnen.get_center().y - (hoog + laag) * 0.5 * maat
		for i in ls.size():
			var t := "%s_%s" % [ls[i]["wie"], ls[i]["vorm"]]
			var hier := Transform2D(0.0, Vector2(maat, maat), 0.0, Vector2(x - om[i].end.x * maat, y))
			x -= (om[i].size.x + 26.0) * maat
			var daar := Transform2D(0.0, Vector2.ONE * b._maat / Schrift.HONDERD, 0.0, b._nul + s.nul(i) * b._maat)
			var naar: PackedVector2Array = Schrijver.romp(t)[0]
			if i + 1 < ls.size() and ls[i]["vorm"] in ["begin", "midden"]:      # zijn arm reikt tot zijn buur
				var buur: Vector2 = Schrijver.romp("%s_%s" % [ls[i + 1]["wie"], ls[i + 1]["vorm"]])[0][0] + (s.nul(i + 1) - s.nul(i)) * Schrift.HONDERD
				naar.append(buur)
			_l.append({"van": hier * Schrijver.verdeel(los[i]["romp"], N), "naar": daar * Schrijver.verdeel(naar, N), "lvan": hier * (los[i]["licht"] as PackedVector2Array), "lnaar": daar * Schrijver.puntjes(t), "er": false, "gaat": false, "d": 0.0,
				"r0": maxi(3, roundi(TekenLicht.DIK * maat)), "r1": maxi(3, roundi(TekenLicht.DIK * b._maat / Schrift.HONDERD))})

	func toon(i: int) -> void:
		_l[i]["er"] = true
		queue_redraw()

	func ga(i: int) -> void:
		_l[i]["gaat"] = true
		if Hoofd.rust: _l[i]["d"] = 1.0
		queue_redraw()

	func is_er(i: int) -> bool: return _l[i]["d"] >= 1.0
	## Het midden van letter i, op het scherm.
	func plek(i: int) -> Vector2: return get_global_transform() * (Schrijver.kader([_punten(i)]).get_center() * PixelVak.PX)

	func _punten(i: int) -> PackedVector2Array:
		var d := smoothstep(0.0, 1.0, _l[i]["d"])
		if d <= 0.0: return _l[i]["van"]
		var uit := PackedVector2Array()
		for k in N: uit.append((_l[i]["van"][k] as Vector2).lerp(_l[i]["naar"][k], d))
		return uit

	func _process(delta: float) -> void:
		_t += delta
		for q: Dictionary in _l: if q["gaat"] and q["d"] < 1.0: q["d"] = minf(1.0, q["d"] + delta / STAP_S)
		queue_redraw()

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * PixelVak.PX)
		var lijnen := range(_l.size()).map(func(i: int) -> PackedVector2Array: return _punten(i) if _l[i]["er"] else PackedVector2Array())
		for laag in 4: for i in _l.size():
			var q: Dictionary = _l[i]
			if not q["er"]: continue
			var r := roundi(lerpf(q["r0"], q["r1"], q["d"]))
			var zo: Array = [[r, "rand", 0, 0], [r - 1, "diep", 0, 0], [r - 2, "vol", 0, -1], [r / 2 - 1, "licht", -r / 6, -r / 4]][laag]
			var rr := maxi(1, zo[0])
			var t := Schrift.rondje(rr, TekenLicht.GOUD[zo[1]])
			var fijn := Schrijver.verdeel(lijnen[i], clampi(ceili(Schrijver.lengte(lijnen[i]) / 2.5), 8, 150))
			for p in fijn: draw_texture(t, (p + Vector2(zo[2], zo[3]) - Vector2(rr, rr)).round())
		for i in _l.size(): if _l[i]["er"]: for k in _l[i]["lvan"].size():
			var p: Vector2 = (_l[i]["lvan"][k] as Vector2).lerp(_l[i]["lnaar"][mini(k, _l[i]["lnaar"].size() - 1)], smoothstep(0.0, 1.0, _l[i]["d"]))
			Schrift.teken_lichtje(self, p.floor(), roundi(lerpf(_l[i]["r0"], _l[i]["r1"], _l[i]["d"]) * TekenLicht.GAT), _t + k)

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

## Voor `vooruit()` van een hoofdstukje (docs/BOUW.md): wat er anders pas uitgerekend wordt als het kind eraan begint. Een rij met "veeg:taa", "planten:noen,baa,taa,waaw",
## "ruil:nabaat:banaat", "gat:noer:naar" en "stap:jad"; alleen wat er in dat hoofdstukje zit. Een heel bord en de toeter staan in Bordwerk.vooruit().
static func vooruit(wat: Array) -> Array[Callable]:
	var uit: Array[Callable] = []
	for q: String in wat:
		var een := q.get_slice(":", 1)
		match q.get_slice(":", 0):
			"veeg":
				uit.append(func(bij: Control) -> void:
					var v := Damp.new()
					v.size = Regie.maten(bij.size)["vlak"].size.round()
					bij.add_child(v)
					v.vraag(een, "los", "gleuf"))
				uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(een, Damp.FIGUUR)))
			"planten": for l in een.split(","): uit.append(func(bij: Control) -> void: bij.add_child(LetterPlant.van(l, LetterPlant.gewoon(l), {"voet": [80, 80], "hoog": 24, "bordje": {"midden": [70, 90], "breed": 19, "hoog": 10}})))
			"ruil": uit.append_array(_ruil_klaar(Woorden.woord(een), Woorden.woord(q.get_slice(":", 2))))
			"gat": uit.append_array(_gat_klaar(Array(q.split(":")).slice(1).map(func(w: String) -> Dictionary: return Woorden.woord(w))))
			"stap":
				uit.append(func(bij: Control) -> void: _zet_vast(bij, Woorden.woord(een)))
				for l: Dictionary in Woorden.woord(een)["letters"]: uit.append(func(_bij: Control) -> void: TekenVlak.plaat(str(l["wie"]) + "_los", 60.0))
	return uit

static func _ruil_klaar(w: Dictionary, a: Dictionary) -> Array[Callable]:
	var paar := _paar(w, a)
	var kaal := _nog_kaal(w, paar)
	var goud := _allemaal("goud", w)
	var zoekt := kaal.duplicate()
	zoekt[paar[0]] = "weg"                                   # zolang het kind kiest is het eerste tandje van licht, en ligt het niet op het bord
	var kale := func() -> Schrift: return _kale_streken(w, paar)
	var goed: Array = [w, a].map(func(q: Dictionary) -> Callable: return func() -> Schrift: return Streken.van_woord(q))
	var uit := _bord_klaar(func(v: TekenVlak) -> void: (v as Ruilvlak).leg_ruil(w, paar), Ruilvlak, [[w, kale, zoekt], [w, kale, kaal], [w, goed[0], kaal], [a, goed[1], kaal], [w, goed[0], goud], [a, goed[1], goud]])
	for q: Dictionary in [w, a]: uit.append(func(bij: Control) -> void: _zet_vast(bij, q))
	for k in kaal.size() + 1: uit.append(func(bij: Control) -> void: _zet_vast(bij, w, _kaal_schrift(w, paar), kaal, k - 1))
	for q: Dictionary in [w, a]: uit.append(func(bij: Control) -> void: _zet_vast(bij, q, null, kaal))
	uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(str(w["letters"][paar[0]]["wie"]), 36.0)))      # wie er komt kijken als het niet lukt
	return uit

## `woorden` = wat er kan komen te staan. Ze verschillen in een letter, en daar is het gat.
static func _gat_klaar(woorden: Array) -> Array[Callable]:
	if _paar(woorden[0], woorden[-1]).is_empty(): return [func(bij: Control) -> void: _zet_vast(bij, woorden[0])]      # maar een woord: dan weten we niet waar het gat is
	var i: int = _paar(woorden[0], woorden[-1])[0]
	var past := {}
	for w: Dictionary in woorden: past[str(w["letters"][i]["wie"])] = str(w["latijn"])
	var borden := []
	for w: Dictionary in woorden:
		var ruim := func() -> Schrift: return Gatvlak._ruim_genoeg(w, i, past)
		var vol := Gatvlak._open_gat(w, i)
		vol[i] = "goud"
		for standen: Array in [Gatvlak._open_gat(w, i), vol, _allemaal("goud", w)]: borden.append([w, ruim, standen])
	var uit := _bord_klaar(func(v: TekenVlak) -> void:
		(v as Gatvlak).woorden = past
		(v as Gatvlak).leg_gat(woorden[0], i)
		v.vraag_letter(i, "hoofd"), Gatvlak, borden)
	for w: Dictionary in woorden:
		uit.append(func(bij: Control) -> void: _zet_vast(bij, w))
		uit.append(func(bij: Control) -> void: _zet_vast(bij, w, null, _met_gat(w, i), 0))
	for l: String in past: for hoog: float in [OP_DE_RAND, UIT_HET_BORD]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, hoog)))
	return uit

## Het bord onder de hand rekent een letter pas uit als hij er komt te staan. Hier gebeurt dat vast, letter voor letter, op een vlak dat niemand ziet.
## `soort` = de klasse van het tekenvlak, `leg` = func(v): zo ligt het woord erop, `borden` = [woord, func() -> Schrift, standen] van alles wat erop kan komen te staan.
static func _bord_klaar(leg: Callable, soort: GDScript, borden: Array) -> Array[Callable]:
	var hier := [null]
	var uit: Array[Callable] = [func(bij: Control) -> void:
		var v: TekenVlak = soort.new()
		v.stijl = "hout"
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		v.hide()
		bij.add_child(v)
		leg.call(v)
		hier[0] = v]
	var al := {}
	for q: Array in borden: for k in q[2].size():
		var er := func(n: int) -> bool: return n >= 0 and n < q[2].size() and q[2][n] in ["goud", "kaal"]
		var zo := [q[1], k, q[2][k], er.call(k - 1), er.call(k + 1)]      # wie er naast hem ligt hoort erbij: daar loopt de glans in door
		if not er.call(k) or al.has(zo): continue
		al[zo] = true
		uit.append(func(_bij: Control) -> void:
			if not is_instance_valid(hier[0]): return
			var b: TekenBord = hier[0].bord
			b.zet_los(q[0], q[1].call(), q[2])
			b._s.plaat(k, b._maat, b._stijl(k))
			if q[2][k] == "kaal" and Schrift.klinker(q[0], k) != "": b._s.plaat(k, b._maat, "streepje"))
	uit.append(func(_bij: Control) -> void: if is_instance_valid(hier[0]): hier[0].show())
	return uit

## Het grote bord met dit woord erop, een beeld lang achter wat er te zien is. `gloed` = van deze letter ook het licht eromheen: dat hoort er bij als het hele bord even oplicht.
static func _zet_vast(bij: Control, w: Dictionary, s: Schrift = null, standen: Array = _allemaal("goud", w), gloed := -1) -> void:
	var b := Bord.new()
	b.size = Regie.maten(bij.size)["bord"]
	bij.add_child(b)
	b.zet_los(w, s if s != null else Schrift.woord(str(w["latijn"])), standen)
	if gloed >= 0: b._s.plaat(gloed, b._maat, "gloed" if standen[gloed] == "goud" else "gloed_kaal")
	if "kaal" not in standen: b.toon_plaatje(str(w.get("plaatje", "")))      # als het voorgelezen is komt zijn plaatje erboven

func _toon(woord: String) -> void:
	r.sluit_bord()
	if not Woorden.woord(woord).is_empty(): r.toon_bord(woord, Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
