# SPDX-License-Identifier: GPL-3.0-or-later
extends Spelletje
## Brood bakken: het bakspel van verhaal 5 als uitdaging. De winkel is dezelfde (ui/bakvlak.gd): klanten met een letter, schrijven in het deeg, en op tijd op de oven tikken. Hier komen er steeds nieuwe
## klanten, bakt het brood vlugger, en is het uit als het nacht wordt. Hoeveel broden verkoopt het kind? Een donker brood kost niets: dezelfde klant wacht gewoon op een nieuw.

const BAK_S := 9.0                     ## s: vlugger dan in het verhaal (15), anders staat het kind in twee minuten vooral te wachten
const KLANTEN := ["beer", "noera", "goudsmid", "baba", "yara", "wasbeer", "rana", "haan"]
const GROEF := {"rand": Color("fff6e0"), "licht": Color("b98b57"), "vol": Color("d9b27c"), "diep": Color("e6c794")}      ## de groef in het deeg (kern/regie/bakken.gd)

var vlak: BakVlak
var deeg: TekenVlak
var _rij: Array = []                   ## klanten van wie de letter nog geschreven moet worden
var _nu := {}                          ## voor deze klant schrijft het kind nu
var _na := 0.0
var _wie := 0
var _stil := 0.0

func klaarzetten() -> void:
	vlak = BakVlak.new()
	vlak.vakken = 2
	vlak.baktijd = BAK_S
	vlak.bolletjes = 6
	vlak.wacht_op_kind = func(_b: Dictionary) -> bool: return not haast
	add_child(vlak)
	resized.connect(_leg)
	_leg()
	vlak.bezorgd.connect(func(b: Dictionary) -> void:
		if loopt: erbij.emit(vlak.global_position + Vector2(b["klant"]["x"], vlak.blad_y() - 20.0) * PX))
	vlak.donker.connect(func(b: Dictionary) -> void: _rij.push_front(b["klant"]))
	vlak.klant_getikt.connect(func(k: Dictionary) -> void: zeg(k["wat"]))
	_wie = randi() % KLANTEN.size()
	for i in 2: _klant()

func _leg() -> void:
	if vlak == null or vrij.size.y < 100.0: return
	vlak.position = vrij.position
	vlak.size = vrij.size
	_leg_deeg()

func _leg_deeg() -> void:
	if not is_instance_valid(deeg): return
	var q := vlak.lap_vlak()
	if deeg.position.distance_to(vlak.position + q.position) + deeg.size.distance_to(q.size) < 0.5: return
	deeg.position = vlak.position + q.position
	deeg.size = q.size

func _klant() -> void:
	var er := vlak.klanten.map(func(k: Dictionary) -> String: return k["wat"])
	var mag := ken().filter(func(l: String) -> bool: return not er.any(func(q: String) -> bool: return lijken(l, q)))
	_wie = (_wie + 1) % KLANTEN.size()
	_rij.append(vlak.komt(KLANTEN[_wie], kies(mag if not mag.is_empty() else ken(), er)))
	_na = 0.8

func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color("e9b98f"))      # de muur boven de luifel, achter de balk met de tijd
func start() -> void: pass
func stop() -> void:
	vlak.staat_stil = true
	if is_instance_valid(deeg): deeg.mouse_filter = Control.MOUSE_FILTER_IGNORE

func roep() -> void: if not _nu.is_empty(): zeg(_nu["wat"])

func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	_t += dt
	if not loopt: return
	vlak.staat_stil = Hoofd.nu != null and Hoofd.nu.blad() != null
	_na -= dt
	if vlak.klanten.size() < 2 and _na < 0.0: _klant()
	vlak.bolletjes = 6
	_leg_deeg()
	if not _nu.is_empty():
		if is_instance_valid(deeg):
			_stil = 0.0 if deeg._pen else _stil + dt
			if _stil > 10.0:
				_stil = 0.0
				roep()
		return
	if _rij.is_empty() or not vlak.plaats(): return
	var k: Dictionary = _rij[0]
	if not vlak.staat(k): return
	if not vlak.ligt_er_deeg(): return vlak.nieuw_deeg()
	if not vlak.deeg_klaar(): return
	_rij.pop_front()
	_schrijf(k)

func _schrijf(k: Dictionary) -> void:
	_nu = k
	_stil = 0.0
	k["hup"] = 1.0
	vlak.aan_de_beurt = k
	var hulp: String = "gleuf" if k["mis"] > 0 else ["gleuf", "pijlen", "hoofd"][Staat.trede(k["wat"])]      # een donker brood gaat zo vlug nog eens
	deeg = TekenVlak.new()
	deeg.stijl = "deeg"
	deeg.vlak = false                                        # de lap tekent de winkel zelf
	if hulp != "gleuf": deeg.kwast = GROEF
	deeg.kent = PackedStringArray(ken())
	add_child(deeg)
	_leg_deeg()
	deeg.vandaan = vlak.global_position + vlak.oven_vlak().get_center() * PX
	deeg.klaar.connect(_af)
	deeg.vraag(k["wat"], "los", hulp)
	roep()

func _af(u: Dictionary) -> void:
	Staat.schreef(str(u["letter"]), str(u["hulp"]))
	var k := _nu
	_nu = {}
	vlak.aan_de_beurt = {}
	deeg.queue_free()
	deeg = null
	if not loopt: return
	vlak.wordt_brood(k, BakBeeld.letter(k["wat"], u["lijnen"] if u["hulp"] != "gleuf" else []))

func vlakken() -> Dictionary:
	var uit := vlak.vlakken()
	if is_instance_valid(deeg):
		var pen := deeg.vlakken()
		for n: String in pen: uit[n] = Rect2(pen[n].position + deeg.global_position, pen[n].size)
	return uit
func stand() -> Dictionary: return {"doel": _nu.get("wat", ""), "oven_klaar": vlak.klaar_vak()}
