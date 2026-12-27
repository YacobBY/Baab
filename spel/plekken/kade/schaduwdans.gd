# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De schaduwdans van dichtbij, in de laatste nacht (docs/VERHAAL-7.md, hoofdstukje 5, stap 5). De lamp schijnt op de lege stadsmuur, en daar dansen ze allemaal, zo groot als huizen: twee rijen
## schaduwen die langs elkaar heen trekken, op het liedje van de stad. Vooraan staan alleen jij en Stip, op de rug gezien, en met `baba` Baba ernaast. Zo is iedereen erbij, en blijft het rustig.
##   const Schaduwdans := preload("res://plekken/kade/schaduwdans.gd")
##   var d := await Schaduwdans.open(r)         op de kade: het beeld gaat naar de muur. De schaduwen staan nog stil. Schaduwdans.open(r, true) = Baba staat er ook
##   d.tok()                                    de trommel: iedereen springt tegelijk, en vanaf de eerste keer dansen ze, met muziek
##   await d.dans(12.0)                         zoveel tellen dansen; een tik van het kind is ook een tok, en telt er een paar tellen bij
##   await d.dicht()                            terug naar de kade
##   r.grapjes["muurlicht7"] = Schaduwdans.vrij.bind(r)      zomaar dansen, tot het vinkje, of tot het kind tien tellen niets doet. Ook goed voor "trommel7"
## Elke tik is een tok, waar dan ook; op een schaduw springt die het hoogst. Wacht het verhaal op `trommel7`, dan is een tik hier dat ook.
## Wie er danst staat in GROOT en KLEIN; de silhouetten zijn van gereedschap/kunst/kern/dieren/_schaduw.gd. De wachter staat er niet bij: die draait boven aan het wiel.

const TEL := 0.46                      ## s per tel; het geluid sfeer/feest loopt in dezelfde maat (gereedschap/geluid/kadenacht7.py)
const VLOER := 50.0                    ## zo hoog is de strook kade onderaan, in kunstpixels
const GROOT := ["leeuw", "qamar", "nabil", "baba", "beer", "oma", "bakker", "haan", "tuinman"]      ## de achterste rij, van links naar rechts ...
const KLEIN := ["noera", "yara", "wasbeer", "rana", "goudsmid"]                                    ## ... en de voorste
const BREED := {"leeuw": 138, "qamar": 86, "nabil": 134, "baba": 100, "beer": 124, "oma": 76, "bakker": 118, "haan": 100, "tuinman": 120, "noera": 108, "yara": 108, "wasbeer": 120, "rana": 108, "goudsmid": 120}      ## zoveel plaats krijgt elk: ruim, dan zie je wie het is
const STAP := 7.0                      ## kunstpixels per tel
const JIJ := 98.0                      ## jouw schaduw en die van Stip blijven in het midden
const STIP := 178.0
const HOOG := 26.0                     ## zo hoog springen ze bij een tok
const SPRING_S := 0.55
const NIETS_S := 10.0
const KOMT_S := 0.5
const TOON := [0, 2, 4, 7, 9]

var r: Regie
var baba := false
var danst := false
var getikt := 0
var _t := 0.0                          ## s sinds de eerste tok
var _s := 0.0                          ## s sinds het beeld er is
var _tok := 9.0                        ## s sinds de laatste tok
var _hoogst := ""
var _niets := 0.0
var _af := false
var _top := 0.0                        ## wat er van de plek in beeld is, in rijen
var _eind := 326.0

static func open(regie: Regie, met_baba := false) -> Control:
	var d: Control = load("res://plekken/kade/schaduwdans.gd").new()
	d.r = regie
	d.baba = met_baba
	d.name = "schaduwdans"
	d.z_index = 4010                    # voor alles wat er op de kade staat en hangt
	d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	d.position = Vector2(-60, -200)
	d.size = Vector2(390, 760)
	if not regie.op_plek(): return d
	regie.wereld.toneel().add_child(d)
	d._meet()
	await d._zacht(0.0, 1.0)
	return d

