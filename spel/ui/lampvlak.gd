# SPDX-License-Identifier: GPL-3.0-or-later
class_name LampVlak
extends Control
## Het lampje van de wachter van dichtbij (docs/VERHAAL-7.md, "Zo gaat het lampje"): een vlam, een wiel met achtentwintig ruitjes eromheen, en op de muur de letter die er net voor zit. Draaien,
## vegen, een ruitje dicht en weer open: alles klinkt en schijnt. Er staat altijd maar een letter tegelijk op de muur. De plek erachter wordt donker, dus het kan overal.
##   var v := LampVlak.new()      v.size = ..      add_child(v)      v.zet(["alif", "baa", ...])      deze letters kent het kind; de andere ruitjes zijn donker
##   v.zet_groot()                de lamp van de toren: geen muur, maar de nacht boven de zee (ui/lampzee.gd)
##   v.speel_alles()              van het eerste ruitje tot waar het liedje ophoudt
## Het wiel telt in ruitjes: `hoek` 3.0 = het vierde zit voor de vlam. Laat het kind los, dan loopt het wiel uit, en speelt het verder in de maat van het liedje: lang, kort, kort, lang.

signal schijnt(letter: String, nr: int)      ## deze letter staat nu op de muur
signal zegt(letter: String)                  ## hij zegt zijn naam: het kind draait langzaam, of tikt op hem
signal af(heel: bool)                        ## het liedje is uit; heel = alle achtentwintig
signal losgelaten()

const PX := PixelVak.PX
## In de volgorde van het liedje van de stad: per verhaal vier tonen (gereedschap/geluid/LEESMIJ.md).
const RIJ := ["alif", "baa", "noen", "raa", "taa", "jaa", "waaw", "daal", "sien", "laam", "kaaf", "miem", "sjien", "zaaj", "thaa", "haa", "chaa", "djiem", "dhaal", "faa", "qaaf", "ajn", "ghajn", "haa_dik", "saad", "taa_dik", "dhaa_dik", "daad"]
const N := 28
const STAP := TAU / N
const TIK := 9.0                       ## kunstpixels: minder ver, dan was het een tik
const TEL_S := 0.36                    ## s per tel van het liedje
const MAAT := [1.0, 0.5, 0.5, 2.0]     ## lang, kort, kort, lang
const LANGZAAM_S := 0.38               ## s: zo lang voor de vlam, dan zegt hij ook zijn naam
const ROND := 1.15 * PI                ## zoveel draaide de vinger al dezelfde kant op: het kind maakt rondjes, waar dan ook
const RONDJE := 30.0                   ## kunstpixels vinger per ruitje, in een rondje
const VRIJ_S := 4.0                    ## s: een hand die stil op het glas blijft liggen houdt het wiel niet vast
const HOOR_S := 2.4                    ## s: na een tik op een ruitje speelt het lampje je wijsje

var hoek := 0.0
var modus := "rust"                    ## rust, vinger, glijdt, loopt, hik
var mag := true                        ## false = het wiel maakt het zelf af
var groot := false
var gedraaid := 0                      ## zo vaak liet het kind het wiel los
var getikt := 0
var stilte := 0.0                      ## s: zo lang deed het kind niets
var mag_lopen := Callable()            ## f() -> bool: praat er iemand, dan wacht het liedje even
var vol := false                       ## het hele liedje klonk, van de eerste tot de laatste toon
var feest := 0.0                       ## na de laatste toon van de grote lamp: alles straalt

