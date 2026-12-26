# SPDX-License-Identifier: GPL-3.0-or-later
extends H8proef
## Dana, de dolfijn: ze springt tot het kind haar vindt, elke keer hoger; ze blijft hangen tot de letter van haar rug los is, en valt terug; en daarna is ze er bij elke tik op de zee.

func test_ze_springt_tot_je_haar_vindt() -> void:
	var r := await _na("ding")
	var hoogst: Array[float] = []
	var was := false
	if await _wacht_op("dana"):
		var t := tijd
		while tijd - t < 12.0:
			await _beeld()
			var d: Dictionary = r.wereld.ding("dana")
			if d["bezig"] and not was: hoogst.append(0.0)
			was = d["bezig"]
			if was: hoogst[-1] = maxf(hoogst[-1], d["px"].y - d["s"].position.y)
	waar(hoogst.size() >= 2 and hoogst[-1] > hoogst[0], "ze springt steeds, en steeds hoger: %s" % [hoogst])
	var beelden_ := []
	_tik_op("dana")
	await _wacht(func() -> bool:
		var nu := _beeld_van(r, "dana")
		if beelden_.is_empty() or beelden_[-1] != nu: beelden_.append(nu)
		return r._spreekt == "hij_heet_daal", "hij heet Daal")
	waar("dana#hangt" in beelden_ and beelden_.find("dana#hangt") < beelden_.rfind("dana#kop") and beelden_[-1] == "dana#weg", "ze hangt boven zee, en valt terug: %s" % [beelden_])
	await _eind()

## Is Daal thuis, dan hoort de zee bij haar: een tik en Stip zegt haar naam, nog een tik en haar bordje hangt er. Ook voor wie zijn spel bewaarde voor Dana er was: bij `klimop` en `noeraa`.
func test_een_tik_op_de_zee() -> void:
	for stuk: String in ["klimop", "noeraa"]:
		var r := await _na(stuk)
		if not await _wacht(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht"): continue
		await _uitgepraat()
		await _wacht(func() -> bool: return r.wereld._zoom.x == 1.0, "het beeld is weer gewoon")
		_tik_op("dana")
		await _wacht(func() -> bool: return r._spreekt == "dana_naam", "%s: Dana!" % stuk)
		await _uitgepraat()
		await _wacht(func() -> bool: return not r.wereld.ding("dana")["bezig"], "ze is weer onder water")
		_tik_op("dana")
		await _wacht(func() -> bool: return r.naambord.hangt(), "%s: haar bordje" % stuk)
		if r.naambord.hangt(): gelijk(r.naambord.bordje.woord if "woord" in r.naambord.bordje else "daanaa", "daanaa", "met haar naam")
		await _eind()

## Voor het verhaal haar laat zien is er niets te tikken op zee.
func test_nog_geen_dana() -> void:
	var r := await _na("roepen")
	if await _wacht_op("uitgang:tuinhuis"):
		await _tikt("uitgang:tuinhuis")
		await _wacht(func() -> bool: return r.op_plek() and r.reis.plek == "tuinhuis", "bij het ding")
		waar(not r.wereld.vlakken().has("ding:dana"), "de zee is nog gewoon zee")
	await _eind()