## Zomaar dansen. Het vinkje, en tien tellen niets doen, brengen je terug.
static func vrij(regie: Regie) -> void:
	if regie.gestopt or not regie.op_plek() or regie.wereld.toneel().has_node("schaduwdans"): return
	var d := await open(regie)
	if not d.is_inside_tree(): return
	d._vinkje()
	d.tok()
	var hij := [d]
	await regie.tot(func() -> bool: return not is_instance_valid(hij[0]) or hij[0]._af or hij[0]._niets > NIETS_S)
	if is_instance_valid(hij[0]): await hij[0].dicht()

func tok() -> void:
	if not is_inside_tree(): return
	if not danst:
		danst = true
		_t = 0.0
		Geluid.lus("feest", 9.0)
	_tok = 0.0
	r.hoor("druppel_trommel", -2.0)

func dans(s: float) -> void:
	if not is_inside_tree(): return
	if not danst: tok()
	var over := [s, getikt]
	var hij := [self]
	await r.tot(func() -> bool:
		if not is_instance_valid(hij[0]): return true
		over[0] -= r.get_process_delta_time() if not Hoofd.rust else 1.0
		if getikt != over[1]: over[0] = maxf(over[0], 4.0)      # het kind trommelt nog
		over[1] = getikt
		r._stil = 0.0
		return over[0] <= 0.0, s + 40.0)

func dicht() -> void:
	if not is_inside_tree(): return
	Geluid.lus("")
	await _zacht(1.0, 0.0)
	if is_instance_valid(self): queue_free()

func _exit_tree() -> void: if danst: Geluid.lus("")

func _zacht(van: float, naar: float) -> void:
	modulate.a = naar
	if Hoofd.rust: return
	modulate.a = van
	var t := create_tween()
	t.tween_property(self, "modulate:a", naar, KOMT_S)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)

func _vinkje() -> void:
	var k := Paneel.Knopje.maak("toeter_klaar", "sluit")
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_af = true)
	k.name = "vinkje"
	add_child(k)
	_meet()

## Wat er van de plek te zien is verschilt per scherm: de vloer hangt aan de onderkant, en de slinger aan de bovenkant.
func _meet() -> void:
	if not is_instance_valid(r) or not r.op_plek(): return
	_top = r.wereld.van_scherm(Vector2.ZERO).y
	_eind = r.wereld.van_scherm(Vector2(0, r.paneel.position.y)).y
	var k := get_node_or_null("vinkje") as Control
	if k != null:
		var f: float = r.wereld.op_scherm(Vector2(1, 0)).x - r.wereld.op_scherm(Vector2.ZERO).x
		k.scale = Vector2.ONE / f
		k.position = Vector2(266.0 - k.size.x / f, _top + 6.0) - position

func voet() -> float: return _eind - VLOER
## De achterste rij staat hoger op de muur, zoveel als het scherm toelaat: dan komen ze boven de voorste uit.
func hoger() -> float: return clampf(voet() - _top - 178.0, 10.0, 46.0)
## Boven het licht hangt de slinger, ook op een heel lang scherm.
func slinger() -> float: return maxf(_top, voet() - 262.0) + 2.0
## Hoe hoog iedereen nu is: een kleine hup op elke tel, en een grote na een tok.
func _hup(nr: int, wie := "") -> float:
	var h := absf(sin(PI * (_t / TEL + (0.5 if nr % 2 else 0.0)))) * 4.0 if danst and not Hoofd.rust else 0.0
	if _tok < SPRING_S: h += sin(PI * _tok / SPRING_S) * HOOG * (1.45 if wie != "" and wie == _hoogst else 1.0)
	return h

func _process(delta: float) -> void:
	_s += delta
	_tok += delta
	_niets += delta if not Hoofd.rust else 0.5
	if danst: _t += delta
	_meet()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	accept_event()
	getikt += 1
	_niets = 0.0
	_hoogst = _wie_is((e.position as Vector2) + position)
	tok()
	if _hoogst != "": Geluid.toon("lampion_wip", TOON[absi(hash(_hoogst)) % TOON.size()])
	if r.op_plek(): r.wereld.getikt.emit("trommel7")

# ------------------------------------------------------------------ wie waar danst