var _kent := {}
var _uit := {}
var _nu := -1                          ## dit ruitje zit voor de vlam
var _v := 0.0                          ## ruitjes per tel
var _doel := 0
var _wacht := 0.0
var _op_deze := 0.0
var _zei := true
var _toon_s := 0.0
var _t := 0.0
var _los_s := 0.0
var _wil_horen := false
var _tot := 1                          ## tot en met hier klonk het zonder overslaan, vanaf het begin
var _vinger := -1
var _van := Vector2.ZERO
var _was := Vector2.ZERO
var _was_s := 0.0
var _begon := 0.0
var _ver := 0.0
var _kop := INF
var _draai := 0.0
var _stil_vinger := 0.0
var _knip := {}                        ## donkere ruitjes waar net op getikt is: er knipperen even oogjes in
var _hup := {}
var _pop := 1.0
var _licht := 0.0                      ## 0 = de muur is donker, 1 = er staat een letter
var _kleur := Color.WHITE
var _vonk: Array = []
var _hik := 0.0
var _vlam_op := 0.0
var _achter := Node2D.new()
var _straal := Node2D.new()
var _letter := Node2D.new()
var _wiel := Node2D.new()
var _voor := Node2D.new()
var zee: Node2D                        ## alleen bij de grote lamp
var _stip: Stipje
var _toont := ""

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	for q: Array in [[_achter, _teken_achter], [_straal, _teken_straal], [_letter, _teken_letter], [_wiel, _teken_wiel], [_voor, _teken_voor]]:
		q[0].scale = Vector2(PX, PX)
		q[0].draw.connect(q[1])
		add_child(q[0])
	_stip = Stipje.maak(Stipje.nu(), 3)
	_stip.hupt = false
	add_child(_stip)
	resized.connect(_leg)

func zet(kent: Array, uit: Array = []) -> void:
	_kent.clear()
	_uit.clear()
	for l: String in RIJ: if l in kent: _kent[l] = true
	for l: String in uit: _uit[l] = true
	_wissel(false)

func zet_groot() -> void:
	groot = true
	zee = load("res://ui/lampzee.gd").new()
	zee.scale = Vector2(PX, PX)
	add_child(zee)
	move_child(zee, 0)
	_leg()

func uit() -> Array: return _uit.keys()
func kent(nr: int) -> bool: return _kent.has(RIJ[posmod(nr, N)])
func klinkt(nr: int) -> bool: return kent(nr) and not _uit.has(RIJ[posmod(nr, N)])
func laatste() -> int:                 ## het laatste ruitje dat het kind kent
	for i in range(N - 1, -1, -1): if kent(i): return i
	return -1
func letter() -> String: return RIJ[_nu] if _nu >= 0 and klinkt(_nu) else ""
func bezig() -> bool: return modus != "rust" or _vinger >= 0 or _wil_horen or feest > 0.0

# ------------------------------------------------------------------ waar alles zit, in kunstpixels

func maat() -> Vector2: return size / PX
func straal() -> float: return maxf(161.0, maat().x * 0.56)
func top() -> float: return maat().y - 112.0                ## de buitenkant van het wiel, midden boven
func naaf() -> Vector2: return Vector2(maat().x * 0.5, top() + 24.0 + straal())
func licht_straal() -> float: return clampf(minf(maat().x * 0.45, (top() + 6.0) * 0.5), 60.0, 170.0)
func licht_plek() -> Vector2: return Vector2(maat().x * 0.5, maxf(licht_straal() + 2.0, top() * 0.5 - 4.0))
func ruit_plek(nr: float) -> Vector2: return naaf() + Vector2(-sin((nr - _toon_hoek()) * STAP), -cos((nr - _toon_hoek()) * STAP)) * straal()
## Op het scherm, voor de proefspeler: het wiel om te vegen, en een ruitje om op te tikken.
func vlak_wiel() -> Rect2: return Rect2(global_position + Vector2(maat().x * 0.22, top()) * PX, Vector2(maat().x * 0.56, 50.0) * PX)
func vlak_ruit(nr: int) -> Rect2: return Rect2(global_position + (ruit_plek(_dicht(nr)) - Vector2(18, 20)) * PX, Vector2(36, 40) * PX)
func vlak_vlam() -> Rect2: return Rect2(global_position + Vector2(maat().x * 0.5 - 30.0, maat().y - 62.0) * PX, Vector2(60, 62) * PX)

## Hetzelfde ruitje, maar dan de keer dat het het dichtst bij de vlam zit.
func _dicht(nr: int) -> float: return nr + N * roundf((hoek - nr) / N)

