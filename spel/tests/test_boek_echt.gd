# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het boek en je boekje (nep/hoofdstuk11.gd) in echte tijd, tien keer zo snel, met een echte vinger: vliegen, omslaan, ritselen, vegen en wachten.

func _speelt(maat := Vector2i(360, 640)) -> void:
	Hoofd.boek = {11: "res://tests/nep/hoofdstuk11.gd"}
	await _in(11, {}, maat)

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}

func test_alles_achter_elkaar() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		_met_microfoon("goed")
		await _speelt(maat)
		waar(await _tot("klaar"), "van begin tot eind op %s" % maat)
		waar("boekje" in Staat.tas, "het boekje zit in de tas")
		for w: String in ["noer", "daar", "naar", "ranaa", "jad"]: waar(Staat.keer_gelezen(w) >= 2, "%s: %d keer" % [w, Staat.keer_gelezen(w)])
		waar(Staat.gegevens.get("handschrift", {}).has("waaw"), "en Waaw staat erin zoals het kind hem schreef")
		await _klaar()

## Ligt het grote boek open, dan kan een vinger nog bij de balk: het verhaal mag wachten op iets in je tas, en het pijltje terug doet het ook.
func test_bij_het_open_boek_kan_een_vinger_bij_de_tas() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(768, 1024)]:
		await _speelt(maat)
		var r: Regie = h.regie
		await _wacht(func() -> bool: return r._wacht["wat"] == "ezel" and r._vrij(), "%s: het verhaal wacht op het kind" % maat)
		r.boek_open("noer", {"van": "ezel"})
		await _wacht(r.boek().is_open, "%s: het boek ligt open" % maat)
		await _s(1.0)
		var raak: Array[String] = []
		r.paneel.getikt.connect(func(wat: String) -> void: raak.append(wat))
		_tik_op("tas:briefje")
		await _wacht(func() -> bool: return "tas:briefje" in raak, "%s: een tik op het briefje komt aan" % maat)
		waar(r.boek().is_open(), "%s: en het boek blijft open" % maat)
		await _klaar()
