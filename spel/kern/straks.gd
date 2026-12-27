# SPDX-License-Identifier: GPL-3.0-or-later
class_name Straks
extends RefCounted
## De pakketten die na het begin binnenkomen: straks.pck met de rest van verhaal 1 (hoofdstukje 2 en verder), en dan een per verhaal: verhaal2.pck tot en met verhaal7.pck (gereedschap/spel/splits.py).
## Een kind begint zonder.
## De pagina haalt ze na elkaar op zodra het beginscherm er staat (web/straks.js), en hier gaan ze open. In de editor en in de proeven is er maar een pakket, en is alles er al.
##   Straks.heeft(3)                  hoofdstukje 3 zit in een later pakket: het hoort bij deze uitgave, ook als het nog onderweg is
##   await Straks.kom(3) -> bool      er wacht een kind op. false = het komt nu niet (er is geen internet), of het kind wil niet meer wachten: Straks.weg = true
##   await Straks.vel(true)           het wachtvel van de pagina, met het spelletje met de lichtjes, gaat voor het spel hangen; vel(false) haalt het weer weg
## Wie een hoofdstukje wil spelen hoeft dit niet te kennen: Hoofd.speel() wacht erop.

const LIJST := "res://straks.json"
const STIL_S := 20.0                 ## komt er zo lang niets bij, dan komt het nu niet ...
const KEER := 3                      ## ... en ook niet als het zo vaak achter elkaar niet lukte. De pagina blijft het daarna wel proberen
const VEL_S := 3.0                   ## zo lang mag de pagina over haar wachtvel doen

static var pakketten: Array = _lees()      ## per pakket de hoofdstukjes die erin zitten: [[2, 3, 4, 5], [6, 7, 8, 9, 10], [11, 12, 13, 14, 15], ...]
static var open := {}                ## nummer van het pakket -> true: het is binnen, en open
static var weg := false              ## het kind wil niet meer wachten. Wie het laat wachten zet dit eerst weer uit
static var _mis := 0
static var _stil := 0.0
static var _hangt := false           ## het wachtvel

static func _lees() -> Array:
	if not FileAccess.file_exists(LIJST): return []
	return JSON.parse_string(FileAccess.get_file_as_string(LIJST))["pakketten"].map(func(p: Array) -> Array: return p.map(func(n: float) -> int: return int(n)))

static func heeft(nr: int) -> bool: return pakket_van(nr) >= 0
## In welk pakket zit dit hoofdstukje? -1 = in geen, dan is het er al, of het hoort niet bij deze uitgave.
static func pakket_van(nr: int) -> int:
	for i in pakketten.size(): if nr in pakketten[i]: return i
	return -1

static func kom(nr: int) -> bool:
	_mis = 0
	_stil = 0.0
	var i := pakket_van(nr)
	if not open.has(i): Brug.stuur("straks", {"nodig": true})
	var boom := Engine.get_main_loop() as SceneTree
	while not open.has(i):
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

## Van de pagina: {"deel": 0.4} zoveel is er binnen, {"pad": ..., "nr": 0} dit pakket ligt klaar, {"mis": waarom} het lukte net niet.
static func op_bericht(b: Dictionary) -> void:
	if b.has("deel"): _stil = 0.0
	if b.has("mis"): _mis += 1
	var nr := int(b.get("nr", 0))
	if not b.has("pad") or open.has(nr): return
	var t := Time.get_ticks_usec()
	if not ProjectSettings.load_resource_pack(str(b["pad"]), false):
		push_warning("Straks: %s gaat niet open" % b["pad"])
		_mis = KEER
		return
	open[nr] = true
	_mis = 0                                                 # het volgende mag weer een paar keer misgaan
	Platen.vergeet_lege()
	Geluid.vergeet_lege()
	if Hoofd.proef: print("[proef] straks open in %d ms (pakket %d)" % [(Time.get_ticks_usec() - t) / 1000, nr])

static func op_vel(b: Dictionary) -> void: _hangt = bool(b.get("ja", false))
