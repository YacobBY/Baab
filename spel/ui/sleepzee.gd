# SPDX-License-Identifier: GPL-3.0-or-later
class_name SleepZee
extends Node2D
## De sleep zelf (docs/VERHAAL-6.md, "Zo gaat de sleep"): een walvis die je vinger volgt, een bootje aan een touw, en letters die aanhaken en elkaar een hand geven. Hangt in het toneel van een plek:
## alle maten zijn kunstpixels. Wat er klinkt en wat het verhaal ermee doet staat in kern/regie/sleep.gd.
##   var z := SleepZee.van({"water": 180, "kleuren": {...}})      r.wereld.toneel().add_child(z)
##   z.leg_bel("miem", Vector2(200, 270))      z.leg_bel("faa", p, true)      een bel, of een bootje met een lantaarn. x telt mee met de zee, y is de rij op de plek
##   z.stuur(p)      z.laat_los()      z.druk(p)      waar de vinger is, in kunstpixels van de plek
##   z.zelf = true                     de walvis zwemt zelf langs de bellen
##   z.golf()      z.staart()          een golf onder de sleep door, van voren naar achteren; en alles de lucht in
## De boot en de walvis varen naar rechts, en de rij hangt links achter de boot: zo lees je hem van rechts naar links. Stuurt het kind naar links, dan zwemt de walvis om en duwt hij de boot terug met
## zijn neus; de rij spiegelt nooit. Nergens is een rand: links en rechts gaat de zee altijd door, en de lucht en de toren blijven staan waar ze staan.

signal ving(letter: String, nr: int)   ## plop: deze letter haakt aan, als de hoeveelste
signal hangt(letter: String, nr: int)  ## en nu houdt hij vast
signal boven(letter: String, nr: int)  ## hij is boven op de golf: dan roept hij zijn klank
signal golf_af()
signal vrijgelaten()                   ## de staart gooide ze op, en ze drijven weer
signal getikt(wat: String, nr: int)    ## "walvis", "boot" of "letter": het kind tikte erop

const MAAT := 0.33                     ## kunstpixels per letterhonderdste, in de sleep ...
const IN_BEL := 0.22                   ## ... en in een bel
const HAND := 9.0                      ## letterhonderdsten arm tussen twee letters die elkaar vasthouden ...
const LOS := 22.0                      ## ... en touw tussen twee die dat niet doen
const VOL := 5
const BREED := 270.0
const RONDE := 560.0                   ## zo lang is de zee voor alles rondkomt: wat links uit beeld drijft komt rechts weer terug
const VAART := 175.0                   ## kunstpixels per tel, het hardst
const TOUW := [5.0, 26.0]              ## tussen zijn staart en de boeg: zo dicht op elkaar, en zo ver uit elkaar
const HALF_BOOT := 41.0
const VOOR := 37.0                     ## van het midden van de walvis naar zijn staart, of zijn neus
const VLIEG_S := 0.5
const GOLF_HOOG := 13.0
const KLEUREN := {"ver": "8fc6cf", "midden": "5fa9bd", "dichtbij": "3f88a6", "schuim": "f4fffc", "donker": "2f7494"}

var walvis := Vector2(190, 260)        ## x in de zee, y = de rij van zijn waterlijn
var boot := Vector2(112, 262)
var rij: Array = []                    ## de sleep, van voren naar achteren: {letter, n: SleepLetter, p, vlieg, van, hop}
var bellen: Array = []                 ## {letter, n: Bel, p, lantaarn, t}
var zelf := false
var dicht_bij := 0.0                   ## zo hard drijven de bellen naar de walvis toe
var wolken := false                    ## in de mist
var bezig := ""                        ## "" of wat de staart nu doet: "duikt", "gooit", "komt"
var meest := VOL

var _g := {}
var _kleur := {}
var _w := Node2D.new()                 ## alles wat op zee drijft
var _touw := Node2D.new()
var _arm := Node2D.new()
var _spat := Node2D.new()              ## druppels in de lucht, en op het glas
var _mist: ColorRect
var _dier: WalvisNode
var _boot: BootNode
var _doel := Vector2.INF               ## hier is de vinger, in kunstpixels van de plek
var _v := Vector2.ZERO
var _cam := 0.0
var _t := 0.0
var _duwt := false
var _golf := {}                        ## {x, v, al}
var _fase_t := 0.0
var _deeltjes: Array = []              ## {p, v, t, duur, r, val}
var _schuim: Array = []                ## {p, t, r}
var _ringen: Array = []                ## {p, t}
var _glas: Array = []                  ## {p, t, r}
var _gaten: Array = []                 ## {p, r}
var _spoor_t := 0.0
var _spuit := 0.0
var _zicht := Rect2(0, 0, 270, 360)

static func van(g: Dictionary) -> SleepZee:
	var z := SleepZee.new()
	z._g = g
	for k: String in KLEUREN: z._kleur[k] = Color(str(g.get("kleuren", {}).get(k, KLEUREN[k])))
	z.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z._maak()
	return z

func _maak() -> void:
	add_child(_w)
	_touw.z_index = 1
	_touw.draw.connect(_teken_touw)
	_w.add_child(_touw)
	_arm.z_index = 399
	_arm.draw.connect(_teken_armen)
	_w.add_child(_arm)
	_boot = BootNode.new()
	_w.add_child(_boot)
	_dier = WalvisNode.new()
	_w.add_child(_dier)
	_spat.z_index = 402
	_spat.draw.connect(_teken_spat)
	add_child(_spat)

## Zoveel van de plek is er te zien (kunstpixels): daarbinnen blijft alles.
func zet_zicht(v: Rect2) -> void:
	_zicht = v
	walvis.y = clampf(walvis.y, hoogst(), laagst())
	boot.y = clampf(boot.y, hoogst(), laagst())
	if _mist != null: _leg_mist()

## Wie er in het bootje zitten: jij en Stip altijd, en Qamar als zij er is.
func zet_wie(wie: Array) -> void: _boot.qamar = "ooievaar" in wie

func water() -> float: return float(_g.get("water", 180))
func hoogst() -> float: return water() + 30.0
func laagst() -> float: return maxf(hoogst() + 20.0, _zicht.end.y - 28.0)
func midden() -> float: return (hoogst() + laagst()) * 0.5

