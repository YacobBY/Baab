# SPDX-License-Identifier: GPL-3.0-or-later
class_name NaamSpel
extends ZeeSpel
## Je eigen naam (docs/VERHAAL-7.md, hoofdstukje 5, stap 6): een leeg bord, en het kind schrijft wat het wil. Het spel leest het niet, en zegt er niets over.
##   await r.eigen_naam({"kleur": "blauw", "zinnen": ["schrijf_hem_zoals_jij_wilt"]}) -> bool      tot het vinkje. Tien tellen niets, en Stip vraagt of hij af is; nog eens tien, en het bord hangt
##                                          vanzelf, ook als het leeg is. true = er staat iets op. Ging het verhaal weg, dan is r.gestopt waar
##   r.zet_eigen_naam("naam")               in de functie van de plek: hij hangt op het lege hout "borden"."naam" uit <plek>.json
##   r.grapjes["naambord"] = r.eigen_naam_vrij      verder schrijven, zo vaak als het wil
## Een tik op het boekje doet het open, om naar de letters te kijken. Bewaard op het toestel, en nergens anders: EigenNaam.wis() maakt het bord weer leeg.

const VRAAG_NA := 10.0
const VRAAG := "is_hij_af_tik_op_het_vinkje"

var vlak: EigenNaam
var _af := false

func hangt() -> bool: return is_instance_valid(r) and _is_groot(vlak) and r.op_plek()

func _leg() -> void:
	if not hangt(): return
	var v := r._vak_vlak()
	vlak.position = v.position.round()
	vlak.size = v.size.round()

func _begin(kleur: String) -> void:
	weg()                                                    # speelde het kind er al mee, dan gaat dat eerst weg: anders ruimt _zet_groot() het nieuwe op
	vlak = EigenNaam.new()
	if EigenBord.KLEUR.has(kleur): vlak.kleur = kleur
	_zet_groot(vlak)
	vlak.set_meta("weg", weg)
	_leg()
	vlak.haal_terug()
	if EigenBord.KLEUR.has(kleur): vlak.kleur = kleur
	if not r.wereld.resized.is_connected(_leg): r.wereld.resized.connect(_leg)
	var k := Paneel.Knopje.maak("toeter_klaar", "sluit")
	k.position = Vector2(-4.0, -16.0)
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_af = true
		_speelt = false)
	vlak.add_child(k)
	_af = false
	r._kom_op(vlak)

func weg() -> void:
	if not is_instance_valid(vlak): return
	var v := vlak
	vlak = null
	if not v.leeg(): v.bewaar()
	if not is_instance_valid(r): return v.queue_free()
	if r.op_plek() and r.wereld.resized.is_connected(_leg): r.wereld.resized.disconnect(_leg)
	if r.groot == v: r.groot = null
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dooft(v)
	_leg_klein()

func speel(hoe := {}) -> bool:
	if r.gestopt or not r.op_plek(): return false
	_begin(str(hoe.get("kleur", "")))
	r._zet_wacht("tik", "naambord")
	r.zeg(hoe.get("zinnen", []))
	var vroeg := [false]
	await r.tot(func() -> bool:
		if not hangt() or _af: return true
		r._stil = 0.0
		if _praat() or Hoofd.nu.blad() != null or r.paneel.boekje_is_open(): vlak.stilte = 0.0
		if vlak.stilte <= VRAAG_NA: return false
		if vroeg[0]: return true                             # hij hangt vanzelf
		vroeg[0] = true
		vlak.stilte = 0.0
		if not Zinnen.van(VRAAG).is_empty(): r.zeg([VRAAG])
		return false)
	if r.gestopt or not hangt(): return false
	r._zet_wacht("")
	var staat := not vlak.leeg()
	weg()
	return staat

func vrij(kleur := "") -> void:
	if r.gestopt or not r.op_plek() or not _mag_spelen(): return
	_begin(kleur)
	var mijn := vlak.get_instance_id()
	await _speelt_door(vlak, func() -> bool: return hangt() and vlak.stilte < 0.5)
	if is_instance_valid(vlak) and vlak.get_instance_id() == mijn: weg()      # begon het verhaal er intussen zelf een, dan blijft die
	_uitgespeeld()

var _hangt: Array = []                 ## [waar, het kleine bord]
func hang_op(waar: String) -> void:
	var g: Dictionary = r.kade.get("borden", {}).get(waar, {})
	if g.is_empty() or not r.op_plek(): return
	_hangt = [waar, EigenNaam.klein(g)]
	r.wereld.toneel().add_child(_hangt[1])
func _leg_klein() -> void: if _hangt.size() > 1 and is_instance_valid(_hangt[1]): _hangt[1].queue_redraw()
