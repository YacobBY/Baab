# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## Het kind geeft het pakje aan Rana of aan Nabil (aan de toren geeft het kind in de andere proeven). Het liep naar de lantaarn, en Nabil komt ook naar de tafel: als hij praat, staat er niemand voor hem, en
## niemand voor het bordje dat het kind schilderde.

const ZEGT := {"rana": "rana_dan_deel_ik_het", "nabil": "nabil_er_staat_cadeau"}

func _voor(wie: String, maat: Vector2i) -> void:
	var r := await _na("cadeau", maat)
	if await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r.wereld.vlakken().has("ding:wielamp5_" + wie), "de lantaarn van %s" % wie):
		await _uitgepraat()
		await _s(0.5)
		_tik_op("wielamp5_" + wie)
		if await _wacht(func() -> bool: return r._spreekt == ZEGT[wie], "%s praat" % wie):
			await _s(0.4)
			var q: Dictionary = r.kade["borden"]["pakje"]
			var hout := Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"])
			var d: Node2D = r.wereld.dier(wie)
			var kop := Rect2(d.vlak().position + d.vlak().size * Vector2(0.45 if wie == "nabil" else 0.25, 0.1), d.vlak().size * Vector2(0.5, 0.4))      # hij kijkt naar rechts, naar de tafel
			for id: String in ["speler", "maatje"]:
				var n: Node2D = r.wereld.dier(id)
				waar(not n.vlak().grow(-4.0).intersects(hout), "%s, %s: %s staat niet voor het bordje (%s)" % [maat, wie, id, n.vlak()])
				waar(n.z_index < d.z_index or not n.vlak().grow(-4.0).intersects(kop), "%s: %s staat niet voor %s (%s)" % [maat, id, wie, n.vlak()])
		await _wacht(func() -> bool: return "wie" in Staat.gegevens["gebleven"].get("af", []), "en verder")
		waar(Staat.heeft("belletje_" + wie), "%s heeft het belletje" % wie)
	await _eind()

func test_rana() -> void: for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]: await _voor("rana", maat)
func test_nabil() -> void: for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]: await _voor("nabil", maat)