func zet_mist(ja: bool) -> void:
	wolken = ja
	if ja and _mist == null:
		_mist = ColorRect.new()
		_mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://ui/sleepmist.gdshader")
		_mist.material = m
		_mist.z_index = 401
		add_child(_mist)
		_leg_mist()
	elif not ja and _mist != null:
		var m := _mist
		_mist = null
		if Hoofd.rust: m.queue_free()
		else:
			var t := m.create_tween()
			t.tween_property(m, "modulate:a", 0.0, 1.2)
			t.tween_callback(m.queue_free)

func _leg_mist() -> void:
	_mist.position = Vector2(0, minf(0.0, _zicht.position.y))
	_mist.size = Vector2(BREED, _zicht.end.y - _mist.position.y + 4.0)
	_mist.material.set_shader_parameter("maat", _mist.size)

# ------------------------------------------------------------------ bellen

func leg_bel(letter: String, p: Vector2, lantaarn := false) -> void:
	var n := Bel.new()
	n.lantaarn = lantaarn
	n.zet(letter)
	_w.add_child(n)
	bellen.append({"letter": letter, "n": n, "p": Vector2(p.x, clampf(p.y, hoogst() + 4.0, laagst() + 12.0)), "lantaarn": lantaarn, "t": randf() * 6.0, "komt": 0.0})

## Van deze plek op het beeld naar de zee, en terug.
func op_zee(p: Vector2) -> Vector2: return p + Vector2(roundf(_cam), 0.0)
func in_beeld(p: Vector2) -> Vector2: return p - Vector2(roundf(_cam), 0.0)

func bel_vlak(i: int) -> Rect2: return Rect2(in_beeld(bellen[i]["p"]) - Vector2(SleepBeeld.BEL, SleepBeeld.BEL * 2.0), Vector2.ONE * SleepBeeld.BEL * 2.0)

## De bel waar de walvis het vlugst bij is; -1 = er is er geen.
func dichtstbij() -> int:
	var uit := -1
	for i in bellen.size(): if uit < 0 or _ver(i) < _ver(uit): uit = i
	return uit
func _ver(i: int) -> float:
	var d: Vector2 = bellen[i]["p"] - walvis
	return d.length() * (1.0 if d.x > -10.0 else 1.7)       # wat voor hem ligt gaat voor

# ------------------------------------------------------------------ sturen

## De vinger komt neer. Op de walvis, het bootje of een letter gebeurt er ook nog iets.
func druk(p: Vector2) -> void:
	var z := op_zee(p)
	_ringen.append({"p": Vector2(z.x, maxf(z.y, water() + 6.0)), "t": 0.0})
	if bezig == "" and Rect2(walvis - Vector2(36, 32), Vector2(72, 38)).has_point(z): getikt.emit("walvis", 0)
	elif Rect2(boot - Vector2(36, 62), Vector2(72, 68)).has_point(z): getikt.emit("boot", 0)
	else:
		for i in rij.size(): if _vak(i).grow(4.0).has_point(z):
			getikt.emit("letter", i)
			break
	stuur(p)

func stuur(p: Vector2) -> void:
	_doel = p
	zelf = false

func laat_los() -> void: _doel = Vector2.INF
func stuurt() -> bool: return _doel != Vector2.INF
func vaart() -> float: return _v.length()

func _vak(i: int) -> Rect2:
	var k := LetterWissel.kader(rij[i]["letter"], rij[i]["n"].vorm, MAAT)
	return Rect2(k.position + rij[i]["p"], k.size)

func hup(i: int) -> void: if i < rij.size(): rij[i]["hop"] = 1.0
func juich() -> void: _boot.blij = 1.2
func spuit() -> void:
	_spuit = 1.1
	_dier.knijpt = 0.5

# ------------------------------------------------------------------ de sleep

static func geeft_hand(letter: String) -> bool: return Schrijver.bron().has(letter + "_begin")

## Welke vorm elke letter in deze rij krijgt. Wie geen hand geeft laat een gat, en de volgende begint opnieuw.
static func vormen(letters: Array) -> Array:
	var uit := []
	for i in letters.size():
		var voor: bool = i > 0 and geeft_hand(letters[i - 1])
		var na: bool = i < letters.size() - 1 and geeft_hand(letters[i])
		uit.append("midden" if voor and na else "eind" if voor else "begin" if na else "los")
	return uit

func letters() -> Array: return rij.map(func(q: Dictionary) -> String: return q["letter"])

func _verkleed() -> void:
	var v := vormen(letters())
	for i in rij.size(): if rij[i]["n"].vorm != v[i]: rij[i]["n"].verander(v[i], 0.38)

## Zover staat het nulpunt van letter i links van dat van zijn voorganger (of van de achtersteven).
func _afstand(i: int) -> float:
	var n: SleepLetter = rij[i]["n"]
	var k := LetterWissel.kader(n.letter, n.vorm, MAAT)
	if i == 0: return HALF_BOOT + 9.0 + k.end.x
	var voor: SleepLetter = rij[i - 1]["n"]
	if voor.links != Vector2.INF and n.rechts != Vector2.INF: return -voor.links.x + HAND * MAAT + n.rechts.x
	return -LetterWissel.kader(voor.letter, voor.vorm, MAAT).position.x + LOS * MAAT + k.end.x

func _plek_in_rij(i: int) -> Vector2:
	var p: Vector2 = boot if i == 0 else rij[i - 1]["p"]
	return Vector2(p.x - _afstand(i), p.y)

func _vang(i: int) -> void:
	var b: Dictionary = bellen[i]
	bellen.remove_at(i)
	var n: SleepLetter = b["n"].geef_letter()
	b["n"].plop()
	_w.add_child(n)
	n.stil = true
	var p: Vector2 = b["p"] - Vector2(0, SleepBeeld.BEL)
	n.position = p
	rij.append({"letter": b["letter"], "n": n, "p": b["p"], "vlieg": 0.0, "van": p, "hop": 0.0})
	for k in 9: _spetter(p + Vector2.from_angle(k * TAU / 9.0) * 18.0, Vector2.from_angle(k * TAU / 9.0) * 55.0 - Vector2(0, 25))
	ving.emit(b["letter"], rij.size() - 1)
	if Hoofd.rust: _landt(rij.size() - 1)

