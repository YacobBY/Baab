# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Het oor: luistert of het kind iets zegt. Het luisteren zelf gebeurt in de pagina (de map oor/), op het toestel. Hier komt alleen binnen wat voor iets het was;
## het geluid en de verstane tekst komen hier nooit. Het verhaal hangt er nooit van af.
##   Oor.laad()                                          begin met ophalen, op de achtergrond
##   var mag: bool = await Oor.vraag_microfoon()         vanuit een tik; er is binnen VRAAG_S altijd een antwoord. Mag het later alsnog, dan wordt kan() waar
##   var u := await Oor.beurt(["naam_baa"], 6.0)         {"soort": "goed", "wie": "naam_baa"}
##       goed  een stem die dit zei, of iets wat erop lijkt      stem  wel een stem, niet herkend      stil  zoveel tellen niets
##       geen  er is geen microfoon                              weg   afgebroken met stop(), of de app ging weg
##   Met een lege lijst ("Zeg eens hoi!") is elke stem goed. Is de herkenner nog niet binnen, dan ook.
##   Oor.nu, signaal toestand     uit · laadt · klaar · luistert · geen (hij mag niet, of er is geen pagina). Het signaal komt ook als kan() verandert
## Zegt het spel zelf iets, dan is het oor dicht tot een halve tel erna, ook midden in een beurt; daarna begint het stil zijn opnieuw te tellen.
## ?oor=nep in het adres: een nagedaan oor (BaabNepOor.zeg("goed")).  ?oor=geen: er is geen oor.

signal toestand(naam: String)
signal _af(nr: int, uit: Dictionary)

const VRAAG_S := 90.0                 ## zo lang wachten we op antwoord op de vraag om de microfoon: een groot mens leest hem eerst. Wie niet wil wachten: laat_maar()
const HARTSLAG_S := 12.0              ## in een beurt laat de pagina steeds iets van zich horen; blijft dat zo lang weg, dan hangt ze

var nu := "uit"
var sterkte := 0.0                    ## 0 tot 1: hoe hard het nu klinkt
var voortgang := 0.0                  ## 0 tot 1: hoeveel er al binnen is
var waarom := ""                      ## waarom de microfoon niet mag: "geweigerd", "geen microfoon", "bezet" of "kan niet"

## Een proef zet hier zijn eigen pagina, zijn eigen spel en een kortere klok neer.
var stuur: Callable = func(soort: String, gegevens := {}) -> void: Brug.stuur("oor." + soort, gegevens)
var met_pagina: Callable = func() -> bool: return Brug.aan()
var spel_praat: Callable = func() -> bool: return Geluid.praat()
var vraag_s := VRAAG_S
var hartslag_s := HARTSLAG_S

var _model := "uit"                   # uit laadt klaar
var _mag := false                     # mag de microfoon
var _geen := false                    # er is geen oor: geweigerd, of geen pagina
var _nr := 0                          # de beurt die nu loopt; 0 = geen
var _teller := 0
var _verwacht := PackedStringArray()
var _over := 0.0
var _praat := false                   # wat de pagina weet: zegt het spel nu iets
var _antwoord := ""                   # op de vraag om de microfoon
var _mis := 0                         # zoveel beurten achter elkaar ging de microfoon niet open
var _was := ["uit", false]            # wat `toestand` het laatst meldde: nu en kan()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Brug.bericht.connect(_op_bericht)

## Mag vaker, en doet het werk een keer.
func laad() -> void:
	if _model != "uit": return
	if not met_pagina.call():
		_geen = true
		_zet()
		return
	_model = "laadt"
	_zet()
	stuur.call("laad")

## Is er een microfoon die mag?
func kan() -> bool: return _mag and not _geen

func vraag_microfoon() -> bool:
	if kan(): return true
	if not met_pagina.call(): return false
	_antwoord = ""
	stuur.call("mic")
	var tot := Time.get_ticks_msec() + int(vraag_s * 1000.0)
	while _antwoord == "" and Time.get_ticks_msec() < tot: await get_tree().process_frame
	return kan()

