# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dak/torenraam.gd"
## Het raam in de toren van dichtbij, in de nacht van verhaal 4 (docs/VERHAAL-4.md, hoofdstukje 5, stap 4): nu gaat het open. Alles van torenraam.gd werkt hier ook; de platen komen uit
## gereedschap/kunst/plekken/dak/torenraam4.gd.
##   const Torenzwaai := preload("res://plekken/dak/torenzwaai.gd")
##   var t := await Torenzwaai.ga(r)       op het dak: het beeld gaat langzaam naar de toren. Het lichtje staat stil (toren#half)
##   await t.raam_open()                   het raam gaat open, en er komt een klein, oud kopje uit, met een rond schild erachter
##   await t.leest()                       hij kijkt naar jouw bord, en leest het
##   await t.zwaait()                      heel langzaam gaat er een poot omhoog, en dan zwaait hij, tot je t.stil() zegt
##   t.stil()                              hij houdt op, met zijn poot weer op de vensterbank
##   await t.raam_dicht()                  het raam gaat zacht weer dicht
##   await t.dicht()                       terug naar het dak; in de toren brandt het lichtje nog
## Op een tablet is de bovenkant van het dak niet te zien, en daar zou zijn raam zijn: dan zakt het zo ver als nodig (`omlaag`, in torenraam.gd), ook als het toestel draait.
## Hij heeft geen naam en geen stem. Van wie hij is weet het verhaal pas veel later.

const STAAT := Vector2(133, 175)       ## midden op de vensterbank
const BOVENKANT := 80.0                ## de rij waar zijn raam begint, met de luikjes open
const DUIKT := 86.0                    ## zo ver zit hij eerst onder de vensterbank

var raam := 0                          ## 0 dicht, 1 half, 2 open
var wie := ""                          ## zijn plaat; "" = hij is er niet
var zakt := DUIKT
var zwaait_nu := false

static func ga(regie: Regie) -> Control:
	var t: Control = load("res://plekken/dak/torenzwaai.gd").new()
	t.r = regie
	t.name = "torenzwaai"
	t.z_index = 4010
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.position = Vector2(0, -180)
	t.size = Vector2(270, 720)
	if not regie.op_plek(): return t
	regie.beeld("toren", "toren#half")
	regie.zoom("toren_4")                              # zo staat Stip er helemaal op, of helemaal niet
	await regie.pauze(1.6)
	if not regie.op_plek(): return t
	regie.wereld.toneel().add_child(t)
	regie.zoom("")
	await t._zacht(0.0, 1.0)
	return t

func _bovenkant() -> float: return BOVENKANT

func raam_open() -> void:
	if not is_inside_tree(): return
	r.hoor("beddeurtje_open")
	for k: int in [1, 2]:
		raam = k
		await r.pauze(0.22)
	wie = "kijkt"
	r.beeld("toren", "toren#half_schim")
	await _schuif(DUIKT, 0.0, 1.5)
	await r.pauze(0.4)

func leest() -> void:
	if not is_inside_tree(): return
	for s: String in ["dicht", "leest"]:
		wie = s
		await r.pauze(0.25 if s == "dicht" else 1.5)

func zwaait() -> void:
	if not is_inside_tree(): return
	r.beeld("toren", "toren#half_zwaai", true)
	for i in range(1, 4):                                    # heel langzaam
		wie = "poot%d" % i
		await r.pauze(0.45)
	zwaait_nu = true
	await r.pauze(1.6)

func stil() -> void:
	zwaait_nu = false
	wie = "kijkt"

func raam_dicht() -> void:
	if not is_inside_tree(): return
	stil()
	await _schuif(0.0, DUIKT, 1.2)
	wie = ""
	r.beeld("toren", "toren#half")
	r.hoor("beddeurtje_dicht")
	for k: int in [1, 0]:
		raam = k
		await r.pauze(0.22)

func dicht() -> void:
	if not is_inside_tree(): return
	r.beeld("toren", "toren#half")
	await _zacht(1.0, 0.0)
	queue_free()

func _schuif(van: float, naar: float, s: float) -> void:
	zakt = naar
	if Hoofd.rust: return
	zakt = van
	var t := create_tween()
	t.tween_property(self, "zakt", naar, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), s + 1.0)

func _draw() -> void:
	var flakkert := 1.0 if Hoofd.rust else 0.97 + 0.03 * sin(_t * 5.3) * sin(_t * 2.1)
	_teken("torenraam#binnen", Vector2(0, TOP), DONKER.lerp(Color.WHITE, licht * flakkert))
	if wie != "" and zakt > 0.5: _hem()                       # hij komt nog omhoog: de muur en de vensterbank zitten ervoor
	_teken("torenraam4#%d" % raam, Vector2(0, TOP))
	var muur := Platen.ding("dak", "torenwand")
	for i in range(-5, 11): if i < 0 or i > 2: draw_texture(muur.tex, Vector2(0, TOP + omlaag + i * STROOK) - position)
	_teken("torenraam#gloed", Vector2(0, TOP), Color(1, 1, 1, licht * flakkert))
	if wie != "" and zakt <= 0.5: _hem()

func _hem() -> void:
	var naam := wie
	if zwaait_nu: naam = "zwaait%d" % (int(_t * 1.7) % 2)     # traag: hij is oud
	elif wie == "kijkt" and fmod(_t, 3.6) < 0.16: naam = "dicht"
	_teken("torenraam4#" + naam, STAAT + Vector2(0, roundf(zakt)))
