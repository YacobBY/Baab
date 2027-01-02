# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoorproef
extends Zwerfproef
## De basis van test_hoor_je_dat.gd en test_hoor_je_dat_2.gd: die draaien naast elkaar.
## Vraagt iemand "Hoor je dat?", dan heeft het kind het ook echt gehoord: het geluid klonk net daarvoor, hard genoeg, en er praatte nog niemand overheen (zodra er iemand praat zakt al het andere weg).

## Per hoofdstukje: bij deze zin hoort dit geluid.
const BIJ := {
	6: {"hoor_je_dat_rana": "toeter_pfff"},
	13: {"daar_gromt_iets": "grom", "wie_zegt_daar_mmm": "muis_mmm", "de_leeuw_is_uitgeslapen": "gaap", "hoor_je_die_pan": "pan_sist"},
	16: {"hoor_je_die_pan": "pan_sist"},
	22: {"kijk_eens_naar_de_bel": "bel_dof"},
	29: {"hij_gorgelt": "gorgel_walvis"},
	30: {"baba_ze_doet_zo_raar": "fontein_gorgel"},
	31: {"regent_het_binnen": "tok_groot"},
	32: {"tik_dat_is_taa": "tik_glas", "wie_doet_daar_tok": "tok_groot", "wie_zoemt_daar_zo_dik": "hommel_ver"}}
## Hier is wat je hoort een stem, of het bakspel zelf: daar komt de zin pas als die uit is.
const STEM := ["hoorde_je_dat_noer", "hoorde_je_dat_chajr", "hij_stopt_bij_b", "hoor_je_de_bel"]
const EERST := 2                       ## beelden: in de proeven is een beeld een kwart tel. Zo lang klinkt het alleen
const TERUG := 14                      ## en langer geleden telt het niet meer
const ZACHT := -4.0                    ## dB

var _klonk: Array = []                 ## [geluid, beeld, dB]
var _was := ""
var _zei := {}                         ## zin -> wat er niet klopte; "" = goed

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt == _was: return
	_was = r._spreekt
	var bij: Dictionary = BIJ.get(r.nummer, {})
	if not bij.has(_was) or _zei.has(_was): return           # de eerste keer telt; daarna is het hulp
	var beste := "er klonk geen %s" % bij[_was]
	for q: Array in _klonk: if str(q[0]).begins_with(bij[_was]):
		var geleden: int = Engine.get_process_frames() - int(q[1])
		if geleden > TERUG: continue
		if q[2] < ZACHT: beste = "%s was te zacht: %.0f dB" % [q[0], q[2]]
		elif geleden < EERST: beste = "%s begon maar %d beelden eerder" % [q[0], geleden]
		else:
			beste = ""
			break
	_zei[_was] = beste

func _hoofdstuk(nr: int) -> void:
	oor = "goed"
	_klonk.clear()
	_zei.clear()
	_was = ""
	var hoor := func(naam: String, db: float) -> void: _klonk.append([naam, Engine.get_process_frames(), db])
	Geluid.begint.connect(hoor)
	await _volgt_de_hints(nr)
	Geluid.begint.disconnect(hoor)
	for zin: String in BIJ[nr]: gelijk(_zei.get(zin, "niemand zei het"), "", "hoofdstukje %d, %s" % [nr, zin])
