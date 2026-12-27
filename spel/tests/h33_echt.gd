# SPDX-License-Identifier: GPL-3.0-or-later
class_name H33Echt
extends Echtproef
## Hoofdstukje 33 in echte tijd, met een vinger die ook weet wat hij met de twee snuiten en met de druppels doet.

const PLEK := "wachterskamer/"
const STUKKEN := ["begin", "tok", "zoemt", "raam", "dun", "zaa", "thuis", "kast", "doos", "bril", "ajn", "op", "baba", "halwaa", "snoep", "verder"]

var _snuiten := 0

## Alles wat er af is als dit stuk aan de beurt is.
static func tot(stuk: String) -> Array: return STUKKEN.slice(0, STUKKEN.find(stuk))

## Het spel, met dit al af, zoals het er dan bij staat.
func _met(af: Array, maat := Vector2i(360, 640)) -> void: await _in(33, zo_staat_het(af), maat)

static func zo_staat_het(af: Array) -> Dictionary:
	var b := {"trommel": ["trommel"]}
	if "tok" in af: b["trommel"] = ["trommel#licht"]
	if "zoemt" in af: b["schaduw"] = ["schaduw", true]
	if "raam" in af: b["gordijn"] = ["gordijn#licht"]
	if "doos" in af: b["brillendoos"] = ["brillendoos#open"]
	if "op" in af: b.merge({"plank": ["plank#licht"], "slaaplichtjes": ["slaaplichtjes", true]})
	if "baba" in af: b.merge({"kussen": ["kussen#kleed"], "snoepdoos": ["snoepdoos"]})
	if "halwaa" in af: b["snoepdoos"] = ["snoepdoos#licht"]
	if "snoep" in af: b["snoepdoos"] = ["snoepdoos#open"]
	var beelden := {}
	for k: String in b: beelden[PLEK + k] = b[k]
	var trap: Dictionary = load("res://verhaal/hoofdstuk33.gd").TRAP
	for k: String in trap: beelden["trapgat/" + k] = [trap[k]]
	return {"af": af, "plek": "wachterskamer", "beelden": beelden, "dieren": {"baba": {"plek": "wachterskamer", "staplek": "baba", "plaat": "baba@rand", "houding": "zit"}},
		"thuis": Staat.BEGIN[34 if "thuis" in af else 33]["thuis"], "tas": Staat.BEGIN[33]["tas"]}

func _tik_op(wat: String) -> void:
	var r: Regie = h.regie
	match wat:
		"snuit_dik":                                         # twee keer; daarna luistert dit kind, en gaat het verhaal verder
			_snuiten += 1
			if is_instance_valid(r.groot) and _snuiten % 5 < 3: _tik(r.groot.global_position + r.groot.size * Vector2(0.75, 0.5))
		"trapgat": pass                                      # Dhaal vliegt naar beneden: even wachten
		_: super(wat)
