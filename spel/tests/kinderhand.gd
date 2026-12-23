# SPDX-License-Identifier: GPL-3.0-or-later
class_name KinderHand
extends RefCounted
## Een nagemaakte kinderhand, om het oordeel van kern/schrijver.gd te meten: dezelfde letter, maar wiebelig, scheef, te groot, in stukjes, van de andere
## kant, of met links; en met puntjes die ernaast staan, uitgesmeerd zijn of een streepje werden. En wat niet goed is: een halve letter en gekrabbel. Alles in
## letterhonderdsten.
##   var h := KinderHand.new(zaad)
##   h.teken("baa_los")  h.half("baa_los")  h.krabbel()      -> Array[PackedVector2Array]
##   h.teken("baa_los", "stukjes")                           een ding tegelijk; zonder: van alles wat

const SOORTEN := ["wiebel", "scheef", "groot", "stukjes", "andersom", "links", "haast", "slordig", "streepje"]

var r := RandomNumberGenerator.new()
var soort := ""
var slof := 1.0                        ## hoe slordig: bij 2 is alles twee keer zo erg

func _init(zaad := 1) -> void:
	r.seed = zaad

func _kan(s: String, kans: float) -> bool:
	return r.randf() < 0.95 if soort == s else soort == "" and r.randf() < kans

func teken(letter: String, soort_ := "") -> Array[PackedVector2Array]:
	soort = soort_
	return hand(Schrijver.romp(letter), Schrijver.puntjes(letter))

## Een halve romp, met zijn puntjes al wel.
func half(letter: String) -> Array[PackedVector2Array]:
	soort = ""
	var l := Schrijver.romp(letter)
	return hand([_deel(l[0], 0.0, r.randf_range(0.3, 0.6))] if r.randf() < 0.5 else [_deel(l[0], r.randf_range(0.4, 0.7), 1.0)], Schrijver.puntjes(letter))

func krabbel() -> Array[PackedVector2Array]:
	var l := PackedVector2Array()
	var wat := r.randi() % 6
	var a := r.randf() * TAU
	match wat:
		0:                                                     # heen en weer
			var n := r.randi_range(6, 14)
			for i in n: l.append(Vector2(i * 100.0 / n, (-120.0 if i % 2 == 0 else 0.0) + r.randf_range(-25, 25)))
		1:                                                     # rondjes over elkaar
			var rondes := r.randf_range(2.6, 6.0)
			for i in 90: l.append(Vector2.from_angle(a + i / 90.0 * rondes * TAU) * (50.0 + 14.0 * sin(i * 0.31 + a)) + Vector2(i * 0.3, 0))
		2:                                                     # zomaar wat
			var p := Vector2.ZERO
			for i in r.randi_range(25, 60):
				a += r.randf_range(-1.3, 1.3)
				p = (p + Vector2.from_angle(a) * 22.0).clamp(Vector2(-60, -80), Vector2(60, 80))
				l.append(p)
		3:                                                     # een slakkenhuis
			for i in 80: l.append(Vector2.from_angle(a + i * 0.25) * (4.0 + i * 0.75))
		4:                                                     # inkleuren
			for i in 26: l.append(Vector2((i % 2) * 90.0 + r.randf_range(-9, 9), i * 5.5 + r.randf_range(-4, 4)))
		5:                                                     # losse krassen
			var uit: Array[PackedVector2Array] = []
			for i in r.randi_range(4, 8):
				var b := Vector2(r.randf_range(-60, 60), r.randf_range(-70, 70))
				uit.append(PackedVector2Array([b, b + Vector2.from_angle(r.randf() * TAU) * r.randf_range(40, 120)]))
			return uit
	return [Schrijver.verdeel(l, maxi(20, l.size() * 2))]

func _deel(l: PackedVector2Array, van: float, tot: float) -> PackedVector2Array:
	return Schrijver.verdeel(l, 60).slice(int(van * 59.0), int(tot * 59.0) + 1)

