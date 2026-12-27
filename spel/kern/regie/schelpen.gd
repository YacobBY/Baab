# SPDX-License-Identifier: GPL-3.0-or-later
class_name Schelpen
extends ZeeSpel
## De schelpen (docs/VERHAAL-6.md, "Zo gaan de schelpen"): in elke schelp woont een klank, en er zijn er altijd twee met dezelfde. Luisteren, en tegen elkaar leggen. Er is niets fout.
##   await r.schelpen({"zinnen": ["twee_dezelfde_schelpen"], "pot": "glas"}) -> bool      de les: twee keer de lichte Haa, twee keer de diepe. Na twee keer slepen gaat het verder, wat het
##                                       kind ook bij elkaar legde. Lag er dan nog geen parel, of doet het tien tellen niets (of tikt het alleen maar), dan legt een golf er twee tegen elkaar. false = gestopt
##       "hints": ["hint_een_bij_je_oor"]      doet het kind helemaal niets, dan zegt Stip eerst die (kern/regie/zeespel.gd)
##       "paar": ["kaaf", "qaaf"]        andere klanken      "pot": "glas" = het theeglas van Baba      "blijft": true = daarna zelf r.schelpen_weg()
##   r.grapjes["schelpenmand"] = r.schelpen_vrij      vrij spelen: zes schelpen, twee paren die bijna gelijk klinken en twee grapjes, en steeds weer nieuwe
## Hoe het eruitziet staat in ui/schelpvlak.gd.

## Twee klanken die voor een Nederlands oor bijna gelijk zijn. Ze doen mee zodra het kind ze allebei kent, en de opnames er allebei zijn.
const PAREN := [["haa", "haa_dik"], ["kaaf", "qaaf"], ["haa_dik", "chaa"], ["raa", "ghajn"], ["ajn", "hamza"]]
const GRAPJES := ["krab", "boertje", "leeuw"]
const NIETS_S := 10.0                  ## s: doet het kind zo lang niets, dan helpt een golf
const KEREN := 2                       ## zo vaak slepen, en het verhaal gaat verder
const TIKKEN := 8                      ## tikt het kind alleen maar, dan doet de golf na zoveel keer voor dat je ze tegen elkaar kunt leggen
const NIEUW_NA := 2.2                  ## s: zijn alle paren gevonden, dan komt er een nieuwe golf met nieuwe

var vlak: SchelpVlak
var _wil := ""                         ## deze klank komt zodra Stip uitgepraat is

func hangt() -> bool: return is_instance_valid(r) and _is_groot(vlak) and r.op_plek()

func _begin(pot: String) -> void:
	weg()                                                    # speelde het kind er al mee, dan gaat dat eerst weg: anders ruimt _zet_groot() het nieuwe op
	vlak = SchelpVlak.new()
	vlak.pot = pot
	_zet_groot(vlak)
	vlak.set_meta("weg", weg)
	_leg()
	if not r.wereld.resized.is_connected(_leg): r.wereld.resized.connect(_leg)      # haalde de regie de schelpen weg toen het verhaal verderging, dan luistert hij nog
	vlak.zegt.connect(func(letter: String) -> void: _wil = "" if _zegt("klank_" + letter) else letter)
	_stip(false)
	r._kom_op(vlak)

func _leg() -> void:
	if not hangt(): return
	var v := r._vak_vlak()
	vlak.position = v.position.round()
	vlak.size = v.size.round()

