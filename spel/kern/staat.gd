# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Wat het spel onthoudt, in user://baab.json. Alles blijft op dit toestel.
##   Staat.pak("pet")   Staat.heeft("pet")                  de tas
##   Staat.schreef("baa", "gleuf")   Staat.trede("baa")     hoe goed het kind een letter of teken kent: 0 nieuw, 1 met pijlen geschreven, 2 uit het hoofd
##   Staat.thuis("baa")   Staat.is_thuis("baa")             letters die thuis zijn: een speldje op de tas
##   Staat.stel_in("ondertitel", "regel")                   instellingen, voor "Voor grote mensen"
##   Staat.tel("roep_meteen")                               tellen voor de maker, alleen op dit toestel
signal veranderd()
signal instelling_veranderd(naam: String, waarde: Variant)

const BESTAND := "user://baab.json"
const VERSIE := 1
const LEEG := {"versie": VERSIE, "hoofdstuk": 1, "klaar": [], "tas": [], "thuis": [], "geschreven": {}, "gelezen": {}, "instellingen": {}, "geteld": {}, "vlaggen": {}, "gebleven": {}, "laatst": 0}

var plek := ""                    ## waar je nu bent (de wereld zet dit)
var gegevens := LEEG.duplicate(true)
var bewaart := true               ## een proef zet dit uit
var tas: Array:
	get: return gegevens["tas"]
var _vuil := false

func _ready() -> void:
	laad()
	get_tree().auto_accept_quit = true

func laad() -> void:
	if not FileAccess.file_exists(BESTAND): return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(BESTAND)) != OK or not json.data is Dictionary:
		push_warning("Staat: %s is onleesbaar; het spel begint opnieuw" % BESTAND)
		return
	gegevens = LEEG.duplicate(true).merged(json.data, true)
	gegevens["hoofdstuk"] = int(gegevens["hoofdstuk"])
	var klaar := {}                                      # uit een bestand komt 1 terug als 1.0, en dan is `1 in klaar` niet waar
	for nr: Variant in gegevens["klaar"]: klaar[int(nr)] = true
	gegevens["klaar"] = klaar.keys()

## Bewaren gaat vanzelf, hoogstens een keer per beeld.
func _merk() -> void:
	_vuil = true
	veranderd.emit()

func _process(_delta: float) -> void:
	if _vuil: bewaar()

func bewaar() -> void:
	_vuil = false
	if not bewaart: return
	gegevens["laatst"] = int(Time.get_unix_time_from_system())
	var f := FileAccess.open(BESTAND, FileAccess.WRITE)
	if f == null:
		push_warning("Staat: bewaren lukt niet (%s)" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(gegevens))
	f.close()

## Het verhaal begint opnieuw; de instellingen blijven.
func begin_opnieuw() -> void:
	var was: Dictionary = gegevens["instellingen"]
	gegevens = LEEG.duplicate(true)
	gegevens["instellingen"] = was
	_merk()

# ------------------------------------------------------------------ tas, vlaggen, instellingen

func pak(ding: String) -> void:
	if ding in gegevens["tas"]: return
	gegevens["tas"].append(ding)
	_merk()

func heeft(ding: String) -> bool: return ding in gegevens["tas"] or bool(gegevens["vlaggen"].get(ding, false))

func geef(ding: String) -> void:
	gegevens["tas"].erase(ding)
	_merk()

func vlag(naam: String, ja := true) -> void:
	gegevens["vlaggen"][naam] = ja
	_merk()

func instelling(naam: String, anders: Variant = null) -> Variant: return gegevens["instellingen"].get(naam, anders)

func stel_in(naam: String, waarde: Variant) -> void:
	gegevens["instellingen"][naam] = waarde
	_merk()
	instelling_veranderd.emit(naam, waarde)

func tel(naam: String, erbij := 1.0) -> void:
	gegevens["geteld"][naam] = float(gegevens["geteld"].get(naam, 0.0)) + erbij
	_merk()

# ------------------------------------------------------------------ letters

func thuis(letter: String) -> void:
	if letter in gegevens["thuis"]: return
	gegevens["thuis"].append(letter)
	_merk()

func is_thuis(letter: String) -> bool: return letter in gegevens["thuis"]

## Het kind schreef een letter of een teken, met deze hulp: "gleuf", "pijlen" of "hoofd".
func schreef(wat: String, hulp: String) -> void:
	var g: Dictionary = gegevens["geschreven"].get_or_add(wat, {"gleuf": 0, "pijlen": 0, "hoofd": 0})
	g[hulp] = int(g.get(hulp, 0)) + 1
	_merk()

## Het kind las deze letter hardop in een woord.
func las(letter: String) -> void:
	gegevens["gelezen"][letter] = int(gegevens["gelezen"].get(letter, 0)) + 1
	_merk()

func keer_zonder_gleuf(wat: String) -> int:
	var g: Dictionary = gegevens["geschreven"].get(wat, {})
	return int(g.get("pijlen", 0)) + int(g.get("hoofd", 0))

## 0 = nieuw of alleen overgetrokken, 1 = met alleen de pijlen geschreven, 2 = uit het hoofd.
func trede(wat: String) -> int:
	var g: Dictionary = gegevens["geschreven"].get(wat, {})
	return 2 if int(g.get("hoofd", 0)) > 0 else 1 if int(g.get("pijlen", 0)) > 0 else 0
