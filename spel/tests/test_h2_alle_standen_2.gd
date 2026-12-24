# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Alle standen, voor een kind dat meteen door de poort liep: zonder de bootjes, en dus zonder bananen. Het kan ze later nog roepen, of niet. Vanaf elke stand is het einde te halen.
const BOOTJES := ["riep_baa", "roep_1", "boot_baa", "riep_alif", "roep_2", "boot_alif"]

## Het begint waar Nabil zijn verhaal al deed: daarvoor roept Stip bij de kade nog vanzelf om de bootjes, en is het alsnog het gewone verhaal.
func _begin(zaad: int) -> Hoofd:
	var h := await super(zaad)
	OS.low_processor_usage_mode_sleep_usec = 500
	Staat.gegevens["gebleven"] = H2Kind.stand("raam", [], BOOTJES)
	return h

func _eind(h: Hoofd) -> void:
	OS.low_processor_usage_mode_sleep_usec = 6900
	await super(h)

func test_zonder_de_bootjes() -> void:
	var naar := await _alle_standen(2)
	print("%d standen" % naar.size())
	for wat: String in ["riep_baa", "riep_alif", "bananen"]: waar(naar.keys().any(func(s: String) -> bool: return wat in s), "ook de bootjes komen nog: %s" % wat)
	waar(naar.keys().any(func(s: String) -> bool: return "deur" in s and not "riep_" in s), "en zonder bootjes kan het ook")
