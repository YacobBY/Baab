# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het plein in de avond van verhaal 6 (docs/VERHAAL-6.md, hoofdstukje 5): paarse lucht, licht achter de ramen, een warme streep uit het luik van de bakker, en een fontein die droog staat. Verhaal 1 tot en met
## 5 merken er niets van: het beeld is avond.png, wat er los bij komt staat in een eigen vel (dingen6), en de punten staan in plein.json onder `avond6`.
##   const Pleinavond := preload("res://plekken/plein/pleinavond.gd")
##   await r.begin("plein", {"avond": true, "staplek": "speler6"})
##   Pleinavond.zet(r)                     in de functie van de plek, elke keer. De fontein is zoals hij was: droog, open of vol. De letters op haar bord zet het hoofdstukje: r.opschrift("fontein", "maa_hamza", [0, 1])
##   await Pleinavond.gorgelt(r)           "ghhh", doet de pijp, en er komt een druppel uit
##   await Pleinavond.kurk(r)              plop: de kurk vliegt eruit, en valt op de stenen. Daarna Pleinavond.kurk_weg(r) (Yasmin neemt hem mee)
##   Pleinavond.stroomt(r)                 het water loopt weer, en alle druppels geven licht. De hoge straal: r.straal(...) of r.straal_vrij
##   await Pleinavond.ramen_open(r)        de ramen gaan open, en overal komt een poot naar buiten om te voelen      Pleinavond.ramen_dicht(r)
##   await Pleinavond.chaira(r)            ze steekt haar kop uit het luik, met meel op haar snavel, en zwaait
##   Pleinavond.ketel(r)   Pleinavond.ketel(r, true)      Baba's ketel naast de fontein, leeg en vol

const POTEN := ["raam", "luik", "deur", "dak"]
const NIETS := "kurk6#weg"

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("plein/" + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld("plein/" + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)
static func is_vol(r: Regie) -> bool: return _nu(r, "fontein").begins_with("fontein6#vol")

static func zet(r: Regie) -> void:
	if not r.op_plek(): return
	var n: Dictionary = r.kade["avond6"]                      # een kopie: het bestand zelf blijft zoals het is
	r.kade = r.kade.merged({"straal": n["straal"], "zoom": r.kade["zoom"].merged(n["zoom"], true)}, true)
	if not _nu(r, "fontein").begins_with("fontein6"): _zet(r, "fontein", "fontein6#droog")
	if _nu(r, "raam") == "": _zet(r, "raam", "kier6#raam")
	if _nu(r, "bakkerluik") == "": _zet(r, "bakkerluik", "kier6#luik")
	if _nu(r, "streep6") == "": _zet(r, "streep6", "streep6")
	for g: String in ["fontein", "raam", "bakkerluik"]: r.geen_grapje(g)      # wat ze overdag doen is met water en in het licht: hier doet het verhaal het zelf

# ------------------------------------------------------------------ de fontein

static func gorgelt(r: Regie) -> void:
	if not r.op_plek() or is_vol(r): return
	var stam := "fontein6#druppel" if _nu(r, "fontein") == "fontein6#open" else "fontein6#gorgel"
	r.hoor("fontein_gorgel")
	for i in 7:
		_even(r, "fontein", stam + str(i % 2))
		await r.pauze(0.11)
	if not r.op_plek(): return
	r.wereld.deeltjes().strooi("druppel", Vector2(r.kade["straal"]["van"][0], r.kade["straal"]["van"][1]), 1, 6.0)
	r.hoor("druppel")
	_even(r, "fontein", _nu(r, "fontein"))

static func kurk(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("kurk")
	_zet(r, "fontein", "fontein6#open")
	if not Hoofd.rust: await r.toon("kurk6", [{"beeld": "kurk6", "ms": 1}, {"schuif": [-10, -52], "ms": 260}, {"schuif": [-14, -10], "ms": 160}, {"schuif": [-16, 66], "ms": 300}, {"geluid": "tik"}, {"schuif": [-8, 46], "ms": 220}, {"geluid": "tik"}, {"schuif": [0, 0], "ms": 700}, {"schuif": [48, -50], "ms": 1}])
	_zet(r, "kurk6", NIETS)
static func kurk_weg(r: Regie) -> void: _zet(r, "kurk6", NIETS)

static func stroomt(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("splasj")
	_zet(r, "fontein", "fontein6#vol", true)
	_zet(r, "fonteinbord", "fonteinbord#licht")

static func ketel(r: Regie, vol := false) -> void:
	if vol: r.hoor("ketel_vol")
	_zet(r, "ketel6", "ketel6#vol" if vol else "ketel6")

# ------------------------------------------------------------------ de ramen

static func luik(r: Regie, open := true) -> void:
	r.hoor("luik_open" if open else "luik_dicht")
	_zet(r, "bakkerluik", "kier6#luik_open" if open else "kier6#luik")
	_zet(r, "streep6", "streep6#breed" if open else "streep6")

static func ramen_open(r: Regie) -> void:
	luik(r)
	_zet(r, "raam", "kier6#raam_open")
	_zet(r, "deur", "deur#kier")
	for w: String in POTEN:
		if not r.op_plek(): return
		r.hoor("plop", -8.0)
		_zet(r, "poot6_" + w, "poot6_" + w, true)
		await r.pauze(0.28)
	await r.pauze(0.8)

static func ramen_dicht(r: Regie) -> void:
	for w: String in POTEN: _zet(r, "poot6_" + w, NIETS)
	_zet(r, "raam", "kier6#raam")
	_zet(r, "deur", "deur#dicht")
	luik(r, false)

static func chaira(r: Regie) -> void:
	if not r.op_plek(): return
	var was_open := _nu(r, "bakkerluik") == "kier6#luik_open"
	var poot := _nu(r, "poot6_luik")
	_zet(r, "poot6_luik", NIETS)
	if not was_open: luik(r)
	for i in 7:
		_even(r, "chaira6", "chaira6#%d" % (i % 2))
		await r.pauze(0.2)
	_zet(r, "chaira6", NIETS)
	if not was_open: luik(r, false)
	elif poot != "" and poot != NIETS: _zet(r, "poot6_luik", poot, true)
