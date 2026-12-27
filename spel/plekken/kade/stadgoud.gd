# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De stad krijgt haar naam terug (docs/VERHAAL-5.md, hoofdstukje 5, stap 2): op de kade zie je geen daken, dus het beeld gaat even omhoog. Het goud begint bij het grote bord en loopt over alle daken, tot boven op
## de berg. Elk bord dat aangaat heeft zijn eigen toon, van dichtbij naar heel ver. De platen komen uit gereedschap/kunst/plekken/kade/stadgoud.gd.
##   const Stadgoud := preload("res://plekken/kade/stadgoud.gd")
##   await Stadgoud.loopt(r)            het hele stukje, en dan terug naar de kade
##   var s := await Stadgoud.open(r)    los: open, await s.goud(), await s.dicht(). Zo kan er iets gezegd worden terwijl het goud er nog ligt ("Zo heet deze stad!")
## Zolang het er is doet een tik niets.

const KOMT_S := 0.7
const DUUR := 6.0
const BORD := Vector2(57, 323)            ## het midden van het grote bord ...
const BORDMAAT := Vector2(72, 32)         ## ... en zoveel plaats is er voor de naam
const VER := 372.0                        ## zo ver ligt de bel op de berg
const TONEN := 12                         ## zoveel tonen klinken er onderweg, van laag en dichtbij naar hoog en ver
const BOVEN := 36.0                       ## de bovenste rij die te zien moet zijn (de balk van de bel) ...
const ONDER := 348.0                      ## ... en de onderste (de lijst van het bord)
const LADDER := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 28]

var r: Regie
var ver := 0.0:                           ## zo ver is het goud, in kunstpixels vanaf het bord
	set(w):
		ver = w
		(material as ShaderMaterial).set_shader_parameter("ver", w)
var _klonk := 0

static func open(regie: Regie) -> Control:
	var s: Control = load("res://plekken/kade/stadgoud.gd").new()
	s.r = regie
	s.name = "stadgoud"
	s.z_index = 4010                      # voor alles op de kade
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = Vector2(0, -120)
	s.size = Vector2(270, 480)
	var m := ShaderMaterial.new()
	m.shader = load("res://plekken/kade/stadgoud.gdshader")
	s.material = m
	var goud := Platen.ding("kade", "stadgoud#goud")
	m.set_shader_parameter("goud", goud.tex.atlas)
	var maat := Vector2(goud.tex.atlas.get_size())
	m.set_shader_parameter("schuif", (goud.tex.region.position - Platen.ding("kade", "stadgoud#nacht").tex.region.position) / maat)
	m.set_shader_parameter("bord", BORD + Vector2(0, 120))
	if not regie.op_plek(): return s
	var o := Opschrift.maak("manaara", {"midden": [BORD.x, BORD.y + 120], "breed": BORDMAAT.x, "hoog": BORDMAAT.y, "helling": 0.0, "heel": true})
	o.wakker()
	o.z_index = 1
	s.add_child(o)
	regie.wereld.toneel().add_child(s)
	s._kijk(0.0)
	await s._zacht(0.0, 1.0)
	return s

static func loopt(regie: Regie) -> void:
	var s := await open(regie)
	await s.goud()
	await s.dicht()

## Waar het beeld is: 0 = bij het bord, 1 = bij de berg. Past alles op het scherm, dan staat het stil; op een kleine telefoon en op een tablet klimt het beeld met het goud mee omhoog.
func _kijk(t: float) -> void:
	var w: Scherm = r.wereld
	var nul: float = w.op_scherm(Vector2.ZERO).y
	var rij: float = w.op_scherm(Vector2(0, 100)).y - nul      # honderd rijen, in eenheden
	var top := -nul * 100.0 / rij
	var onder: float = (r.paneel.position.y - nul) * 100.0 / rij
	position.y = -120.0 + roundf(lerpf(minf(0.0, onder - ONDER), maxf(minf(0.0, onder - ONDER), top - BOVEN), t))

func goud(s := DUUR) -> void:
	if not is_inside_tree(): return
	r.hoor("goud_loopt")
	if Hoofd.rust: ver = VER
	else:
		var t := create_tween()
		t.tween_property(self, "ver", VER, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await r.tot(func() -> bool: return not t.is_running(), s + 1.0)
	await r.pauze(1.2)                    # en dan is het even stil

func _process(_delta: float) -> void:
	if ver > 0.0 and r != null and r.op_plek(): _kijk(smoothstep(0.12, 0.95, ver / VER))
	if _klonk < TONEN and ver >= VER * (_klonk + 0.6) / TONEN:
		if not Hoofd.rust: Geluid.toon("bord_aan", LADDER[_klonk], -1.2 * _klonk)
		_klonk += 1

func dicht() -> void:
	if not is_inside_tree(): return
	await _zacht(1.0, 0.0)
	queue_free()

func _zacht(van: float, naar: float) -> void:
	modulate.a = naar
	if Hoofd.rust: return
	modulate.a = van
	var t := create_tween()
	t.tween_property(self, "modulate:a", naar, KOMT_S)
	await r.tot(func() -> bool: return not t.is_running(), 1.6)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 270, 121), Color("#161C48"))       # wat er op een lange telefoon nog boven zit: lucht
	var q := Platen.ding("kade", "stadgoud#nacht")
	draw_texture(q.tex, Vector2(0, 120) + q.schuif)