## Dezelfde streken en puntjes, maar door een kind.
func hand(lijnen: Array, puntjes := PackedVector2Array()) -> Array[PackedVector2Array]:
	var uit: Array[PackedVector2Array] = []
	var klein := slof * sqrt(Schrijver.kader(lijnen).size.length() / 180.0)      # een kleine letter staat groter in het vlak, dus daar trilt de hand minder
	var links := _kan("links", 0.12)
	var draai := deg_to_rad(r.randf_range(-7, 7)) * slof
	var schuin := r.randf_range(-0.08, 0.16) * slof
	if links: schuin = r.randf_range(-0.35, 0.0) * slof
	if _kan("scheef", 0.25):
		draai = deg_to_rad(r.randf_range(-16, 16)) * slof
		schuin = r.randf_range(-0.3, 0.4) * slof
	var rek := exp(r.randf_range(-0.16, 0.16) * slof)
	var groot := exp(r.randf_range(-0.2, 0.3))
	if _kan("groot", 0.2):
		groot = exp(r.randf_range(-0.9, 0.9))
		rek = exp(r.randf_range(-0.3, 0.3))
	var beeld := Transform2D(draai, Vector2.ZERO) * Transform2D(Vector2(groot * rek, 0), Vector2(-schuin * groot, groot / rek), Vector2(r.randf_range(-30, 30), r.randf_range(-30, 30)))
	var golf := r.randf_range(1.5, 5.0) * klein
	var tril := r.randf_range(0.2, 1.2) * klein
	if _kan("wiebel", 0.3):
		golf = r.randf_range(5.0, 9.0) * klein
		tril = r.randf_range(1.0, 2.4) * klein
	var los := r.randf_range(1.0, 5.0) * klein
	var haast := _kan("haast", 0.2)
	for l: PackedVector2Array in lijnen:
		var lang := Schrijver.lengte(l)
		var n := maxi(8, roundi(lang / r.randf_range(3.0, 9.0)))
		var f := Schrijver.verdeel(l, n)
		if haast: for i in 3: f = Schrijver.glad(f)            # hoeken worden rond
		var f1 := r.randf() * TAU
		var f2 := r.randf() * TAU
		var t1 := r.randf_range(0.012, 0.03)
		var t2 := r.randf_range(0.03, 0.06)
		var weg := _ruis(los)
		var pad := 0.0
		for i in f.size():
			if i > 0: pad += lang / (n - 1)
			f[i] += weg + Vector2(sin(pad * t1 * TAU * 0.5 + f1) + 0.4 * sin(pad * t2 * TAU * 0.5 + f2), cos(pad * t1 * TAU * 0.5 + f2) + 0.4 * sin(pad * t2 * TAU * 0.5 + f1)) * golf * 0.7 + _ruis(tril)
		# te vroeg gestopt of doorgeschoten
		var eind := lang * r.randf_range(-0.05, 0.05)
		if eind > 0.0 and f.size() > 3: f.append(f[-1] + (f[-1] - f[-3]).normalized() * eind)
		elif f.size() > 14 and r.randf() < 0.5: f = f.slice(0, f.size() - 1)
		if _kan("andersom", 0.12): f.reverse()
		if r.randf() < 0.05: uit.append(PackedVector2Array([beeld * (f[0] + _ruis(8.0 * klein))]))      # eerst even tikken op de plek waar je begint
		var stukken: Array[PackedVector2Array] = [f]
		if f.size() > 12 and _kan("stukjes", 0.12):
			var k := r.randi_range(4, f.size() - 5)
			stukken = [f.slice(0, k + r.randi_range(0, 2)), f.slice(k + r.randi_range(0, 1))]
		for s in stukken: uit.append(beeld * s)
	for s in _puntjes(puntjes, klein): uit.append(beeld * s)
	if _kan("andersom", 0.15): uit.shuffle()
	return uit

## De puntjes: een tik, een rondje, een veeg of een krasje, en nooit precies op hun plek. Twee naast elkaar worden soms een streepje.
func _puntjes(p: PackedVector2Array, klein: float) -> Array[PackedVector2Array]:
	var uit: Array[PackedVector2Array] = []
	var ernaast := _ruis((12.0 if _kan("slordig", 0.25) else 5.0) * klein)
	if p.size() > 1:                                           # dichter bij elkaar, maar zo dat je ze los ziet
		var m := (p[0] + p[1]) * 0.5
		var dicht := r.randf_range(0.55, 1.1)
		for i in p.size(): p[i] = m + (p[i] - m) * dicht
		if _kan("streepje", 0.2):
			var half := Vector2(r.randf_range(15.0, 25.0), r.randf_range(-4.0, 4.0))
			uit.append(PackedVector2Array([m + ernaast + half, m + ernaast + _ruis(1.5), m + ernaast - half]))
			p = p.slice(2)
	for q in p:
		q += ernaast + _ruis(2.0 * klein)
		var s := PackedVector2Array([q])
		var hoe := r.randi() % 4
		var dik := r.randf_range(3.0, 8.0) * klein
		var kant := Vector2.from_angle(r.randf() * TAU)
		if hoe == 1: for i in 6: s.append(q + Vector2.from_angle(i * 1.3) * dik)
		elif hoe == 2: for i in 5: s.append(q + kant * i * dik * 0.4)
		elif hoe == 3: for i in 8: s.append(q + _ruis(dik * 0.4))
		uit.append(s)
		if r.randf() < 0.06: uit.append(PackedVector2Array([q + _ruis(2.0 * klein)]))      # nog eens op dezelfde plek
	return uit

func _ruis(s: float) -> Vector2:
	return Vector2(r.randfn(0.0, s), r.randfn(0.0, s))
