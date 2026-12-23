# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoofd
extends Control
## De hoofdscene: toont een scherm (schermen/<naam>/<naam>.tscn), wisselt met een korte overgang, en legt er bladen overheen.  (Naar hoofd.gd van Leesspel.)
##   await Hoofd.nu.ga("wereld", {"plek": "kade"})        ander scherm
##   var u: Dictionary = await Hoofd.nu.vraag("ouder")    een blad eroverheen, tot het klaar is
##   Hoofd.nu.scherm   Hoofd.nu.blad()                    wat er nu staat

signal gewisseld(naam: String)
signal randen_veranderd()

const OVERGANG := 0.14          ## s dicht en s open
const STAPPEN := 4              ## in vier treden, dat past bij de pixels
const ARABISCH := preload("res://letters/Bordletter-Bold.ttf")

static var nu: Hoofd
## Links, boven, rechts, onder: cameragat en veegbalk, in eenheden.
static var randen: Array[float] = [0.0, 0.0, 0.0, 0.0]
## Zonder overgangen en wachttijden: voor proeven en voor ?rust=1.
static var rust := false
## Mag de proefspeler meekijken? Altijd in een debug-export, met ?proef=1 ook in de gewone.
static var proef := OS.is_debug_build()

var scherm: Scherm
var naam := ""
var regie: Node                 ## de Regie die het hoofdstukje speelt; null = er loopt geen verhaal. (Niet bij naam: dan trekt dit script in een keer alles mee, zie start.gd.)

var _onder := Control.new()
var _boven := Control.new()
var _doek := ColorRect.new()
var _wisselt := false
var _beelden: Array[float] = []

func _ready() -> void:
	nu = self
	for f: FontFile in [Stijl.LEES, Stijl.LEES_VET, Stijl.KNOP]: f.fallbacks = [ARABISCH]      # zo kan elk Label en elke knop ook Arabisch
	_zet_breed(Brug.breed())
	theme = Stijl.thema()
	_doek.color = Color("232a52")
	_doek.visible = false
	var lagen := {_onder: 0, _boven: 5, _doek: 10}           # bladen en doek in een eigen laag: de dingen in de wereld hebben een hoge z_index
	for c: Control in lagen:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.theme = theme
		if lagen[c] == 0: add_child(c)
		else:
			var l := CanvasLayer.new()
			l.layer = lagen[c]
			add_child(l)
			l.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Brug.stand_van = stand
	Brug.bericht.connect(_op_bericht)
	rust = rust or Brug.uit_adres("rust") == "1"
	proef = proef or Brug.uit_adres("proef") == "1"
	await ga("titel")
	await _laad_vooruit()
	print("[proef] spel staat versie=%s ms=%d" % [ProjectSettings.get_setting("application/config/version"), Time.get_ticks_msec()])
	Brug.stuur("staat")          # de pagina haalt haar wachtvel weg
	Oor.laad()

func _exit_tree() -> void:
	if nu == self:
		nu = null
		Brug.stand_van = Callable()

# ------------------------------------------------------------------ alvast laden

## Zet klaar wat er achter de deur ligt, terwijl het wachtvel van de pagina er nog voor hangt. Elk stuk staat een beeld lang onder de titel: dan is het ingelezen,
## uitgerekend en door de grafische kaart klaargezet, en blijft het spel er straks niet op hangen. Wat dat is weet het hoofdstukje zelf: `vooruit()`.
## Alleen in de browser; op een computer is alles er meteen.
func _laad_vooruit() -> void:
	var h := "res://verhaal/hoofdstuk%d.gd" % int(Staat.gegevens["hoofdstuk"])
	if rust or not Brug.aan() or not ResourceLoader.exists(h): return
	var onder := Control.new()
	onder.size = _onder.size
	_onder.add_child(onder)
	_onder.move_child(onder, 0)
	for stuk: Callable in load(h).vooruit():
		var t := Time.get_ticks_usec()
		stuk.call(onder)
		var t2 := Time.get_ticks_usec()
		await get_tree().process_frame
		if proef: print("[proef] vooruit %d + %d ms" % [(t2 - t) / 1000, (Time.get_ticks_usec() - t2) / 1000])
	onder.queue_free()

