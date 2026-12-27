# SPDX-License-Identifier: GPL-3.0-or-later
class_name Echtproef
extends Speelproef
## Een proef in echte tijd, alleen tien keer zo snel: met de stemmen, de film, de sprongen en het wachten. In de rust-stand valt niet op wat er tussen twee
## stappen misgaat. Het kind tikt en schrijft met een echte vinger op het glas, en zijn duim ligt er al.
##   await _vanaf("baa")                         hoofdstukje 1, waar Baa al thuis is; "" = vooraan. Of _begin({..}): alleen het beginscherm
##   await _in(3, {"af": ["wakker"], "plek": "kade"})      een ander hoofdstukje, waar dat al af is en het kind daar was; zonder = vooraan
##   if await _tot("paal", "tik"): ...           speelt door tot het verhaal bij de paal op een tik wacht. Dan _tik_op("paal"), _tik(punt), _tik_midden(knop)
##   if await _wacht(func() -> bool: ..., wat)   tot iets waar is. En _s(0.5): zoveel tellen in het spel
##   await _eind()                               altijd, ook als er iets misging: dit zet alles terug
## Wacht op een toestand, en reken in tellen van het spel (`tijd`), nooit in beelden: op een drukke computer zijn dat er veel minder.

const SNEL := 10.0
const DUIM := Vector2(5, 330)          ## hier houdt het kind zijn toestel vast
const EVEN := 15000                    ## ms: komt het dan nog niet, dan komt het niet meer; ruim, ook voor een drukke computer
const GENOEG := 60000                  ## ... en voor een heel stuk verhaal

var h: Hoofd
var tijd := 0.0                        ## tellen in het spel, sinds _begin
var zinnen: Array[String] = []         ## wat het verhaal zei, in volgorde
var stemmen: Array[String] = []        ## elke stem die uit is, in volgorde; met " afgekapt" als er iets anders doorheen kwam
var _us := 0
var _zin := ""
var _duim := Vector2.INF               ## waar hij ligt
var _oor: Script                       ## het echte, zolang er een nagedaan oor zit

func _begin(vlaggen := {}, maat := Vector2i(360, 640)) -> void:
	h = await hoofd(maat)
	Staat.gegevens["vlaggen"] = vlaggen
	Hoofd.rust = false
	OS.low_processor_usage_mode_sleep_usec = 2000         # zonder scherm slaapt de motor 7 ms per beeld; zo zijn er in het spel ongeveer vijftig beelden per tel
	Geluid.set_process(false)                             # die telt op de klok: hieronder krijgt hij zijn tijd zelf
	Geluid.stem_klaar.connect(_op_stem)
	zinnen.clear()
	stemmen.clear()
	_duim = Vector2.INF
	_us = Time.get_ticks_usec()
	_vaart(SNEL)

## Zonder film, voor een kind dat Stip al kent. `al` = wat er de vorige keer al thuis was: "", "baa" of "alif".
func _vanaf(al: String, maat := Vector2i(360, 640)) -> void:
	await _begin({"kent_stip": true, "zag_film": al == "", "weet_van_stip": true}, maat)
	if al != "":
		Staat.gegevens["thuis"] = ["baa"] if al == "baa" else ["baa", "alif"]
		Staat.gegevens["gebleven"] = {"hoofdstuk": 1, "tot": al}
	h.speel(1)

## Hoofdstukje `nr`, van voren af aan, of waar `gebleven` zegt: {"af": ["ketel"], "plek": "plein", "tas": [...], "dieren": {...}} (docs/BOUW.md, "Bewaren").
func _in(nr: int, gebleven := {}, maat := Vector2i(360, 640)) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	if not gebleven.is_empty(): Staat.gegevens["gebleven"] = {"hoofdstuk": nr, "tot": gebleven["af"][-1], "tas": Staat.BEGIN[nr]["tas"], "thuis": Staat.BEGIN[nr]["thuis"]}.merged(gebleven, true)
	h.speel(nr)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje %d begint" % nr)

func _eind() -> void:
	h.stop_verhaal()
	await _s(5.0)                                         # wat nog wachtte loopt eerst leeg
	while h._wisselt: await _beeld()
	_vaart(1.0)
	OS.low_processor_usage_mode_sleep_usec = 6900         # zoals het was
	Geluid.zwijg()
	Geluid.stop_geluidjes()
	Geluid.set_process(true)
	Geluid.stem_klaar.disconnect(_op_stem)
	if _oor != null: Oor.set_script(_oor)
	_oor = null
	ruim_op()

## Er is een microfoon die mag, en het oor hoort steeds dit; `tijdens` wordt geroepen terwijl het luistert (nep_oor.gd). Voor _begin of _vanaf.
func _met_microfoon(hoort := "goed", tijdens := Callable()) -> void:
	_oor = Oor.get_script()
	Oor.set_script(load("res://tests/nep_oor.gd"))
	Oor.daarna = hoort
	Oor.tijdens = tijdens

func _op_stem(id: String) -> void: stemmen.append(id + (" afgekapt" if Geluid.praat() else ""))

