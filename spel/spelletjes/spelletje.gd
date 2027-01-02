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
## Alle spelletjes, in de volgorde van het kiesscherm. s = zo lang duurt het. zin = wat Stip vooraf zegt. ken = zoveel letters moet het kind kennen. na = dit hoofdstukje moet uit zijn: daar leerde het kind dit spel. mic = het kan alleen met de microfoon. race = van elk ander spelletje een stukje (rondes()).
const ALLE := {
	"lampjes": {"s": 90.0, "zin": "spel_lampjes", "ken": 3},
	"memory": {"s": 75.0, "zin": "spel_memory", "ken": 4},
	"vissen": {"s": 60.0, "zin": "spel_vissen", "ken": 4},
	"roepen": {"s": 75.0, "zin": "spel_roepen", "ken": 3, "mic": true},
	"boot": {"s": 90.0, "zin": "spel_boot", "ken": 4, "na": 5},
	"borden": {"s": 120.0, "zin": "spel_borden", "ken": 4, "na": 5},
	"post": {"s": 75.0, "zin": "spel_post", "ken": 4, "na": 5},
	"lichtjes": {"s": 60.0, "zin": "spel_lichtjes", "ken": 6},
	"deurtjes": {"s": 60.0, "zin": "spel_deurtjes", "ken": 6, "na": 9},
	"race": {"s": 75.0, "zin": "spel_race", "ken": 4, "race": true},
	"bakkerij": {"s": 120.0, "zin": "spel_bakkerij", "ken": 4, "na": 24},
	# De tweede deur (docs/REEKS.md): `deur` = alleen daar te kiezen. Wie daar speelt kent alle letters
	"een_of_de": {"s": 75.0, "zin": "spel_een_of_de", "ken": 0, "na": 37, "deur": 2},
	"zon_maan": {"s": 60.0, "zin": "spel_zon_maan", "ken": 0, "na": 38, "deur": 2},
	"groot_klein": {"s": 75.0, "zin": "spel_groot_klein", "ken": 0, "na": 40, "deur": 2},
	# De derde deur: het kleine woord zegt waar
	"waar_is_rana": {"s": 75.0, "zin": "spel_waar_is_rana", "ken": 0, "na": 52, "deur": 3},
	"lees_waar": {"s": 90.0, "zin": "spel_lees_waar", "ken": 0, "na": 53, "deur": 3},
	"spring_rana": {"s": 75.0, "zin": "spel_spring_rana", "ken": 0, "na": 54, "deur": 3},
	# De vierde deur: een doe-woord zegt wat iemand deed, en zijn staart zegt wie
	"hij_of_zij": {"s": 60.0, "zin": "spel_hij_of_zij", "ken": 0, "na": 67, "deur": 4},
	"wat_deed": {"s": 75.0, "zin": "spel_wat_deed", "ken": 0, "na": 68, "deur": 4},
	"doe_bord": {"s": 75.0, "zin": "spel_doe_bord", "ken": 0, "na": 69, "deur": 4},
	# De vijfde deur: drie letters zijn een familie
	"familie": {"s": 75.0, "zin": "spel_familie", "ken": 0, "na": 83, "deur": 5},
	"wie_wat_waar": {"s": 60.0, "zin": "spel_wie_wat_waar", "ken": 0, "na": 84, "deur": 5},
	"welk_woord": {"s": 75.0, "zin": "spel_welk_woord", "ken": 0, "na": 85, "deur": 5},
	# De zesde deur: een zin zegt wat er gebeurde en wie het deed
	"wie_deed": {"s": 75.0, "zin": "spel_wie_deed", "ken": 0, "na": 98, "deur": 6},
	"zin_plaatje": {"s": 75.0, "zin": "spel_zin_plaatje", "ken": 0, "na": 99, "deur": 6},
	"plaatje_zin": {"s": 90.0, "zin": "spel_plaatje_zin", "ken": 0, "na": 100, "deur": 6}}
## De spelletjes van de deur waar het kind nu voor staat, in de volgorde van het kiesscherm.
static func lijst() -> Array: return ALLE.keys().filter(func(n: String) -> bool: return int(ALLE[n].get("deur", 1)) == Staat.deur)
## Letters die op elkaar lijken, of bijna hetzelfde klinken. In het begin staan ze niet naast elkaar.
const LIJKT := [["baa", "taa", "thaa", "noen", "jaa"], ["chaa", "djiem", "haa_dik"], ["daal", "dhaal", "raa", "zaaj"], ["sien", "sjien", "saad", "daad"], ["taa_dik", "dhaa_dik"], ["ajn", "ghajn"], ["faa", "qaaf", "waaw"], ["kaaf", "laam", "alif"],
	["haa", "haa_dik"], ["taa", "taa_dik"], ["sien", "thaa", "saad"], ["dhaal", "dhaa_dik", "zaaj"], ["daal", "daad"], ["kaaf", "qaaf"]]

