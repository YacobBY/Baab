# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoofdstuk4Echt
extends Echtproef
## Hoofdstukje 4 in echte tijd (echtproef.gd).
##   await _vanaf_stuk("toeter")                       het kind was al tot hier; alles van daarvoor is af, en staat zoals het dan hoort
##   await _weg_bij("thee", als, wat, "donker", f)     het gaat in dit stuk weg zodra `als` waar is, en komt terug. Daar mag f kijken; dan speelt het door tot "donker"

const STUKKEN := ["hallo", "bootje", "nog_een_bootje", "van_wie", "toeter", "toeter_lang", "hutbord", "geheim", "wekken", "roepbord", "baba", "thee", "donker"]
const BEELDEN_NA := {"bootje": {"dak/hut": ["hut#vast", false]}, "nog_een_bootje": {"dak/kussens": ["kussens", false]}, "hutbord": {"dak/hutbord": ["hutbord#licht", false]}, "roepbord": {"dak/roepbord": ["roepbord#licht", false]}, "thee": {"dak/theeblad": ["theeblad", false]}}

func _vanaf_stuk(stuk: String, maat := Vector2i(360, 640)) -> void:
	var af: Array = STUKKEN.slice(0, STUKKEN.find(stuk))
	if af.is_empty():
		await _in(4, {}, maat)
		return
	var beelden_ := {}
	for a: String in af: beelden_.merge(BEELDEN_NA.get(a, {}))
	var boten := {}
	for q: Array in [["bootje", "alif", 0], ["nog_een_bootje", "noen", 1]]: if q[0] in af: boten["dak/" + q[1]] = {"nr": q[2], "lading": "leeg"}
	var dieren := {"rana": {"plek": "dak", "staplek": "rana"}}
	if "baba" in af: dieren["baba"] = {"plek": "dak", "staplek": "baba", "plaat": "baba@theepot", "houding": "kijk"}
	await _in(4, {"af": af, "plek": "dak", "dieren": dieren, "beelden": beelden_, "boten": boten, "dicht": {"werkplaats": ["rana_niet_weggaan"]}}, maat)

## Een bootje staat niet tussen de dingen van de plek.
func _tik_op(wat: String) -> void:
	var v: Dictionary = h.regie.vlakken()
	if not wat.begins_with("bootje:"): super(wat)
	elif v.has(wat): _tik(v[wat].get_center())
	else: fout("op %s kan het kind niet tikken" % wat)

## Hangt er in het toneel een kijkgat met dit erin: Nabils slurf, Baba op de trap ...
func _hangt(r: Regie, wat: Callable) -> bool: return r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is Kijkgat and n.get_children().any(wat))

## Weg bij `stuk` zodra dit waar is, en terug. Dan speelt het kind door tot `verder`.
func _weg_bij(stuk: String, als: Callable, wat: String, verder: String, daarna := Callable()) -> void:
	_met_microfoon("goed")
	await _vanaf_stuk(stuk)
	var nu := [false]
	var straks := [0.0]
	for i in 100000:
		if nu[0] or h.regie._stap == verder: break
		var r: Regie = h.regie
		if r.op_plek() and not h._wisselt:
			if als.call(r):
				nu[0] = true
				break
			if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			elif r._wacht["soort"] == "tik" and tijd > straks[0]:
				straks[0] = tijd + 3.0
				_tik_op(str(r._wacht["wat"]))
		await _beeld()
	if not nu[0]: fout("%s: %s, dat kwam niet" % [stuk, wat])
	else:
		for i in 2: h.terug()
		await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
		await _s(2.0)
		h.speel(4)
		await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "verder")
		var r: Regie = h.regie
		gelijk([r._stap, r.wereld.dier("speler") != null, r.wereld.dier("maatje") != null], [stuk, true, true], "terug bij %s, na %s" % [stuk, wat])
		if daarna.is_valid(): daarna.call(r)
		await _tot(verder)
	await _eind()