func _landt(i: int) -> void:
	rij[i]["vlieg"] = -1.0
	rij[i]["p"] = _plek_in_rij(i)
	_verkleed()
	for k in 5: _spetter(rij[i]["p"] + Vector2(randf_range(-10, 10), 0), Vector2(randf_range(-30, 30), randf_range(-70, -40)))
	hangt.emit(rij[i]["letter"], i)

# ------------------------------------------------------------------ de golf en de staart

func golf() -> void:
	if not _golf.is_empty() or bezig != "": return
	_golf = {"x": (walvis.x if walvis.x > boot.x else boot.x) + 70.0, "al": {}, "klok": 0.0}
	if Hoofd.rust:
		for i in rij.size(): boven.emit(rij[i]["letter"], i)
		_golf = {}
		golf_af.emit()

func in_golf() -> bool: return not _golf.is_empty()

func _golf_x(y: float) -> float: return _golf["x"] + (y - midden()) * 0.22
func _til(p: Vector2) -> float:
	if _golf.is_empty(): return 0.0
	var d := (p.x - _golf_x(p.y)) / 15.0
	return GOLF_HOOG * exp(-d * d)

## Hij gaat zo vlug dat je elke letter apart hoort: tussen twee letters zit altijd ruim een halve tel.
func _stap_golf(dt: float) -> void:
	if _golf.is_empty(): return
	_golf["klok"] += dt
	var v := 150.0
	for i in rij.size():
		var m := _vak(i).get_center().x
		var x := _golf_x(rij[i]["p"].y)
		if not _golf["al"].has(i):
			var ver := x - m
			var vorige: float = _golf.get("laatst", -9.0)
			var over: float = 0.62 - (_golf["klok"] - vorige)      # zoveel tellen moet hij er nog over doen
			if over > 0.0: v = minf(v, maxf(ver, 0.0) / over)
			if ver <= 0.5 and over <= 0.0:
				_golf["al"][i] = true
				_golf["laatst"] = _golf["klok"]
				rij[i]["hop"] = 0.6
				boven.emit(rij[i]["letter"], i)
			break
	_golf["x"] -= maxf(v, 12.0) * dt
	var tot: float = (rij[-1]["p"].x if not rij.is_empty() else boot.x) - 60.0
	if _golf["al"].size() >= rij.size() and _golf["x"] < tot:
		_golf = {}
		golf_af.emit()

## De walvis duikt, en zijn staart gooit alle letters op. Ze landen elk weer in een bel.
func staart() -> void:
	if bezig != "" or rij.is_empty(): return
	if Hoofd.rust:
		_gooi_op()
		for q: Dictionary in rij.duplicate(): _land_in_bel(q)
		rij.clear()
		vrijgelaten.emit()
		return
	bezig = "duikt"
	_fase_t = 0.0

func _gooi_op() -> void:
	var n := rij.size()
	for i in n:
		var q: Dictionary = rij[i]
		q["naar"] = _vrije_plek(rij.slice(0, i).map(func(k: Dictionary) -> Vector2: return k["naar"]))
		q["van"] = q["n"].position
		q["vlieg"] = -0.09 * i
		q["n"].verander("los", 0.4)
		q["keer"] = [1.0, -1.0, 2.0][i % 3]

## Zo ver mogelijk van alles wat er al drijft, en in beeld.
func _vrije_plek(ook: Array) -> Vector2:
	var al: Array = bellen.map(func(b: Dictionary) -> Vector2: return b["p"]) + ook + [boot, walvis]
	var uit := Vector2.ZERO
	var best := -1.0
	for i in 24:
		var p := Vector2(_cam + 28.0 + (i % 8) * (BREED - 56.0) / 7.0 + randf_range(-9, 9), lerpf(hoogst() + 4.0, laagst() + 8.0, (i / 8) * 0.5))
		var ver: float = al.map(func(q: Vector2) -> float: return Vector2(p.x - q.x, (p.y - q.y) * 1.3).length()).min()
		if ver > best:
			best = ver
			uit = p
	return uit

func _land_in_bel(q: Dictionary) -> void:
	q["n"].queue_free()
	leg_bel(q["letter"], q["naar"])
	bellen[-1]["komt"] = 0.25
	for k in 6: _spetter(q["naar"] + Vector2(randf_range(-12, 12), 0), Vector2(randf_range(-40, 40), randf_range(-80, -40)))

func _stap_staart(dt: float) -> void:
	if bezig == "": return
	_fase_t += dt
	match bezig:
		"duikt":
			_dier.duik = clampf(_fase_t / 0.5, 0.0, 1.0)
			if _fase_t > 1.0:
				bezig = "gooit"
				_fase_t = 0.0
				Geluid.speel("walvis_staart")
				_gooi_op()
		"gooit":
			var midden_: float = (rij[0]["van"].x + rij[-1]["van"].x) * 0.5 if not rij.is_empty() else boot.x
			_dier.staart_x = midden_ - walvis.x if not rij.is_empty() else _dier.staart_x
			_dier.staart = sin(clampf(_fase_t / 1.3, 0.0, 1.0) * PI)
			for q: Dictionary in rij.duplicate():
				q["vlieg"] += dt
				var d: float = clampf(q["vlieg"] / 1.35, 0.0, 1.0)
				q["n"].position = q["van"].lerp(q["naar"] - Vector2(0, SleepBeeld.BEL - 4.0), d) - Vector2(0, sin(d * PI) * 120.0)
				q["n"].draai = smoothstep(0.0, 1.0, d) * TAU * q["keer"]
				q["p"] = q["n"].position
				if d >= 1.0:
					rij.erase(q)
					_land_in_bel(q)
					Geluid.toon("bel_terug", [0, 2, 4, 7, 9][bellen.size() % 5], -6.0)
			if rij.is_empty() and _fase_t > 1.4:
				bezig = "komt"
				_fase_t = 0.0
				_dier.staart = 0.0
				spuit()
				Geluid.speel("walvis_spuit", -4.0)
				vrijgelaten.emit()
		"komt":
			_dier.duik = 1.0 - clampf(_fase_t / 0.5, 0.0, 1.0)
			if _fase_t >= 0.5: bezig = ""

