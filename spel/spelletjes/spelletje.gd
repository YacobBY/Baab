# SPDX-License-Identifier: GPL-3.0-or-later
class_name Spelletje
extends Control
## De basis van een spelletje op het beginscherm: een kleine uitdaging met een tijd, los van het verhaal (docs/BOUW.md, "De spelletjes op het beginscherm"). Een spelletje is een bestand
## spelletjes/<naam>.gd; schermen/spel/spel.gd zet het neer, houdt de tijd bij, telt, en laat aan het eind zien hoeveel het er zijn. Schermen/spelletjes is het scherm waar het kind kiest.
##   func klaarzetten()                 alles staat er, maar er kan nog niets. `vrij` = waar plaats is, onder de balk met de tijd
##   func start()     func stop()       nu mag het kind; en: de tijd is om
##   func nog_even() -> bool            de tijd is om, maar het kind is nog ergens mee bezig (een halve letter): dan mag dat af, hoogstens NOG_EVEN_S
##   erbij.emit(punt)                   er is er een bij: hier, op het scherm. Een ding dat niet lukt kost nooit iets, en niemand zegt dat het fout was
##   func roep()                        zegt nog eens welke letter het is
## Niets hiervan raakt het verhaal: een spelletje verandert niet waar het kind is, wat er in de tas zit of wie er thuis is. Het beste van een kind staat in Staat.gegevens["geteld"]["beste_<naam>"].

signal erbij(waar: Vector2)

const PX := PixelVak.PX
const NOG_EVEN_S := 8.0
## Alle spelletjes, in de volgorde van het kiesscherm. s = zo lang duurt het. zin = wat Stip vooraf zegt. ken = zoveel letters moet het kind kennen. na = dit hoofdstukje moet uit zijn: daar leerde het kind dit spel.
const ALLE := {
	"lampjes": {"s": 90.0, "zin": "spel_lampjes", "ken": 3},
	"memory": {"s": 75.0, "zin": "spel_memory", "ken": 4},
	"vissen": {"s": 60.0, "zin": "spel_vissen", "ken": 4},
	"lichtjes": {"s": 60.0, "zin": "spel_lichtjes", "ken": 6},
	"bakkerij": {"s": 120.0, "zin": "spel_bakkerij", "ken": 4, "na": 24}}
## Letters die op elkaar lijken, of bijna hetzelfde klinken. In het begin staan ze niet naast elkaar.
const LIJKT := [["baa", "taa", "thaa", "noen", "jaa"], ["chaa", "djiem", "haa_dik"], ["daal", "dhaal", "raa", "zaaj"], ["sien", "sjien", "saad", "daad"], ["taa_dik", "dhaa_dik"], ["ajn", "ghajn"], ["faa", "qaaf", "waaw"], ["kaaf", "laam", "alif"],
	["haa", "haa_dik"], ["taa", "taa_dik"], ["sien", "thaa", "saad"], ["dhaal", "dhaa_dik", "zaaj"], ["daal", "daad"], ["kaaf", "qaaf"]]

var vrij := Rect2()                    ## hier is plaats: onder de balk
var loopt := false
var deel := 0.0                        ## zoveel van de tijd is er om, 0 tot 1
var haast := true                      ## false: er is geen tijd, en niets hoeft vlug ("Voor grote mensen")
var aantal := 0
var _t := 0.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP

func klaarzetten() -> void: pass
func start() -> void: pass
func stop() -> void: pass
func nog_even() -> bool: return false
func roep() -> void: pass
func vlakken() -> Dictionary: return {}
func stand() -> Dictionary: return {}

# ------------------------------------------------------------------ wat het kind kan

## Mogen alle spelletjes meteen open? Dat zet een groot mens aan.
static func alles_open() -> bool: return bool(Staat.instelling("spelletjes_open", false))

## Zo ver kwam het kind: het laatste hoofdstukje dat uit is. 0 = nog geen.
static func ver() -> int: return Staat.gegevens["klaar"].reduce(func(n: int, q: int) -> int: return maxi(n, q), 0)

## De letters die het kind kent, ook als het nu een oud hoofdstukje overdoet: dan staan er minder thuis.
static func ken() -> Array:
	var uit: Array = Staat.gegevens["thuis"].duplicate()
	var tot := ver()
	if tot > 0: for l: String in Staat.BEGIN[mini(tot + 1, Staat.BEGIN.size())]["thuis"]: if not l in uit: uit.append(l)
	if alles_open(): for l: String in Staat.BEGIN[10]["thuis"]: if not l in uit: uit.append(l)      # dan minstens de letters van verhaal 1 en 2: genoeg voor elk spelletje
	return uit.filter(func(l: String) -> bool: return Schrijver.bron().has(l + "_los"))

static func open(naam: String) -> bool:
	if not Hoofd.is_er(int(ALLE[naam].get("na", 1))): return false
	return alles_open() or ken().size() >= ALLE[naam]["ken"] and (not ALLE[naam].has("na") or ALLE[naam]["na"] in Staat.gegevens["klaar"])
