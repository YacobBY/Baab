# SPDX-License-Identifier: GPL-3.0-or-later
class_name DoeBeeld
extends RefCounted
## Het plaatje van de vierde deur (docs/REEKS.md): iemand en een ding van licht, en wat die ermee deed. Hij is Nabil, zij is Rana: wie het deed zegt de staart van het doe-woord.
##   var b := DoeBeeld.new()
##   b.zet("hij", "deur")            hij staat naast de deur, en die is dicht
##   b.doe("opent")                  nu doet hij hem open (dat duurt DUUR_S)
##   b.zet("zij", "huis", "uit")     meteen zoals het is als het gedaan is
##   b.teken(op, hoog, t)            in kunstpixels, met het midden van de onderkant op (0, 0)
## `lus`: het speelt zich steeds opnieuw af (op een kaart van een spelletje). `pijl`: bij naar binnen en naar buiten staat er een pijl bij: dan zie je het ook als er niets beweegt.

const LICHT := WaarBeeld.LICHT
const VOL := WaarBeeld.VOL
const WIE := {"hij": "nabil", "zij": "rana"}
const KOP := 28.0                      ## zo groot is zijn hoofd
const DUUR_S := 0.9
const LUS_S := 3.2
## Wat je bij welk ding kunt doen.
const KAN := {"deur": ["opent"], "kist": ["opent"], "huis": ["in", "uit"], "brood": ["pakt", "eet"], "vis": ["pakt", "eet"]}
const ETEN := {"brood": "rondbrood", "vis": "vissen"}      ## wat er op tafel ligt: een plaatje van licht
## Waar het hoofd staat, en hoeveel alles opzij schuift om in het midden te staan.
const BIJ := {"deur": Vector2(32, -15), "kist": Vector2(-44, -15), "huis": Vector2(-46, -15), "brood": Vector2(-24, -17), "vis": Vector2(-24, -17)}
const SCHUIF := {"deur": -16.0, "kist": 16.0, "huis": 15.0, "brood": -4.0, "vis": -4.0}
const RAAM := Vector2(15, -21)
const BLAD := Vector2(22, -22)         ## het midden van het tafelblad

var wie := "hij"
var ding := "deur"
var doet := ""                         ## "" = er is nog niets gedaan
var binnen := false                    ## bij het huis: zit hij er nu in (dan kan hij naar buiten)
var heeft := false                     ## bij het brood: heeft hij het al vast
var lus := false
var pijl := false
var _sinds := -1.0
var _nu := 0.0

func zet(wie_: String, ding_: String, doet_ := "") -> void:
	wie = wie_
	ding = ding_
	doet = doet_
	binnen = false
	heeft = false
	_sinds = -1.0
func doe(doet_: String) -> void:
	doet = doet_
	_sinds = _nu
func bezig() -> bool: return not lus and _sinds >= 0.0 and _nu - _sinds < DUUR_S

## Hoe ver het is: 0 = nog niet begonnen, 1 = gedaan.
func deel() -> float:
	if doet == "": return 0.0
	if Hoofd.rust: return 1.0
	if lus: return clampf((fmod(_nu, LUS_S) - 0.6) / DUUR_S, 0.0, 1.0)
	return 1.0 if _sinds < 0.0 else clampf((_nu - _sinds) / DUUR_S, 0.0, 1.0)