# ------------------------------------------------------------------ bewegen

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_t += dt
	if Hoofd.rust: _spring()
	else:
		_zwem(dt)
		_trek(dt)
		_stap_golf(dt)
		_stap_staart(dt)
		_kijk_mee(dt)
	_kijk_of_er_een_bel_is()
	_drijf(dt)
	_leg_neer(dt)
	queue_redraw()
	_touw.queue_redraw()
	_spat.queue_redraw()
	_arm.queue_redraw()
	if _mist != null: _stap_mist(dt)

## In de rust-stand is hij er meteen.
func _spring() -> void:
	var i := dichtstbij()
	if zelf and i >= 0: walvis = bellen[i]["p"]
	elif _doel != Vector2.INF: walvis = Vector2(op_zee(_doel).x, clampf(_doel.y, hoogst(), laagst()))
	boot = Vector2(walvis.x - VOOR - TOUW[1] - HALF_BOOT, walvis.y)
	for k in rij.size(): rij[k]["p"] = _plek_in_rij(k)
	_cam = _wil_camera()

func _waarheen() -> Vector2:
	if bezig != "": return Vector2.INF
	if _doel != Vector2.INF: return op_zee(_doel)
	if zelf and dichtstbij() >= 0: return bellen[dichtstbij()]["p"] + Vector2(0, -4)
	return Vector2.INF

func _zwem(dt: float) -> void:
	var naar := _waarheen()
	_duwt = false
	if naar == Vector2.INF:
		_v *= exp(-1.1 * dt)                                 # hij drijft uit
		if bezig == "" and _v.length() < 25.0: _v.x += (boot.x + HALF_BOOT + TOUW[1] * 0.7 + VOOR - walvis.x) * 0.25 * dt
	else:
		var boeg := boot.x + HALF_BOOT
		if naar.x < boeg + 6.0:                              # het kind wijst achter de boeg: dan duwt hij de boot daarheen
			_duwt = true
			naar.x += HALF_BOOT + VOOR + TOUW[0]
		var wil := (naar - walvis) * 4.2
		_v += (wil.limit_length(VAART) - _v) * (1.0 - exp(-5.5 * dt))
	walvis += _v * dt
	walvis.x = maxf(walvis.x, boot.x + HALF_BOOT + VOOR - 12.0)      # hij komt nooit achter de boot: daar hangen de letters
	var y := clampf(walvis.y, hoogst(), laagst())
	if y != walvis.y: _v.y *= 0.2
	walvis.y = y
	if absf(_v.x) > 14.0 or _duwt: _dier.naar_links = _v.x < 0.0 and (_duwt or _v.x < -14.0)
	_spoor(dt)

func _trek(dt: float) -> void:
	var gat := walvis.x - VOOR - (boot.x + HALF_BOOT)
	if gat > TOUW[1]: boot.x += (gat - TOUW[1]) * (1.0 - exp(-9.0 * dt))
	elif gat < TOUW[0]: boot.x += (gat - TOUW[0]) * (1.0 - exp(-16.0 * dt))
	var hard := clampf(_v.length() / 70.0, 0.12, 1.0)
	boot.y += (walvis.y - boot.y) * (1.0 - exp(-2.6 * hard * dt))
	for i in rij.size():
		if rij[i]["vlieg"] >= 0.0 or bezig == "gooit": continue
		var naar := _plek_in_rij(i)
		var p: Vector2 = rij[i]["p"]
		p.x += (naar.x - p.x) * (1.0 - exp(-15.0 * dt))
		p.y += (naar.y - p.y) * (1.0 - exp(-(7.0 * hard + 1.5) * dt))
		p.y = clampf(p.y, naar.y - 11.0, naar.y + 11.0)      # hij kronkelt, maar je kunt hem blijven lezen
		rij[i]["p"] = p

## Links op het beeld hoort de staart van de sleep, rechts de walvis. Past dat niet samen, dan gaat onder het sturen de walvis voor, en als het kind loslaat de letters.
func _wil_camera() -> float:
	var rechts := maxf(walvis.x + VOOR, boot.x + HALF_BOOT) + 8.0
	var links := boot.x - HALF_BOOT - 6.0
	if not rij.is_empty(): links = minf(links, rij[-1]["p"].x + LetterWissel.kader(rij[-1]["letter"], rij[-1]["n"].vorm, MAAT).position.x - 8.0)
	if bezig == "gooit": return _cam
	if rechts - links <= BREED: return clampf((rechts + links - BREED) * 0.5 + (28.0 if _v.x > 20.0 and rechts - links < BREED - 60.0 else 0.0), rechts - BREED, links)
	return rechts - BREED if stuurt() and _golf.is_empty() and rij.size() < meest else links

func _kijk_mee(dt: float) -> void: _cam += (_wil_camera() - _cam) * (1.0 - exp(-3.2 * dt))

func _kijk_of_er_een_bel_is() -> void:
	if bezig != "" or rij.size() >= meest or not _golf.is_empty(): return
	if rij.any(func(q: Dictionary) -> bool: return q["vlieg"] >= 0.0): return
	for i in bellen.size():
		if bellen[i]["komt"] > 0.0: continue
		var p: Vector2 = bellen[i]["p"]
		var raak := _raakt(p, walvis, 48.0) or _raakt(p, boot, 46.0)
		for q: Dictionary in rij: raak = raak or _raakt(p, q["p"] + Vector2(10, 0), 26.0)
		if raak: return _vang(i)

static func _raakt(p: Vector2, q: Vector2, r: float) -> bool: return Vector2(p.x - q.x, (p.y - q.y) * 1.7).length() < r

