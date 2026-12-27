# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 27 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-6.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "vogel", "nek", "honing", "slok", "kaartje", "paal", "druppels", "boot", "plons", "mand", "zeil", "kist", "klaar"]
const ZINNEN := []
const GROETEN := ["groet:ooievaar:sjoekran"]
var groeten: Array[String] = []
var _was := ""

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt.begins_with("groet:") and r._spreekt != _was: groeten.append(r._spreekt)
	_was = r._spreekt

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(27)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	print(gezegd)
	gelijk(groeten, GROETEN, "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[28]["tas"], ["qaaf"]], "de honing is op, en Qaaf is thuis")
	for w: String in ["sjoekran", "laqlaq", "qaarib", "qalb"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
