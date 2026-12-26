# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## Yasmin, de eend: na Jaa woont ze in haar plas, ook bij een kind dat hier al was toen er nog geen eend was. Een tik geeft "kwak" en haar naam.

func test_ook_bij_een_kind_dat_al_verder_was() -> void:
	if _bewaard.is_empty(): await _speel_voor()
	for q: Array in [["wekken", "yasmin#jojos"], ["hand", ""], ["jaa", "yasmin#zwemt"], ["wijzer", "yasmin#zwemt"]]:
		var was: Dictionary = _bewaard[q[0]].duplicate(true)
		for k: String in ["tuinhuis/plas", "tuinhuis/yasmin"]: _bewaard[q[0]]["gebleven"].get("beelden", {}).erase(k)      # zo is het bewaard in een spel van voor de eend
		var r := await _na(q[0])
		_bewaard[q[0]] = was
		gelijk(r.wereld.ding("plas")["naam"], "plas#0", "na %s: de plas is er" % q[0])
		var y: Dictionary = r.wereld.ding("yasmin")
		if q[1] == "": waar(y.get("weg", false), "na %s: ze is nu even de letter" % q[0])
		else: waar(not y.get("weg", false) and str(y["naam"]).begins_with(q[1]), "na %s: daar zwemt ze (%s)" % [q[0], y["naam"]])
		await _eind()

func test_een_tik() -> void:
	var gehoord: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: gehoord.append(naam)
	Geluid.begint.connect(hoor)
	var r := await _na("wijzer")
	await _wacht(func() -> bool: return r._wacht["wat"] == "dier:yara" and r.wereld._zoom.z == 1.0, "het verhaal wacht op Yara, en het beeld is weer gewoon")
	await _uitgepraat()
	await _s(0.8)
	gehoord.clear()
	zinnen.clear()
	_tik_op("yasmin")
	await _wacht(func() -> bool: return "yasmin_naam" in zinnen, "Stip zegt haar naam")
	waar(gehoord.any(func(g: String) -> bool: return g.begins_with("eend_kwak")), "en zij zegt kwak: %s" % [gehoord])
	waar(r._wacht["wat"] == "dier:yara", "en het verhaal wacht nog gewoon")
	Geluid.begint.disconnect(hoor)
	await _eind()

## 's Nachts slaapt ze op het gras, en een tik maakt haar niet wakker.
func test_ze_slaapt_in_hoofdstukje_10() -> void:
	await _in(10)
	var r: Regie = h.regie
	gelijk([r.wereld.ding("yasmin")["naam"], r.wereld.ding("plas")["naam"]], ["yasmin#slaapt", "plas#0"], "ze slaapt")
	waar(r.wereld.ding_px("yasmin").distance_to(r.wereld.ding_px("plas")) > 60.0, "naast het bankje, en niet in het water")
	await _eind()
