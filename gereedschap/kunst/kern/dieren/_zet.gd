# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Draait, verschuift of vergroot wat een rond dier (kern/dier_rond.gd) al verzameld heeft: vormen, vlekken en punten samen.
##   Zet.om(self, Transform3D(Basis(Vector3.UP, -0.3), Vector3.ZERO))      het hele dier een beetje naar de kijker
##   var m := Zet.merk(self); _oren(); Zet.om(self, Transform3D.IDENTITY, 1.2, m, Vector3(8, 18, 0))      alleen wat er sinds `merk` bij kwam, 1,2 keer zo groot rond dat punt

static func merk(d: Object) -> Array: return [d._vorm.size(), d._vlek.size(), d._punt.keys()]

## Eerst `maat` keer zo groot rond `midden`, dan `t` (draaien en schuiven).
static func om(d: Object, t: Transform3D, maat := 1.0, sinds: Array = [0, 0, []], midden := Vector3.ZERO) -> void:
	var naar := func(q: Vector3) -> Vector3: return t * (midden + (q - midden) * maat)
	var stelsel := func(inv: Transform3D) -> Transform3D:
		var x := inv.affine_inverse()
		return (t * Transform3D(x.basis, midden + (x.origin - midden) * maat)).affine_inverse()
	for i in range(sinds[0], d._vorm.size()):
		var w: Dictionary = d._vorm[i]
		w["m"] = naar.call(w["m"])
		for k: String in ["straal", "vloei", "r", "ra", "rb", "h", "ro", "rond"]: if w.has(k): w[k] *= maat
		if w.has("inv"): w["inv"] = stelsel.call(w["inv"])
		elif w.has("bus"): w["bus"] = stelsel.call(w["bus"])
		elif w.has("doos"): w["doos"] = stelsel.call(w["doos"])
		else:
			w["a"] = naar.call(w["a"])
			w["b"] = naar.call(w["b"])
	for i in range(sinds[1], d._vlek.size()): d._vlek[i] = [stelsel.call(d._vlek[i][0]), d._vlek[i][1] * maat, d._vlek[i][2], d._vlek[i][3]]
	for n: String in d._punt: if not n in sinds[2]: d._punt[n] = naar.call(d._punt[n])

## Er is alleen een staart of een slurf te zien: de kop die dier_rond.gd verwacht ligt dan diep onder de vloer.
static func zonder_kop(d: Object) -> void:
	d._T = Transform3D.IDENTITY
	d._bol(Vector3(0, -60, 0), Vector3.ONE * 0.1, d.C["b"], "kop")
	for n: String in ["oog", "oog_ver", "neus", "bek", "wang", "rug"]: if not d._punt.has(n): d._wijs(n, Vector3(0, -60, 0))
