# SPDX-License-Identifier: GPL-3.0-or-later
class_name Straks
extends RefCounted
## Het tweede pakket van het spel, straks.pck: alles van hoofdstukje 2 en verder (gereedschap/spel/splits.py). Een kind begint zonder. De pagina haalt het op zodra het
## beginscherm er staat (web/straks.js), en hier gaat het open. In de editor, in de proeven en in een bouw met een hoofdstukje is er maar een pakket, en is alles er al.
##   Straks.heeft(3)                  hoofdstukje 3 zit in het tweede pakket: het hoort bij deze uitgave, ook als het nog onderweg is
##   await Straks.kom() -> bool       er wacht een kind op. false = het komt nu niet (er is geen internet), of het kind wil niet meer wachten: Straks.weg = true
##   await Straks.vel(true)           het wachtvel van de pagina, met het spelletje met de lichtjes, gaat voor het spel hangen; vel(false) haalt het weer weg
## Wie een hoofdstukje wil spelen hoeft dit niet te kennen: Hoofd.speel() wacht erop.

const LIJST := "res://straks.json"
const STIL_S := 20.0                 ## komt er zo lang niets bij, dan komt het nu niet ...
const KEER := 3                      ## ... en ook niet als het zo vaak achter elkaar niet lukte. De pagina blijft het daarna wel proberen
const VEL_S := 3.0                   ## zo lang mag de pagina over haar wachtvel doen

static var open := false
static var hoort: Array = _lees()    ## de hoofdstukjes die erin zitten
static var weg := false              ## het kind wil niet meer wachten. Wie het laat wachten zet dit eerst weer uit
static var _mis := 0
static var _stil := 0.0
static var _hangt := false           ## het wachtvel

static func _lees() -> Array:
	if not FileAccess.file_exists(LIJST): return []
	return JSON.parse_string(FileAccess.get_file_as_string(LIJST))["hoofdstukken"].map(func(n: float) -> int: return int(n))

static func heeft(nr: int) -> bool: return nr in hoort

static func kom() -> bool:
	_mis = 0
	_stil = 0.0
	if not open: Brug.stuur("straks", {"nodig": true})
	var boom := Engine.get_main_loop() as SceneTree
	while not open:
		if weg or _mis >= KEER or _stil >= STIL_S:
			Brug.stuur("straks", {"nodig": false})
			return false
		await boom.process_frame
		_stil += minf(boom.root.get_process_delta_time(), 0.5)      # was de app even weg, dan telt dat niet
	return true

static func vel(ja: bool) -> void:
	if not Brug.aan(): return
	Brug.stuur("wacht", {"ja": ja})
	var tot := Time.get_ticks_msec() + int(VEL_S * 1000.0)
	while _hangt != ja and Time.get_ticks_msec() < tot: await (Engine.get_main_loop() as SceneTree).process_frame

## Van de pagina: {"deel": 0.4} zoveel is er binnen, {"pad": ...} het ligt klaar, {"mis": waarom} het lukte net niet.
static func op_bericht(b: Dictionary) -> void:
	if b.has("deel"): _stil = 0.0
	if b.has("mis"): _mis += 1
	if not b.has("pad") or open: return
	var t := Time.get_ticks_usec()
	open = ProjectSettings.load_resource_pack(str(b["pad"]), false)
	if not open:
		push_warning("Straks: %s gaat niet open" % b["pad"])
		_mis = KEER
		return
	Platen.vergeet_lege()
	Geluid.vergeet_lege()
	if Hoofd.proef: print("[proef] straks open in %d ms" % ((Time.get_ticks_usec() - t) / 1000))

static func op_vel(b: Dictionary) -> void: _hangt = bool(b.get("ja", false))