# ------------------------------------------------------------------ schermen

static func bestaat(naam_: String) -> bool: return ResourceLoader.exists("res://schermen/%s/%s.tscn" % [naam_, naam_])

static func _maak(naam_: String) -> Scherm:
	if not bestaat(naam_):
		push_error("Hoofd: scherm '%s' bestaat niet" % naam_)
		return null
	var s := (load("res://schermen/%s/%s.tscn" % [naam_, naam_]) as PackedScene).instantiate() as Scherm
	s.set_meta("naam", naam_)
	return s

## Naar een ander scherm. Bladen gaan weg. Geeft het nieuwe scherm, of null als het niet bestaat (dan blijft alles staan). `klaarzet` krijgt het nieuwe scherm
## terwijl het doek nog dicht is: zo zie je nooit een half beeld.
func ga(naam_: String, gegevens := {}, klaarzet := Callable()) -> Scherm:
	while _wisselt: await gewisseld
	var nieuw := _maak(naam_)
	if nieuw == null: return null
	_wisselt = true
	if scherm != null: await _trek(0.0, 1.0)
	for b in _boven.get_children(): _weg(b)
	if scherm != null: _weg(scherm)
	scherm = nieuw
	naam = naam_
	_hang(_onder, nieuw)
	nieuw.begin(gegevens)
	if klaarzet.is_valid(): klaarzet.call(nieuw)
	Brug.stuur("scherm", {"naam": naam})
	await _trek(1.0, 0.0)
	_wisselt = false
	gewisseld.emit(naam_)
	return nieuw

## Een blad over het scherm heen. Het gaat vanzelf weg bij zijn signaal `klaar`.
func leg_op(naam_: String, gegevens := {}) -> Scherm:
	var b := _maak(naam_)
	if b == null: return null
	var onder := blad()
	if onder != null: onder.hide()
	_hang(_boven, b)
	Brug.stuur("scherm", {"naam": "blad"})
	b.klaar.connect(func(_u: Dictionary) -> void:
		_weg(b)
		if blad() != null: blad().show()
		else: Brug.stuur("scherm", {"naam": naam})
	, CONNECT_ONE_SHOT)
	b.begin(gegevens)
	return b

func vraag(naam_: String, gegevens := {}) -> Dictionary:
	var b := leg_op(naam_, gegevens)
	return await b.klaar if b != null else {}

func blad() -> Scherm:
	for i in range(_boven.get_child_count() - 1, -1, -1):
		if not _boven.get_child(i).is_queued_for_deletion(): return _boven.get_child(i)
	return null

func _hang(onder: Control, s: Scherm) -> void:
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	onder.add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _weg(s: Node) -> void:
	s.process_mode = Node.PROCESS_MODE_DISABLED
	if s is Control: (s as Control).hide()
	s.queue_free()

func _trek(van: float, naar: float) -> void:
	_doek.visible = true
	_doek.mouse_filter = Control.MOUSE_FILTER_STOP
	if not rust:
		var t0 := Time.get_ticks_msec()
		_doek.color.a = van
		await get_tree().process_frame
		while Time.get_ticks_msec() - t0 < OVERGANG * 1000.0:
			_doek.color.a = lerpf(van, naar, floorf((Time.get_ticks_msec() - t0) / (OVERGANG * 1000.0) * (STAPPEN + 1)) / STAPPEN)
			await get_tree().process_frame
	_doek.color.a = naar
	_doek.visible = naar > 0.0
	_doek.mouse_filter = Control.MOUSE_FILTER_IGNORE

# ------------------------------------------------------------------ het verhaal

## Speel een hoofdstukje, van voren af aan.
func speel(hoofdstuk: int) -> void:
	stop_verhaal()
	regie = load("res://kern/regie.gd").new()
	add_child(regie)
	regie.speel(hoofdstuk)