func _leg() -> void:
	if zee != null: zee.zet(maat(), licht_plek(), licht_straal(), top())
	var a := STAP * 2.6                                      # Stip staat op het wiel, naast de vlam
	_stip.position = (naaf() + Vector2(sin(a), -cos(a)) * (straal() + 23.0)) * PX
	for n in [_achter, _straal, _wiel, _voor]: n.queue_redraw()
	if _toont != "": _letter.queue_redraw()

func _toon_hoek() -> float:
	if modus == "rust": return hoek + sin(_t * 2.3) * 0.30 * clampf(_t, 0.0, 1.0)      # het staat nooit helemaal stil: zo zie je dat het kan draaien
	return hoek

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var nr: int = e.index if e is InputEventScreenTouch else 0
		if e.pressed and _vinger < 0: _druk(e.position / PX, nr)
		elif e.pressed and _ver < TIK: _druk(e.position / PX, nr)      # een hand die op het glas rust: de vinger die erbij komt gaat voor
		elif not e.pressed and nr == _vinger: _los(e.position / PX)
	elif _vinger >= 0 and (e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion): _sleep(e.position / PX)

func _druk(p: Vector2, nr: int) -> void:
	stilte = 0.0
	_wil_horen = false
	_vinger = nr
	_van = p
	_was = p
	_was_s = _t
	_begon = _t
	_ver = 0.0
	_kop = INF
	_draai = 0.0
	_stil_vinger = 0.0
	if mag and feest <= 0.0 and _op_het_wiel(p):             # een vinger op het wiel houdt het vast
		_v = 0.0
		if modus != "hik": modus = "vinger"

func _op_het_wiel(p: Vector2) -> bool: return absf(p.distance_to(naaf()) - straal()) < 30.0

func _sleep(p: Vector2) -> void:
	var d := p - _was
	if d.length() < 0.6: return
	stilte = 0.0
	_stil_vinger = 0.0
	_ver += d.length()
	if not mag or feest > 0.0:
		_was = p
		return _spat(p, 1)
	if _ver < TIK: return
	if modus != "vinger":
		modus = "vinger"
		_v = 0.0
	if _kop == INF: _kop = d.angle()
	elif d.length() > 2.0:                                   # maakt het rondjes? dan telt hoe de vinger draait, en niet waar
		var om := wrapf(d.angle() - _kop, -PI, PI)
		_kop = d.angle()
		_draai = om if absf(om) > 2.3 or signf(om) != signf(_draai) and absf(om) > 0.9 else _draai + om
	var naar := p - naaf()
	var stap := d.dot(naar.orthogonal().normalized() * -1.0) / (minf(naar.length(), straal()) * STAP)
	if absf(_draai) > ROND: stap = signf(_draai) * d.length() / RONDJE
	stap = clampf(stap, -2.4, 2.4)
	var dt := maxf(_t - _was_s, 0.008)
	_v = lerpf(_v, stap / dt, 0.45)
	_was = p
	_was_s = _t
	_draai_naar(hoek + stap)

func _los(p: Vector2) -> void:
	_vinger = -1
	stilte = 0.0
	if _ver < TIK:
		if modus == "vinger": modus = "rust"
		_t = maxf(_t, 1.0)
		return _tik(p)
	if modus != "vinger": return
	gedraaid += 1
	if _t - _was_s > 0.12: _v = 0.0                          # hij hield al stil
	_v = clampf(_v, -24.0, 24.0)
	modus = "glijdt"
	_los_s = 0.0
	losgelaten.emit()