var vrij := Rect2()                    ## hier is plaats: onder de balk
var loopt := false
var deel := 0.0                        ## zoveel van de tijd is er om, 0 tot 1
var haast := true                      ## false: er is geen tijd, en niets hoeft vlug ("Voor grote mensen")
var aantal := 0
var eerste_keer := false               ## dit kind speelde dit spelletje nog nooit: dan wijst een handje de eerste twee keer wat je doet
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

# ------------------------------------------------------------------ hulp

const VOORDOEN := 2                    ## zo vaak wijst het handje ...
const VOORDOEN_S := 1.4                ## ... als het kind zo lang nog niets deed
func voordoen() -> bool: return eerste_keer and aantal < VOORDOEN
## Mag het goede oplichten? Na twee keer iets anders, of als het zoeken lang duurt. En de allereerste keren al vlug.
func hulp(zoekt: float, mis: int, gewoon: float) -> bool: return mis >= 2 or zoekt > (VOORDOEN_S if voordoen() else gewoon)
## Vond het kind het zelf, in een keer?
func zelf(zoekt: float, mis: int, gewoon: float) -> bool: return mis == 0 and zoekt < (VOORDOEN_S if voordoen() else gewoon)
## Een handje dat op `p` tikt.
func teken_hand(op: CanvasItem, p: Vector2) -> void:
	if not loopt or not voordoen(): return
	var tex := SpelBeeld.hand()
	var g := Vector2(tex.get_size()) * PX * 1.25
	var tikt := absf(sin(_t * 4.0)) if not Hoofd.rust else 0.0
	op.draw_texture_rect(tex, Rect2((p + Vector2(-g.x * 0.3, 4.0 + 12.0 * tikt)).round(), g), false)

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
	if ALLE[naam].get("race", false): return voor_de_race().size() >= 3
	return alles_open() or ken().size() >= ALLE[naam]["ken"] and (not ALLE[naam].has("na") or ALLE[naam]["na"] in Staat.gegevens["klaar"])
## De race: vijf rondes, elk een ander spelletje, uit wat het kind al eens speelde. Daar hoeft dan niets meer uitgelegd te worden. Met minder dan drie is er nog geen race. Brood bakken duurt te lang voor een
## ronde, en roepen kan alleen als de microfoon al mag.
const RONDE_S := 15.0
const NIET_IN_DE_RACE := ["race", "bakkerij"]
static func voor_de_race() -> Array: return lijst().filter(func(n: String) -> bool: return not n in NIET_IN_DE_RACE and int(Staat.gegevens["geteld"].get("spel_" + n, 0)) > 0 and open(n) and (not ALLE[n].get("mic", false) or Oor.kan()))
static func rondes() -> Array:
	var mag := voor_de_race()
	var uit: Array = []
	while uit.size() < int(ALLE["race"]["s"] / RONDE_S) and not mag.is_empty():
		var nog := mag.filter(func(n: String) -> bool: return not n in uit)
		if nog.is_empty(): nog = mag.filter(func(n: String) -> bool: return n != uit[-1])      # zijn het er minder dan vijf, dan komt er een nog eens, nooit twee keer achter elkaar
		uit.append(nog.pick_random())
	return uit

static func iets_open() -> bool: return lijst().any(open)

## Dit hoofdstukje moet er zijn voor het spelletje kan: zijn letters, hun namen en zijn plaatjes zitten in dat pakket (kern/straks.gd).
static func nodig(naam: String) -> int:
	var nr := maxi(int(ALLE.get(naam, {}).get("na", 2)), mini(ver(), 35))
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

# --- wat het kind al goed kan, en wat nog niet ---
# Elk spelletje zegt na een letter of die in een keer goed ging. Wat vaak misgaat, en wat lang niet langskwam, komt vaker. Niemand zegt er iets van: het kind merkt alleen dat die letter er
# weer is. Bij "Voor grote mensen" staat het op een rij. Het staat in Staat.gegevens["geteld"]: "kan_<letter>" (0 tot 1) en "dag_<letter>" (de laatste dag dat hij langskwam).

const LEERT := 0.3                     ## zo ver gaat het omhoog als het in een keer goed ging ...
const VERGEET := 0.4                   ## ... en omlaag als het zoeken was
const HALF_NA := 14.0                  ## dagen: zo lang niet gezien, dan telt het nog maar half

static func _vandaag() -> float: return floorf(Time.get_unix_time_from_system() / 86400.0)

static func oefende(wie: String, goed: bool) -> void:
	var g: Dictionary = Staat.gegevens["geteld"]
	var kan := float(g.get("kan_" + wie, 0.3))
	g["kan_" + wie] = snappedf(lerpf(kan, 1.0 if goed else 0.0, LEERT if goed else VERGEET), 0.001)
	g["dag_" + wie] = _vandaag()