func _drijf(dt: float) -> void:
	for b: Dictionary in bellen:
		b["t"] += dt
		b["komt"] = maxf(0.0, b["komt"] - dt)
		if dicht_bij > 0.0: b["p"] = b["p"].move_toward(walvis, dicht_bij * dt)
		elif not Hoofd.rust: b["p"] += _duw(b) * dt
		var x: float = in_beeld(b["p"]).x                    # wat uit beeld drijft komt aan de andere kant weer terug
		if x < -(RONDE - BREED) * 0.5: b["p"].x += RONDE
		elif x > BREED + (RONDE - BREED) * 0.5: b["p"].x -= RONDE
		var n: Bel = b["n"]
		n.position = (b["p"] + Vector2(sin(b["t"] * 0.7) * 3.0, sin(b["t"] * 1.5) * 1.6 - _til(b["p"]))).round()
		n.z_index = clampi(int(b["p"].y), 2, 399)
		n.kijk(walvis - b["p"])
	for lijst: Array in [_deeltjes, _schuim, _ringen, _glas]: for q: Dictionary in lijst: q["t"] += dt
	for q: Dictionary in _deeltjes:
		q["p"] += q["v"] * dt
		q["v"].y += 190.0 * dt
	_deeltjes = _deeltjes.filter(func(q: Dictionary) -> bool: return q["t"] < 0.55)
	_schuim = _schuim.filter(func(q: Dictionary) -> bool: return q["t"] < 1.5)
	_ringen = _ringen.filter(func(q: Dictionary) -> bool: return q["t"] < 1.0)
	_glas = _glas.filter(func(q: Dictionary) -> bool: return q["t"] < 1.5)

## Bellen drijven niet over elkaar heen. En kan er geen letter meer bij, dan drijven ze opzij: de sleep blijft te lezen.
func _duw(b: Dictionary) -> Vector2:
	var p: Vector2 = b["p"]
	var uit := Vector2.ZERO
	for q: Dictionary in bellen: if not is_same(q, b):
		var d := p - (q["p"] as Vector2)
		if d.length() < 54.0: uit += d.normalized() * (54.0 - d.length()) * 0.6
	if rij.size() >= meest or in_golf():
		for q: Vector2 in rij.map(func(k: Dictionary) -> Vector2: return k["p"] + Vector2(12, 0)) + [boot + Vector2(-20, 0), boot + Vector2(20, 0)]:
			var d := p - q
			if absf(d.x) < 46.0 and absf(d.y) < 62.0:         # naar de kant waar plaats is
				var kant := signf(d.y) if d.y != 0.0 else 1.0
				if q.y + 62.0 > laagst() + 12.0: kant = -1.0
				elif q.y - 62.0 < hoogst(): kant = 1.0
				uit.y += kant * (24.0 + (62.0 - d.y * kant) * 1.2)
				if (q.y + 62.0 > laagst() + 12.0) and (q.y - 62.0 < hoogst()): uit.x += 60.0 if d.x > 0.0 else -60.0      # nergens plaats: dan opzij
	uit = uit.limit_length(130.0)
	if p.y + uit.y * 0.1 < hoogst() + 4.0 or p.y + uit.y * 0.1 > laagst() + 12.0: uit.y = 0.0
	return uit

func _leg_neer(dt: float) -> void:
	_w.position.x = -roundf(_cam)
	var bob := sin(_t * 1.7) * 1.3
	_boot.position = (boot + Vector2(0, bob - _til(boot))).round()
	_boot.z_index = clampi(int(boot.y), 2, 399)
	_boot.stap(dt)
	_dier.position = (walvis + Vector2(0, sin(_t * 1.4 + 1.0) * 1.5 - _til(walvis))).round()
	_dier.z_index = clampi(int(walvis.y) + 1, 2, 399)
	_dier.vaart = _v.length()
	_dier.stap(dt)
	_spuit = maxf(0.0, _spuit - dt)
	if _spuit > 0.3: for k in 2: _spetter(walvis + Vector2(-4.0 if _dier.naar_links else 4.0, -30.0), Vector2(randf_range(-34, 34), randf_range(-150, -95)))
	if bezig == "gooit": return
	for i in rij.size():
		var q: Dictionary = rij[i]
		var n: SleepLetter = q["n"]
		q["hop"] = maxf(0.0, q["hop"] - dt * 2.4)
		if q["vlieg"] >= 0.0:
			q["vlieg"] += dt
			var d := clampf(q["vlieg"] / VLIEG_S, 0.0, 1.0)
			q["p"] = _plek_in_rij(i)
			n.position = (q["van"] as Vector2).lerp(q["p"], smoothstep(0.0, 1.0, d)) - Vector2(0, sin(d * PI) * 34.0)
			n.scale = Vector2.ONE / PixelVak.PX * lerpf(IN_BEL / MAAT, 1.0, d)
			n.z_index = 400
			if d >= 1.0: _landt(i)
			continue
		n.scale = Vector2.ONE / PixelVak.PX
		n.position = (q["p"] + Vector2(0, sin(_t * 1.8 - i * 0.7) * 1.2 - _til(q["p"]) - sin(q["hop"] * PI) * 9.0)).round()
		n.z_index = clampi(int(q["p"].y), 2, 399)
		n.kijk(walvis - q["p"] if i == 0 else rij[i - 1]["p"] - q["p"])

# ------------------------------------------------------------------ water, touw en druppels

func _spetter(p: Vector2, v: Vector2) -> void:
	if not Hoofd.rust and _deeltjes.size() < 90: _deeltjes.append({"p": p, "v": v, "t": 0.0, "r": randi_range(1, 2)})

func _spoor(dt: float) -> void:
	_spoor_t -= dt
	var hard := _v.length()
	if hard < 30.0 or _spoor_t > 0.0 or bezig != "": return
	_spoor_t = 0.07
	var kop := walvis + Vector2(signf(_v.x) * 30.0 if absf(_v.x) > 20.0 else 0.0, 0)
	_schuim.append({"p": walvis + Vector2(randf_range(-24, 24), randf_range(-2, 4)), "t": 0.0, "r": 5.0})
	_schuim.append({"p": boot + Vector2(-HALF_BOOT + 6.0, randf_range(-1, 5)), "t": 0.2, "r": 4.0})
	if hard > 80.0: for k in 2: _spetter(kop, Vector2(randf_range(-30, 30) + _v.x * 0.35, randf_range(-90, -45)))
	if hard > 140.0 and randf() < 0.35 and _glas.size() < 9:      # zo hard dat het tegen het glas spat
		_glas.append({"p": Vector2(randf_range(10, BREED - 10), randf_range(water() - 60.0, _zicht.end.y - 40.0)), "t": 0.0, "r": randi_range(3, 7)})
		Geluid.speel("glas_spat", -10.0)
	if wolken: _gaten.append({"p": walvis, "r": 66.0})

