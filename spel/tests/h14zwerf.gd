# SPDX-License-Identifier: GPL-3.0-or-later
class_name H14zwerf
extends Zwerfproef
## Voor de proeven van hoofdstukje 14 zonder wachten: een kind dat het laatste streepje boven of onder Taa zet, of niets kiest, en alles wat er gezegd wordt.
##   kiest = "onder"          "boven", "onder" of "" (het doet niets)
##   var alles := await _hoort(func() -> Array: return await _volgt_de_hints(14))      [stap, wat er klonk], in volgorde

##   al = "anti"              dat koos het de vorige keer al
##   las                      elk bord dat het las: [stap, woord]

var kiest := "boven"
var al := ""
var las: Array = []
var _alles: Array = []

func _begin(zaad: int) -> Hoofd:
	var h := await super(zaad)
	las = []
	if al != "": Staat.kies_jij(al)
	return h

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._wacht["soort"] in ["roep", "zelf"] and is_instance_valid(r.bord) and r.bord.woord == r._wacht["wat"] and (las.is_empty() or las[-1] != [r._stap, r.bord.woord]): las.append([r._stap, r.bord.woord])

func _schrijf(v: TekenVlak) -> void:
	if not is_het_streepje(v): return super(v)
	zet_streepje(self, v, kiest)

static func is_het_streepje(v: TekenVlak) -> bool: return v.get("_gezichten") is Array

## Boven of onder Taa, zoals een kind het doet; "" = het doet niets, en de proef spoelt die tellen door.
static func zet_streepje(p: Speelproef, v: TekenVlak, waar: String) -> void:
	var r: Regie = Hoofd.nu.regie
	if v._fase != "schrijft" or v._pen or not v._lijnen.is_empty() or r._spreekt != "": return
	if waar == "":
		r._van_jij()._stil += 1.0
		return
	var q: Vector2 = v._waar_het_teken_hoort()[1 if waar == "onder" else 0]
	var half := 11.0 * v._schaal
	p._pen_neer(v, q + Vector2(half, -2.0))
	for i in 9: p._pen_naar(v, q + Vector2(half - half * i * 0.25, -2.0 + i * 0.5))
	p._pen_op(v)

## Alles wat er klinkt terwijl het kind speelt, met de stap erbij.
func _hoort(speelt: Callable) -> Array:
	_alles = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		var stap: String = Hoofd.nu.regie._stap if is_instance_valid(Hoofd.nu) and is_instance_valid(Hoofd.nu.regie) else ""
		if _alles.is_empty() or _alles[-1] != [stap, zin]: _alles.append([stap, zin])
	Geluid.stem_klaar.connect(hoor)
	await speelt.call()
	Geluid.stem_klaar.disconnect(hoor)
	return _alles

func _hier(stap: String) -> Array: return _alles.filter(func(q: Array) -> bool: return q[0] == stap).map(func(q: Array) -> String: return q[1])

## Vijf kinderen die alles door elkaar doen, elk met eigen grillen.
func _vijf(vanaf: int) -> void:
	OS.low_processor_usage_mode_sleep_usec = 1500        # zonder scherm slaapt de motor er anders 6900 per beeld
	var weg := 0
	for z in range(vanaf, vanaf + 5):
		kiest = ["boven", "onder", ""][z % 3]
		await _zwerf(14, z)
		weg += weg_geweest
	OS.low_processor_usage_mode_sleep_usec = 6900
	waar(weg > 3, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
