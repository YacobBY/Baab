# SPDX-License-Identifier: GPL-3.0-or-later
class_name DruppelSpel
extends ZeeSpel
## Druppels vangen (docs/VERHAAL-7.md, "Zo gaat druppels vangen"): een plank met een glas en een trommel onder druppels met een letter erin. Op het glas wordt alles dun, op de trommel dik. Niets is fout.
##   await r.druppels({"zinnen": ["op_het_glas_wordt_alles_dun", "op_de_trommel_wordt_alles_dik"]}) -> bool      de les: acht druppels, en dan speelt de toren het wijsje. false = gestopt
##       "waar": "kamer"                in de kamer van de wachter, op een dienblad      "blijft": true = daarna zelf r.druppels_weg()
##       "hints": ["hint_rijd_met_de_plank"]      doet het kind niets, dan zegt Stip dit eerst (elk een keer), en pas daarna duwt ze
##       "bij": func(dik, nr)           na elke druppel: iets van de plek doet mee. Met de toon van het wijsje mee: "maat": func(dik, nr)
##   r.grapjes["trommel"] = r.druppels_vrij.bind("trap")      zomaar spelen: steeds acht nieuwe
## Doet het kind niets, dan duwt Stip de plank, en vallen ze vanzelf. Hoe het eruitziet staat in ui/druppelvang.gd.

const NIETS_S := 6.0                   ## s: rijdt het kind niet, dan duwt Stip
const VLUGGER_S := 1.4                 ## en daarna zo vlug, tot het kind weer iets doet
const KEER := 8

var vlak: DruppelVang
var _wil := ""
var _af := false

func hangt() -> bool: return is_instance_valid(r) and _is_groot(vlak) and r.op_plek()

## Welke paren er nu mee mogen doen: het kind kent ze allebei, en ze zijn getekend. Een letter die nog niet thuis is valt er nooit uit.
static func paren() -> Array: return DruppelVang.BROER.keys().filter(func(d: String) -> bool: return Staat.is_thuis(d) and Staat.is_thuis(DruppelVang.BROER[d]) and Schrijver.bron().has(DruppelVang.BROER[d] + "_los"))

## Acht druppels: van elk paar even vaak dun als dik, door elkaar, en nooit twee keer dezelfde achter elkaar. De eerste is dun.
static func acht(al: Array) -> Array:
	var zak: Array = []
	for i in KEER: zak.append(al[(i / 2) % al.size()] if i % 2 == 0 else DruppelVang.BROER[al[(i / 2) % al.size()]])
	if Hoofd.rust: return zak
	for poging in 40:
		var zo := zak.duplicate()
		zo.shuffle()
		if zo[0] in al and range(1, KEER).all(func(i: int) -> bool: return zo[i] != zo[i - 1]): return zo
	return zak                                               # met maar een paar lukt husselen niet: dan om en om

func _begin(waar: String) -> void:
	weg()                                                    # speelde het kind er al mee, dan gaat dat eerst weg: anders ruimt _zet_groot() het nieuwe op
	vlak = DruppelVang.new()
	vlak.waar = waar
	_zet_groot(vlak)
	vlak.set_meta("weg", weg)
	_leg()
	vlak._plank = vlak.maat().x * 0.5
	vlak._wil = vlak._plank
	if not r.wereld.resized.is_connected(_leg): r.wereld.resized.connect(_leg)      # ging het vorige beeld weg zonder weg(), dan luistert het nog
	vlak.zegt.connect(func(l: String) -> void: _wil = "" if _zegt("klank_" + l) else l)
	vlak.af.connect(func() -> void: _af = true)
	_af = false
	_wil = ""
	_stip(false)
	if not Hoofd.rust:
		vlak.modulate.a = 0.0
		vlak.create_tween().tween_property(vlak, "modulate:a", 1.0, 0.35)
		r.hoor("blad")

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
	if not is_instance_valid(r): return v.queue_free()
	if r.op_plek():
		if r.wereld.resized.is_connected(_leg): r.wereld.resized.disconnect(_leg)
		_stip(true)
	if r.groot == v: r.groot = null
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dooft(v)

func _stap() -> void: if _wil != "" and _zegt("klank_" + _wil): _wil = ""

func speel(hoe := {}) -> bool:
	if r.gestopt: return false
	var al := paren()
	if al.is_empty(): return true                            # geen enkel paar is thuis: dan valt er niets te horen
	_begin(str(hoe.get("waar", "trap")))
	if hoe.has("bij"): vlak.landde.connect(func(_l: String, dik: bool, nr: int) -> void: if r.op_plek(): hoe["bij"].call(dik, nr))
	vlak.leg(acht(al))
	_hints = hoe.get("hints", []).duplicate()
	r._zet_wacht("tik", "plank")
	r.zeg(hoe.get("zinnen", []))
	var deed := [0]
	var zelf := [false]                                      # Stip doet het nu
	await r.tot(func() -> bool:
		if not hangt(): return true
		_stap()
		r._stil = 0.0
		if _praat() and _mijn != r._spreekt: vlak.stilte = 0.0
		if vlak.deed > deed[0]:
			deed[0] = vlak.deed
			zelf[0] = false
		if vlak.hangt() and not zelf[0] and _hint_na(vlak.stilte): return false
		if vlak.hangt() and vlak.stilte > (VLUGGER_S if zelf[0] else NIETS_S) and vlak._druppel["t"] > 1.0:
			zelf[0] = true
			vlak.valt_zelf()
		return _af)
	if r.gestopt or not hangt(): return false
	r._zet_wacht("")
	await r.pauze(0.8)
	if r.gestopt: return false
	if not hoe.get("blijft", false): weg()
	return true

func vrij(waar := "trap") -> void:
	if r.gestopt or not r.op_plek() or not _mag_spelen(): return
	var al := paren()
	if al.is_empty(): return _uitgespeeld()
	_begin(waar)
	var mijn := vlak.get_instance_id()
	_vinkje(vlak, Vector2(4.0, 4.0 + r.wereld.veilig().position.y))
	vlak.leg(acht(al))
	var rust := [0.0]
	await _speelt_door(vlak, func() -> bool:
		if not hangt(): return false
		_stap()
		if _af:                                              # en weer acht nieuwe
			rust[0] += minf(r.get_process_delta_time(), 0.5)
			if rust[0] > 1.2:
				rust[0] = 0.0
				_af = false
				vlak.leg(acht(al))
		return vlak.stilte < 0.5 or vlak.speelt or _praat())
	if is_instance_valid(vlak) and vlak.get_instance_id() == mijn: weg()      # begon het verhaal er intussen zelf een, dan blijft die
	_uitgespeeld()

## Voor `vooruit()` van een hoofdstukje: load("res://kern/regie/druppels.gd").klaar("trap")
static func klaar(waar := "trap") -> Array[Callable]:
	return [func(_bij: Control) -> void: DruppelBeeld.druppel(),
		func(_bij: Control) -> void: DruppelBeeld.trommel(),
		func(_bij: Control) -> void: for ja: bool in [true, false]: DruppelBeeld.glas(ja),
		func(_bij: Control) -> void: for i: int in [-1, 0, 1]: DruppelBeeld.slak(i),
		func(_bij: Control) -> void:
			DruppelBeeld.plank(DruppelVang.BREED)
			LampBeeld.rondje(56),
		func(bij: Control) -> void: DruppelBeeld.wand(waar, Vector2i((Vector2(bij.size.x, roundf(_onder(bij.size))) / PixelVak.PX).round()))]
static func _onder(scherm: Vector2) -> float: return Regie.maten(scherm)["vlak"].end.y