func _tik(p: Vector2) -> void:
	getikt += 1
	if not mag or feest > 0.0: return _spat(p, 7)
	if _stip.vlak().has_point(p * PX):
		_stip.giechel()
		return Geluid.speel("giechel", -8.0)
	if _op_het_wiel(p):
		var a := atan2(-(p.x - naaf().x), -(p.y - naaf().y))
		return tik_ruit(posmod(roundi(_toon_hoek() + a / STAP), N))
	if p.y > top() + 50.0 and absf(p.x - maat().x * 0.5) < 40.0:
		_vlam_op = 1.0
		Geluid.speel("lamp_vlam", -3.0)
		return speel_alles()
	if letter() != "" and p.distance_to(licht_plek()) < licht_straal():
		_pop = 0.0
		_toon(_nu)
		_zei = true
		zegt.emit(letter())                                  # niet `return zegt.emit(...)`: dat is een motorfout, en in de browser staat het beeld dan stil
		return
	_spat(p, 7)
	Geluid.speel("tinkel", -10.0)

## Een ruitje gaat uit, en weer aan. Zo maakt het kind zijn eigen wijsje. In een donker ruitje knipperen er twee oogjes: daar woont straks iemand.
func tik_ruit(nr: int) -> void:
	var l: String = RIJ[nr]
	_hup[nr] = 1.0
	_spat(ruit_plek(_dicht(nr)), 5)
	if not kent(nr):
		_knip[nr] = 1.4
		return Geluid.speel("ruit_donker", -3.0)
	if _uit.has(l):
		_uit.erase(l)
		Geluid.speel("ruit_open", -8.0)
		_toon(nr)
	else:
		_uit[l] = true
		Geluid.speel("ruit_dicht", -3.0)
	if nr == _nu: _wissel(false)
	_wil_horen = true

## Een ruitje dat tot nu toe donker was gaat branden: er kwam een letter thuis.
func gaat_aan(l: String) -> void:
	_kent[l] = true
	var nr := RIJ.find(l)
	_hup[nr] = 1.0
	_spat(ruit_plek(_dicht(nr)), 14)

# ------------------------------------------------------------------ draaien

func _draai_naar(h: float) -> void:
	var van := roundi(hoek)
	hoek = h
	var tot := roundi(hoek)
	if van == tot: return
	var kant := signi(tot - van)
	while van != tot:                                        # ook wie heel vlug draait slaat geen ruitje over
		van += kant
		_langs(posmod(van, N), van == tot)

func _langs(nr: int, blijft: bool) -> void:
	_nu = nr
	if nr == 0: _tot = 1
	elif nr == _tot: _tot += 1
	if klinkt(nr):
		if blijft or _toon_s <= 0.0: _toon(nr)
	else: Geluid.speel("ruit_tik", -9.0)
	if blijft: _wissel(true)

func _toon(nr: int) -> void:
	_toon_s = 0.05
	Geluid.speel("letter_" + RIJ[nr] if Geluid.bestaat("letter_" + RIJ[nr]) else "sleep_ting", -1.0)

## Er zit een ander ruitje voor de vlam.
func _wissel(pop: bool) -> void:
	if _nu < 0: _nu = posmod(roundi(hoek), N)
	_op_deze = 0.0
	_zei = false
	var l := letter()
	if l != "":
		_kleur = LampBeeld.kleur(_nu, 0.5)
		if pop:
			_pop = 0.0
			schijnt.emit(l, _nu)
			if zee != null: zee.stap(l, _nu, LampBeeld.kleur(_nu, 0.35))
	if l != _toont:
		_toont = l if l != "" else _toont
		if l != "": _letter.queue_redraw()
	_straal.queue_redraw()
	if Hoofd.rust: _licht = 1.0 if l != "" else 0.0

## Het hele liedje, vanaf het eerste ruitje.
func speel_alles() -> void:
	if laatste() < 0: return
	_wil_horen = false
	_vinger = -1
	modus = "terug"
	_v = 0.0
	_tot = 1
	if Hoofd.rust: _begin_vooraan()

func _begin_vooraan() -> void:
	hoek = N * roundf(hoek / N) - 0.6
	_nu = -1
	_tot = 0
	modus = "loopt"
	_doel = roundi(hoek + 0.6)
	_wacht = TEL_S * MAAT[0] + 0.12

