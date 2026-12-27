# SPDX-License-Identifier: GPL-3.0-or-later
extends Sprite2D
## Zayn de bij: klein leven zonder stem, op elke plek (verhaal 4). Hij hangt boven de goot van Zaaj, zit op zijn lichtje, op de rand van de wasmand of in een mast, en vliegt van het een naar het ander.
##   const Zayn := preload("res://ui/zayn.gd")
##   var bij := Zayn.maak(r.wereld, Vector2(250, 142))       hij hangt en zoemt; dat punt is het midden van zijn lijf
##   await bij.vliegt(Vector2(120, 60), 1.0)                 met een lus erin. Hij kijkt de kant op die hij op gaat
##   bij.zit(Vector2(250, 138))                              dat punt is waar hij op zit: de bovenkant van het lichtje, een rand, de top van een mast
##   bij.rijdt_mee(bootje, Vector2(9, -21))                 hij zit op een bootje (dat punt telt vanaf zijn voetpunt, voor `maat`), en vaart en deint mee. Is het bootje weg, dan is hij dat ook
##   In het winkeltje en op de wasmand hoeft dat niet zelf: Winkeltje.zayn(r) en Strand.zayn(r, bootje) zetten hem goed, ook voor de plank langs
##   bij.hangt()   bij.blij()   bij.kijkt = -1.0             weer omhoog op dezelfde plek; even blij, ook als hij zit; naar links
##   bij.vlak()                                              waar een vinger hem raakt, in kunstpixels: ruim, want hij is klein
##   var h := Zayn.maak(r.wereld, punt, INF, "zafir")       Zafir de hommel (verhaal 7) kan precies hetzelfde. h.licht = true: hij licht bij, met een lichtje onder zijn buik (alleen als hij hangt of vliegt)
## Een geluid maakt hij niet zelf: dat doet het verhaal.
## Of het Zayn blijft kiest de eigenaar nog. Komt er iets anders boven de goot, verander dan WIE (een vel in beeld/dieren met hangtA, hangtB, zit, blijA, blijB en zit_blij); de aanroepen blijven.
const WIE := "zayn"
const VLEUGEL := 0.07                  ## s per slag
const TIK := Vector2(36, 36)

var wie := WIE                         ## een ander die net zo vliegt: "zafir", de hommel (verhaal 7)
var licht := false:                    ## Zafir hangt met een lichtje onder zijn buik
	set(w):
		licht = w
		if _wereld != null: _toon()

var kijkt := 1.0:
	set(w):
		kijkt = w
		scale.x = signf(w)
var zittend := false
var _punt := Vector2.ZERO
var _t := 0.0
var _blij := 0.0
var _wereld: Scherm
var _reis: Tween
var _laag := 0                         ## zijn eigen laag; op een bootje heeft hij die van het bootje
var _bootje: Bootje
var _op := Vector2.ZERO

static func maak(wereld: Scherm, punt: Vector2, laag := INF, wie_ := WIE) -> Sprite2D:
	var b := (load("res://ui/zayn.gd") as GDScript).new() as Sprite2D
	b._wereld = wereld
	b.wie = wie_
	b.centered = false
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b._laag = wereld.laag(Vector2(punt.x, punt.y if laag == INF else laag))
	b.material = wereld.licht_voor()
	wereld.toneel().add_child(b)
	b.hangt(punt)
	return b

func hangt(punt := Vector2.INF) -> void:
	if punt != Vector2.INF: _punt = punt
	zittend = false
	_stap_af()
	_toon()

func zit(punt := Vector2.INF) -> void:
	if punt != Vector2.INF: _punt = punt
	zittend = true
	_stap_af()
	_toon()

func rijdt_mee(b: Bootje, op: Vector2) -> void:
	_stap_af()
	_bootje = b
	_op = op
	zittend = true
	b.tree_exiting.connect(queue_free)
	_toon()

func _stap_af() -> void:
	if is_instance_valid(_bootje) and _bootje.tree_exiting.is_connected(queue_free): _bootje.tree_exiting.disconnect(queue_free)
	_bootje = null
	z_index = _laag

func blij(s := 1.6) -> void:
	_blij = s
	_toon()

func plek() -> Vector2: return _punt
func vlak() -> Rect2: return Rect2(_punt - TIK * 0.5 - Vector2(0, 5.0 if zittend else 0.0), TIK)

## Naar een ander punt, met een lus onderweg. In de rust-stand is hij er meteen. Geeft pas terug als hij er is; hij hangt dan.
func vliegt(naar: Vector2, s := 0.9) -> void:
	if _reis != null: _reis.kill()
	zittend = false
	_stap_af()
	var van := _punt
	if absf(naar.x - van.x) > 2.0: kijkt = signf(naar.x - van.x)
	if Hoofd.rust or not is_inside_tree():
		hangt(naar)
		return
	var lus := minf(14.0, van.distance_to(naar) * 0.2)
	_reis = create_tween()
	_reis.tween_method(func(t: float) -> void:
		var q := van.lerp(naar, t)
		_punt = q + Vector2(sin(t * TAU) * lus, (cos(t * TAU) - 1.0) * lus)
		_toon(), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _reis.finished

func _process(delta: float) -> void:
	if Hoofd.rust:
		if is_instance_valid(_bootje): _toon()
		return
	_t += delta
	_blij = maxf(0.0, _blij - delta)
	_toon()

func _toon() -> void:
	if is_instance_valid(_bootje):
		_punt = _bootje.position + (_op + Vector2(0, _bootje.gegevens["deint"][_bootje._beeldje()])) * _bootje.maat
		z_index = _bootje.z_index + 1
	var slag := "AB"[int(_t / VLEUGEL) % 2]
	var naam := ("zit_blij" if _blij > 0.0 else "zit_dicht" if fposmod(_t, 3.9) > 3.76 else "zit") if zittend else ("blij" if _blij > 0.0 else "licht" if licht and wie == "zafir" else "hangt") + slag
	var q := Platen.plaat("dieren", "%s/%s/0" % [wie, naam])
	if q == null: return
	texture = q.tex
	offset = q.schuif
	position = _punt.round() + (Vector2.ZERO if zittend else Vector2(0, roundf(sin(_t * 3.4) * 1.4)))
