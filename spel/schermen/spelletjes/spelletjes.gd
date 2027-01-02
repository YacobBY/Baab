# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Hier kiest het kind een spelletje: Hoofd.nu.ga("spelletjes"), met een tik op het broodje op het beginscherm. Een kraam met een luifel, en per spelletje een kaart met een plaatje: een kind kan niet
## lezen wat er staat. Onder het plaatje het beste van dit kind, als het dat al eens speelde. Een spelletje waar het kind nog te weinig letters voor kent is dicht: dan zegt Stip dat het later komt.

const DICHT := 3                       ## zoveel kaarten met een slotje staan er hoogstens: wat er straks bij komt. Een kind dat net begint ziet anders bijna alleen slotjes
signal _beeld()                        ## elk beeld. Wie hierop wacht houdt vanzelf op als dit weg is: op een beeld of een timer van de boom wachten geeft dan een fout, en in de browser staat alles stil
var _stip := Stipje.maak(Stipje.PLAAT, 0)
var _ballon := Ballon.maak("", 0.3, false)
var _kaarten: Array = []
var _beurt := 0
var _t := 0.0

func begin(g: Dictionary) -> void:                       # "zin": wat Stip zegt als het kind hier terugkomt
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	Geluid.sfeer("")
	var dicht := Spelletje.lijst().filter(func(n: String) -> bool: return not Spelletje.open(n))
	for naam: String in Spelletje.lijst().filter(func(n: String) -> bool: return not n in dicht.slice(DICHT)) + (["mijnletters"] if Staat.deur == 1 else []):
		var k := Kaart.new()
		k.spel = naam
		k.name = "spel_" + naam
		k.pressed.connect(_op_kaart.bind(k))
		add_child(k)
		_kaarten.append(k)
	var terug_ := Paneel.Knopje.maak("terug", "terug")
	terug_.pressed.connect(func() -> void:
		Geluid.speel("tik")
		terug())
	add_child(terug_)
	add_child(_stip)
	add_child(_ballon)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE         # een tik op de ballon is voor wat eronder staat
	_ballon.hide()
	resized.connect(_leg)
	_leg()
	_zeg(str(g.get("zin", "spel_kies")))
	Hoofd.nu.lees_vast(["res://schermen/spel/spel.tscn", "res://schermen/mijnletters/mijnletters.tscn"] + (["res://ui/damp.gd", "res://ui/deegbrood.gd", "res://ui/bakbeeld.gd", "res://ui/bakvlak.gd"] if Spelletje.open("bakkerij") else []) + Spelletje.ALLE.keys().filter(Spelletje.open).map(func(n: String) -> String: return "res://spelletjes/%s.gd" % n), 0.5)

## Zoveel kaarten naast elkaar dat hun plaatjes zo groot mogelijk zijn; de laatste rij in het midden.
func _leg() -> void:
	var v := veilig()
	get_node("terug").position = v.position + Vector2(8, 8)
	var top := v.position.y + 92.0
	var ruimte := Vector2(v.size.x - 24.0, v.end.y - top - 92.0)
	var kol := 2
	var m := Vector2.ZERO
	for k in range(2, 5):
		var q := Vector2(minf(floorf(ruimte.x / k) - 10.0, 190.0), minf(floorf(ruimte.y / ceili(_kaarten.size() / float(k))) - 10.0, 170.0))
		if minf((q.x - 20.0) / SpelBeeld.ICOON.x, (q.y - 48.0) / SpelBeeld.ICOON.y) > minf((m.x - 20.0) / SpelBeeld.ICOON.x, (m.y - 48.0) / SpelBeeld.ICOON.y):
			m = q
			kol = k
	for i in _kaarten.size():
		var in_rij := mini(kol, _kaarten.size() - (i / kol) * kol)
		var k: Kaart = _kaarten[i]
		k.size = m
		k.position = Vector2(v.get_center().x + (i % kol - (in_rij - 1) * 0.5) * (m.x + 10.0) - m.x * 0.5, top + (i / kol) * (m.y + 10.0)).round()
	_stip.position = Vector2(v.position.x + 48.0, v.end.y - 14.0).round()
	queue_redraw()

func _op_kaart(k: Kaart) -> void:
	Geluid.speel("tik")
	if not k.is_open():
		_zeg("die_komt_later")
		return
	_wil = ""
	if Spelletje.ALLE.get(k.spel, {}).get("mic", false) and not Oor.kan():      # dit spelletje luistert naar het kind: eerst mag een groot mens de microfoon aanzetten
		_wil = k.spel
		_vraagt = 0.0
		Oor.laad()
		Oor.vraag_microfoon()                                # niet op wachten: het antwoord komt langs in _process, ook als dit scherm dan al weg is
		return
	_speel(k.spel)

func _speel(spel: String) -> void:
	_wil = ""
	_beurt += 1
	Geluid.zwijg()
	Hoofd.nu.speel_los(spel)

var _wil := ""                         ## dit spelletje wacht op de microfoon
const VRAAGT_S := 0.6                  ## s: staat de vraag van het toestel er dan nog, dan zegt Stip wat het is. Mag het al, dan is hij voor die tijd weg
var _vraagt := 0.0
func _kijk_naar_het_oor(delta: float) -> void:
	if Oor.kan(): _speel(_wil)
	elif Oor.vraagt():
		var was := _vraagt
		_vraagt += delta
		if was < VRAAGT_S and _vraagt >= VRAAGT_S: _vraag_het()
	else:                                                    # het mag niet, of er is er geen
		_wil = ""
		_zeg("ik_hoor_je_niet")