## `laag`: 0 = alles; 1 = alleen het ding; 2 = alleen wie het doet, en wat die vasthoudt (in het verhaal ligt dat boven de plank van Stip).
func teken(op: CanvasItem, hoog: float, t: float, midden := Vector2.ZERO, laag := 0) -> void:
	_nu = t
	var s := clampf(hoog / 84.0, 0.45, 1.25)
	var o := midden + Vector2(float(SCHUIF.get(ding, 0.0)), 0.0) * s
	var naar := func(p: Vector2) -> Vector2: return o + p * s
	var lijn := func(pts: Array) -> void:
		var q := PackedVector2Array()
		for p: Vector2 in pts: q.append(naar.call(p))
		op.draw_polyline(q, Color(LICHT, 0.28), 4.0 * s)
		op.draw_polyline(q, LICHT, 1.6 * s)
	var vlak := func(pts: Array, kleur: Color) -> void:
		var q := PackedVector2Array()
		for p: Vector2 in pts: q.append(naar.call(p))
		op.draw_colored_polygon(q, kleur)
	var plaat := func(naam: String, m: Vector2, g: float) -> void:
		if g <= 0.5 or not Platen.heeft("licht", naam): return
		op.draw_texture_rect(Platen.plaat("licht", naam).tex, Rect2(naar.call(m) - Vector2(g, g) * s * 0.5, Vector2(g, g) * s), false)
	var e := smoothstep(0.0, 1.0, deel())
	var bij: Vector2 = BIJ.get(ding, Vector2(-40, -15))
	var kop := bij
	var kop_g := KOP
	var wiebel := Vector2(0, sin(t * 2.2) * 1.2 if not Hoofd.rust and deel() in [0.0, 1.0] else 0.0)
	if laag != 2:
		match ding:
			"deur":
				var a := deg_to_rad(72.0) * (e if doet == "opent" else 0.0)
				vlak.call([Vector2(-14, 0), Vector2(-14, -56), Vector2(14, -56), Vector2(14, 0)], VOL.lerp(Color(1.0, 0.84, 0.45, 0.8), sin(a)))      # erachter brandt licht
				lijn.call([Vector2(-14, 0), Vector2(-14, -56), Vector2(14, -56), Vector2(14, 0)])
				var x := -14.0 + 28.0 * cos(a)
				var blad := [Vector2(-14, 0), Vector2(-14, -56), Vector2(x, -56.0 + 5.0 * sin(a)), Vector2(x, 9.0 * sin(a))]
				vlak.call(blad, Color(VOL, 1.0))
				lijn.call(blad + [blad[0]])
				lijn.call([Vector2(x - 6.0 * cos(a), -26.0 + 7.0 * sin(a)), Vector2(x - 4.0 * cos(a), -26.0 + 7.0 * sin(a))])
			"kist":
				var k := e if doet == "opent" else 0.0
				vlak.call([Vector2(-26, 0), Vector2(-26, -22), Vector2(26, -22), Vector2(26, 0)], VOL)
				lijn.call([Vector2(-26, -22), Vector2(-26, 0), Vector2(26, 0), Vector2(26, -22)])
				var deksel := [Vector2(-26, -22), Vector2(26, -22), Vector2(26.0 - 5.0 * k, -30.0 - 18.0 * k), Vector2(-26.0 + 5.0 * k, -30.0 - 18.0 * k)]
				vlak.call(deksel, VOL.lerp(Color(1.0, 0.84, 0.45, 0.8), k))      # de binnenkant van het deksel vangt het licht uit de kist
				lijn.call(deksel + [deksel[0]])
				if k < 0.3: lijn.call([Vector2(-3, -22), Vector2(-3, -16), Vector2(3, -16), Vector2(3, -22)])
			"huis":
				for v: Array in WaarBeeld.DING["huis"]["dicht"]: op.draw_rect(Rect2(naar.call(Vector2(v[0], v[1])), Vector2(v[2], v[3]) * s), VOL)
				for l: Array in WaarBeeld.DING["huis"]["lijnen"]: lijn.call(l.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1])))
			"brood", "vis":
				lijn.call([Vector2(4, -22), Vector2(40, -22)])
				lijn.call([Vector2(8, -22), Vector2(8, 0)])
				lijn.call([Vector2(36, -22), Vector2(36, 0)])
	if laag == 1: return
	match ding:
		"deur", "kist":
			if doet == "opent": kop = bij + Vector2(-signf(bij.x) * 5.0 * sin(deel() * PI), -5.0 * sin(deel() * PI))
		"huis":
			var erin := e if doet == "in" else 1.0 - e if doet == "uit" else 1.0 if binnen else 0.0
			kop = bij.lerp(RAAM, erin) + Vector2(0, -12.0 * sin(deel() * PI) if doet in ["in", "uit"] else 0.0)
			kop_g = lerpf(KOP, KOP * 0.52, erin)
			if pijl and doet in ["in", "uit"]:
				var van := bij + Vector2(16, -4) if doet == "in" else RAAM + Vector2(-11, 0)
				var tot := RAAM + Vector2(-11, 0) if doet == "in" else bij + Vector2(16, -4)
				var r := (tot - van).normalized()
				lijn.call([van, tot])
				lijn.call([tot - r.rotated(0.6) * 6.0, tot, tot - r.rotated(-0.6) * 6.0])
		"brood", "vis":
			var eten := str(ETEN[ding])
			var vast := bij + Vector2(16, 4)                       # daar houdt hij het
			var ligt := BLAD + Vector2(0, -10)
			if doet == "pakt": plaat.call(eten, ligt.lerp(vast, e) + Vector2(0, -10.0 * sin(deel() * PI)), 22.0)
			elif doet == "eet":
				var happen := floorf(deel() * 3.0 + 0.001)
				plaat.call(eten, vast if heeft else ligt.lerp(vast, clampf(deel() * 5.0, 0.0, 1.0)), 22.0 * (1.0 - happen / 3.0))
				if happen > 0.0: for q: Vector2 in [Vector2(-5, 9), Vector2(1, 11), Vector2(6, 8)].slice(0, int(happen)): op.draw_rect(Rect2(naar.call(vast + q), Vector2(1.6, 1.6) * s), LICHT)
				kop += Vector2(0, 1.5 * sin(deel() * PI * 6.0)) if deel() < 1.0 else Vector2.ZERO
			else: plaat.call(eten, vast if heeft else ligt, 22.0)
	plaat.call(str(WIE.get(wie, wie)), kop + wiebel, kop_g)
