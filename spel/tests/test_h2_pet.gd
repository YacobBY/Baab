# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De pet op de kruk, in echte tijd: het kind tikt erop, hij hupt en vliegt naar de tas, en dan ligt hij er niet meer. Ook niet als het kind nog eens op de kruk tikt, of straks
## terugkomt. En door de poort lopen op het moment dat hij vliegt kan geen kwaad.
func _ligt_er(r: Regie) -> bool: return r.wereld.ding("pet")["s"].visible

func _tik_en_kijk(r: Regie, wat: String) -> void:
	_tik_op("kruk")
	for i in 12:
		await _s(0.3)
		if _ligt_er(r): return fout("de pet ligt weer op de kruk: " + wat)

func test_hij_ligt_er_maar_een_keer() -> void:
	for stuk: String in ["nabil", "pet"]:                      # uit zichzelf gepakt, en omdat Nabil erom vroeg
		await _in(2, H2Kind.stand(stuk).merged({"plek": "kade"}, true))
		var r: Regie = h.regie
		await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and r._tussendoor.is_empty(), "het verhaal wacht")
		waar(_ligt_er(r), "eerst ligt hij er")
		_tik_op("kruk")
		if await _wacht(func() -> bool: return Staat.heeft("pet"), "hij zit in de tas"):
			await _wacht(func() -> bool: return "he_zijn_pet" in zinnen, "Stip ziet hem ook")
			await _tik_en_kijk(r, "nog eens tikken, bij " + stuk)
			_tik_op("uitgang:plein")
			await _wacht(func() -> bool: return r.reis.plek == "plein" and not h._wisselt, "het plein")
			await _s(1.5)
			_tik_op("uitgang:kade")
			await _wacht(func() -> bool: return r.reis.plek == "kade" and not h._wisselt, "weer terug")
			waar(not _ligt_er(r), "bij het terugkomen is de kruk leeg")
			await _tik_en_kijk(r, "na het terugkomen, bij " + stuk)
		await _eind()

## Tikt het kind op de kruk en loopt het meteen door, dan is het al op het plein als Stip de pet ziet. Dan blijft hij liggen: daar is geen kruk, en in de browser stond het beeld dan stil.
func test_wie_al_wegliep_pakt_hem_niet() -> void:
	await _in(2, H2Kind.stand("nabil").merged({"plek": "kade"}, true))
	var r: Regie = h.regie
	await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and r._tussendoor.is_empty(), "het verhaal wacht")
	var kruk: Callable = r.grapjes["kruk"]                      # wat een tik op de kruk doet
	_tik_op("uitgang:plein")
	await _wacht(func() -> bool: return r.reis.plek == "plein" and not h._wisselt, "het plein")
	var klaar := [false]
	(func() -> void:
		await kruk.call()
		klaar[0] = true).call()
	await _wacht(func() -> bool: return klaar[0], "en dan pas ziet Stip de pet")
	waar(not Staat.heeft("pet"), "die ligt nog op de kruk")
	_tik_op("uitgang:kade")
	await _wacht(func() -> bool: return r.reis.plek == "kade" and not h._wisselt, "weer terug")
	waar(_ligt_er(r), "en daar is hij straks nog te vinden")
	await _eind()
