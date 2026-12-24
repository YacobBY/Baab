# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kijkgat
extends Control
## Iemand komt ergens achter of onder vandaan: Nabil achter het muurtje van het dak, Baba uit het trapgat, Rana's oren boven het laken. Wat hierin hangt zie je alleen boven de rand.
##   var g := Kijkgat.maak(r.wereld, 246.0)                              alles onder rij 246 van de plek is weg (dak.json: rand.hoofd[1], hut.oren[1], of luik.gat: y + hoog)
##   var n := g.hang("nabil/rand#0", r.kade["rand"]["hoofd"])            een los stukje van iemand (beeld/figuren), nog achter de rand
##   await g.omhoog(n)      await g.omlaag(n)                            tevoorschijn, en weer weg. Met een dier kan het ook: g.omhoog(r.wereld.dier("baba"))
##   n.wissel("nabil/rand_pakt#0")                                       hij doet nu iets anders. Knipperen gaat vanzelf
##   g.laat_los(dier)                                                    er helemaal uit: hij hangt weer gewoon in het toneel, op dezelfde plaats
##   Kijkgat.los(r.wereld, "rana/slaapt", r.kade["hut"]["kussens"])      een los stukje zonder rand, gewoon op de plek
## Een punt is [x, y, laag, kant], zoals in dak.json. laag = de rij waarop hij meetelt voor wat er voor hem staat en wat erachter (anders is dat y); kant -1 = gespiegeld.

var _wereld: Scherm

## Een los stukje van iemand: alleen zijn kop boven een rand, zijn slurf, of hoe hij opgerold ligt te slapen.
class Stuk extends Sprite2D:
	var vel := "figuren"
	var naam := ""
	var _t := 0.0

	func wissel(naam_: String) -> void:
		naam = naam_
		_process(0.0)

	## Wie #0 heet en ook een #knipper heeft, knippert af en toe. Zonder # erachter wisselen #0 en #1 elkaar langzaam af: zo ademt wie slaapt.
	func _process(delta: float) -> void:
		_t += delta
		var stam := naam.get_slice("#", 0)
		var nu := naam
		if naam == stam and Platen.heeft(vel, stam + "#1"): nu = stam + "#%d" % (int(_t / (0.17 if stam.ends_with("_praat") else 0.9)) % 2)
		elif naam == stam + "#0" and Platen.heeft(vel, stam + "#knipper") and fposmod(_t, 3.7) > 3.56: nu = stam + "#knipper"
		var q := Platen.plaat(vel, nu)
		if q == null: return
		texture = q.tex
		offset = q.schuif

static func maak(wereld: Scherm, rand: float) -> Kijkgat:
	var g := Kijkgat.new()
	g._wereld = wereld
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.clip_contents = true
	wereld.toneel().add_child(g)
	g.position = Vector2(0, rand - 400.0)
	g.size = Vector2(540.0, 400.0)
	return g

static func los(wereld: Scherm, naam: String, punt: Array, vel := "figuren") -> Stuk:
	var s := Stuk.new()
	s.vel = vel
	s.centered = false
	s.wissel(naam)
	s.position = Vector2(punt[0], punt[1])
	s.scale.x = punt[3] if punt.size() > 3 else 1.0
	s.z_index = wereld.laag(Vector2(punt[0], punt[2] if punt.size() > 2 else punt[1]))
	s.material = wereld.licht_voor()                      # 's nachts net zo donker als een dier
	wereld.toneel().add_child(s)
	return s

func hang(naam: String, punt: Array, vel := "figuren") -> Stuk:
	var s := los(_wereld, naam, punt, vel)
	_neem(s)
	s.position.y += _diep(s)
	return s

## `ver` = zoveel kunstpixels onder zijn plaats begint of eindigt hij; 0 = net zo ver dat hij helemaal achter de rand zit.
func omhoog(wie: Node2D, ver := 0.0, s := 0.7) -> void: await _schuif(wie, 1.0, 0.0, ver, s, Tween.EASE_OUT)
func omlaag(wie: Node2D, ver := 0.0, s := 0.5) -> void: await _schuif(wie, 0.0, 1.0, ver, s, Tween.EASE_IN)

func _schuif(wie: Node2D, van: float, naar: float, ver: float, s: float, hoe: Tween.EaseType) -> void:
	_neem(wie)
	if ver == 0.0: ver = _diep(wie)
	var hier: Vector2 = wie.get_meta("kijkgat")
	if Hoofd.rust or not is_inside_tree():
		wie.position = hier + Vector2(0, naar * ver)
		return
	wie.position = hier + Vector2(0, van * ver)
	var t := create_tween()
	t.tween_method(func(d: float) -> void: if is_instance_valid(wie): wie.position = hier + Vector2(0, roundf(d * ver)), van, naar, s).set_trans(Tween.TRANS_SINE).set_ease(hoe)
	await t.finished

func _diep(wie: Node2D) -> float:
	var top: float = wie.vlak().position.y - wie.position.y if wie.has_method("vlak") else (wie as Sprite2D).offset.y
	return maxf(0.0, ceilf(size.y - wie.get_meta("kijkgat").y - top))

## Hangt iemand in het gat. Zijn plaats telt nu vanaf de hoek van het gat, en staat vast: daar komt hij uit.
func _neem(wie: Node2D) -> void:
	if wie.get_parent() == self: return
	if wie.get_parent() != null: wie.get_parent().remove_child(wie)
	add_child(wie)
	wie.position -= position
	wie.set_meta("kijkgat", wie.position)

func laat_los(wie: Node2D) -> void:
	if wie.get_parent() != self: return
	remove_child(wie)
	_wereld.toneel().add_child(wie)
	wie.position += position
	wie.remove_meta("kijkgat")