static func iets_open() -> bool: return ALLE.keys().any(open)

## Dit hoofdstukje moet er zijn voor het spelletje kan: zijn letters, hun namen en zijn plaatjes zitten in dat pakket (kern/straks.gd).
static func nodig(naam: String) -> int:
	var nr := maxi(int(ALLE[naam].get("na", 2)), mini(ver(), 35))
	if alles_open(): nr = maxi(nr, 10)
	for l: String in ken(): for n: int in Staat.BEGIN: if l in Staat.BEGIN[n]["thuis"]:
		nr = maxi(nr, n - 1)
		break
	while nr > 1 and not Hoofd.is_er(nr): nr -= 1
	return nr

static func beste(naam: String) -> int: return int(Staat.gegevens["geteld"].get("beste_" + naam, 0))
## true = zo veel waren het er nog nooit.
static func onthoud(naam: String, n: int) -> bool:
	if n <= beste(naam): return false
	Staat.gegevens["geteld"]["beste_" + naam] = float(n)
	Staat.bewaar()
	return true

static func lijken(a: String, b: String) -> bool: return a == b or LIJKT.any(func(g: Array) -> bool: return a in g and b in g)

## Een letter uit `van` die niet in `niet` zit. Wat het kind nog weinig schreef komt wat vaker.
static func kies(van: Array, niet: Array = []) -> String:
	var mag := van.filter(func(l: String) -> bool: return not l in niet)
	if mag.is_empty(): mag = van
	if mag.is_empty(): return "baa"
	var a: String = mag.pick_random()
	var b: String = mag.pick_random()
	return a if Staat.trede(a) <= Staat.trede(b) else b

static func naam_van(wie: String) -> String: return Woorden.zo_zeg_je("naam_" + wie)
func zeg(wie: String) -> void: Geluid.stem("ar/" + Woorden.naam_van("naam_" + wie))

# ------------------------------------------------------------------ tekenen

## Het houten bordje met de naam van de letter, zoals je die zegt, en een golfje geluid ernaast: tik erop, en je hoort hem weer. `m` = het midden onderaan het bordje, in eenheden.
static func bordje_maat(wie: String) -> Vector2: return Vector2(maxf(96.0, Stijl.KNOP.get_string_size(naam_van(wie), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 62.0), 48.0)
static func teken_bordje(op: CanvasItem, vak: Rect2, wie: String, t: float, praat := false) -> void:
	for q: Array in [[0.0, "4a2f1c"], [2.0, "dba568"], [4.0, "b67c48"]]: op.draw_rect(vak.grow(-q[0]), Color(q[1]))
	for y: float in [0.36, 0.7]: op.draw_rect(Rect2(vak.position + Vector2(6, roundf(vak.size.y * y)), Vector2(vak.size.x - 12.0, 2)), Color("a06a3a"))
	var m := vak.position + Vector2(26, vak.size.y * 0.5)
	op.draw_rect(Rect2(m + Vector2(-9, -4), Vector2(6, 8)), Color("4a2f1c"))      # een toetertje
	op.draw_colored_polygon(PackedVector2Array([m + Vector2(-4, -4), m + Vector2(3, -10), m + Vector2(3, 10), m + Vector2(-4, 4)]), Color("4a2f1c"))
	for i in 2:
		var a := 0.95 if praat and fmod(t * 5.0, 2.0) > i * 0.7 else 0.45
		op.draw_arc(m + Vector2(3, 0), 5.0 + i * 5.0, -0.9, 0.9, 8, Color(Color("4a2f1c"), a), 2.0)
	op.draw_string(Stijl.KNOP, vak.position + Vector2(44, vak.size.y * 0.5 + 11.0), naam_van(wie), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("fff6e0"))

## Sterretjes die uit elkaar spatten. Een lijst van {p, v, t}: `spat` legt ze neer, `loop_spat` beweegt ze, `teken_spat` tekent ze.
var _spat: Array = []
func spat(p: Vector2, n := 12, kleur := Color("ffe07a")) -> void:
	if Hoofd.rust: return
	for i in n: _spat.append({"p": p, "v": Vector2.from_angle(i * TAU / n + randf() * 0.3) * randf_range(50, 130), "t": 0.0, "duur": randf_range(0.4, 0.8), "k": kleur})
func loop_spat(dt: float) -> void:
	for q: Dictionary in _spat:
		q["t"] += dt
		q["p"] += q["v"] * dt
		q["v"] *= 1.0 - minf(1.0, dt * 2.4)
	_spat = _spat.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"])
func teken_spat(op: CanvasItem) -> void:
	for q: Dictionary in _spat:
		var r: float = 6.0 * (1.0 - q["t"] / q["duur"]) + 1.0
		op.draw_rect(Rect2((q["p"] - Vector2(r, r) * 0.5).round(), Vector2(r, r).ceil()), q["k"])
