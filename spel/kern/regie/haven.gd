# SPDX-License-Identifier: GPL-3.0-or-later
class_name Haven
extends RefCounted
## De zeilbootjes van een plek: ze wachten op zee, varen binnen, en liggen er nog als het kind straks terugkomt, ook als het spel intussen dicht was. Hoort bij de reis
## (reis.gd); een hoofdstukje gebruikt `r`:
##   r.zet_bootje("baa", "bananen", 0)               in de functie van de plek, elke keer als het kind er binnenkomt. 0 = de eerste plaats in `boot.wacht` van <plek>.json.
##                                                   Kwam hij al binnen, dan ligt hij aan de kade. Met false erachter ligt er geen doek over de lading
##   var b := await r.vaart_binnen("baa", 0)         hij vaart naar ligplaats 0, legt aan, en het doek gaat eraf. Roepen doet het hoofdstukje eerst zelf. Is hij al onderweg, zet dan
##                                                   zijn s en de rest van zijn weg erachter: r.vaart_binnen("daal", 2, 0.9, [[99, 173], [87, 174]])
##   await r.uitladen(b)                             wat er aan dek ligt vliegt naar de tas; daarna is hij leeg
##   await r.uitladen(b, "bankje")                   ... of naar het ding `bankje` op de plek, dat er tot dan nog niet is: te groot voor de tas
## Ging het kind intussen weg, dan geeft vaart_binnen null, en doet uitladen niets.

const VAART_S := 3.2
const DOEK_S := 0.4                    ## s: eerst hoor en zie je het doek eraf gaan, dan pas zegt iemand wat eronder ligt
const LAND_S := 0.75                   ## s: zo lang vliegt iets van het dek naar zijn plek aan wal

var r: Regie
var binnen := {}                       ## "kade/baa" -> {"nr", "lading"}: deze liggen aan de kade

func _init(regie: Regie) -> void: r = regie

func _sleutel(letter: String) -> String: return "%s/%s" % [r.reis.plek, letter]

func zet_bootje(letter: String, lading: String, nr: int, doek := true) -> Bootje:
	if not r.op_plek(): return null
	var b := Bootje.maak(letter, r.punten["boot"])
	var ligt: Dictionary = binnen.get(_sleutel(letter), {})
	b.lading = ligt.get("lading", lading)
	b.doek = doek and ligt.is_empty() and not lading in ["leeg", "nacht"]
	b.wakker = not ligt.is_empty() or Staat.is_thuis(letter)
	var p: Array = r.punten["boot"]["wacht"][nr] if ligt.is_empty() else r.punten["boot"]["lig"][int(ligt["nr"])]
	b.position = Vector2(p[0], p[1])
	if p.size() > 2: b.maat = float(p[2])                    # het ene wacht dichtbij, het andere heel ver weg
	b.z_index = 2 + nr if ligt.is_empty() else r.wereld.laag(b.position) - 1
	_blik_op_zee()
	r.wereld.toneel().add_child(b)
	r.bootjes = r.bootjes.filter(func(q: Variant) -> bool: return is_instance_valid(q))
	r.bootjes.append(b)
	return b

## Met twee rijen in de tas (vanaf verhaal 2) schuift een tablet de plek verder omhoog, en van wie achteraan op zee wacht viel dan het lichtje uit beeld. Heeft de plek daarvoor een
## eigen blik op zee (`zoom.zee_2`), dan geldt die zolang het kind hier is.
func _blik_op_zee() -> void:
	var z: Dictionary = r.kade.get("zoom", {})
	if Paneel.rijen().size() > 1 and z.has("zee_2"): r.kade = r.kade.merged({"zoom": z.merged({"zee": z["zee_2"]}, true)}, true)

func vaart_binnen(letter: String, nr: int, s := VAART_S, weg: Array = []) -> Bootje:
	var hier := r.bootjes.filter(func(q: Variant) -> bool: return is_instance_valid(q) and q.letter == letter)
	if not r.op_plek() or hier.is_empty(): return null
	var b: Bootje = hier[0]
	var boot: Dictionary = r.punten["boot"]
	if weg.is_empty(): r.hoor("bootje_vaart")
	r.zoom_uit_na(1.3)
	await b.vaar(weg if not weg.is_empty() else boot["vaart"][nr] if boot.has("vaart") else [boot["lig"][nr]], s)
	if not r.op_plek() or not is_instance_valid(b): return null
	b.z_index = r.wereld.laag(b.position) - 1
	r.hoor("bootje_aan")
	binnen[_sleutel(letter)] = {"nr": nr, "lading": b.lading}
	await r.pauze(0.3)
	if not r.op_plek() or not is_instance_valid(b): return null
	if not b.doek: return b
	r.hoor("doek")
	b.doek = false
	r.wereld.deeltjes().strooi("ster", b.dek(), 8, 12.0)
	await r.pauze(DOEK_S)
	return b if r.op_plek() and is_instance_valid(b) else null

func uitladen(b: Variant, naar := "") -> void:
	if not r.op_plek() or not is_instance_valid(b) or b.lading == "leeg": return
	if naar == "": await r.krijg(b.lading, b.dek())
	else: await _aan_wal(b, naar)
	if not is_instance_valid(b): return
	b.lading = "leeg"
	if binnen.has(_sleutel(b.letter)): binnen[_sleutel(b.letter)]["lading"] = "leeg"

## De lading gaat met een boog van het dek naar het ding `naar`: klein als op het bootje, en onderweg zo groot als het daar is. Dan staat het er, ook als het kind straks terugkomt.
func _aan_wal(b: Bootje, naar: String) -> void:
	var plek := r.reis.plek
	var q := Platen.ding(plek, naar)
	if not Hoofd.rust and q != null:
		var s := Sprite2D.new()
		s.texture = q.tex
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.z_index = r.wereld.VOOR + 5
		s.material = r.wereld.licht_voor(false)
		r.wereld.toneel().add_child(s)
		var van := b.dek()
		var tot: Vector2 = r.wereld.ding_px(naar) + q.schuif + q.maat() * 0.5
		var klein := 24.0 / q.maat().x                       # zo breed is wat er aan dek ligt
		b.lading = "leeg"
		r.hoor("zwiep")
		var t := s.create_tween()
		t.tween_method(func(d: float) -> void:
			s.position = (van.lerp(tot, d) - Vector2(0.0, sin(d * PI) * 34.0)).round()
			s.scale = Vector2.ONE * lerpf(klein, 1.0, minf(1.0, d * 1.6)), 0.0, 1.0, LAND_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await r.tot(func() -> bool: return not t.is_running(), LAND_S * 3.0)
		if not r.op_plek() or r.reis.plek != plek: return
		s.queue_free()
	r.beeld(naar, naar)
	r.hoor("plof")
	r.wereld.deeltjes().strooi("stof", r.wereld.vlak_van(naar).get_center() + Vector2(0.0, r.wereld.vlak_van(naar).size.y * 0.4), 6, 24.0)
