# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Speelt hoofdstukje 1 van begin tot eind, zonder wachten: het kind tikt waar het verhaal om vraagt en schrijft wat er moet staan.

func _speel(h: Hoofd) -> Array:
	var stil := 0
	var vorig := ""
	for i in 6000:
		await beelden()
		var r := h.regie
		if h.naam == "kijkje" and h.scherm.stand()["kijkje"]["klaar"]: return r.stappen
		if r == null or not is_instance_valid(r): continue
		var s := r.stand()
		if s["stap"] != vorig:
			vorig = s["stap"]
			stil = 0
		stil += 1
		if stil > 900:
			fout("blijft hangen bij %s, wacht op %s" % [s["stap"], s["wacht"]])
			return r.stappen
		match s["wacht"]["soort"]:
			"tik": r.wereld.getikt.emit(s["wacht"]["wat"])
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	fout("niet uitgespeeld: %s" % [h.regie.stappen])
	return h.regie.stappen

## Trekt de streken die er moeten staan.
func _schrijf(v: TekenVlak) -> void:
	if v._fase != "schrijft" or not v._lijnen.is_empty(): return
	var nr := -1
	for i in v._punt.size():
		if v._streek[i] != nr:
			if nr >= 0: v._op()
			nr = v._streek[i]
			v._neer(v._punt[i], 0)
		else: v._sleep(v._punt[i])
	if nr >= 0: v._op()

func test_zonder_microfoon() -> void:
	var h := await hoofd()
	h.speel(1)
	var stappen := await _speel(h)
	for s: String in ["film_nacht", "opening", "sloep", "baa_gieten", "bootje_baa", "paal", "alif_gieten", "bootje_alif", "bord", "bord_schrijven", "bord_lezen", "poort"]: waar(s in stappen, "stap " + s)
	waar(Staat.is_thuis("baa") and Staat.is_thuis("alif"), "beide letters thuis")
	waar(Staat.heeft("verf") and Staat.heeft("thee"), "verf en thee in de tas")
	waar(1 in Staat.gegevens["klaar"], "hoofdstukje 1 is af")
	ruim_op()