func _loop(dt: float) -> void:
	hoek = lerpf(hoek, float(_doel), 1.0 - exp(-dt * 17.0)) if not Hoofd.rust else float(_doel)
	if _nu != posmod(_doel, N) and absf(hoek - _doel) < 0.5:
		_langs(posmod(_doel, N), true)
	if mag_lopen.is_valid() and not mag_lopen.call(): return
	_wacht -= dt
	if _wacht > 0.0: return
	var volgend := posmod(_doel + 1, N)
	if posmod(_doel, N) >= laatste(): return _uitgespeeld()
	_doel += 1
	_wacht = TEL_S * (MAAT[volgend % 4] if klinkt(volgend) or kent(volgend) and not _uit.has(RIJ[volgend]) else 0.7)

func _uitgespeeld() -> void:
	vol = _tot >= N and _uit.is_empty()
	if laatste() < N - 1:                                    # het wil nog verder, maar daar is het donker
		modus = "hik"
		_hik = 0.0
		Geluid.speel("ruit_tik", -5.0)
		return
	modus = "rust"
	_t = 0.0
	if groot and vol: _feest()
	af.emit(true)

func _feest() -> void:
	feest = 3.6
	Geluid.speel("lamp_feest")
	if zee != null: zee.alles_aan()
	for i in 26: _spat(licht_plek() + Vector2.from_angle(TAU * i / 26.0) * licht_straal() * randf_range(0.4, 1.0), 2)
	if Hoofd.rust: feest = 0.0

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05) if not Hoofd.rust else 0.25
	_t += dt
	_toon_s -= dt
	stilte = 0.0 if _vinger >= 0 and mag else stilte + dt
	_stil_vinger += dt
	if _vinger >= 0 and _stil_vinger > VRIJ_S:
		if modus == "vinger" and _ver >= TIK: _los(_was)
		else:
			_vinger = -1
			if modus == "vinger": modus = "rust"
	match modus:
		"glijdt":
			if Hoofd.rust: _v = 0.0
			_draai_naar(hoek + _v * dt)
			_v *= exp(-dt * 1.5)
			_los_s = _los_s + dt if absf(_v) < 2.6 else 0.0
			if absf(_v) < 2.6: _v = move_toward(_v, 0.0, dt * 6.0)
			if _los_s > 0.55 and (not mag_lopen.is_valid() or mag_lopen.call()):
				modus = "loopt"
				_doel = roundi(hoek)
				_wacht = 0.05
				if posmod(_doel, N) > laatste(): _begin_vooraan()      # voorbij het eind: het liedje begint weer
		"loopt": _loop(dt)
		"terug":                                             # met een zwaai terug naar het begin
			_v = move_toward(_v, -46.0, dt * 130.0)
			var naar := N * floorf((hoek + 0.6) / N) - 0.6
			hoek = maxf(naar, hoek + _v * dt)
			_nu = -1
			if hoek <= naar + 0.01: _begin_vooraan()
		"hik":
			_hik += dt
			hoek = _doel + (0.62 * smoothstep(0.0, 0.3, _hik) + 0.05 * sin(_hik * 40.0) * float(_hik < 0.6) if _hik < 1.25 else 0.62 * (1.0 - smoothstep(1.25, 1.5, _hik)))
			if _hik > 1.55 or Hoofd.rust:
				hoek = _doel
				modus = "rust"
				_t = 0.0
				af.emit(false)
		"rust":
			if _wil_horen and stilte > HOOR_S: speel_alles()
	if modus == "vinger" or modus == "rust" and not _zei:
		_op_deze += dt
		if _op_deze > LANGZAAM_S and not _zei and modus == "vinger":
			_zei = true
			if letter() != "": zegt.emit(letter())
	var wil := 1.0 if letter() != "" and modus != "terug" and not (modus == "hik" and _hik > 0.12 and _hik < 1.3) else 0.0
	_licht = move_toward(_licht, wil, dt * 7.0)
	_pop = minf(1.0, _pop + dt * 5.0)
	_vlam_op = maxf(0.0, _vlam_op - dt * 1.6)
	feest = maxf(0.0, feest - dt)
	for d: Dictionary in [_hup, _knip]:
		for k: int in d.keys():
			d[k] -= dt * (3.0 if d == _hup else 1.0)
			if d[k] <= 0.0: d.erase(k)
	for q: Dictionary in _vonk:
		q["t"] += dt
		q["p"] += q["v"] * dt
		q["v"] = q["v"] * exp(-dt * 2.0) + Vector2(0, 26.0) * dt
	_vonk = _vonk.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"])
	if modus in ["loopt", "glijdt"] and absf(hoek - _was_hoek) > 0.02 and _stip._sprong >= 1.0: _stip.hup()      # het wiel gaat onder haar door: ze hupt mee
	_was_hoek = hoek
	_beweeg()