func _stap_mist(dt: float) -> void:
	var lijst := [Vector3(in_beeld(walvis).x, walvis.y - 16.0, 70.0), Vector3(in_beeld(boot).x, boot.y - 28.0, 66.0)]
	for i in rij.size(): lijst.append(Vector3(in_beeld(_vak(i).get_center()).x, rij[i]["p"].y - 12.0, 62.0))
	for b: Dictionary in bellen: if b["lantaarn"]: lijst.append(Vector3(in_beeld(b["p"]).x - 9.0, b["p"].y - 24.0, 30.0 + sin(_t * 2.4 + b["t"]) * 3.0))
	for q: Dictionary in _gaten:                             # het groeit langzaam weer dicht
		q["r"] -= dt * 16.0
	_gaten = _gaten.filter(func(q: Dictionary) -> bool: return q["r"] > 14.0).slice(-60)
	for i in range(_gaten.size() - 1, -1, -5): if lijst.size() < 24: lijst.append(Vector3(in_beeld(_gaten[i]["p"]).x, _gaten[i]["p"].y - 14.0, _gaten[i]["r"]))
	var m: ShaderMaterial = _mist.material
	lijst = lijst.slice(0, 24).map(func(g: Vector3) -> Vector3: return g - Vector3(0.0, _mist.position.y, 0.0))
	var alle := PackedVector3Array(lijst)
	alle.resize(24)
	m.set_shader_parameter("gaten", alle)
	m.set_shader_parameter("hoeveel", lijst.size())
	m.set_shader_parameter("tijd", _t)
	m.set_shader_parameter("schuif", _cam * 0.6)

func _draw() -> void:
	var top := water()
	var onder := maxf(360.0, _zicht.end.y + 4.0)
	draw_texture_rect(_verloop(), Rect2(0, top, BREED, onder - top), false)
	for i in 64:                                             # kleine golfjes: dichtbij gaan ze vlugger voorbij
		var d := fposmod(i * 0.6180339, 1.0)
		var y := roundf(top + 5.0 + pow(d, 1.25) * (onder - top - 8.0))
		var x := fposmod(i * 83.0 - _cam * lerpf(0.7, 1.08, d) + sin(_t * 0.6 + i) * 3.0, BREED + 40.0) - 20.0
		var lang := roundf(lerpf(3.0, 13.0, d) * (0.75 + 0.25 * sin(_t * 1.3 + i * 2.0)))
		draw_rect(Rect2(roundf(x), y, lang, 1), _kleur["donker"] * Color(1, 1, 1, 0.55) if i % 3 == 0 else _kleur["schuim"] * Color(1, 1, 1, 0.38 + 0.2 * sin(_t * 1.6 + i)))
		if i % 3 != 0 and d > 0.4: draw_rect(Rect2(roundf(x) + 2.0, y + 1.0, lang - 3.0, 1), _kleur["donker"] * Color(1, 1, 1, 0.35))
	var w := -roundf(_cam)
	for q: Dictionary in _schuim: _ovaal(q["p"] + Vector2(w, 0), q["r"] + q["t"] * 6.0, _kleur["schuim"] * Color(1, 1, 1, 0.6 * (1.0 - q["t"] / 1.5)))
	for q: Dictionary in _ringen: for k in 2:
		var r: float = 3.0 + (q["t"] - k * 0.18) * 26.0
		if r > 3.0: _ring(q["p"] + Vector2(w, 0), r, _kleur["schuim"] * Color(1, 1, 1, 0.9 * (1.0 - q["t"])))
	if not _golf.is_empty(): _teken_golf(top, onder)
	if bezig == "duikt": _ovaal(walvis.lerp(rij[rij.size() / 2]["p"], clampf(_fase_t - 0.2, 0.0, 1.0)) + Vector2(w, 0), 34.0, _kleur["donker"] * Color(1, 1, 1, 0.5))
	# een zacht donker randje onder alles wat drijft
	_ovaal(boot + Vector2(w, 4), 40.0, _kleur["donker"] * Color(1, 1, 1, 0.5), 0.16)
	if bezig == "": _ovaal(walvis + Vector2(w, 1), 40.0, _kleur["schuim"] * Color(1, 1, 1, 0.55), 0.15)
	for i in rij.size(): if rij[i]["vlieg"] < 0.0 and bezig != "gooit":
		var v := _vak(i)
		_ovaal(Vector2(v.get_center().x + w, maxf(v.end.y, rij[i]["p"].y) + 1.0), v.size.x * 0.5, _kleur["donker"] * Color(1, 1, 1, 0.45), 0.18)
	for b: Dictionary in bellen: _ovaal(b["p"] + Vector2(w, 1), 20.0, _kleur["donker"] * Color(1, 1, 1, 0.42), 0.22)

## Een brede deining, die van voren naar achteren onder alles door rolt: schuim op zijn kop, licht ervoor en donker erachter.
func _teken_golf(top: float, onder: float) -> void:
	for y in range(int(top) + 5, int(onder), 2):
		var d := (y - top) / (onder - top)
		var x := roundf(_golf_x(y) - _cam + sin(y * 0.09 + _t * 2.0) * 3.0)
		var b := lerpf(6.0, 30.0, d)
		for q: Array in [[-0.9, 0.9, "ver", 0.35], [-0.5, 0.55, "ver", 0.75], [0.05, 1.0, "donker", 0.3], [0.05, 0.55, "donker", 0.4]]: draw_rect(Rect2(roundf(x + b * q[0]), y, roundf(b * q[1]), 2), _kleur[q[2]] * Color(1, 1, 1, q[3]))
		draw_rect(Rect2(x - roundf(1.0 + 2.0 * d), y, roundf(2.0 + 4.0 * d) + (y / 2) % 3, 2), _kleur["schuim"] * Color(1, 1, 1, 0.9))

