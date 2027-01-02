# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoorproef
## Zie hoorproef.gd: bij "Hoor je dat?" is er ook echt iets te horen.

func test_6() -> void: await _hoofdstuk(6)
func test_13() -> void: await _hoofdstuk(13)
func test_16() -> void: await _hoofdstuk(16)
func test_22() -> void: await _hoofdstuk(22)

## Komt er een zin bij die "Hoor je" vraagt, dan hoort hij in een van de twee lijsten.
func test_elke_hoor_je_zin_staat_erbij() -> void:
	var er: Array = STEM.duplicate()
	for nr: int in BIJ: er.append_array(BIJ[nr].keys())
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/zinnen.json"))["zinnen"]
	for id: String in alle:
		var t := str(alle[id]["tekst"])
		if ["Hoor je d", "Hoorde je d"].any(func(q: String) -> bool: return t.begins_with(q)): waar(id in er, "%s (%s) staat in BIJ of STEM" % [id, t])
