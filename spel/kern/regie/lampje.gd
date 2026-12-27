# SPDX-License-Identifier: GPL-3.0-or-later
class_name Lampje
extends ZeeSpel
## Het lampje van de wachter (docs/VERHAAL-7.md, "Zo gaat het lampje"): draaien aan een wiel met achtentwintig ruitjes, en elke letter die het kind kent schijnt met zijn eigen toon op de muur.
##   await r.lampje({"zinnen": [...]}) -> bool     de les: het kind draait, laat los, en het liedje loopt uit tot waar het ophoudt. Doet het niets (of tikt het alleen), dan speelt het lampje zichzelf.
##                                      false = gestopt. "blijft": true = het blijft staan tot r.lampje_weg()      "bij": func(letter, nr) = iets van de plek doet mee
##   await r.lampje({"groot": true})    de lamp van de toren: over de hele zee, en daarna klinkt het liedje een keer helemaal, van de eerste tot de achtentwintigste toon
##   r.lampje_vrij()                    zomaar spelen; een tik op het lampje in de tas doet dit vanzelf. In de laatste nacht: r.grapjes["wiel"] = r.lampje_vrij.bind(true)
##   await r.ruitje_aan("saad")         er kwam een letter thuis: het lampje komt even uit de tas, een ruitje gaat branden, en het eind van het liedje klinkt, met een toon erbij
## Welke ruitjes het kind dichtdeed onthoudt het spel tot het hoofdstukje uit is. Wat er te zien is staat in ui/lampvlak.gd.

const NIETS_S := 7.0                   ## s: doet het kind niets, dan speelt het lampje zichzelf een keer
const TIKKEN := 9                      ## en tikt het alleen maar, dan na zoveel keer
const GENOEG_S := 40.0                 ## s: pakt het kind in de les het wiel steeds weer vast, dan loopt het na zoveel tellen een keer helemaal uit

static var _wijsje := {}               ## hoofdstukje -> welke ruitjes er dicht zijn

var vlak: LampVlak
var _af := false
var _wil := ""

func hangt() -> bool: return is_instance_valid(r) and _is_groot(vlak) and r.op_plek()

func _begin(groot: bool, bij := Callable()) -> void:
	weg()                                                    # speelde het kind er al mee, dan gaat dat eerst weg: anders ruimt _zet_groot() het nieuwe op
	vlak = LampVlak.new()
	if groot: vlak.zet_groot()
	_zet_groot(vlak)
	vlak.set_meta("weg", weg)
	_leg()
	vlak.zet(Staat.gegevens["thuis"], _wijsje.get(Staat.nu, []))
	if not r.wereld.resized.is_connected(_leg): r.wereld.resized.connect(_leg)      # ging het vorige beeld weg zonder weg(), dan luistert het nog
	vlak.mag_lopen = func() -> bool: return is_instance_valid(r) and (r._spreekt == "" or r._spreekt == _mijn and not Geluid.praat())
	vlak.zegt.connect(func(l: String) -> void: _wil = l)
	vlak.af.connect(func(_heel: bool) -> void: _af = true)
	vlak.schijnt.connect(func(l: String, _nr: int) -> void:      # draait het kind door, dan houdt de vorige naam op: anders hoor je Qaaf terwijl je Ajn ziet
		if _mijn != "naam_" + l and _mijn.begins_with("naam_") and r._spreekt == _mijn:
			r._wees_stil()
			r.paneel._ballon.hide())
	if bij.is_valid(): vlak.schijnt.connect(func(l: String, nr: int) -> void: if r.op_plek(): bij.call(l, nr))
	_stip(false)
	_af = false
	_wil = ""
	if not Hoofd.rust:
		vlak.modulate.a = 0.0
		vlak.create_tween().tween_property(vlak, "modulate:a", 1.0, 0.4)
		r.hoor("lamp_vlam", -4.0)

## Zo breed als het beeld, van boven tot aan de balk.
func _leg() -> void:
	if not hangt(): return
	vlak.position = Vector2.ZERO
	vlak.size = Vector2(r.wereld.size.x, roundf(r.paneel.position.y))

func _stip(ja: bool) -> void:
	var m: Variant = r.wereld.dier("maatje") if r.op_plek() else null
	if is_instance_valid(m): m.visible = ja

func weg() -> void:
	if not is_instance_valid(vlak): return
	var v := vlak
	vlak = null
	_wijsje[Staat.nu] = v.uit()
	if not is_instance_valid(r): return v.queue_free()
	if r.op_plek():
		if r.wereld.resized.is_connected(_leg): r.wereld.resized.disconnect(_leg)
		_stip(true)
	if r.groot == v: r.groot = null
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dooft(v)

func _stap() -> void:
	if _wil == "": return
	if _zegt("naam_" + _wil) or _praat(): _wil = ""          # praat er iemand, dan hoeft zijn naam niet ook nog

