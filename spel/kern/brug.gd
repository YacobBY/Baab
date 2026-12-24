# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## De brug tussen het spel en de pagina eromheen (web/brug.js). Een kanaal per richting, met een JSON-tekst per bericht.  (Naar Leesspel.)
##   Brug.stuur("scherm", {"naam": "wereld"})     naar de pagina; wat met "oor." begint gaat naar oor/oor.js
##   Brug.bericht.connect(_op_bericht)            func _op_bericht(soort: String, gegevens: Dictionary)
##   Brug.uit_adres("oor")                        "nep" bij ?oor=nep, anders ""
## Waarom een JSON-tekst: een Dictionary komt in JavaScript aan als `undefined`. Elk getal komt terug als float: zet er int() omheen.
## Buiten de browser (proeven, foto's) gaat er niets heen; een proef voert `ontvang()` zelf.

signal bericht(soort: String, gegevens: Dictionary)

## Hoofd vult dit in: func() -> Dictionary, wat er nu te zien en te tikken is (voor de proefspeler).
var stand_van: Callable = Callable()

var _js: JavaScriptObject = null
var _hoor: JavaScriptObject = null        # wie een callback niet bewaart, is hem meteen kwijt, zonder melding
var _kijk: JavaScriptObject = null
var _rij: Array[String] = []
var _wacht := false                       # berichten blijven in de rij tot het hoofd er is: dat komt pas na een tel of wat (start.gd), en eerder luistert er niemand

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.has_feature("web"): return
	_js = JavaScriptBridge.get_interface("BaabBrug")
	if _js == null:
		push_warning("Brug: window.BaabBrug bestaat niet; het spel gaat verder zonder pagina")
		return
	_wacht = true
	_hoor = JavaScriptBridge.create_callback(_van_js)
	_kijk = JavaScriptBridge.create_callback(_geef_stand)
	_js.verbind(_hoor, _kijk)

## Is er een pagina die meedoet?
func aan() -> bool: return _js != null

func stuur(soort: String, gegevens := {}) -> void:
	if _js != null: _js.stuur(JSON.stringify({"soort": soort, "gegevens": gegevens}))

## Een waarde uit het adres van de pagina (?naam=waarde), of "".
func uit_adres(naam: String) -> String:
	if _js == null: return ""
	return str(JavaScriptBridge.eval("new URLSearchParams(location.search).get(%s) || ''" % JSON.stringify(naam), true))

## Zoveel eenheden is het spel breed: 360 op een telefoon, meer op een staande tablet (web/shell.html kiest). 0 = er is geen pagina.
func breed() -> int:
	return int(JavaScriptBridge.eval("window.baabSchil.eenheden", true)) if _js != null else 0

## De pagina roept dit midden in haar eigen werk. Dus alleen in de rij zetten; _process doet de rest.
func _van_js(args: Array) -> void: _rij.append(str(args[0]))

func _process(_delta: float) -> void:
	if _wacht and not stand_van.is_valid(): return
	while not _rij.is_empty(): ontvang(_rij.pop_front())

## Een bericht van de pagina: {"soort": "randen", "gegevens": {...}}. Is het onleesbaar, dan gaat het weg; het spel loopt door.
func ontvang(tekst: String) -> void:
	var json := JSON.new()                    # niet JSON.parse_string: die meldt een fout
	if json.parse(tekst) != OK or not json.data is Dictionary or not json.data.get("soort") is String:
		push_warning("Brug: onleesbaar bericht")
		return
	var gegevens: Variant = json.data.get("gegevens")
	bericht.emit(json.data["soort"], gegevens if gegevens is Dictionary else {})

## Een callback geeft in JavaScript altijd null terug. Daarom legt het spel zijn antwoord in de pagina neer.
func _geef_stand(_args: Array) -> void:
	_js.zetStand(JSON.stringify(stand_van.call() if stand_van.is_valid() else {}))