## Kwam deze letter al eens langs in een spelletje?
static func geoefend(wie: String) -> bool: return Staat.gegevens["geteld"].has("kan_" + wie)

## Hoe goed het kind deze letter kent, 0 tot 1. Kwam hij in de spelletjes nog niet langs, dan zegt alleen het schrijven iets.
static func kan(wie: String) -> float:
	var g: Dictionary = Staat.gegevens["geteld"]
	if not geoefend(wie): return 0.2 + 0.15 * Staat.trede(wie)
	return float(g["kan_" + wie]) * pow(0.5, maxf(0.0, _vandaag() - float(g.get("dag_" + wie, 0.0))) / HALF_NA)

## Is deze letter wakker (schermen/mijnletters)? Wie in de spelletjes vaak misging, of lang niet langskwam, valt in slaap: na een week of twee, hoe beter het kind hem kent hoe later. En een letter
## die nog nooit in een spelletje zat slaapt ook: die maakt het kind een keer wakker.
const WAKKER := 0.5
const WEKT := {"gleuf": 0.68, "pijlen": 0.78, "hoofd": 0.9}      ## zo goed kent het kind hem als het hem met die hulp schreef
static func wakker(wie: String) -> bool: return geoefend(wie) and kan(wie) >= WAKKER
static func maak_wakker(wie: String, hulp: String) -> void:
	var g: Dictionary = Staat.gegevens["geteld"]
	g["kan_" + wie] = maxf(float(g.get("kan_" + wie, 0.0)), float(WEKT.get(hulp, 0.68)))
	g["dag_" + wie] = _vandaag()

## Een letter uit `van` die niet in `niet` zit. Hoe minder goed het kind hem kent, hoe vaker hij komt: tot zes keer zo vaak als een die het goed kent.
static func kies(van: Array, niet: Array = []) -> String:
	var mag := van.filter(func(l: String) -> bool: return not l in niet)
	if mag.is_empty(): mag = van
	if mag.is_empty(): return "baa"
	var tot := 0.0
	for l: String in mag: tot += 1.2 - kan(l)
	var r := randf() * tot
	for l: String in mag:
		r -= 1.2 - kan(l)
		if r <= 0.0: return l
	return mag[-1]

static func naam_van(wie: String) -> String: return Woorden.zo_zeg_je("naam_" + wie)
func zeg(wie: String) -> void: Geluid.stem("ar/" + Woorden.naam_van("naam_" + wie))

# ------------------------------------------------------------------ tekenen

## Het houten bordje met de naam van de letter, zoals je die zegt, en een golfje geluid ernaast: tik erop, en je hoort hem weer. `m` = het midden onderaan het bordje, in eenheden.
## `tekst` = iets anders dan zijn naam: "boe". De f en de i staan altijd los: dit lettertype plakt ze aan elkaar, en dan ziet een kind een letter die het niet kent.
static func bordje_maat(wie: String, tekst := "") -> Vector2: return Vector2(maxf(96.0, Stijl.KNOP.get_string_size(tekst if tekst != "" else naam_van(wie), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 62.0), 48.0)
static func teken_bordje(op: CanvasItem, vak: Rect2, wie: String, t: float, praat := false, tekst := "", maat := 30) -> void:
	for q: Array in [[0.0, "4a2f1c"], [2.0, "dba568"], [4.0, "b67c48"]]: op.draw_rect(vak.grow(-q[0]), Color(q[1]))
	for y: float in [0.36, 0.7]: op.draw_rect(Rect2(vak.position + Vector2(6, roundf(vak.size.y * y)), Vector2(vak.size.x - 12.0, 2)), Color("a06a3a"))
	var m := vak.position + Vector2(26, vak.size.y * 0.5)
	op.draw_rect(Rect2(m + Vector2(-9, -4), Vector2(6, 8)), Color("4a2f1c"))      # een toetertje
	op.draw_colored_polygon(PackedVector2Array([m + Vector2(-4, -4), m + Vector2(3, -10), m + Vector2(3, 10), m + Vector2(-4, 4)]), Color("4a2f1c"))
	for i in 2:
		var a := 0.95 if praat and fmod(t * 5.0, 2.0) > i * 0.7 else 0.45
		op.draw_arc(m + Vector2(3, 0), 5.0 + i * 5.0, -0.9, 0.9, 8, Color(Color("4a2f1c"), a), 2.0)
	op.draw_string(Stijl.KNOP, vak.position + Vector2(44, vak.size.y * 0.5 + roundf(maat * 0.37)), (tekst if tekst != "" else naam_van(wie)).replace("fi", "f\u200ci"), HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color("fff6e0"))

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
