# SPDX-License-Identifier: GPL-3.0-or-later
class_name PratendPortret
extends Control
## Het hoofd van wie er praat: de mond beweegt zolang `praat` waar is, het knippert en ademt, en `hop()` laat het opspringen.  (Naar Leesspel.)
##   p.zet("stip", "blij")
##   p.zet_ding(Platen.ding("werkplaats", "fornuis#uit"))      een ding dat iets fluistert: het staat er zelf, en trilt een beetje als het praat
##   PratendPortret.plaat("nabil")                             zijn vel in beeld/dieren; is dat er (nog) niet, dan dat van de olifant

const MONDEN := [1, 2, 1, 0, 2, 1, 0]
const MOND_S := 0.11
const BREED := 88
const HOOG := 97

## Wie is wie: id -> {"naam", "portret" (vel in beeld/portretten), "plaat" (vel in beeld/dieren)}. Achter een @ staat hoe hij er nu uitziet.
static var figuren := {
	"stip": {"naam": "Stip", "portret": Stipje.PLAAT, "plaat": Stipje.PLAAT},
	"baba": {"naam": "Baba", "portret": "baba", "plaat": "baba"},
	"rana": {"naam": "Rana", "portret": "rana", "plaat": "rana"},
	"nabil": {"naam": "Nabil", "portret": "nabil", "plaat": "nabil"},
	"nabil@kaal": {"naam": "Nabil", "portret": "nabil@kaal", "plaat": "nabil@kaal"},      # zonder zijn pet
	"noera": {"naam": "Noera", "portret": "noera", "plaat": "noera"},                     # met de gele strik
	"yara": {"naam": "Yara", "portret": "yara", "plaat": "yara"},                         # met de blauwe
	"tuinman": {"naam": "de tuinman", "portret": "tuinman", "plaat": "tuinman"},
	"leeuw": {"naam": "de leeuw", "portret": "leeuw", "plaat": "leeuw"},                  # verhaal 3
	"leeuw@ogen": {"naam": "het stemmetje", "portret": "leeuw@ogen", "plaat": "leeuw@ogen"},      # zolang je alleen zijn ogen ziet: dan staat het luikje naast de ballon
	"haan": {"naam": "de haan", "portret": "haan", "plaat": "haan"},
	"rana@vol": {"naam": "Rana", "portret": "rana@vol", "plaat": "rana@vol"},             # tussen de dadels: bolle wangen, en een masker op haar kop
	"nabil@kaartje": {"naam": "Nabil", "portret": "nabil@kaartje", "plaat": "nabil@kaartje"},      # met zijn naam op zijn pet
	"beer": {"naam": "de beer", "portret": "beer", "plaat": "beer"},                      # verhaal 4
	"beer@kussen": {"naam": "de beer", "portret": "beer@kussen", "plaat": "beer@kussen"},      # met een kussen op zijn kop: er komt een oog onderuit
	"wasbeer": {"naam": "de wasbeer", "portret": "wasbeer", "plaat": "wasbeer"},
	"bakker": {"naam": "de bakker", "portret": "bakker", "plaat": "bakker"},                # verhaal 5: een gans
	"bakker@vlag": {"naam": "Chaira", "portret": "bakker@vlag", "plaat": "bakker@vlag"},      # met het vlaggetje in haar muts: vanaf dan weet het kind hoe ze heet
	"goudsmid": {"naam": "de goudsmid", "portret": "goudsmid", "plaat": "goudsmid"},        # een mol
	"goudsmid@zand": {"naam": "de goudsmid", "portret": "goudsmid@zand", "plaat": "goudsmid@zand"},      # met zijn brilletje vol zand: tot het kind het schoonveegt
	"ooievaar": {"naam": "Qamar", "portret": "ooievaar", "plaat": "ooievaar"},              # verhaal 6
	"ooievaar@kriebel": {"naam": "de ooievaar", "portret": "ooievaar@kriebel", "plaat": "ooievaar@kriebel"},      # tot ze zegt hoe ze heet (hoofdstukje 27, stap 5)
	"wachter": {"naam": "de wachter", "portret": "wachter", "plaat": "wachter"},              # verhaal 7: de oude schildpad die op de lamp past
	"oma": {"naam": "oma", "portret": "oma", "plaat": "oma"},                              # van de drie zusjes; ze zegt niets
}
const INVAL := "olifant"         ## wie nog geen eigen plaat heeft

