# SPDX-License-Identifier: GPL-3.0-or-later
class_name Trapgat
extends ZeeSpel
## Het trapgat dat terugpraat (docs/VERHAAL-7.md): wat je erin roept komt terug, lager en met een galm. Sien, Taa, Dhaal en Daal komen dik terug, als hun broer; alle andere letters als zichzelf.
##   if await r.roepen("sien", null, ["saad"]) == "": return
##   await r.trapgat("sien")            in de les: Sien vliegt naar boven, en Saad komt terug. false = gestopt. {"blijft": true} = het beeld blijft, tot r.trapgat_weg()
##   await r.trapgat_zegt("hallo_in_de_toren")      een zin van Stip komt terug, op de plek zelf; kringen bij het ding `trapgat`
##   r.grapjes["trapgat"] = r.trapgat_vrij      zomaar roepen: het boekje gaat open, en elke letter waar het kind op tikt vliegt het gat in
## Er wordt nooit iets van de microfoon afgespeeld: wat terugkomt is altijd een opname uit het spel, die Geluid.galmt lager laat klinken. Er zijn dus geen opnames extra nodig.

var vlak: GatVlak
var _vrij_nu := false
var _straks := ""                      ## hier tikte het kind op terwijl er nog een onderweg was
var _laatste := ""

func hangt() -> bool: return is_instance_valid(r) and _is_groot(vlak) and r.op_plek()

## Wie er terugkomt. In de les altijd de broer; daarna pas als die thuis is.
static func antwoord(letter: String, les := false) -> String:
	var b: String = DruppelVang.BROER.get(letter, letter)
	return b if les or Staat.is_thuis(b) else letter

func _begin() -> void:
	weg()                                                    # speelde het kind er al mee, dan gaat dat eerst weg: anders ruimt _zet_groot() het nieuwe op
	vlak = GatVlak.new()
	_zet_groot(vlak)
	vlak.set_meta("weg", weg)
	_leg()
	if not r.wereld.resized.is_connected(_leg): r.wereld.resized.connect(_leg)      # ging het vorige beeld weg zonder weg(), dan luistert het nog
	_stip(false)
	if not Hoofd.rust:
		vlak.modulate.a = 0.0
		vlak.create_tween().tween_property(vlak, "modulate:a", 1.0, 0.3)

func _leg() -> void:
	if not hangt(): return
	vlak.position = Vector2.ZERO
	vlak.size = Vector2(r.wereld.size.x, roundf(r.paneel.position.y))

func _stip(ja: bool) -> void:
	var m: Variant = r.wereld.dier("maatje") if r.op_plek() else null
	if is_instance_valid(m): m.visible = ja

func weg() -> void:
	_vrij_nu = false
	if not is_instance_valid(vlak): return
	var v := vlak
	vlak = null
	if not is_instance_valid(r): return v.queue_free()
	if r.op_plek():
		if r.wereld.resized.is_connected(_leg): r.wereld.resized.disconnect(_leg)
		_stip(true)
	if r.groot == v: r.groot = null
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dooft(v)

## De stem van boven. Praat er nog iemand, dan wacht hij daar even op.
func _van_boven(id: String) -> void:
	if r.gestopt: return
	await r.tot(func() -> bool: return r._spreekt == "" or r._spreekt == _mijn, 1.5)
	if r.gestopt or not hangt(): return
	Geluid.galmt = "ar/" + id                                # eerst: _zegt laat de stem meteen beginnen
	if not _zegt(id): Geluid.galmt = ""

func terug(letter: String, hoe := {}) -> bool:
	if r.gestopt or not r.op_plek(): return false
	_begin()
	r._zet_wacht("tik", "trapgat")
	var af := [false]
	vlak.roep(letter, antwoord(letter, true), func() -> void:
		af[0] = true
		_van_boven("naam_" + antwoord(letter, true)))
	await r.tot(func() -> bool: return not hangt() or af[0] and not vlak.bezig() and not _praat(), 12.0)
	if r.gestopt or not hangt(): return false
	r._zet_wacht("")
	if not hoe.get("blijft", false): weg()
	return true

## Een letter in het boekje of op de tas, terwijl het kind hier speelt: true = die is voor het trapgat.
func roept(letter: String) -> bool:
	if not _vrij_nu or not hangt(): return false
	if vlak.bezig(): _straks = letter
	else: _roep(letter)
	return true

func _roep(letter: String) -> void:
	_straks = ""
	_laatste = letter
	r.paneel.hup("speld/" + letter)
	_zegt("naam_" + letter)
	vlak.roep(letter, antwoord(letter), func() -> void: _van_boven("naam_" + antwoord(letter)))

func vrij() -> void:
	if r.gestopt or not r.op_plek() or not _mag_spelen(): return
	_begin()
	var mijn := vlak.get_instance_id()
	_vrij_nu = true
	_straks = ""
	_laatste = ""
	_vinkje(vlak, Vector2(4.0, 4.0 + r.wereld.veilig().position.y))
	vlak.getikt.connect(func() -> void:                      # een tik op het gat: de vorige nog eens, en anders alleen een galm
		if _laatste != "": _roep(_laatste)
		else: vlak.galm())
	r.paneel.boekje_open("sien")
	vlak.galm()
	await _speelt_door(vlak, func() -> bool:
		if not hangt(): return false
		if _straks != "" and not vlak.bezig(): _roep(_straks)
		if not r.paneel.boekje_is_open() and vlak.stilte < UITGESPEELD_S - 4.0: r.paneel.boekje_open("")      # hier blijft het open
		return vlak.stilte < 0.5 or vlak.bezig() or _praat())
	if is_instance_valid(vlak) and vlak.get_instance_id() == mijn: weg()      # begon het verhaal er intussen zelf een, dan blijft die
	if r.op_plek(): r.paneel.boekje_dicht()
	_uitgespeeld()

## Een zin van het spel komt terug uit de toren: «Hallo!» en dan, van heel hoog, "hallo…"
func zin(id: String) -> bool:
	if r.gestopt: return false
	await r.tot(func() -> bool: return r._vrij())
	await r.pauze(0.7)
	if r.gestopt or not r.op_plek(): return false
	for i in 3: Echo._kring(r, "trapgat", i)
	if not Hoofd.rust: Geluid.galmt = "nl/" + id
	var klaar := [false]
	var luister := func(wie: String) -> void: if wie == "nl/" + id: klaar[0] = true
	Geluid.stem_klaar.connect(luister)
	Geluid.stem("nl/" + id)
	await r.tot(func() -> bool: return klaar[0], 6.0)
	Geluid.stem_klaar.disconnect(luister)
	await r.pauze(0.5)
	return not r.gestopt

## Voor `vooruit()`: load("res://kern/regie/trapgat.gd").klaar()
static func klaar() -> Array[Callable]:
	var uit: Array[Callable] = []
	for i in GatVlak.DELEN: uit.append(func(bij: Control) -> void: GatVlak.reken(Vector2i((Vector2(bij.size.x, roundf(Regie.maten(bij.size)["vlak"].end.y)) / PixelVak.PX).round()), i))
	return uit
