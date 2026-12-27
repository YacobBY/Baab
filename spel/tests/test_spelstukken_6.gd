# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Kleine spelstukken van verhaal 6 die over horen gaan: heen en weer tussen twee klanken bij Stips snuit, kiezen op het gehoor bij een gat, en Faa waar Qaaf hoort.

func _in(nr: int, maat := Vector2i(360, 640)) -> Regie:
	var r := await _tuin(maat, nr)
	Staat.gegevens["thuis"] = Staat.BEGIN[nr]["thuis"].duplicate()
	r.paneel.leg()
	return r

## Wie niets doet hoort k en q toch een keer om en om, en het eindigt bij Qaaf. Wie op het kaartje tikt hoort wat het zelf koos.
func test_heen_en_weer() -> void:
	var r := await _in(28)
	await _kind(r, r.snuit.bind("keel_qaaf", {"meteen": true, "klank": "klank_qaaf", "naast": "keel_kaaf"}))
	var s := r.groot as Snuit
	_gezegd.clear()
	await _kind(r, s.heen_en_weer)
	gelijk([_gezegd, s.wat], [["klank_kaaf", "klank_qaaf"], "keel_qaaf"], "vanzelf om en om, en Qaaf blijft staan")
	_gezegd.clear()
	var af := [false]
	var loop := func() -> void:
		await s.heen_en_weer()
		af[0] = true
	loop.call()
	var e := InputEventScreenTouch.new()
	e.pressed = true
	e.position = s.kaartje().get_center()
	s._gui_input(e)
	await _tot(func() -> bool: return not s._bezig, "Kaaf")
	gelijk(s.wat, "keel_kaaf", "een tik op het kaartje, en nu doet ze Kaaf")
	await _tot(func() -> bool: return af[0], "het verhaal gaat verder")
	gelijk(s.wat, "keel_qaaf", "en het eindigt weer bij Qaaf")
	r.snuit_weg()
	await _weg()

## Hart of hond. Het kind tikt op Kaaf, en dan zijn de pijlen van Kaaf; zo ook bij Qaaf. Schrijft het meteen, zonder te tikken, dan is dat ook goed.
func test_kiezen_op_het_gehoor() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		for wil: String in ["kaaf", "qaaf"]:
			var r := await _in(28, maat)
			var tikte := [0]
			var af: Variant = await _kind(r, r.vul_het_gat.bind("qalb", 0, {"ook": {"kaaf": "kalb"}, "hulp": "hoofd", "zinnen": ["kaaf_of_qaaf"], "kiest": ["schrijf_wie_je_wilt"]}), func(r_: Regie, v: TekenVlak) -> bool:
				for l: String in ["qaaf" if wil == "kaaf" else "kaaf", wil].slice(tikte[0], tikte[0] + 1):
					var k: Control = r_._boven.get_node_or_null("kies_" + l)
					if k == null: return true
					var past := Rect2(Vector2.ZERO, r_.wereld.size).encloses(k.get_global_rect()) and minf(k.size.x, k.size.y) >= 44.0
					if not past: fout("%s: de knop van %s is te klein of niet in beeld: %s" % [maat, l, k.get_global_rect()])
					k.emit_signal("getikt")
					tikte[0] += 1
					if Schrijver.letter(v.teken) != l: fout("de pijlen zijn nog niet van %s: %s" % [l, v.teken])
					return true
				return false)
			gelijk([af, r.bord.woord, r.bord.stand()["standen"]], [wil, "kalb" if wil == "kaaf" else "qalb", ["goud", "goud", "goud"]], "%s: het kind schreef %s" % [maat, wil])
			await _weg()

## Een lichtje te weinig, en er staat Faa. Dat zegt Stip er meteen bij.
func test_faa_waar_qaaf_hoort() -> void:
	var r := await _in(28)
	r._zet_wacht("schrijf", "qaaf")
	await r._andere("bekend", "faa")
	waar(r.praten != null and r._laatste == "faa_maar_qaaf_heeft_er_twee", "Hoi Faa! Maar Qaaf heeft er twee: %s" % r._laatste)
	r._zet_wacht("")
	await _weg()

## Het naambordje hangt ook bij wie los op de plek staat, en niet over zijn kop heen.
func test_een_naambordje_bij_een_dier() -> void:
	var r := await _in(28)
	r.naambord.dier(r.reis.plek + "/maatje", "qamar", "")
	waar(not r.naambord.tik_op(r.reis.plek + "/maatje"), "bij de eerste tik doet het hoofdstukje iets")
	waar(r.naambord._staat_er(r.reis.plek + "/maatje") and not r.naambord._staat_er("steiger/maatje"), "het dier staat hier, en niet ergens anders")
	await _weg()