## Zijn vel in beeld/dieren: dat van hoe hij er nu uitziet, anders zijn gewone, en anders zolang de olifant.
static func plaat(id: String) -> String:
	var p := str(figuren.get(id, {}).get("plaat", id)) if id != "stip" or not Stipje.bordje_om else Stipje.nu()      # met of zonder haar bordje
	for q: String in [p, p.get_slice("@", 0)]: if Platen.heeft("dieren", q + "/rust/0"): return q
	return INVAL

## Zijn vel in beeld/portretten; "" = er is geen portret van hem, en dan staat er niemand naast de ballon.
static func portret(id: String) -> String:
	var p := str(figuren.get(id, {}).get("portret", "")) if id != "stip" or not Stipje.bordje_om else Stipje.nu()
	for q: String in [p, p.get_slice("@", 0)]: if q != "" and Platen.heeft("portretten", q + "/neutraal/0"): return q
	return ""

var wie := ""
var gevoel := "neutraal"
var praat := false:
	set(w):
		if w and not praat: _mond = 0.0
		praat = w
## Er wordt geluisterd: het hoofd komt een stukje omhoog en houdt de ogen open. Stip zet haar oren rechtop, met een poot erachter.
var luistert := false
var rechtop := false             ## haar oren staan nu rechtop: de golfjes erboven maken plaats
var _toont := ""                 ## <vel>/<gevoel> dat er nu te zien is
var _ding: Platen.Plaat           ## geen hoofd maar een ding
var _plaat := TextureRect.new()
var _rek := 0.0
var _tijd := 0.0
var _mond := 0.0
var _knipper := 2.0
var _op := 0.0
var _pixel := 1.0                ## eenheden per kunstpixel

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_plaat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plaat.stretch_mode = TextureRect.STRETCH_SCALE
	_plaat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plaat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_plaat)

func zet(wie_: String, gevoel_ := "neutraal") -> void:
	wie = wie_
	gevoel = gevoel_
	_ding = null
	_teken()

func zet_ding(q: Platen.Plaat) -> void:
	wie = ""
	_ding = q
	_teken()

func maat(pixel: float) -> void:
	_pixel = pixel
	_teken()

func hop(hoog := 6.0) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	var t := create_tween()
	t.tween_property(self, "_op", hoog, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "_op", 0.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## De gouden stip van Stip, in eenheden op dit vak. INF = er staat nu een ander.
func stip() -> Vector2:
	var a := Platen.anker("portretten", _toont, "stip") if _ding == null and _plaat.visible else Vector2.INF
	return _plaat.position + (a + Vector2(0.5, 0.5)) * _pixel if a != Vector2.INF else a

func glinster() -> void: Glinster.op(self, stip, _pixel, 5)      # hier is haar stip wat groter

func _process(delta: float) -> void:
	_tijd += delta
	_mond += delta
	_knipper -= delta
	if _knipper < -0.12 or luistert and _knipper < 0.0: _knipper = randf_range(2.8, 4.8)
	_rek = move_toward(_rek, 5.0 if luistert else 0.0, delta * 30.0)
	_teken()

func _teken() -> void:
	var n := portret(wie) if _ding == null else ""
	_plaat.visible = n != "" or _ding != null
	if not _plaat.visible: return
	if _ding != null: return _teken_ding()
	var stand: Variant = 0
	if praat: stand = MONDEN[int(_mond / MOND_S) % MONDEN.size()]
	elif _knipper < 0.0: stand = "dicht"
	var g := gevoel if Platen.heeft("portretten", "%s/%s/0" % [n, gevoel]) else "neutraal"
	rechtop = luistert and not praat and Platen.heeft("portretten", n + "/luistert/0")
	if rechtop: g = "luistert"
	if not Platen.heeft("portretten", "%s/%s/%s" % [n, g, stand]): stand = 0
	_toont = n + "/" + g
	var q := Platen.plaat("portretten", "%s/%s" % [_toont, stand])
	_plaat.texture = q.tex
	_plaat.size = q.maat() * _pixel
	var adem := 1.0 if (stand is int and stand > 0) or (not praat and fmod(_tijd, 2.4) > 1.5) else 0.0
	_plaat.position = Vector2(0, 7.0 - roundf(_op + adem + _rek)) * _pixel

## Midden in het vak, met zijn voet onderaan. Is het hoger, dan zie je de bovenkant.
func _teken_ding() -> void:
	_plaat.texture = _ding.tex
	_plaat.size = _ding.maat() * _pixel
	var tril := roundf(absf(sin(_tijd * 11.0)) * 2.0) if praat and not Hoofd.rust else 0.0
	_plaat.position = Vector2(roundf((size.x - _plaat.size.x) * 0.5), maxf(2.0, size.y - _plaat.size.y - 3.0) - tril - _op)
