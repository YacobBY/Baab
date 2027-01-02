# SPDX-License-Identifier: GPL-3.0-or-later
extends Kiesspel
## Een of de (de tweede deur): de stem zegt "al-baaboe", en het kind tikt op het bord waar dat op staat. Er liggen vier borden: twee woorden, elk als "een" (met de twee krullen) en als "de"
## (met Alif en Laam ervoor). Wie alleen naar het woord luistert weet het nog niet: je moet ook horen of er al- voor zit, en of het op -oen eindigt.

var _was := ""

func _opgave() -> Dictionary:
	var er := vormen()
	var kan: Array = er.keys().filter(func(g: String) -> bool: return er[g].has("een") and er[g].has("de"))
	if kan.size() < 2: return {}
	kan.shuffle()
	var kaarten: Array = []
	for g: String in kan.slice(0, 2): for regel: String in ["een", "de"]: kaarten.append({"woord": er[g][regel], "zegt": "ar/woord_" + str(er[g][regel]), "regel": regel})
	kaarten.shuffle()
	var doel_ := range(4).filter(func(i: int) -> bool: return kaarten[i]["woord"] != _was).pick_random() as int
	_was = kaarten[doel_]["woord"]
	return {"kaarten": kaarten, "doel": doel_, "hoor": kaarten[doel_]["zegt"], "na": kaarten[doel_]["zegt"], "oefent": "een_of_de"}

func _teken_boven(v: Rect2) -> void:
	if doel < 0: return
	var tekst := str(Woorden.woord(str(_kaarten[doel]["woord"]))["latijn"])
	var m := bordje_maat("", tekst)
	teken_bordje(self, Rect2(Vector2(v.get_center().x - m.x * 0.5, v.position.y + 10.0).round(), m), "", _t, false, tekst)

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_woordbord(v, str(d["woord"]), Color("8a5a33") if d["regel"] == "een" else Color("7a4a3a"), float(d["spring"]) > 0.0)
