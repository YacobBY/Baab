# SPDX-License-Identifier: GPL-3.0-or-later
extends H15proef
## Mag het kind roepen of lezen, dan staat er in de ballon niets meer over het schrijven van net daarvoor.

## Het koos zijn trap al, en nu leest het "jamien": dan zegt Stip "Nu jij", en niet meer "Kies een trap".
func test_na_het_kiezen() -> void:
	_met_microfoon("stil")
	var r := await _na("")
	if await _tot("wijzer_lezen", "roep"): gelijk(r.paneel.tekst(), Zinnen.tekst("nu_jij"), "bij het lezen van jamien")
	await _eind()

## Eerst de kar, en het kind denkt na: «En zijn krul?» Staat de krul er, dan is die vraag weg voor het Kaaf roept.
func test_zijn_krul_staat_er() -> void:
	_met_microfoon("stil")
	var r := await _na("halverwege")
	if await _tot("lucht_kaaf", "schrijf") and await _uitgepraat():
		var v := r.vlak
		var streken := Schrijver.romp("kaaf_los")
		var kader := Schrijver.kader(streken)
		var maat := minf(v.binnen.size.x / kader.size.x, v.binnen.size.y / kader.size.y) * 0.7      # groot: het is in de lucht
		var zet := Transform2D(0.0, Vector2(maat, maat), 0.0, v.binnen.get_center() - kader.get_center() * maat)
		for nr in streken.size():
			_pen_neer(v, zet * streken[nr][0])
			for p in streken[nr]: _pen_naar(v, zet * p)
			_pen_op(v)
			if nr == 0:
				await _wacht(func() -> bool: return r.paneel.tekst() == Zinnen.tekst("en_zijn_krul"), "Stip vraagt naar zijn krul")
		await _wacht(func() -> bool: return r._wacht["soort"] == "roep", "het kind mag hem roepen")
		waar(r.paneel.tekst() != Zinnen.tekst("en_zijn_krul"), "die vraag is weg: '%s'" % r.paneel.tekst())
	await _eind()