func speel(hoe := {}) -> bool:
	if r.gestopt: return false
	var groot: bool = hoe.get("groot", false)
	_begin(groot, hoe.get("bij", Callable()))
	r._zet_wacht("tik", "wiel")
	r.zeg(hoe.get("zinnen", []))
	var s := [0.0]
	await r.tot(func() -> bool:                              # tot het liedje een keer uitliep, nadat het kind losliet
		if not hangt(): return true
		_stap()
		r._stil = 0.0
		var dt := minf(r.get_process_delta_time(), 0.5)
		if not _praat() or vlak.gedraaid > 0: s[0] += dt
		if _praat() and _mijn != r._spreekt: vlak.stilte = 0.0
		if vlak._vinger < 0 and vlak.mag and (vlak.modus == "rust" and vlak.stilte > NIETS_S or vlak.getikt >= TIKKEN and vlak.gedraaid == 0 or s[0] > GENOEG_S):      # het lampje doet het zelf
			vlak.mag = false
			if vlak.modus == "rust": vlak.speel_alles()
		if _af and vlak._vinger >= 0: _af = false            # het kind pakte het net weer vast
		return _af and not vlak.bezig())
	if r.gestopt or not hangt(): return false
	r._zet_wacht("")
	if groot and not vlak.vol:                               # voor het eerst helemaal: van de eerste tot de achtentwintigste toon
		vlak.mag = false
		vlak._uit.clear()
		_af = false
		await r.pauze(0.5)
		if r.gestopt or not hangt(): return false
		vlak.speel_alles()
		await r.tot(func() -> bool: return not hangt() or _af and not vlak.bezig(), 40.0)
		if r.gestopt or not hangt(): return false
	await r.pauze(0.6)
	if r.gestopt: return false
	if hangt(): vlak.mag = true
	if not hoe.get("blijft", false): weg()
	return true

func vrij(groot := false) -> void:
	if r.gestopt or not r.op_plek() or not _mag_spelen(): return
	if not Staat.gegevens["thuis"].any(func(l: String) -> bool: return l in LampVlak.RIJ): return _uitgespeeld()
	_begin(groot)
	var mijn := vlak.get_instance_id()
	_vinkje(vlak, Vector2(4.0, 4.0 + r.wereld.veilig().position.y))
	await _speelt_door(vlak, func() -> bool:
		if not hangt(): return false
		_stap()
		return vlak.stilte < 0.5 or vlak.bezig() or _praat())
	if is_instance_valid(vlak) and vlak.get_instance_id() == mijn: weg()      # begon het verhaal er intussen zelf een, dan blijft die
	_uitgespeeld()

## Een klein lampje hupt uit de tas, een donker ruitje gaat branden, en je hoort de laatste tonen van het liedje, met de nieuwe erbij.
func ruitje(letter: String) -> void:
	var nr := LampVlak.RIJ.find(letter)
	if r.gestopt or nr < 0 or not r.op_plek(): return
	var k := r.paneel.vakje("tas/lampje")
	var van: Vector2 = k.get_global_rect().get_center() if k != null else Vector2(r.wereld.size.x * 0.5, r.paneel.position.y + 30.0)
	if Hoofd.rust: return r.hoor("letter_" + letter)
	var s := Ruitje.new()
	s.nr = nr
	s.position = van
	r._boven.add_child(s)
	var naar := Vector2(clampf(van.x, 70.0, r.wereld.size.x - 70.0), r.paneel.position.y - 64.0)
	r.hoor("tas_in")
	var t := s.create_tween()
	t.tween_property(s, "position", naar, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(s, "scale", Vector2.ONE * 2.6, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await r.pauze(0.5)
	for i in range(maxi(0, nr - 3), nr + 1):
		if r.gestopt or not is_instance_valid(s): break
		if i == nr: s.aan = true
		r.hoor("letter_" + LampVlak.RIJ[i] if Geluid.bestaat("letter_" + LampVlak.RIJ[i]) else "sleep_ting", -2.0)
		await r.pauze(LampVlak.TEL_S * LampVlak.MAAT[i % 4] if i < nr else 0.8)
	if not is_instance_valid(s): return
	var w := s.create_tween()
	w.tween_property(s, "position", van, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	w.parallel().tween_property(s, "scale", Vector2.ONE, 0.3)
	w.tween_callback(s.queue_free)
	await r.pauze(0.3)

class Ruitje extends Node2D:
	var nr := 0
	var aan := false
	var _t := 0.0
	var _s := 0.0
	func _init() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _process(dt: float) -> void:
		_t += dt
		if aan: _s += dt
		queue_redraw()
	func _draw() -> void:
		var a := -(nr * TAU / 28.0) - PI / 2.0
		var p := Vector2.from_angle(a) * 11.5
		if aan:
			var g := 40.0 + 14.0 * sin(minf(_s * 5.0, PI))
			draw_texture_rect(TekenLicht.gloed(), Rect2(-Vector2(g, g), Vector2(g, g) * 2.0), false, Color(LampBeeld.kleur(nr, 0.4), 0.55))
		draw_texture(LampBeeld.klein(nr + 1 if aan else nr), Vector2(-15.5, -15.5))
		if aan: draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(7, 7), Vector2(14, 14)), false, Color(1, 1, 0.9, 0.7 + 0.3 * sin(_t * 9.0)))

## Voor `vooruit()` van een hoofdstukje: load("res://kern/regie/lampje.gd").klaar(true)      true = ook de grote lamp
static func klaar(_groot := false) -> Array[Callable]:
	var uit: Array[Callable] = [func(_bij: Control) -> void: LampBeeld.rondje(56), func(_bij: Control) -> void: LampBeeld.bundel(), func(_bij: Control) -> void: LampBeeld.huisje()]
	for nr in LampVlak.N:
		uit.append(func(_bij: Control) -> void: LampBeeld.ruit(LampVlak.RIJ[nr], "aan" if Staat.is_thuis(LampVlak.RIJ[nr]) else "donker", nr))
		uit.append(func(_bij: Control) -> void: if Geluid.bestaat("letter_" + LampVlak.RIJ[nr]): Geluid.haal_vast(["letter_" + LampVlak.RIJ[nr]]))
	return uit
