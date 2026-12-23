# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Wat er gebeurt als het kind zomaar ergens op tikt.

func _tot(h: Hoofd, stap: String, soort: String) -> bool:
	for i in 3000:
		await beelden()
		if h.regie == null or not is_instance_valid(h.regie): continue
		var s: Dictionary = h.regie.stand()
		if s["stap"] == stap and s["wacht"]["soort"] == soort: return true
		match s["wacht"]["soort"]:
			"tik": h.regie.wereld.getikt.emit(s["wacht"]["wat"])
			"schrijf": if h.regie.vlak != null and is_instance_valid(h.regie.vlak): _schrijf(h.regie.vlak)
	fout("%s met %s komt niet" % [stap, soort])
	return false

func test_een_bootje_zegt_wie_het_is() -> void:
	var h := await hoofd()
	h.speel(1)
	if not await _tot(h, "paal", "tik"): return
	var r: Regie = h.regie
	while r.bezig(): await beelden()
	var gezegd: Array[String] = []
	Geluid.stem_klaar.connect(func(id: String) -> void: gezegd.append(id))
	for b in r.bootjes: waar(r._tik_eerst(b.zeil(), false), "de tik is voor het bootje")
	for i in 200: await beelden()
	gelijk(gezegd.filter(func(id: String) -> bool: return id.begins_with("ar/")), ["ar/naam_baa", "ar/klank_baa"], "Baa heeft zijn lichtje en zegt wie hij is; Alif slaapt nog")
	gelijk(r.stand()["wacht"], {"soort": "tik", "wat": "paal"}, "en het verhaal wacht nog op hetzelfde")
	waar(not r._tik_eerst(Vector2(100, 300), false), "op de kade is er niemand")
	r.stop()
	ruim_op()
