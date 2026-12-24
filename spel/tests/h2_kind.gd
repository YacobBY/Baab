# SPDX-License-Identifier: GPL-3.0-or-later
class_name H2Kind
extends Zwerfproef
## Een kind dat hoofdstukje 2 speelt, zonder wachten: het doet wat het verhaal vraagt. Voor de proeven test_h2_*.
##   var u := await _speel_2("goed")            van begin tot eind; het oor hoort steeds dit ("goed" "stem" "stil" "geen"). Geeft {"zei", "vroeg", "schreef", "tas", "stappen", "telt"}
##   await _speel_2("goed", f)                  f(r) mag elk beeld eerst iets anders doen; waar = het deed iets
##   var r := await _bij("deur", ["pet"])       het hoofdstukje, op het moment dat dit stuk begint, met deze dingen er nog bij in de tas. Daarna _klaar()
##   zei                                        alles wat er klonk, in volgorde: zinnen, groeten, en wat een letter of een bord zegt ("ar/naam_baa")

const STUKKEN := ["op_het_plein", "riep_baa", "roep_1", "boot_baa", "riep_alif", "roep_2", "boot_alif", "dag_nabil", "nabil", "raam", "fluister", "nest", "wek", "muur", "puntje", "deur", "pet", "baba", "kwast", "verf"]
var zei: Array[String] = []
var _h: Hoofd
var _vorig := ""

func _hoor(id: String) -> void:
	if not "-" in id or id.ends_with("-1"):                  # zit er een letter in een zin, dan klinkt die in stukjes: hij_heet_noen-1, ar/naam_noen
		zei.append(id.trim_prefix("nl/").get_slice("-", 0))

## Groeten hebben nog geen opname: die staan alleen in de ballon.
func _kijk_wat_er_klinkt(r: Regie) -> void:
	if r._spreekt != _vorig and r._spreekt.begins_with("groet:"): zei.append(r._spreekt)
	_vorig = r._spreekt

func _start(hoort: String, zaad := 2) -> void:
	oor = hoort
	grillig = 0.0
	zei.clear()
	_vorig = ""
	_h = await _begin(zaad)
	OS.low_processor_usage_mode_sleep_usec = 500         # zonder scherm slaapt de motor 7 ms per beeld, en hier hoeft er niets te rusten
	Geluid.stem_klaar.connect(_hoor)

func _klaar() -> void:
	Geluid.stem_klaar.disconnect(_hoor)
	OS.low_processor_usage_mode_sleep_usec = 6900
	await _eind(_h)

## Speelt door tot `tot` waar is.
func _speel_door(tot: Callable, anders := Callable()) -> void:
	for i in BEELDEN:
		await beelden()
		var r: Regie = _h.regie
		if r == null or not is_instance_valid(r) or r.paneel == null or _h._wisselt: continue
		_kijk_wat_er_klinkt(r)
		if tot.call(): return
		if oor != "geen": Oor.daarna = oor
		_kijk_na(r)
		if anders.is_valid() and anders.call(r): continue
		_doe_iets(_h, r, 0.0)
	fout("hier komt het kind niet uit: %s op %s; vlak: %s" % [_h.regie.stand(), _h.regie.reis.plek, _h.regie.vlak.stand() if is_instance_valid(_h.regie.vlak) and _h.regie.vlak != null else {}])

func _speel_2(hoort: String, anders := Callable(), tas: Array = []) -> Dictionary:
	await _start(hoort)
	for d: String in tas: Staat.pak(d)
	_h.speel(2)
	await _speel_door(func() -> bool: return _h.regie._stap == "klaar", anders)
	var uit := {"zei": zei.duplicate(), "vroeg": Oor.gevraagd.duplicate() if oor != "geen" else [], "schreef": Staat.gegevens["geschreven"].duplicate(true), "tas": Staat.tas.duplicate(),
		"thuis": Staat.gegevens["thuis"].duplicate(), "stappen": _h.regie.stappen.duplicate(), "telt": Staat.gegevens["geteld"].duplicate(), "nabil": _h.regie.reis.dieren["nabil"].duplicate(), "klaar": Staat.gegevens["klaar"].duplicate()}
	await _klaar()
	return uit

## Zo stond alles erbij toen dit stuk begon. `erbij` = in de tas, `zonder` = stukken die het kind oversloeg.
static func stand(stuk: String, erbij: Array = [], zonder: Array = []) -> Dictionary:
	var af := STUKKEN.slice(0, STUKKEN.find(stuk)).filter(func(s: String) -> bool: return not s in zonder and not (stuk == "deur" and s == "puntje"))
	var opzij := "deur" in af
	var uit := {"hoofdstuk": 2, "tot": af[-1] if not af.is_empty() else "op_het_plein", "af": af, "plek": "plein", "tas": ["verf", "thee"] + erbij, "thuis": ["baa", "alif"] + (["noen"] if "nest" in af else []),
		"dieren": {"nabil": {"plaat": "nabil@kaal", "plek": "plein", "staplek": "nabil_opzij" if opzij else "nabil_deur", "houding": "sip" if opzij else "leest"}},
		"beelden": {}, "dicht": {"werkplaats": ["nabil_waar_is_mijn_pet" if opzij else "dicht_eerst_het_bord"]}, "boten": {}}
	if "pet" in af:
		uit["dieren"]["nabil"] = {"plaat": "nabil@kruk", "plek": "kade", "staplek": "nabil_kruk"}
		uit["dicht"] = {"werkplaats": []}
	if "baba" in af:
		uit["dieren"]["baba"] = {"plek": "plein", "staplek": "baba_deur"}
		uit["beelden"]["plein/deur"] = ["deur#open", false]
	if "kwast" in af: uit["tas"].append("kwast")
	if "raam" in af: uit["beelden"]["plein/raam"] = ["raam#open", false]
	if "muur" in af: uit["beelden"]["plein/bakkerluik"] = ["bakkerluik#zwaai", true]
	if "boot_baa" in af: uit["boten"]["kade/baa"] = {"nr": 0, "lading": "leeg"}
	if "boot_alif" in af:
		uit["boten"]["kade/alif"] = {"nr": 1, "lading": "krab"}
		uit["beelden"]["kade/krab"] = [""]
	return uit

func _bij(stuk: String, erbij: Array = [], hoort := "goed", zonder: Array = []) -> Regie:
	await _start(hoort)
	Staat.gegevens["gebleven"] = stand(stuk, erbij, zonder)
	_h.speel(2)
	for i in 600:
		await beelden()
		if _h.regie != null and _h.regie.paneel != null and not _h._wisselt and _h.regie._stap != "": break
	return _h.regie
