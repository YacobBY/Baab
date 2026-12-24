# SPDX-License-Identifier: GPL-3.0-or-later
class_name Speelproef
extends Proef
## Speelt een hoofdstukje van begin tot eind, zonder wachten: het kind tikt waar het verhaal om vraagt en schrijft wat er moet staan.
## Elke proef staat in een eigen bestand, dan draaien ze naast elkaar.

func _speel(h: Hoofd) -> Array:
	var stil := 0
	var vorig := ""
	for i in 6000:
		await beelden()
		var r: Regie = h.regie
		if h.naam == "kijkje" and h.scherm.stand()["kijkje"]["klaar"]: return r.stappen
		if r == null or not is_instance_valid(r): continue
		var s := r.stand()
		if s["stap"] != vorig:
			vorig = s["stap"]
			stil = 0
		stil += 1
		if stil > 900:
			fout("blijft hangen bij %s, wacht op %s" % [s["stap"], s["wacht"]])
			return r.stappen
		match s["wacht"]["soort"]:
			"tik": (r.paneel if str(s["wacht"]["wat"]).begins_with("tas:") else r.wereld).getikt.emit(s["wacht"]["wat"])
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	fout("niet uitgespeeld: %s" % [h.regie.stappen])
	return h.regie.stappen

## Eerst de romp, dan de puntjes: een keer per beeld wat er nu aan de beurt is.
func _schrijf(v: TekenVlak) -> void:
	if v._fase != "schrijft" or v._pen: return
	if not v._romp:
		if v.beurt().x < 0 or not v._lijnen.is_empty(): return
		var nr := -1
		for i in v._punt.size():
			if v._streek[i] != nr:
				if nr >= 0: _pen_op(v)
				nr = v._streek[i]
				_pen_neer(v, v._punt[i])
			else: _pen_naar(v, v._punt[i])
		_pen_op(v)
	elif v._lichtjes.size() < v._gaten.size():
		_pen_neer(v, v._gaten[v._lichtjes.size()])
		_pen_op(v)

func _pen_neer(v: TekenVlak, p: Vector2) -> void: v._neer(p, 0)
func _pen_naar(v: TekenVlak, p: Vector2) -> void: v._sleep(p)
func _pen_op(v: TekenVlak) -> void: v._op()

## Met een oor dat antwoordt; `f` krijgt het nep-oor voor het begint.
func _met_oor(f: Callable) -> Array:
	var echt: Script = Oor.get_script()
	Oor.set_script(load("res://tests/nep_oor.gd"))
	f.call(Oor)
	var h := await hoofd()
	h.speel(1)
	var stappen := await _speel(h)
	var uit := [stappen, Oor.gevraagd.duplicate(), h.regie.stil_geroepen if is_instance_valid(h.regie) else -1, Staat.gegevens["geteld"].duplicate()]
	ruim_op()
	Oor.set_script(echt)
	return uit