## Stip zit nu bij de schelpen, en dus niet ook nog op de plek.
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
	var paar: Array = hoe.get("paar", PAREN[0])
	_begin(str(hoe.get("pot", "pot")))
	vlak.leg([paar[0], paar[1], paar[0], paar[1]])
	if not Hoofd.rust: await r.tot(func() -> bool: return not hangt() or not vlak.bezig(), 4.0)
	if r.gestopt or not hangt(): return false
	r._zet_wacht("tik", "schelp")
	_hints = hoe.get("hints", []).duplicate()
	r.zeg(hoe.get("zinnen", []))
	await r.tot(func() -> bool:
		if not hangt(): return true
		_stap()
		r._stil = 0.0
		if _praat() or vlak.bezig(): vlak.stilte = 0.0
		if vlak.geluisterd == 0 and vlak.keer == 0 and _hint_na(vlak.stilte): vlak.stilte = 0.0
		if vlak.keer >= KEREN: vlak.mag = false              # deze twee maken het af: wie maar door blijft slepen zou ze steeds opnieuw laten beginnen
		return vlak.keer >= KEREN and not vlak.bezig() or vlak.stilte > NIETS_S or vlak.keer == 0 and vlak.geluisterd >= TIKKEN and (not vlak.bezig() and not _praat() or vlak.geluisterd >= TIKKEN * 2))
	if r.gestopt or not hangt(): return false
	r._zet_wacht("")
	if vlak.in_de_pot.is_empty():
		vlak.mag = false
		vlak.golf_helpt()
		await r.tot(func() -> bool:
			_stap()
			return not hangt() or not vlak.in_de_pot.is_empty(), 8.0)
	await r.tot(func() -> bool:
		_stap()
		return not hangt() or not vlak.bezig() and not _praat(), 5.0)
	if r.gestopt or not hangt(): return false
	await r.pauze(0.7)
	if r.gestopt: return false
	if not hoe.get("blijft", false): weg()
	return true

# ------------------------------------------------------------------ zomaar spelen

## Welke paren er nu mee mogen doen. Achteraan staat het paar met de letter die het laatst thuiskwam: daar beginnen we mee (in hoofdstukje 27 Kaaf en Qaaf).
static func paren() -> Array:
	var al := _mogen()
	var laat := func(p: Array) -> int: return p.map(func(l: String) -> int: return Staat.gegevens["thuis"].find(l) if l != "hamza" else 99).max()
	var laatst: Variant = null
	for p: Array in al: if laatst == null or laat.call(p) >= laat.call(laatst): laatst = p
	return al.filter(func(p: Array) -> bool: return p != laatst) + ([laatst] if laatst != null else [])
static func _mogen() -> Array: return PAREN.filter(func(p: Array) -> bool: return p.all(func(l: String) -> bool: return _kent(l) and ResourceLoader.exists("res://stem/ar/klank_%s.ogg" % l)))
static func _kent(l: String) -> bool: return Staat.is_thuis(l) if l != "hamza" else "hamza" in Staat.tekens() or "vogeltje" in Staat.tekens() and Staat.is_thuis("ajn")

func _nieuwe(nr: int) -> Array:
	var al := paren()
	var paar: Array = al[(al.size() - 1 + nr) % al.size()] if not al.is_empty() else ["haa", "haa"]      # het nieuwste eerst
	return [paar[0], paar[1], paar[0], paar[1], GRAPJES[nr % 3], GRAPJES[(nr + 1) % 3]]

func vrij() -> void:
	if r.gestopt or not r.op_plek() or not _mag_spelen(): return
	_begin("pot")
	var mijn := vlak.get_instance_id()
	_vinkje(vlak, Vector2(-4.0, -16.0))
	var nr := [0]
	var klaar := [0.0]
	vlak.leg(_nieuwe(0))
	await _speelt_door(vlak, func() -> bool:
		if not hangt(): return false
		_stap()
		if not vlak.bezig() and not _praat():
			klaar[0] += minf(r.get_process_delta_time(), 0.5)
			if vlak.in_de_pot.size() >= SchelpVlak.VOL and klaar[0] > 1.0:
				klaar[0] = 0.0
				vlak.strooi_uit()
			elif vlak.een_paar().is_empty() and klaar[0] > NIEUW_NA:
				klaar[0] = 0.0
				nr[0] += 1
				vlak.leg(_nieuwe(nr[0]))
		else: klaar[0] = 0.0
		return vlak.stilte < 0.5 or vlak.bezig() or _praat())
	if is_instance_valid(vlak) and vlak.get_instance_id() == mijn: weg()      # begon het verhaal er intussen zelf een, dan blijft die
	_uitgespeeld()

## Voor `vooruit()` van een hoofdstukje: load("res://kern/regie/schelpen.gd").klaar()
static func klaar(_hoe: Array = []) -> Array[Callable]:
	var uit: Array[Callable] = []
	for k: String in SchelpBeeld.KLEUR:
		uit.append(func(_bij: Control) -> void:
			SchelpBeeld.dop(k)
			SchelpBeeld.bak(k))
		uit.append(func(_bij: Control) -> void: SchelpBeeld.binnen(k))
	uit.append(func(_bij: Control) -> void: for soort: String in ["pot", "glas"]: for voor: bool in [true, false]: SchelpBeeld.pot(soort, voor))
	return uit