## Het toestel zet er een vraag neer die een kind niet kan lezen. Stip vraagt het zoals op het beginscherm.
func _vraag_het() -> void:
	for id: String in ["mag_ik_luisteren", "haal_een_groot_mens", "die_leest_de_vraag"]:
		if _wil == "" or not Oor.vraagt(): return
		var b := _beurt + 1
		await _zeg(id)
		if b != _beurt or not is_inside_tree(): return

func terug() -> bool:
	Geluid.zwijg()
	Hoofd.nu.ga("titel")
	return true

func _zeg(id: String) -> void:
	_beurt += 1
	var b := _beurt
	_ballon.show()
	_ballon.pas(Zinnen.tekst(id), minf(size.x - 120.0, 250.0))
	_ballon.position = Vector2(84.0, minf(_stip.position.y - 34.0 - _ballon.size.y * 0.5, veilig().end.y - 8.0 - _ballon.size.y)).round()
	_stip.doe("praat", INF)
	var klaar_ := [false]
	var af := func(uit: String) -> void: if uit == "nl/" + id: klaar_[0] = true
	Geluid.stem_klaar.connect(af)
	Geluid.stem("nl/" + id)
	var t := 0.0
	while not klaar_[0] and t < 8.0:
		await _beeld
		if b != _beurt: break
		t += get_process_delta_time()
	Geluid.stem_klaar.disconnect(af)
	if b != _beurt: return
	_stip.doe("rust", 0.0)
	_ballon.hide()

func _process(delta: float) -> void:
	_t += delta
	_beeld.emit()
	for k: Kaart in _kaarten: if not k.heeft_plaatje: k.queue_redraw()
	if _wil != "": _kijk_naar_het_oor(delta)

func _draw() -> void:                                    # een kraam: de muur, de plank en de luifel
	draw_rect(Rect2(Vector2.ZERO, size), Color("f6dcc0"))
	for y in range(0, int(size.y), 32): draw_rect(Rect2(0, y, size.x, 1), Color("eccdab"))
	for y in range(0, int(size.y), 32): for x in range((y / 32 % 2) * 32, int(size.x), 64): draw_rect(Rect2(x, y, 1, 32), Color("eccdab"))
	var h := veilig().position.y + 64.0
	var n := ceili(size.x / 40.0)
	for i in n:
		var k := Color("2f8f8f") if i % 2 == 0 else Color("fff3dc")
		draw_rect(Rect2(i * 40.0, 0, 40, h), k)
		for r in 4: draw_rect(Rect2(i * 40.0 + r * 4.0, h + r * 4.0, 40.0 - r * 8.0, 4), k)
	draw_rect(Rect2(0, h - 6.0, size.x, 6), Color(0.29, 0.25, 0.32, 0.14))
	var o := veilig().end.y - 76.0
	draw_rect(Rect2(0, o, size.x, size.y - o), Color("b67c48"))
	draw_rect(Rect2(0, o, size.x, 5), Color("dba568"))
	draw_rect(Rect2(0, o + 5.0, size.x, 3), Color("8f5a33"))
	var b := SpelBeeld.broodje()
	var g := Vector2(b.get_size()) * 1.9
	draw_texture_rect(b, Rect2((Vector2(veilig().get_center().x, veilig().position.y + 34.0) - g * 0.5).round(), g), false)

func stand() -> Dictionary: return {"spelletjes": Spelletje.lijst().filter(Spelletje.open)}

class Kaart extends Button:
	var spel := ""
	var heeft_plaatje := false
	func _init() -> void:
		focus_mode = Control.FOCUS_NONE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		theme_type_variation = "Zacht"
	func is_open() -> bool: return Spelletje.open(spel) if Spelletje.ALLE.has(spel) else true
	func _draw() -> void:
		var mag := is_open()
		var beste := Spelletje.beste(spel) if Spelletje.ALLE.has(spel) else Spelletje.ken().filter(func(l: String) -> bool: return not Spelletje.wakker(l)).size()      # bij Mijn letters: zoveel slapen er
		var onder := 28.0 if beste > 0 else 4.0
		var t := SpelBeeld.icoon(spel)
		heeft_plaatje = t != null
		if t == null: return                                  # zijn plaatje komt zo: een per beeld (_process)
		var s := minf((size.x - 20.0) / t.get_width(), (size.y - 20.0 - onder) / t.get_height())
		var g := Vector2(t.get_size()) * s
		var p := Vector2((size.x - g.x) * 0.5, 8.0 + (size.y - 20.0 - onder - g.y) * 0.5).round()
		draw_texture_rect(t, Rect2(p, g), false, Color.WHITE if mag else Color(0.42, 0.42, 0.56, 0.5))
		if not mag:                                      # een slotje
			var m := p + g * 0.5
			draw_arc(m + Vector2(0, -6), 9.0, PI, TAU, 12, Stijl.INKT, 5.0)
			draw_rect(Rect2(m + Vector2(-15, -6), Vector2(30, 24)), Stijl.INKT)
			draw_rect(Rect2(m + Vector2(-12, -3), Vector2(24, 18)), Stijl.GEEL)
			draw_rect(Rect2(m + Vector2(-2, 2), Vector2(4, 8)), Stijl.INKT)
		if beste > 0:
			var tekst := str(beste)
			var b := Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			var x := (size.x - b - 26.0) * 0.5
			var ster := SpelBeeld.ster(7) if Spelletje.ALLE.has(spel) else SpelBeeld.maan()
			draw_texture_rect(ster, Rect2(Vector2(x, size.y - 36.0), Vector2(ster.get_size()) * 1.25), false)
			draw_string(Stijl.KNOP, Vector2(x + 28.0, size.y - 17.0), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Stijl.INKT)