## Van ver naar dichtbij: de drie kleuren lopen korrel voor korrel in elkaar over.
var _zee_: ImageTexture
func _verloop() -> ImageTexture:
	if _zee_ != null: return _zee_
	var b := Image.create_empty(int(BREED), 190, false, Image.FORMAT_RGBA8)
	var rijen: Array = [_kleur["ver"], (_kleur["ver"] as Color).lerp(_kleur["midden"], 0.5), _kleur["midden"], (_kleur["midden"] as Color).lerp(_kleur["dichtbij"], 0.5), _kleur["dichtbij"]]
	for y in 190:
		var d := y / 189.0 * 4.6 - 0.2
		for x in int(BREED):
			var korrel := (((x / 3 + y * 2) % 4) + (y % 2) * 0.5) / 4.0 - 0.5      # liggende streepjes, zoals water
			if y >= 9 or (y + 1) / 10.0 > korrel + 0.5: b.set_pixel(x, y, rijen[clampi(roundi(d + korrel * 0.55), 0, 4)])      # bovenaan loopt het over in het water van de plek
	_zee_ = ImageTexture.create_from_image(b)
	return _zee_

func _ovaal(m: Vector2, half: float, kleur: Color, plat := 0.3) -> void:
	var h := maxi(1, roundi(half * plat))
	for y in range(-h, h + 1):
		var b := roundf(half * sqrt(maxf(0.0, 1.0 - pow(y / (h + 0.5), 2.0))))
		draw_rect(Rect2(roundf(m.x) - b, roundf(m.y) + y, b * 2.0, 1), kleur)

func _ring(m: Vector2, r: float, kleur: Color) -> void:
	var l := PackedVector2Array()
	for i in 25: l.append(m + Vector2(cos(i * TAU / 24.0) * r, sin(i * TAU / 24.0) * r * 0.42))
	draw_polyline(l, kleur, 1.0)

const LIJN := {"rand": Color("5b3a2c"), "vol": Color("d9b27c")}

## Van de walvis naar de boeg, van de achtersteven naar de eerste letter, en over elk gat. En de handen.
func _teken_touw() -> void:
	if bezig == "":
		var vast := walvis + Vector2(0.0, -_til(walvis))
		vast += Vector2(26.0 if _dier.naar_links == false else -26.0, -7.0) if not _dier.naar_links else Vector2(-28.0, -7.0)
		var boeg := boot + Vector2(HALF_BOOT - 4.0, -12.0 - _til(boot))
		if not _dier.naar_links: vast = walvis + Vector2(-30.0, -5.0 - _til(walvis))
		_lijn(boeg, vast, clampf(22.0 - boeg.distance_to(vast) * 0.5, 0.0, 12.0))
	if bezig == "gooit": return
	for i in rij.size():
		if rij[i]["vlieg"] >= 0.0: continue
		var n: SleepLetter = rij[i]["n"]
		var y := Plekjes.LIJN * MAAT
		var voor: SleepLetter = rij[i - 1]["n"] if i > 0 else null
		if i > 0 and voor.links != Vector2.INF and n.rechts != Vector2.INF: continue
		var van := boot + Vector2(-HALF_BOOT + 3.0, -10.0 - _til(boot)) if i == 0 else voor.position + Vector2(LetterWissel.kader(voor.letter, voor.vorm, MAAT).get_center().x, y)
		_lijn(van, n.position + Vector2(LetterWissel.kader(n.letter, n.vorm, MAAT).get_center().x, y), 2.0)

func _lijn(a: Vector2, b: Vector2, zak: float) -> void:
	var l := PackedVector2Array()
	for i in 13: l.append((a.lerp(b, i / 12.0) + Vector2(0, sin(i / 12.0 * PI) * zak)).round())
	_touw.draw_polyline(l, LIJN["rand"], 3.0)
	_touw.draw_polyline(l, LIJN["vol"], 1.0)

func _teken_spat() -> void:
	var w := -roundf(_cam)
	_spat.draw_set_transform(Vector2(w, 0))
	for q: Dictionary in _deeltjes: _spat.draw_texture(SleepBeeld.druppel(q["r"]), (q["p"] as Vector2).round() - Vector2.ONE * q["r"])
	_spat.draw_set_transform(Vector2.ZERO)
	for q: Dictionary in _glas:
		var a := clampf((1.5 - q["t"]) * 2.0, 0.0, 1.0)
		_spat.draw_texture(SleepBeeld.spat(q["r"]), (q["p"] + Vector2(0, maxf(0.0, q["t"] - 0.4) * 34.0)).round(), Color(1, 1, 1, a))

## De hand tussen twee letters rekt mee als ze niet even hoog drijven.
func _teken_armen() -> void:
	if bezig == "gooit": return
	for i in range(1, rij.size()):
		var a: SleepLetter = rij[i - 1]["n"]
		var b: SleepLetter = rij[i]["n"]
		if rij[i]["vlieg"] >= 0.0 or a.links == Vector2.INF or b.rechts == Vector2.INF: continue
		var van := a.position + a.links
		var naar := b.position + b.rechts
		var al := clampf(1.0 - maxf(a._ver_over(), b._ver_over()), 0.0, 1.0)      # allebei hebben ze hun arm al zover uit
		if al < 0.35: continue
		naar = van.lerp(naar, al)
		var n := maxi(3, ceili(van.distance_to(naar)))
		var verf: Dictionary = LetterWissel.VERF["goud"]
		var dik: int = a._dik
		for laag: Array in [[dik, "rand", Vector2.ZERO, 3], [dik - 1, "diep", Vector2.ZERO, 0], [dik - 2, "vol", Vector2(0, -1), 0]]:
			var r := maxi(1, laag[0])
			var t := Schrift.rondje(r, verf[laag[1]])
			for k in range(laag[3], n + 1 - laag[3]):
				var d := k / float(n)
				var p := van.lerp(naar, d)
				p.y = lerpf(van.y, naar.y, smoothstep(0.0, 1.0, d))
				_arm.draw_texture(t, (p + laag[2] - Vector2(r, r)).round())