## [wie, x, welk van de vier beeldjes, volgnummer], van achter naar voren. De grote rij trekt naar links, de kleine naar rechts.
func rij(grote: bool) -> Array:
	var wie: Array = GROOT if grote else KLEIN
	var lang := 0.0
	for w: String in wie: lang += BREED[w]
	var tel := _t / TEL if danst else 0.0
	var ging := (floorf(tel) + smoothstep(0.0, 0.7, fmod(tel, 1.0))) * STAP * (-1.0 if grote else 0.7) if not Hoofd.rust else 0.0
	var uit: Array = []
	var x := -30.0 if grote else 10.0
	for i in wie.size():
		var hier := fposmod(x + BREED[wie[i]] * 0.5 + ging + 65.0, lang) - 65.0
		if hier < 335.0: uit.append([wie[i], roundf(hier), (int(tel) + i) % 2 + (2 if grote else 0), i])
		x += float(BREED[wie[i]])
	return uit

func _wie_is(p: Vector2) -> String:
	for q: Array in [["stip", STIP], ["jij", JIJ]]: if absf(p.x - q[1]) < 28.0 and p.y > voet() - 90.0 and p.y < voet(): return q[0]
	for grote: bool in [false, true]: for q: Array in rij(grote): if absf(p.x - q[1]) < BREED[q[0]] * 0.36 and p.y > voet() - (170.0 if grote else 70.0) and p.y < voet(): return q[0]
	return ""

# ------------------------------------------------------------------ tekenen

func _plaat(q: Platen.Plaat, p: Vector2, tint := Color.WHITE) -> void: if q != null: draw_texture(q.tex, (p - position + q.schuif).round(), tint)

func _schim(wie: String, x: float, beeld: int, nr: int, a: float) -> void:
	_plaat(Platen.plaat("figuren", "schaduw/%s#%d" % [wie, beeld]), Vector2(x, voet() - 1.0 - _hup(nr, wie) - (hoger() if wie in GROOT else 0.0)), Color(1, 1, 1, a))

func _draw() -> void:
	var muur := Platen.ding("kade", "dansmuur7")
	if muur == null: return
	for y in range(-240, int(voet()), 60): for x in range(-90, 360, 90): _plaat(muur, Vector2(x, y))
	# de lamp draait rond: het licht op de muur wordt steeds even wat voller
	var adem := 0.92 + 0.08 * sin(_s * 0.9) if not Hoofd.rust else 1.0
	var licht := Platen.ding("kade", "danslicht7")
	_plaat(licht, Vector2(135, voet() - 80.0 - hoger() * 0.6), Color(1, 1, 1, adem))
	for q: Array in rij(true): _schim(q[0], q[1], q[2], q[3], 0.42)
	for q: Array in rij(false): _schim(q[0], q[1], q[2], q[3], 0.55)
	var tel := int(_t / TEL) if danst else 0
	_schim("jij", JIJ, tel % 2, 0, 0.86)
	_schim("stip", STIP, 2 + tel % 2, 1, 0.86)
	var vloer := Platen.ding("kade", "dansvloer7")
	for x in range(-90, 360, 90): _plaat(vloer, Vector2(x, voet()))
	# vooraan, op de rug gezien: van dichtbij zie je alleen jezelf en Stip, en soms Baba
	var laag := voet() + 40.0
	var nacht := Color(0.62, 0.64, 0.86)
	var wie := [["konijn", 108.0, 1, 0], [Stipje.nu(), 160.0, 1, 1]]
	if baba: wie.append(["baba", 222.0, 2, 2])
	for q: Array in wie:
		var stap := "rust"
		if danst and not Hoofd.rust and tel % 2 == q[3] % 2: for h: String in ["blijA", "juichA"]: if Platen.heeft("dieren", "%s/%s/%d" % [q[0], h, q[2]]):
			stap = h
			break
		_plaat(Platen.dier(q[0], stap, q[2]), Vector2(q[1], laag - _hup(q[3]) * 0.4), nacht)
	_plaat(Platen.ding("kade", "dansslinger7"), Vector2(0, slinger()))
	for i in 3: _plaat(Platen.ding("kade", "lampion7_%d" % [0, 1, 2][i]), Vector2([60, 135, 210][i], slinger() + [32, 38, 32][i] + (1.0 if danst and (tel + i) % 2 else 0.0)))
