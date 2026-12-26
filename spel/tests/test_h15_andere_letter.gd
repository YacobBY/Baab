# SPDX-License-Identifier: GPL-3.0-or-later
extends H15proef
## Het kind schrijft iets anders dan Stip vraagt ("Als het anders loopt" in VERHAAL-3.md, hoofdstukje 5).

## In de lucht zijn de andere drie ook goed: die letter komt thuis, en daarna vraagt Stip gewoon weer om Kaaf.
func test_achterstevoren() -> void:
	var r := await _na("halverwege")
	for l: String in ["sien", "miem", "laam", "kaaf"]:
		if not await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "Stip vraagt een letter"): break
		await _uitgepraat()
		gelijk([r._wacht["wat"], zinnen.filter(func(z: String) -> bool: return z in ["eerst_kaaf", "nu_laam", "nu_miem", "en_sien"])], ["kaaf", ["eerst_kaaf"]], "ze vraagt nog steeds om Kaaf")
		zinnen.clear()
		_schrijf_zelf(r.vlak, l)
		await _wacht(func() -> bool: return r.is_af("lucht_" + l), "%s komt thuis" % l)
	await _wacht(func() -> bool: return "twaalf_bootjes_binnen" in zinnen, "twaalf bootjes binnen")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker).size(), 4, "de vier van nu met hun letter op het zeil")
	await _eind()

## Een letter van verhaal 1 of 2 is al thuis: hij komt even kijken, en Stip vraagt de hare nog eens.
func test_een_letter_die_al_thuis_is() -> void:
	for q: Array in [["halverwege", "waaw", "eerst_kaaf"], ["lucht_kaaf", "noen", "nu_laam"], ["lucht_kaaf", "daal", "nu_laam"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "Stip vraagt een letter") and await _uitgepraat():
			zinnen.clear()
			var af: Array = r.reis.klaar.duplicate()
			_schrijf_zelf(r.vlak, q[1])
			await _wacht(func() -> bool: return q[2] in zinnen, "%s: Stip vraagt het nog eens" % q[1])
			waar("hoi_%s_kijken" % q[1] in zinnen, "hoi: %s" % [zinnen])
			gelijk(r.reis.klaar, af, "%s: en er is nog niets veranderd" % q[1])
		await _eind()

## Op de wijzer passen alleen Miem en Sien. Een andere komt kijken, en Stip zegt waar het bord op wacht. Er staat dan nog steeds alleen Jaa, en een gat.
func test_een_andere_letter_op_de_wijzer() -> void:
	for q: Array in [["alif", "eind"], ["daal", "los"]]:
		var l: String = q[0]
		var r := await _na("")
		if await _tot("kies", "schrijf") and await _uitgepraat():
			zinnen.clear()
			_schrijf_in_het_gat(r.vlak, l, q[1])
			await _wacht(func() -> bool: return "bord_wacht_op_miem_of_sien" in zinnen, "%s: dit bord wacht op Miem of Sien" % l)
			gelijk([r.is_af("rechts"), r.is_af("links"), r.bord.stand()["standen"].slice(1)], [false, false, ["weg", "weg", "weg"]], "%s: er is niets veranderd" % l)
		await _eind()

## Miem en Sien los, zoals het kind ze leerde: dat is ook goed. Hij maakt zich smal, en springt in het gat. En in hetzelfde beeld staat de rest van zijn woord erbij: nooit even alleen Jaa en Sien.
func test_los_is_ook_goed() -> void:
	for kant: String in KANTEN:
		var r := await _na("", kant)
		if await _tot("kies", "schrijf") and await _uitgepraat():
			_schrijf_in_het_gat(r.vlak, KANTEN[kant], "los")
			var half := []
			await _wacht(func() -> bool:
				for b: Variant in [r.bord, r.vlak.bord if is_instance_valid(r.vlak) else null]:
					if not is_instance_valid(b): continue
					var s: Array = range(b.schrift().letters.size()).map(func(i: int) -> bool: return b.letter_stand(i) in ["goud", "kaal"])
					if s[1] and not s[2]: half.append(b.woord)
				return r.is_af(kant), "%s: los is ook goed" % kant)
			gelijk(half, [], "%s: er staat nooit een half woord" % kant)
			await _wacht(func() -> bool: return r._stap == "wijzer_lezen", "en dan leest het kind")
			gelijk(r.bord.woord, {"rechts": "jamien", "links": "jasaar"}[kant], "%s: zijn eigen woord" % kant)
		await _eind()