## Is de herkenner binnen? Zo niet, dan is elke stem goed, en zegt dat niets over wat het kind kan.
func herkent() -> bool: return _model == "klaar"

## Staat die vraag nog open?
func vraagt() -> bool: return _antwoord == "" and met_pagina.call()

## Het kind wil verder: niet langer wachten op antwoord. Komt er later toch een ja, dan wordt kan() alsnog waar.
func laat_maar() -> void: if _antwoord == "": _antwoord = "later"

func beurt(verwacht: PackedStringArray, seconden: float) -> Dictionary:
	stop()
	if not kan(): return {"soort": "geen", "wie": ""}
	_teller += 1
	var mijn := _teller
	_nr = mijn
	_verwacht = verwacht
	_over = hartslag_s
	_kijk_of_het_spel_praat()
	Geluid.demp(not _praat)
	_zet()
	stuur.call("beurt", {"nr": mijn, "verwacht": Array(verwacht), "seconden": seconden})
	while true:
		var a: Array = await _af
		if a[0] == mijn: return a[1]
	return {}

func stop() -> void:
	if _nr == 0: return
	stuur.call("stop")
	_rond("weg")

func _process(delta: float) -> void:
	_kijk_of_het_spel_praat()
	if _nr == 0: return
	_over -= delta
	if _over <= 0.0: stop()

## Het spel mag zichzelf niet horen. De pagina telt de halve tel erna, in geluid.
func _kijk_of_het_spel_praat() -> void:
	if not _mag or _praat == bool(spel_praat.call()): return
	_praat = not _praat
	stuur.call("dicht", {"ja": _praat})
	if _nr != 0: Geluid.demp(not _praat)          # wat het spel nu zegt moet wel te horen zijn

func _op_bericht(soort: String, b: Dictionary) -> void:
	if not soort.begins_with("oor."): return
	if _nr != 0: _over = hartslag_s
	match soort.trim_prefix("oor."):
		"toestand":
			match str(b.get("naam", "")):
				"klaar": _model = "klaar"
				"geen":                        # de brug zegt dit als het oor er niet is
					_geen = true
					_antwoord = "nee"
					_rond("geen")
			voortgang = clampf(float(b.get("deel", voortgang)), 0.0, 1.0)
			_zet()
		"mic":
			if b.get("stand") == "vraagt": return          # de browser laat de vraag nu zien
			_mag = b.get("stand") == "mag"
			_geen = not _mag
			waarom = str(b.get("waarom", ""))
			if _mag and Staat.heeft("zonder_mic"): Staat.vlag("zonder_mic", false)
			_antwoord = "ja" if _mag else "nee"
			_mis = 0
			if not _mag: _rond("geen")
			_zet()
		"sterkte": if int(b.get("nr", 0)) == _nr: sterkte = clampf(float(b.get("hard", 0.0)), 0.0, 1.0)
		"uitslag":
			if int(b.get("nr", 0)) != _nr or _nr == 0: return
			var hoe := str(b.get("hoe", "weg"))
			_mis = _mis + 1 if hoe == "geen" else 0
			if _mis > 1 or b.get("waarom") == "geweigerd":         # een keer kan pech zijn; daarna is er geen microfoon, tot iemand het weer vraagt
				_mag = false
				_geen = true
			_rond(hoe, str(b.get("wie", "")))

## De beurt is voorbij. Geteld wordt er alleen op dit toestel, voor "Voor grote mensen": hoe vaak het meteen goed was, een stem, of stil.
func _rond(soort: String, wie := "") -> void:
	if _nr == 0: return
	var was := _nr
	_nr = 0
	sterkte = 0.0
	Geluid.demp(false)
	if not _verwacht.is_empty() and soort in ["goed", "stem", "stil"]: Staat.tel("oor_" + soort)
	_zet()
	_af.emit(was, {"soort": soort, "wie": wie})

func _zet() -> void:
	nu = "luistert" if _nr != 0 else "geen" if _geen else _model
	if _was == [nu, kan()]: return
	_was = [nu, kan()]
	toestand.emit(nu)
