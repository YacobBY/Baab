# SPDX-License-Identifier: GPL-3.0-or-later
class_name TuinRand
extends TuinBasis
## Bij het bord met een gat: de plaatjes van licht erboven, en de letters die op de rand van het tekenvlak zitten. Zie tuin_gat.gd, en tuin_basis.gd.

const OP_DE_RAND := 28.0               ## zo groot is een letter die op de rand van het tekenvlak zit ...
const UIT_HET_BORD := 40.0             ## ... en een die uit het grote bord springt

## Een plaatje van licht om op te tikken.
class Plaatje extends Control:
	signal getikt()
	var beeld: Texture2D
	var _t := randf() * TAU
	var _hup := 0.0

	static func maak(naam: String, zo: String) -> Plaatje:
		var p := Plaatje.new()
		p.name = zo
		p.beeld = Platen.plaat("licht", naam).tex
		p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		p.add_to_group("tikbaar")
		return p

	func _gui_input(e: InputEvent) -> void:
		if not Scherm.is_tik(e): return
		accept_event()
		_hup = 0.5
		getikt.emit()

	func _process(delta: float) -> void:
		if Hoofd.rust: return
		_t += delta
		_hup = maxf(0.0, _hup - delta)
		queue_redraw()

	func _draw() -> void:
		var op := sin(_t * 1.7) * 2.0 - absf(sin(_hup / 0.5 * PI)) * 9.0
		var s := minf(size.x, size.y)
		draw_texture_rect(beeld, Rect2((size.x - s) * 0.5, (size.y - s) * 0.5 + op, s, s), false)

var _plaatjes := {}                    ## letter -> zijn plaatje
var _rechts := []                      ## deze zit rechts, want links zit er al een
var _bij_het_gat := {}                 ## letter -> de letter zelf, op de rand

## Boven het tekenvlak, naast het kleine bord: het eerste rechts, het tweede links.
func _zet_plaatjes(wat: Dictionary, past: Array, woorden: Dictionary, _i: int) -> void:
	_plaatjes.clear()
	_bij_het_gat.clear()
	var nr := 0
	for l: String in wat:
		if l in past and Platen.heeft("licht", str(wat[l])):
			var p: Plaatje = _hang_los(Plaatje.maak(str(wat[l]), "plaatje_" + l))
			p.set_meta("nr", nr)
			_plaatjes[l] = p
			p.getikt.connect(func() -> void: _fluister_woord(str(woorden[l])))
			if not Hoofd.rust:
				p.modulate.a = 0.0
				p.create_tween().tween_property(p, "modulate:a", 1.0, 0.4)
		nr += 1
	_leg_plaatjes()
	r.wereld.resized.connect(_leg_plaatjes_straks)

func _leg_plaatjes_straks() -> void:
	await r.get_tree().process_frame
	if not r.gestopt: _leg_plaatjes()

func _naast(nr: int) -> Rect2:
	var v: Rect2 = r.wereld.veilig()
	var tot := r._vlak_top()
	var p := r._bord_plek(true)
	var half: float = r.bord.size.x * 0.5 * p.z if r.bord != null and is_instance_valid(r.bord) else 60.0
	var m := v.get_center().x
	var vak := Rect2(m + half, v.position.y, v.end.x - m - half, tot - v.position.y) if nr == 0 else Rect2(v.position.x, v.position.y, m - half - v.position.x, tot - v.position.y)
	var s := clampf(minf(vak.size.x - 8.0, vak.size.y - 4.0), 52.0, 100.0)
	return Rect2(vak.get_center() - Vector2(s, s) * 0.5, Vector2(s, s))

func _leg_plaatjes() -> void:
	if r.bord == null or not is_instance_valid(r.bord) or r.vlak == null or not is_instance_valid(r.vlak): return
	for l: String in _plaatjes: if is_instance_valid(_plaatjes[l]):
		var hier := _naast(int(_plaatjes[l].get_meta("nr")))
		_plaatjes[l].position = hier.position
		_plaatjes[l].size = hier.size
	for l: String in _bij_het_gat: if is_instance_valid(_bij_het_gat[l]): _bij_het_gat[l].position = _rand_plek(l)

