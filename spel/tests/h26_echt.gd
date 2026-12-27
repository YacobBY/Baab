# SPDX-License-Identifier: GPL-3.0-or-later
class_name H26Echt
extends Echtproef
## Hoofdstukje 26 in echte tijd, met een vinger die ook weet wat hij met Stips snuit, de schelpen en het losse lichtje doet.

const BABA := {"baba": {"plek": "zeepoort", "staplek": "baba", "houding": "zit"}}
const NABIL := {"nabil": {"plek": "zeepoort", "staplek": "nabil"}}
const TOT_DE_HAAK := ["begin", "toren", "wakker", "poets"]
const TOT_DE_SCHELPEN := ["begin", "toren", "wakker", "poets", "haak", "adem", "haa"]
const TOT_DE_POORT := ["begin", "toren", "wakker", "poets", "haak", "adem", "haa", "schelpen"]
const TOT_DE_PALM := ["begin", "toren", "wakker", "poets", "haak", "adem", "haa", "schelpen", "poort", "open"]
const TOT_DE_POT := ["begin", "toren", "wakker", "poets", "haak", "adem", "haa", "schelpen", "poort", "open", "palm"]
const TOT_RANA := ["begin", "toren", "wakker", "poets", "haak", "adem", "haa", "schelpen", "poort", "open", "palm", "honing", "bijen"]

var _handen_vol := false

## Het spel, met dit al af, zoals het er dan bij staat.
func _met(af: Array, maat := Vector2i(360, 640)) -> void: await _in(26, zo_staat_het(af), maat)

static func zo_staat_het(af: Array) -> Dictionary:
	var b := {}
	if "poets" in af: b["haak"] = ["haak#glimt"]
	if "schelpen" in af: b.merge({"theeglas": ["theeglas#parel"], "schelpen": ["schelpen"]})
	if "open" in af: b.merge({"haak": ["niets"], "zeepoort": ["zeepoort#open"], "zonlicht": ["zonlicht#0"], "poortbord": ["poortbord#licht"]}, true)
	if "palm" in af: b.merge({"kar": ["kar#palm"], "honingpot": ["honingpot#licht"]})
	var beelden := {}
	for k: String in b: beelden["zeepoort/" + k] = b[k]
	return {"af": af, "plek": "zeepoort", "dicht": {"steiger": []}, "beelden": beelden, "dieren": NABIL if "palm" in af else {} if "open" in af else BABA,
		"thuis": Staat.BEGIN[27 if "haa" in af else 26]["thuis"], "tas": Staat.BEGIN[27 if "bijen" in af else 26]["tas"]}

func _tik_op(wat: String) -> void:
	var r: Regie = h.regie
	match wat:
		"snuit": if is_instance_valid(r.groot): _tik_midden(r.groot)
		"schelp": if not _handen_vol: _leg_schelpen()
		"lichtje": if not _handen_vol: _pak_lichtje(r._zeespel["lichtjelos"].los.naast())
		_: super(wat)

func _sleep(van: Vector2, naar: Vector2) -> void:
	_handen_vol = true
	_vinger(1, van, true)
	for k in 12:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = van.lerp(naar, (k + 1) / 12.0)
		_vp.push_input(e, true)
		await h.get_tree().process_frame
		await h.get_tree().process_frame
	_vinger(1, naar, false)
	_handen_vol = false

func _schelp(wat: String, niet := -1) -> int:
	var v: SchelpVlak = h.regie._zeespel["schelpen"].vlak
	for i in v.schelpen.size(): if v.schelpen[i]["wat"] == wat and i != niet and not v.schelpen[i]["af"]: return i
	return -1

func _leg_schelpen() -> void:
	var v: SchelpVlak = h.regie._zeespel["schelpen"].vlak
	if v == null or v.bezig(): return
	var wat := "haa" if _schelp("haa") >= 0 else "haa_dik"
	var a := _schelp(wat)
	if a < 0: return
	_sleep(v.vlak_van(a).get_center(), v.vlak_van(_schelp(wat, a)).get_center())

func _pak_lichtje(naar: Vector2) -> void: _sleep(h.regie._zeespel["lichtjelos"].los.licht.plek(), naar)
