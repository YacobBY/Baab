# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De hokjes onder een woord: daar leest een kind de stukjes. Ze blijven dus los van elkaar te zien, ook als het hele woord oplicht en ze allemaal groeien.

const MATEN := [Vector2(344, 190), Vector2(344, 221), Vector2(344, 259), Vector2(460, 248), Vector2(460, 280)]
const LOS := 4.0                       ## kunstpixels hout ertussen, minstens

func _elk_bord(f: Callable) -> void:
	for id: String in Woorden.bron()["woorden"]:
		if not Woorden.woord(id)["leesbaar"]: continue
		for maat: Vector2 in MATEN:
			var b := Bord.new()
			boom().root.add_child(b)
			b.size = maat
			b.zet(id, Woorden.woord(id)["letters"].map(func(_l: Dictionary) -> String: return "goud"))
			f.call(b, "%s op %s" % [id, maat])
			b.free()

func test_ze_groeien_niet_aan_elkaar() -> void:
	var paren := [0]
	_elk_bord(func(b: Bord, wat: String) -> void:
		for sterkte: float in [0.5, 1.0]: for aan: float in [0.0, 0.5, 1.0]:
			for k in b._vakken.size():
				var hier := b.hokje_vlak(k, sterkte, aan)
				waar(Rect2(Vector2.ZERO, b.size / PixelVak.PX).encloses(hier), "%s: hokje %d staat op het bord: %s" % [wat, k, hier])
				if k == 0 or b._van_welk(b._w["hokjes"][k]["letters"][0]) != b._van_welk(b._w["hokjes"][k - 1]["letters"][0]): continue      # van twee woorden hangen de hokjes er om de beurt
				paren[0] += 1
				var buur := b.hokje_vlak(k - 1, sterkte, aan)
				waar(buur.position.x - hier.end.x >= LOS, "%s: tussen hokje %d en %d is hout te zien, ook als ze oplichten (%.1f, %.1f): %s, %s" % [wat, k - 1, k, sterkte, aan, hier, buur]))
	waar(paren[0] > 50, "er is echt iets nagekeken: %d" % paren[0])

func test_oplichten_zie_je() -> void:
	_elk_bord(func(b: Bord, wat: String) -> void:
		for k in b._vakken.size():
			var stil := b.hokje_vlak(k, 1.0, 0.0)
			var vol := b.hokje_vlak(k, 1.0, 1.0)
			waar(vol.size.y >= stil.size.y + 4.0 and vol.size.x >= stil.size.x, "%s: hokje %d wordt groter: %s, %s" % [wat, k, stil, vol])
			var h: Dictionary = b._w["hokjes"][k]
			waar(Bord._breed(h["tekst"], b._vakken[k].size.y, h["dik"]) * 1.16 <= vol.size.x - 5.0, "%s: '%s' past er dan nog in" % [wat, h["tekst"]]))
