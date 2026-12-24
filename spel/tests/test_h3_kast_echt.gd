# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 3: er zit iemand in de verfkast. Ze giechelt en kijkt door een kier tot het kind haar vindt. Een tik op de mand is ook goed, en wie niets doet ziet haar vanzelf komen.

const AF := ["binnen", "wand", "eerst_thee"]
const WIE := {"baba": {"plek": "werkplaats", "staplek": "baba"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}

func _bij_de_kast() -> Regie:
	await _in(3, {"af": AF, "plek": "werkplaats", "dieren": WIE})
	var r: Regie = h.regie
	await _wacht(func() -> bool: return r.wachten.wacht_nu and not zinnen.is_empty() and not r.bezig() and r._tussendoor.is_empty(), "het verhaal wacht")
	return r

func test_wie_giechelt_daar() -> void:
	var giechel := [0]
	var hoor := func(naam: String, _db: float) -> void: giechel[0] += int(naam.begins_with("giechel"))      # er zijn er twee
	Geluid.begint.connect(hoor)
	for op: String in ["verfkast", "mand"]:
		var r := await _bij_de_kast()
		gelijk(zinnen[0], "baba_rana_waar", "wie terugkomt hoort Baba weer vragen waar ze is")
		giechel[0] = 0
		var gezien := {}
		var tot := tijd + 9.0
		while tijd < tot:
			await _beeld()
			gezien[str(r.wereld.ding("verfkast")["naam"])] = true
		waar(giechel[0] >= 2 and gezien.has("verfkast#kier") and gezien.has("verfkast#dicht"), "ze giechelt, en kijkt door een kier: %d keer, %s" % [giechel[0], gezien.keys()])
		gelijk(r.wereld.dier("rana"), null, "maar ze is er nog niet")
		_tik_op(op)
		await _wacht(func() -> bool: return r.wereld.dier("rana") != null, "een tik op de %s: daar is ze" % op)
		giechel[0] = 0
		await _wacht(func() -> bool: return r.is_af("rana"), "en ze gaat naar boven")
		gelijk([giechel[0], str(r.wereld.ding("verfkast")["naam"])], [0, "verfkast#leeg"], "in de kast zit niemand meer")
		await _eind()
	Geluid.begint.disconnect(hoor)

func test_wie_niets_doet() -> void:
	var r := await _bij_de_kast()
	zinnen.clear()
	if await _wacht(func() -> bool: return r.wereld.dier("rana") != null, "ze komt vanzelf"): gelijk(zinnen.slice(0, 3), ["hint_achterin", "hint_bij_de_trap", "baba_rana_waar"], "eerst zegt Stip waar, en dan wijst ze de kast aan")
	await _eind()
