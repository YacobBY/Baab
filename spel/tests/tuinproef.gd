# SPDX-License-Identifier: GPL-3.0-or-later
class_name Tuinproef
extends Toneelproef
## De basis voor proeven met de spelstukken van verhaal 2 (kern/regie/tuinwerk.gd): een lege regie in de tuin, in de rust-stand.
##   var r := await _tuin()                              hoofdstukje 7, met de zes letters die het kind dan kent
##   await _tot(func() -> bool: ..., "wat")              zoveel beelden tot iets waar is; de zinnen komen in _gezegd
##   _streek(v, "alif_los")                              het kind schrijft deze letter, met zijn puntjes: waar hij hoort te staan, en is hij daar te groot voor, dan kleiner in het midden
##   _verder(v)                                          in de gleuf: van waar het licht nu is tot het eind van die streek

const KENT := ["baa", "alif", "noen", "raa", "taa", "waaw"]

func _tuin(maat := Vector2i(360, 640), nummer := 7) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nummer
	Staat.begin_van(nummer)
	await r.begin("tuin", {"staplek": "strook"})
	Staat.gegevens["thuis"] = KENT.duplicate()
	r.paneel.leg()
	_gezegd.clear()
	return r

func _tot(klaar: Callable, wat: String, n := 900) -> bool:
	var r: Regie = Hoofd.nu.regie
	var vorig := ""
	for i in n:
		if klaar.call(): return true
		if is_instance_valid(r) and r._spreekt != vorig:
			vorig = r._spreekt
			if vorig != "": _gezegd.append(vorig)
		await beelden()
	fout("dit komt niet: %s; %s" % [wat, r.stand() if is_instance_valid(r) else {}])
	return false

func _streek(v: TekenVlak, teken: String, puntjes := true) -> void:
	var zet := v._op_vlak()
	var k := Schrijver.kader(Schrijver.romp(teken) + [Schrijver.puntjes(teken)] if not Schrijver.puntjes(teken).is_empty() else Schrijver.romp(teken))
	if not Rect2(Vector2.ZERO, v.size).grow(-6.0).encloses(zet * k):
		var ruim := (v.size - Vector2(70, 70)) / k.size.max(Vector2.ONE)
		var s := minf(ruim.x, ruim.y)
		zet = Transform2D(0.0, Vector2(s, s), 0.0, v.size * 0.5 - k.get_center() * s)
	for l: PackedVector2Array in Schrijver.romp(teken):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
	if puntjes: for p in Schrijver.puntjes(teken): _tikje(v, zet * p)

func _verder(v: TekenVlak) -> void:
	var o := v.beurt()
	if o.x < 0: return
	var tot: int = v._streek.rfind(v._streek[o.x])
	_pen_neer(v, v._punt[o.x])
	for i in range(o.x, tot + 1): _pen_naar(v, v._punt[i])
	_pen_op(v)

func _tikje(v: TekenVlak, p: Vector2) -> void:
	_pen_neer(v, p)
	_pen_op(v)

## Loopt los mee, en zegt of het klaar is: [wat het gaf, klaar].
func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit

func _mag(v: Variant) -> bool: return is_instance_valid(v) and v._fase == "schrijft" and not v._pen