## Zo snel gaat het spel. Voor wat in een halve tel gebeurt is gewoon (1.0) beter: dan zijn er ook op een drukke computer genoeg beelden. Zet het iets eerder
## dan je het nodig hebt: het beeld van nu loopt nog in het oude tempo.
func _vaart(keer: float) -> void: Engine.time_scale = keer

# ------------------------------------------------------------------ de klok

## Een beeld verder; de stemmen gaan even veel sneller als de rest.
func _beeld() -> void:
	await beelden()
	var nu := Time.get_ticks_usec()
	var s := (nu - _us) / 1000000.0
	_us = nu
	Geluid._stap(minf(s, 0.1) * Engine.time_scale)
	if Geluid._klinkt and Geluid._klok >= Geluid._eind: Geluid._stem.finished.emit()      # de speler zelf speelt gewoon door
	tijd += s * Engine.time_scale
	var z: String = h.regie._spreekt if h.regie != null and is_instance_valid(h.regie) else ""
	if z != _zin and z != "": zinnen.append(z)
	_zin = z

## Zoveel tellen in het spel. Net als in de regie telt een beeld voor hoogstens een halve tel: ook als de computer hapert is er dan intussen echt iets gebeurd.
func _s(s: float) -> void:
	while s > 0.0:
		var was := tijd
		await _beeld()
		s -= minf(tijd - was, 0.5)

## Tot dit waar is; false = het kwam niet.
func _wacht(klaar: Callable, wat: String) -> bool:
	var tot := Time.get_ticks_msec() + EVEN
	while not klaar.call():
		if Time.get_ticks_msec() > tot:
			_komt_niet(wat)
			return false
		await _beeld()
	return true

## Ligt het beeld stil? Van dichtbij kan het nog een halve tel opzij schuiven als het al groot genoeg is.
func _beeld_ligt_stil(w: Node) -> bool: return absf(w._zoom.x - w._zoom.z) < 0.01 and (w._schuift == null or not w._schuift.is_running())

## Is er een ander verhaal begonnen dan `was` (r.get_instance_id())? Vraag niet naar r zelf: die is dan al weg, en op een drukke computer kijkt de proef nog een paar beelden rond.
func _ander_verhaal(was: int) -> bool: return is_instance_valid(h.regie) and h.regie.get_instance_id() != was and h.regie.paneel != null and not h._wisselt

func _komt_niet(wat: String) -> void: fout("dit komt niet: %s; het laatst: %s" % [wat, h.regie.stand() if h.regie != null and is_instance_valid(h.regie) else h.naam])

## Speelt tot stap `tot` met wachten op `soort` ("" = zodra die stap er is), of tot "kijkje". `elke`: wordt elk beeld geroepen, met de regie. false = die stap
## kwam niet, is al voorbij, of het kind tikte acht keer en er gebeurde niets.
func _tot(tot: String, soort := "", elke := Callable()) -> bool:
	var laatst := Time.get_ticks_msec() + GENOEG
	var straks := 0.0
	var tikken := 0
	while Time.get_ticks_msec() < laatst and tikken < 8:
		var r: Regie = h.regie
		if tot == "kijkje" and h.naam == tot: return true
		if r != null and is_instance_valid(r) and r.paneel != null:
			if elke.is_valid(): elke.call(r)
			var s := r.stand()
			if s["stap"] == tot and (soort == "" or s["wacht"]["soort"] == soort): return true
			if tot in r.stappen and s["stap"] != tot: break
			match s["wacht"]["soort"]:
				"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				"tik": if _wacht_op_de_oven(): tikken = 0          # het brood bakt nog: dan kijkt het kind naar het ruitje
				elif tijd > straks:
					straks = tijd + 3.0
					tikken += 1
					_tik_op(str(s["wacht"]["wat"]))
				_: tikken = 0
		await _beeld()
	_komt_niet("%s %s" % [tot, soort])
	return false

## Hoe lang het kind hoogstens achter elkaar alleen kijkt en luistert: geef `van` elk beeld aan _tot(). Het telt niet mee zolang het kan tikken, schrijven, roepen of lezen.
##   var k := Kijkt.new()     await _tot("klaar", "", func(r: Regie) -> void: k.van(r, tijd))     k.langst, k.waar
class Kijkt extends RefCounted:
	var nu := 0.0
	var langst := 0.0
	var waar := ""
	var _was := -1.0
	func van(r: Regie, tijd_: float) -> void:
		nu = 0.0 if r._wacht["soort"] != "" else nu + (minf(tijd_ - _was, 0.5) if _was >= 0.0 else 0.0)      # een beeld telt voor hoogstens een halve tel: ook als de computer hapert
		_was = tijd_
		if nu <= langst: return
		langst = nu
		waar = r._stap

## Het konijn staat al bij dit ding: dan komt een tik erop meteen aan.
func _konijn_bij(ding: String) -> void:
	var w: Scherm = h.regie.wereld
	w.dier("speler").halt()
	w.dier("speler").zet_neer(w.staplek(ding))

# ------------------------------------------------------------------ vingers op het glas

