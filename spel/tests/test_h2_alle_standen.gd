# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Geen toeval maar alles: elke stand waar het hoofdstukje in kan komen, met alles wat het kind daar kan aantikken. Vanaf elke stand is het einde te halen.
func _begin(zaad: int) -> Hoofd:
	var h := await super(zaad)
	OS.low_processor_usage_mode_sleep_usec = 500             # zonder scherm slaapt de motor 7 ms per beeld, en hier hoeft er niets te rusten
	return h

func _eind(h: Hoofd) -> void:
	OS.low_processor_usage_mode_sleep_usec = 6900
	await super(h)

func test_vanaf_elke_stand_naar_het_eind() -> void:
	var naar := await _alle_standen(2)
	var stappen := 0
	for s: String in naar: stappen += naar[s].size()
	print("%d standen, %d stappen ertussen" % [naar.size(), stappen])
	waar(naar.size() >= 12, "%d standen" % naar.size())