var _was_hoek := 0.0

func _beweeg() -> void:
	var scheef := (roundf(_toon_hoek()) - _toon_hoek()) * STAP * 0.55      # het licht wiebelt mee met het wiel
	var sterk := _licht * (0.94 + 0.06 * sin(_t * 9.0) * sin(_t * 5.3)) + 0.10
	_straal.modulate = Color(_kleur.lerp(Color("ffd98a"), 1.0 - _licht), sterk)
	_straal.rotation = scheef
	var voet := Vector2(maat().x * 0.5, top() + 24.0)
	_straal.position = voet * PX
	var l := licht_plek()
	var s := 1.0 + 0.16 * sin(_pop * PI) * (1.0 - _pop)
	_letter.position = (voet + (l - voet).rotated(scheef)).round() * PX
	_letter.scale = Vector2.ONE * PX * s
	_letter.modulate.a = _licht
	_letter.visible = _licht > 0.02 and _toont != ""
	if zee != null: zee.schijnsel(_kleur, _licht, (voet + (l - voet).rotated(scheef)).x, feest)
	_wiel.queue_redraw()
	_voor.queue_redraw()

func _spat(p: Vector2, n: int) -> void:
	if Hoofd.rust: return
	for i in n: _vonk.append({"p": p, "v": Vector2.from_angle(randf() * TAU) * randf_range(16, 52), "t": 0.0, "duur": randf_range(0.35, 0.8), "k": LampBeeld.kleur(randi() % N, 0.4)})

# ------------------------------------------------------------------ tekenen

func _teken_achter() -> void: if not groot: _achter.draw_rect(Rect2(Vector2.ZERO, maat()), Color(0.055, 0.045, 0.14, 0.74))

## De bundel en het rondje, vanaf het ruitje voor de vlam: (0, 0) is daar.
func _teken_straal() -> void:
	var voet := Vector2(maat().x * 0.5, top() + 24.0)
	var l := licht_plek() - voet
	var r := licht_straal()
	_straal.draw_texture_rect(LampBeeld.bundel(), Rect2(l.x - r, l.y, r * 2.0, -l.y), false)
	_straal.draw_texture_rect(LampBeeld.rondje(56), Rect2(l - Vector2(r, r), Vector2(r, r) * 2.0), false)

## De letter van licht, groot: hij wordt alleen opnieuw getekend als het een andere is.
func _teken_letter() -> void:
	var teken := _toont + "_los"
	if _toont == "" or not Schrijver.bron().has(teken): return
	var k := LetterWissel.kader(_toont, "los")
	var ruim := licht_straal() * 1.36
	var s := minf(1.35, minf(ruim / k.size.x, ruim * 0.94 / k.size.y))
	var hier := -k.get_center() * s
	var kl := LampBeeld.kleur(_nu, 0.7)
	var verf := {"rand": kl.darkened(0.72), "diep": Color("ffd98a").lerp(kl, 0.35), "vol": Color("fff6dc"), "licht": Color("ffffff")}
	var dik := maxi(4, roundi(LetterFiguur.DIK * s * 1.05))
	_letter.draw_texture_rect(TekenLicht.gloed(), Rect2(-Vector2(ruim, ruim) * 0.78, Vector2(ruim, ruim) * 1.56), false, Color(1.0, 0.96, 0.8, 0.30))
	LetterWissel.streep(_letter, Schrijver.romp(teken).map(func(q: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, Vector2(s, s), 0.0, hier) * q), dik, verf)
	for p in Schrijver.puntjes(teken):
		var m := (p * s + hier).round()
		_letter.draw_texture(Schrift.rondje(dik + 2, verf["rand"]), m - Vector2.ONE * (dik + 2))
		_letter.draw_texture(TekenLicht.bolletje(dik), m - Vector2.ONE * (dik + 1))