func stop_verhaal() -> void:
	if regie != null and is_instance_valid(regie): regie.stop()
	regie = null

# ------------------------------------------------------------------ pagina en proefspeler

func _op_bericht(soort: String, b: Dictionary) -> void:
	match soort:
		"terug": terug()
		"randen":                # css-pixels -> eenheden
			_zet_breed(int(b.get("maat", 0)))
			var f := get_viewport_rect().size.x / maxf(1.0, float(b.get("breed", size.x)))
			for i in 4: randen[i] = float(b.get("vier", [0, 0, 0, 0])[i]) * f
			randen_veranderd.emit()
		"ga": if OS.is_debug_build(): ga(str(b.get("naam")), b.get("gegevens", {}))
		"speel": if OS.is_debug_build(): speel(int(b.get("hoofdstuk", 1)))
		"ping": Brug.stuur("pong", {"nr": b.get("nr", 0)})

## Een tablet rechtop is breder dan 360 eenheden; elk scherm volgt daarna vanzelf zijn eigen maat.
func _zet_breed(b: int) -> void:
	if b > 0 and get_window().content_scale_size.x != b: get_window().content_scale_size = Vector2i(b, 640)

## De terugknop: eerst het blad, dan het scherm, en anders naar de titel. Het spel sluit nooit.
func terug() -> void:
	if _wisselt: return
	var b := blad()
	if b != null: b.terug()
	elif is_instance_valid(regie) and not regie.gestopt and is_instance_valid(regie.paneel): regie.paneel.vraag_weg(regie.naar_de_deur)      # net als het pijltje: pas de tweede keer gaat het kind weg
	elif scherm != null and not scherm.terug() and naam != "titel":
		stop_verhaal()
		ga("titel")

func _process(delta: float) -> void:
	_beelden.append(delta * 1000.0)
	if _beelden.size() > 240: _beelden.pop_front()

## Wat er nu in beeld is. `knoppen`: naam -> [x, y, b, h] in pixels van het canvas, alleen wat NU te tikken is.
func stand() -> Dictionary:
	var top: Scherm = blad() if blad() != null else scherm
	var ms := _beelden.duplicate()
	ms.sort()
	var uit := {"scherm": naam, "blad": blad().get_meta("naam") if blad() != null else "", "wisselt": _wisselt, "oor": Oor.nu, "knoppen": {},
		"beeld_ms": {"midden": ms[ms.size() / 2], "p95": ms[int(ms.size() * 0.95)]} if not ms.is_empty() else {}}
	if regie != null and is_instance_valid(regie): uit["verhaal"] = regie.stand()
	if scherm != null: uit.merge(scherm.stand())
	if top != null and top != scherm: uit.merge(top.stand(), true)
	if top != null and not _wisselt:
		_zoek_knoppen(top, uit["knoppen"])
		for id: String in top.vlakken(): _vlak(uit["knoppen"], id, top, top.vlakken()[id])
		if regie != null and is_instance_valid(regie): for id: String in regie.vlakken(): _vlak(uit["knoppen"], id, self, regie.vlakken()[id])
	return uit

func _zoek_knoppen(n: Node, uit: Dictionary) -> void:
	for k in n.get_children():
		if k is CanvasItem and not (k as CanvasItem).visible: continue
		if (k is BaseButton and not k.disabled or k.is_in_group("tikbaar")) and not k.name.begins_with("@"): _vlak(uit, k.name, k, Rect2(Vector2.ZERO, k.size))
		_zoek_knoppen(k, uit)

func _vlak(uit: Dictionary, id: String, van: CanvasItem, r: Rect2) -> void:
	var v := get_viewport().get_screen_transform() * van.get_global_transform_with_canvas() * r
	v = v.intersection(Rect2(Vector2.ZERO, get_viewport().get_screen_transform() * get_viewport_rect().size))
	if v.has_area(): uit[id] = [v.position.x, v.position.y, v.size.x, v.size.y]
