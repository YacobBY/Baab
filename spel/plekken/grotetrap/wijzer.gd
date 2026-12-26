# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De wijzer bij de grote trap. De pijl draait rustig rond, en 's nachts staat de haan erop en draait hij mee (docs/VERHAAL-3.md, hoofdstukje 1 en 5).
##   const Wijzer := preload("res://plekken/grotetrap/wijzer.gd")
##   var z := Wijzer.zet(r, true)           in de functie van de plek, elke keer als het kind daar binnenkomt. true = met de haan erop, en die praat dan ook (r.laat_praten)
##   await z.tol()                          drie keer vlug rond, steeds langzamer, met gepiep: een tik op de wijzer (r.grapjes["wijzer"] = z.tol als de haan erop staat)
##   z.kijk("rechts")                       hij draait even naar die kant toe, en gaat dan weer verder: om de beurt, zolang het kind nog kiest
##   await z.sta_stil("links")              met een ruk staat hij stil, en de haan wijst met zijn snavel. "rechts" = jamien, langs de bootjes; "links" = jasaar, langs de maan
##   z.slaap()                              weg is zijn kop, onder zijn vleugel
## Staat hij stil, dan onthoudt de reis dat (r.beeld): komt het kind terug, dan zet Wijzer.zet hem weer zo neer, en slaapt de haan.
## De pijl en de haan hebben dezelfde acht standen: 0 = naar rechts, 2 = naar je toe, 4 = naar links, 6 = van je af.

const NAAM := "wijzer_met_de_haan"
const RUSTIG := 0.33                   ## s per stand als hij vanzelf draait ...
const VLUG := 0.06                     ## ... en als hij ergens naartoe wil
const STAND := {"rechts": 0, "links": 4}
const WOORD := {"rechts": "jamien", "links": "jasaar"}

var r: Regie
var haan: Kijkgat.Stuk
var stand := 0
var stil := ""                         ## "rechts" of "links": hij staat, en draait niet meer
var _t := 0.0
var _wacht := 0.0                      ## s: zolang blijft hij even staan kijken
var _bezig := false
var _praat := false
var _slaapt := false

static func zet(regie: Regie, met_haan := false) -> Node2D:
	if not regie.op_plek(): return null
	var toneel: Node2D = regie.wereld.toneel()
	if toneel.has_node(NAAM): return toneel.get_node(NAAM)
	var z: Node2D = load("res://plekken/grotetrap/wijzer.gd").new()
	z.name = NAAM
	z.r = regie
	toneel.add_child(z)
	var was: Array = regie.reis.beelden.get("grotetrap/pijl", [""])
	for kant: String in STAND: if str(was[0]) == "pijl#%d" % STAND[kant]: z.stil = kant
	if z.stil != "": z.stand = STAND[z.stil]
	if met_haan and Platen.heeft("figuren", "haan/draai#0"):
		z.haan = Kijkgat.los(regie.wereld, "haan/draai#0", regie.kade["wijzer"]["haan"])
		z._slaapt = z.stil != ""
		regie.laat_praten("haan", z.praat)
	z._toon()
	return z

func _process(delta: float) -> void:
	if stil != "" or _bezig: return
	if _wacht > 0.0:
		_wacht -= delta
		return
	_t += delta
	if _t < RUSTIG: return
	_t = 0.0
	_verder(1)

func praat(ja: bool) -> void:
	_praat = ja
	_haan()

func slaap() -> void:
	_slaapt = true
	_haan()

func kijk(kant: String, s := 1.6) -> void:
	if stil != "" or _bezig: return
	await _draai_naar(STAND[kant], 0)
	_wacht = s

func tol(keer := 3) -> void:
	if stil != "" or _bezig: return
	_bezig = true
	Geluid.speel("wijzer_piept")
	for i in keer * 8:
		if not is_inside_tree(): return
		if not Hoofd.rust: await get_tree().create_timer(0.045 + i * i / 5000.0).timeout
		_verder(1)
	_bezig = false

func sta_stil(kant: String) -> void:
	if stil == kant or not is_inside_tree(): return
	_wacht = 0.0
	await _draai_naar(STAND[kant], 1)
	if not is_inside_tree(): return
	stil = kant
	Geluid.speel("wijzer_stil")
	r.beeld("pijl", "pijl#%d" % STAND[kant])
	_haan()
	if haan == null or Hoofd.rust: return
	var was := haan.position                                 # hij schokt nog even na, met de haan erop
	var t := create_tween()
	for x: float in [2.0, -1.0, 1.0, 0.0]: t.tween_property(haan, "position", was + Vector2(x if kant == "rechts" else -x, 0.0), 0.06)
	await t.finished

## Verder draaien tot deze stand, altijd dezelfde kant op; `erbij` = zoveel hele rondjes extra.
func _draai_naar(doel: int, erbij: int) -> void:
	_bezig = true
	var nog := posmod(doel - stand, 8) + erbij * 8
	for i in nog:
		if not is_inside_tree(): return
		if not Hoofd.rust: await get_tree().create_timer(VLUG).timeout
		_verder(1)
	_bezig = false

func _verder(n: int) -> void:
	stand = posmod(stand + n, 8)
	_toon()

func _toon() -> void:
	if not is_instance_valid(r) or not r.op_plek(): return
	r.wereld.zet_beeld("pijl", "pijl#%d" % stand)            # niet via de reis: alleen hoe hij stilstaat hoeft bewaard te blijven
	_haan()

func _haan() -> void:
	if haan == null or not is_instance_valid(haan): return
	var naam := "haan/draai%s#%d" % ["_praat" if _praat and int(Time.get_ticks_msec() / 160) % 2 == 0 else "", stand]
	if stil != "": naam = "haan/" + WOORD[stil] + ("_slaap" if _slaapt and not _praat else "_praat" if _praat else "#0")
	if haan.naam != naam: haan.wissel(naam)
