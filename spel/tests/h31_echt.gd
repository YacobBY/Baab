# SPDX-License-Identifier: GPL-3.0-or-later
class_name H31Echt
extends Echtproef
## Hoofdstukje 31 in echte tijd, met een vinger die ook weet wat hij met het lampje en met Stips twee snuiten doet.

const TOT_DE_DEUR := ["begin", "qaaf", "djiem", "bootjes"]
const TOT_DE_WACHTER := TOT_DE_DEUR + ["deur", "open"]
const TOT_DE_MAND := TOT_DE_WACHTER + ["hij"]
const TOT_BINNEN := TOT_DE_MAND + ["tree", "duwtje", "mand", "mee"]
const TOT_DE_SLAK := TOT_BINNEN + ["lampje", "dun"]
const TOT_DE_ZOMER := TOT_DE_SLAK + ["slak", "saad", "daad"]
const TOT_BOVEN := TOT_DE_ZOMER + ["zomer", "sajf_0", "sajf_2", "sajf", "kamer"]

var _draaide: Variant = null           ## bij dit lampje draaide het kind al: een keer, en dan laat het los

## Het spel, met dit al af, zoals het er dan bij staat.
func _met(af: Array, maat := Vector2i(360, 640)) -> void: await _in(31, zo_staat_het(af), maat)

static func zo_staat_het(af: Array) -> Dictionary:
	var binnen := "mee" in af
	var b := {}
	if "djiem" in af: b["rots/mand"] = ["mand#los"]
	if "deur" in af: b["rots/torenbord"] = ["torenbord#licht"]
	if "open" in af: b.merge({"rots/torendeur": ["niets"], "rots/opendeur": ["opendeur#0"], "rots/lampje": ["lampje#", true]})
	if binnen: b.merge({"rots/lampje": ["niets"], "rots/mand": ["niets"], "rots/touw": ["niets"], "trapgat/verdieping": ["onder", false]}, true)
	if "sajf" in af: b["trapgat/zomerbord"] = ["zomerbord#licht"]
	if "kamer" in af: b["trapgat/zomerdeur"] = ["zomerdeur#open"]
	var d := {}
	if "qaaf" in af: d.merge({"nabil": {"plek": "rots", "staplek": "nabil", "plaat": "nabil@touw", "houding": "" if binnen else "rolt"}, "hond": {"plek": "rots", "staplek": "hond", "plaat": "hondje@touw", "houding": "" if binnen else "trekt"}})
	if "hij" in af and not binnen: d["wachter"] = {"plek": "rots", "staplek": "wachter", "plaat": "wachter", "houding": "zit"}
	if "kamer" in af: d["baba"] = {"plek": "trapgat", "staplek": "baba_zomer", "plaat": "baba@dicht", "houding": "zit"}
	elif binnen: d["baba"] = {"plek": "trapgat", "staplek": "baba_achter", "plaat": "baba@dicht"}
	elif not "hij" in af: d["baba"] = {"plek": "rots", "staplek": "baba", "plaat": "baba@zwemvest", "houding": "zit"}
	return {"af": af, "plek": "trapgat" if binnen else "rots", "dicht": {} if binnen else {"trapgat": ["dicht_eerst_het_bord"]}, "beelden": b, "dieren": d,
		"thuis": Staat.BEGIN[32 if "saad" in af else 31]["thuis"], "tas": Staat.BEGIN[32 if binnen else 31]["tas"]}

## Als in Echtproef, maar bij het lampje, de snuiten en het trapgat telt een tik niet mee: het liedje loopt daar eerst helemaal uit.
func _tot(tot: String, soort := "", elke := Callable()) -> bool:
	var laatst := Time.get_ticks_msec() + GENOEG * 2
	var straks := 0.0
	var tikken := 0
	while Time.get_ticks_msec() < laatst and tikken < 8:
		var r: Regie = h.regie
		if r != null and is_instance_valid(r) and r.paneel != null:
			if elke.is_valid(): elke.call(r)
			var s := r.stand()
			if s["stap"] == tot and (soort == "" or s["wacht"]["soort"] == soort): return true
			if tot in r.stappen and s["stap"] != tot: break
			match s["wacht"]["soort"]:
				"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				"tik": if tijd > straks:
					straks = tijd + 3.0
					if not s["wacht"]["wat"] in ["wiel", "snuit_dik", "trapgat"]: tikken += 1
					_tik_op(str(s["wacht"]["wat"]))
				_: tikken = 0
		await _beeld()
	_komt_niet("%s %s" % [tot, soort])
	return false

func _tik_op(wat: String) -> void:
	var r: Regie = h.regie
	match wat:
		"wiel": if is_instance_valid(r.groot) and not (is_instance_valid(_draaide) and _draaide == r.groot): _draai_rondjes()
		"snuit_dik": if is_instance_valid(r.groot): _tik(r.groot.global_position + r.groot.size * Vector2(0.75, 0.5))
		"trapgat": if not is_instance_valid(r.groot): super(wat)      # daar vliegt nu een letter: het kind kijkt
		_: super(wat)

## Een rondje met een vinger, op de muur.
func _draai_rondjes() -> void:
	_draaide = h.regie.groot
	var m: Vector2 = h.regie.groot.global_position + h.regie.groot.size * Vector2(0.5, 0.45)
	_vinger(1, m + Vector2(60, 0), true)
	for k in 48:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = m + Vector2.from_angle(-(k + 1) * TAU / 24.0) * 60.0
		_vp.push_input(e, true)
		await h.get_tree().process_frame
	_vinger(1, m + Vector2(60, 0), false)