func _plaatjes_weg(_wie: String) -> void:
	if is_instance_valid(r.wereld) and r.wereld.resized.is_connected(_leg_plaatjes_straks): r.wereld.resized.disconnect(_leg_plaatjes_straks)
	_plaatjes.clear()
	_ruim_los()

## Zacht, in stukjes: "naa... r".
func _fluister_woord(woord: String) -> void:
	r._stil = 0.0
	for h: Dictionary in Woorden.woord(woord)["hokjes"]:
		if not await r.bordwerk()._klinkt(str(h["klank"]), str(h["tekst"]), Praten.ZACHT): return
		await r.pauze(0.2)

## Waar een letter zit: op de bovenrand van het tekenvlak, onder zijn plaatje. Heeft hij er geen meer, dan links: aan het eind van het woord, nooit ervoor. Zijn het er twee zonder plaatje, dan zit
## de eerste rechts: ze zaten op precies dezelfde plek, en een kind dat de diepe Haa zocht zag alleen Djiem (hoofdstukje 28).
func _rand_plek(l: String) -> Vector2:
	var f: LetterFiguur = _bij_het_gat[l]
	var x: float = _plaatjes[l].position.x + _plaatjes[l].size.x * 0.5 if _plaatjes.has(l) and is_instance_valid(_plaatjes[l]) else r.vlak.position.x + (40.0 if not _rechts.has(l) else r.vlak.size.x - 40.0)
	return Vector2(x, r.vlak.position.y + 5.0 - f.vlak().end.y)

func _op_de_rand(l: String) -> LetterFiguur:
	var f := LetterFiguur.maak(l, OP_DE_RAND)
	_hang_los(f)
	_bij_het_gat[l] = f
	f.position = _rand_plek(l)
	return f

## De letters die erin passen springen van je tas, gaan onder hun plaatje zitten, en zeggen wat ze hier zeggen: "aa", "oe". `zacht`: ze zeggen niets, want Stip praat nog.
func _letters_onder_hun_plaatje(past: Array, woorden: Dictionary, i: int, zacht := false) -> void:
	_rechts = past.filter(func(l: String) -> bool: return not _plaatjes.has(l))
	_rechts = _rechts.slice(0, 1) if _rechts.size() > 1 else []
	for l: String in past:
		if r.gestopt or r.vlak == null or not is_instance_valid(r.vlak): return
		var f := _op_de_rand(l)
		var hier := f.position
		var tas := r.paneel.vakje("speld/" + l)
		if tas != null: f.position = tas.get_global_rect().get_center()
		r.paneel.hup("speld/" + l)
		r.hoor("zwiep")
		await f.vlieg(hier, 0.55)
		if r.gestopt or not is_instance_valid(f): return
		if zacht: continue
		var hij: Dictionary = Woorden.woord(str(woorden[l]))["letters"][i]
		f.praat = true
		await r.bordwerk()._klinkt(str(hij["zegt"]), Schrift.zegt_hier(Woorden.woord(str(woorden[l])), i))
		if is_instance_valid(f): f.praat = false

## Op het grote bord springt letter i eraf, en het gat is weer open. Gaat hij op de rand zitten (`rand`), dan vliegt hij daar straks heen; anders terug naar je tas.
func _springt_eraf(w: Dictionary, i: int, standen: Array, rand := "") -> void:
	var b := r.bord
	var wie := str(Woorden.woord(b.woord)["letters"][i]["wie"])
	var van := b.vak(i).get_center()
	r.hoor("zwiep")
	_zet_bord(w, Schrift.woord(Woorden.id(w)), standen)
	if Hoofd.rust: return
	var f := LetterFiguur.maak(wie, UIT_HET_BORD)
	r._boven.add_child(f)
	f.position = van
	var tas := r.paneel.vakje("speld/" + wie)
	var naar := tas.get_global_rect().get_center() if tas != null and rand == "" else Vector2(b.global_position.x + 34.0, b.global_position.y - 8.0)
	await f.vlieg(naar, 0.55)
	if is_instance_valid(f): f.queue_free()