# ------------------------------------------------------------------ wie er drijft

class Bel extends Node2D:
	var letter: SleepLetter
	var lantaarn := false
	var _klapt := -1.0
	func zet(l: String) -> void:
		letter = SleepLetter.nieuw(l, SleepZee.IN_BEL)
		var k := LetterWissel.kader(l, "los", SleepZee.IN_BEL)
		letter.position = (Vector2(8, -21) if lantaarn else Vector2(0, -SleepBeeld.BEL + 1)) - k.get_center().round()
		letter.stil = true
		add_child(letter)
	func geef_letter() -> SleepLetter:
		var naam := letter.letter
		letter.queue_free()
		letter = null
		return SleepLetter.nieuw(naam, SleepZee.MAAT)
	func kijk(p: Vector2) -> void: if letter != null: letter.kijk(p)
	func plop() -> void:
		if Hoofd.rust: return queue_free()
		_klapt = 0.0
		queue_redraw()
	func _process(delta: float) -> void:
		if _klapt < 0.0: return
		_klapt += delta
		queue_redraw()
		if _klapt > (0.18 if not lantaarn else 1.6): queue_free()
	func _draw() -> void:
		if lantaarn:
			var weg := clampf(1.6 - _klapt, 0.0, 1.0) if _klapt >= 0.0 else 1.0
			draw_texture_rect(TekenLicht.gloed(), Rect2(-36, -54, 62, 62), false, Color(1.0, 0.85, 0.4, 0.75 * weg))
			draw_texture(SleepBeeld.lantaarnboot(), Vector2(-22, -39), Color(1, 1, 1, weg))
			return
		var s := 1.0 + maxf(0.0, _klapt) * 2.2
		draw_set_transform(Vector2(0, -SleepBeeld.BEL), 0.0, Vector2(s, s))
		draw_texture(SleepBeeld.bel(), -Vector2.ONE * (SleepBeeld.BEL + 0.5), Color(1, 1, 1, 1.0 - clampf(_klapt / 0.18, 0.0, 1.0)))

class WalvisNode extends Node2D:
	var naar_links := false
	var duik := 0.0
	var vaart := 0.0
	var staart := 0.0
	var staart_x := 0.0
	var knijpt := 0.0
	var _t := 0.0
	var _knip := 2.0
	var _kant := 1.0
	func stap(dt: float) -> void:
		_t += dt * (1.0 + vaart / 60.0)
		_knip -= dt
		knijpt = maxf(0.0, knijpt - dt)
		if _knip < -0.14: _knip = randf_range(2.0, 5.0)
		_kant = move_toward(_kant, -1.0 if naar_links else 1.0, dt * 7.0) if not Hoofd.rust else (-1.0 if naar_links else 1.0)
		queue_redraw()
	func _draw() -> void:
		var zak := roundi(duik * 34.0)
		var k := _kant if absf(_kant) > 0.25 else 0.25 * (1.0 if _kant >= 0.0 else -1.0)
		if Platen.heeft("figuren", "walvis/ver#0"):              # de echte, uit beeld/figuren18
			if duik < 1.0:
				draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, 1.0))
				var q := Platen.plaat("figuren", "walvis/ver_duik#%d" % mini(2, int(duik * 3.0)) if duik > 0.02 else "walvis/ver_blij#0" if knijpt > 0.0 or _knip < 0.0 else "walvis/ver#%d" % (int(_t * 3.0) % 4))
				draw_texture(q.tex, q.schuif)
				draw_set_transform(Vector2.ZERO)
			return _teken_staart()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, 1.0))
		var s := SleepBeeld.staart(true)
		var op := clampi(roundi(9.0 + sin(_t * 2.6) * 5.0) - zak, 0, s.get_height())
		if op > 0: draw_texture_rect_region(s, Rect2(-52, -op - 1, s.get_width(), op), Rect2(0, 0, s.get_width(), op))
		var w := SleepBeeld.walvis(0.0 if _knip < 0.0 or knijpt > 0.0 else 1.0)
		var hoog := SleepBeeld.WALVIS_VOET.y + 1.0 - zak
		if hoog > 0.0: draw_texture_rect_region(w, Rect2(-SleepBeeld.WALVIS_VOET.x, -hoog + 1.0, SleepBeeld.WALVIS.x, hoog), Rect2(0, 0, SleepBeeld.WALVIS.x, hoog))
		draw_set_transform(Vector2.ZERO)
		_teken_staart()
	func _teken_staart() -> void:
		if staart > 0.02:
			var g := SleepBeeld.staart()
			var h := roundf(staart * g.get_height())
			draw_texture_rect_region(g, Rect2(roundf(staart_x) - 35.0, -h, g.get_width(), h), Rect2(0, 0, g.get_width(), h))

class BootNode extends Node2D:
	var blij := 0.0
	var qamar := false
	var _t := 0.0
	func stap(dt: float) -> void:
		blij = maxf(0.0, blij - dt)
		_t += dt
		queue_redraw()
	static func _dier(wie: String, houding: String) -> Platen.Plaat:
		var vest := wie + "@zwemvest"
		return Platen.dier(vest if ResourceLoader.exists("res://beeld/dieren/%s.png" % vest) else wie, houding, 0)
	func _draw() -> void:
		var op := roundf(absf(sin(blij * 12.0)) * 3.0) if blij > 0.0 else 0.0
		var wie := [["konijn", "zit", -20.0], ["stip", "blijA" if blij > 0.0 else "zit", 19.0]]
		if qamar: wie = [["ooievaar", "rust", -4.0], ["konijn", "zit", -24.0], ["stip", "blijA" if blij > 0.0 else "zit", 22.0]]
		for q: Array in wie:
			var p := _dier(q[0], q[1])
			if p == null: continue
			var hoog := minf(p.maat().y, -p.schuif.y + 8.0)      # wat onder de boot uit zou steken valt weg
			draw_texture_rect_region(p.tex, Rect2(Vector2(q[2], -9.0 - op) + p.schuif, Vector2(p.maat().x, hoog)), Rect2(0, 0, p.maat().x, hoog))
		draw_texture(SleepBeeld.boot(), -SleepBeeld.BOOT_VOET)