## Een vinger komt neer of gaat weer omhoog. Net als op een toestel maakt alleen de eerste vinger er ook een namaakmuis bij.
func _vinger(nr: int, p: Vector2, neer: bool) -> void:
	if nr == 0:
		var m := InputEventMouseButton.new()
		m.device = InputEvent.DEVICE_ID_EMULATION
		m.button_index = MOUSE_BUTTON_LEFT
		m.position = p
		m.global_position = p
		m.pressed = neer
		_vp.push_input(m, true)
	var e := InputEventScreenTouch.new()
	e.index = nr
	e.position = p
	e.pressed = neer
	_vp.push_input(e, true)

## De duim gaat ergens anders liggen, en blijft daar.
func _leg_duim(p: Vector2) -> void:
	if _duim != Vector2.INF: _vinger(0, _duim, false)
	_duim = p
	_vinger(0, p, true)

## Een tik, met een andere vinger dan de duim die er al ligt.
func _tik(p: Vector2) -> void:
	if _duim == Vector2.INF: _leg_duim(DUIM)
	_vinger(1, p, true)
	_vinger(1, p, false)

## Op een ding van de plek ("paal"), op wie er staat ("dier:maatje"), op een bootje waar het verhaal op wacht ("bootje:waaw"), of op iets in de tas ("tas:briefje").
func _tik_op(wat: String) -> void:
	if wat == "knikker": return                          # die mag nog eens rollen, zo vaak als het kind wil: dit kind kijkt er een keer naar, en dan gaat het verhaal vanzelf verder
	if wat.begins_with("tas:"): return _tik_midden(h.regie.paneel.vakje(wat.replace(":", "/")))
	if wat == "snuit": return _tik_midden(h.regie.groot)      # Stips snuit, groot in beeld
	if wat in ["streepje", "helften"]: return _tik(h.regie.vlakken()["ding:" + wat].get_center())      # over een groot bord heen (kern/regie/bordjes5.gd)
	if wat == "trapgat" and h.regie.groot is GatVlak: return      # de letter vliegt het gat in, en komt vanzelf terug
	if _in_het_groot(wat): return
	if wat == "water" and is_instance_valid(h.regie.groot) and h.regie.groot.has_method("vlakken"):      # de sleep: een vinger die de walvis naar de dichtste bel stuurt, en blijft liggen
		var bel: Rect2 = h.regie.groot.vlakken().get("ding:water", Rect2())
		if not bel.has_area(): return
		if _duim == Vector2.INF: _leg_duim(DUIM)
		_vinger(1, Vector2.ZERO, false)
		return _vinger(1, bel.get_center(), true)
	var w: Scherm = h.regie.wereld
	var k := wat if wat.contains(":") else "ding:" + wat
	var v: Dictionary = w.vlakken()
	if wat.begins_with("bootje:") or wat == "donker_puntje" or wat == "touw" and h.regie.vlakken().has(k): v = h.regie.vlakken()      # het touw van de bel in 22 is van het spelletje; dat van de walvis in 28 ligt gewoon in de plek
	if v.has(k): _tik(w.get_global_transform() * v[k].get_center())
	else: fout("op %s kan het kind niet tikken" % wat)

## Past het kind op de winkel van de bakker (hoofdstukje 24), en is er nog geen brood klaar?
func _wacht_op_de_oven() -> bool:
	var g: Variant = h.regie.groot
	return is_instance_valid(g) and g is BakVlak and h.regie._wacht["wat"] == "bakoven" and g.klaar_vak() < 0

## Ligt er iets groot in beeld (de bakplaat van verhaal 5), dan is de tik daarvoor. Is er een plaat gebakken, dan is dit kind klaar met spelen: het vinkje.
func _in_het_groot(wat: String) -> bool:
	var g: Variant = h.regie.groot
	if is_instance_valid(g) and g is BakVlak and not g.is_queued_for_deletion():
		if g.klaar_vak() >= 0: _tik(g.global_position + g.deur_vlak(g.klaar_vak()).get_center() * PixelVak.PX)
		elif wat == "bakken_klaar": _tik_midden(g.get_node(wat))
		return true
	if not is_instance_valid(g) or not g is StrooiVlak or g.is_queued_for_deletion(): return false
	if g.gebakken_platen > 0 and g.has_node("toeter_klaar"): _tik_midden(g.get_node("toeter_klaar"))
	elif g.vlakken().has("ding:" + wat): _tik(g.vlakken()["ding:" + wat].get_center())
	return true

## Op een knop, een speldje, een ballon: midden erop.
func _tik_midden(c: Control) -> void: _tik(c.get_global_rect().get_center())

func _pen_neer(v: TekenVlak, p: Vector2) -> void:
	if _duim == Vector2.INF: _leg_duim(DUIM)
	_vinger(1, v.get_global_transform() * p, true)

func _pen_naar(v: TekenVlak, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 1
	e.position = v.get_global_transform() * p
	_vp.push_input(e, true)

func _pen_op(_v: TekenVlak) -> void: _vinger(1, Vector2.ZERO, false)
