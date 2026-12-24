# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 1: heeft het kind de pet van Nabil, dan ligt hij niet meer op de kruk, hoe vaak het daar ook nog op tikt.

func _ligt_er() -> bool: return h.regie.wereld.ding("pet")["s"].visible

func test_de_pet_gaat_mee() -> void:
	await _vanaf("baa")
	if await _tot("paal", "tik"):
		waar(_ligt_er(), "eerst ligt hij op de kruk")
		_konijn_bij("kruk")
		_tik_op("kruk")
		await _wacht(func() -> bool: return "pet" in Staat.tas, "de pet in de tas")
		await _s(1.5)
		waar(not _ligt_er(), "en dan niet meer")
		for i in 2:
			_tik_op("kruk")
			await _s(2.5)
			waar(not _ligt_er(), "ook niet na nog een tik")
		gelijk(Staat.tas, ["verf", "pet"], "hij zit in de tas, een keer")
	await _eind()

func test_wie_hem_al_heeft() -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true})
	Staat.gegevens.merge({"thuis": ["baa"], "tas": ["verf", "pet"], "gebleven": {"hoofdstuk": 1, "tot": "baa"}}, true)
	h.speel(1)
	if await _tot("paal", "tik"):
		waar(not _ligt_er(), "wie terugkomt met de pet ziet een lege kruk")
		_tik_op("kruk")
		await _s(2.5)
		waar(not _ligt_er(), "ook na een tik")
	await _eind()
