# SPDX-License-Identifier: GPL-3.0-or-later
class_name Haven
extends RefCounted
## De zeilbootjes van een plek: ze wachten op zee, varen binnen, en liggen er nog als het kind straks terugkomt, ook als het spel intussen dicht was. Hoort bij de reis
## (reis.gd); een hoofdstukje gebruikt `r`:
##   r.zet_bootje("baa", "bananen", 0)               in de functie van de plek, elke keer als het kind er binnenkomt. 0 = de eerste plaats in `boot.wacht` van <plek>.json.
##                                                   Kwam hij al binnen, dan ligt hij aan de kade. Met false erachter ligt er geen doek over de lading
##   var b := await r.vaart_binnen("baa", 0)         hij vaart naar ligplaats 0, legt aan, en het doek gaat eraf. Roepen doet het hoofdstukje eerst zelf
##   await r.uitladen(b)                             wat er aan dek ligt vliegt naar de tas; daarna is hij leeg
## Ging het kind intussen weg, dan geeft vaart_binnen null, en doet uitladen niets.

const VAART_S := 3.2
const DOEK_S := 0.4                    ## s: eerst hoor en zie je het doek eraf gaan, dan pas zegt iemand wat eronder ligt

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
	b.z_index = 2 + nr if ligt.is_empty() else r.wereld.laag(b.position) - 1
	r.wereld.toneel().add_child(b)
	r.bootjes = r.bootjes.filter(func(q: Variant) -> bool: return is_instance_valid(q))
	r.bootjes.append(b)
	return b

func vaart_binnen(letter: String, nr: int, s := VAART_S) -> Bootje:
	var hier := r.bootjes.filter(func(q: Variant) -> bool: return is_instance_valid(q) and q.letter == letter)
	if not r.op_plek() or hier.is_empty(): return null
	var b: Bootje = hier[0]
	var boot: Dictionary = r.punten["boot"]
	r.hoor("bootje_vaart")
	r.zoom_uit_na(1.3)
	await b.vaar(boot["vaart"][nr] if boot.has("vaart") else [boot["lig"][nr]], s)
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

func uitladen(b: Variant) -> void:
	if not r.op_plek() or not is_instance_valid(b) or b.lading == "leeg": return
	await r.krijg(b.lading, b.dek())
	if not is_instance_valid(b): return
	b.lading = "leeg"
	if binnen.has(_sleutel(b.letter)): binnen[_sleutel(b.letter)]["lading"] = "leeg"