func _teken_wiel() -> void:
	var c := naaf()
	var r := straal()
	for q: Array in [[24.5, "rand"], [23.0, "vol"], [21.5, "diep"]]:      # de koperen band, kolom voor kolom: zo blijft hij van pixels
		for x in range(0, int(maat().x) + 1):
			var dx := x + 0.5 - c.x
			var boven := c.y - sqrt(maxf(0.0, pow(r + q[0], 2.0) - dx * dx))
			var onder := c.y - sqrt(maxf(0.0, pow(r - q[0], 2.0) - dx * dx))
			_wiel.draw_rect(Rect2(x, roundf(boven), 1, roundf(onder) - roundf(boven)), LampBeeld.BRONS[q[1]])
	var h := _toon_hoek()
	var half := ceili(asin(clampf((maat().x * 0.5 + 24.0) / r, 0.0, 0.98)) / STAP)
	for i in range(roundi(h) - half, roundi(h) + half + 1):
		var a := -(i - h) * STAP
		var nr := posmod(i, N)
		var l: String = RIJ[nr]
		var stand := "donker" if not kent(nr) else "uit" if _uit.has(l) else "aan"
		var wip: float = 1.0 + 0.14 * sin(float(_hup.get(nr, 0.0)) * PI)
		var voor_de_vlam := absf(i - h) < 0.5 and stand == "aan"
		_wiel.draw_set_transform(c + Vector2(sin(a), -cos(a)) * r, a, Vector2(wip, wip))
		_wiel.draw_texture(LampBeeld.ruit(l, stand, nr), -Vector2(LampBeeld.RUIT) * 0.5, Color.WHITE if voor_de_vlam or feest > 0.0 else Color(0.80, 0.80, 0.86))
		if voor_de_vlam: _wiel.draw_texture_rect(TekenLicht.gloed(), Rect2(-34, -34, 68, 68), false, Color(1.0, 0.95, 0.75, 0.55))
		if _knip.has(nr) and fposmod(_knip[nr], 0.7) > 0.14:
			for x: int in [-6, 3]: _wiel.draw_rect(Rect2(x, -4, 4, 5), Color("fff6dc"))
			for x: int in [-5, 4]: _wiel.draw_rect(Rect2(x, -2, 2, 3), Color("26233f"))
	_wiel.draw_set_transform(Vector2.ZERO)

func _teken_voor() -> void:
	var x := roundf(maat().x * 0.5)
	var y := maat().y - 62.0
	_voor.draw_texture_rect(TekenLicht.gloed(), Rect2(x - 60.0, y - 36.0, 120, 120), false, Color(1.0, 0.75, 0.36, 0.30 + 0.05 * sin(_t * 8.0)))
	_voor.draw_texture(LampBeeld.huisje(), Vector2(x - 32.0, y))
	var v := LampBeeld.vlam(int(_t * 7.0) % 4)
	var s := 1.0 + _vlam_op * 0.5
	_voor.draw_texture_rect(v, Rect2((Vector2(x, y + 42.0) - Vector2(7.5, 22.0) * s).round(), v.get_size() * s), false)
	for q: Dictionary in _vonk:
		var d: float = q["t"] / q["duur"]
		var b := 2.0 if d < 0.6 else 1.0
		_voor.draw_rect(Rect2((q["p"] as Vector2).round(), Vector2(b, b)), Color(q["k"], 1.0 - d * d))

# ------------------------------------------------------------------ voor de regie

func ga_weg() -> void: if has_meta("weg"): (get_meta("weg") as Callable).call()

func vlakken() -> Dictionary: return {"ding:wiel": vlak_wiel(), "lamp:vlam": vlak_vlam()} if mag else {}
