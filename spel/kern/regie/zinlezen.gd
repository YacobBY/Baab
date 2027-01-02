# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het kind leest een bord met drie woorden of meer: een zin (de zesde deur, docs/REEKS.md). Net als bij twee woorden (tweewoorden.gd): zegt het kind alleen het eerste woord, dan
## blijft dat aan, hupt Stip naar het volgende, en wacht het oor daarop. Zegt het alles in een keer, dan is het meteen goed. Daarna zegt het bord de hele zin.
##   await load("res://kern/regie/zinlezen.gd").new(r).lees("fataha_baabaa_l_baab", true)      `voorgedaan`: het bord leest de zin eerst voor
## Geeft "goed", "stem" of "hand", net als r.lees.

var r: Regie

func _init(regie: Regie) -> void: r = regie

func lees(zin: String, voorgedaan := false) -> String:
	if r.gestopt or r.bord == null: return ""
	var ids: Array = r.bord.woorden().map(func(q: Dictionary) -> String: return "woord_" + str(q["woord"]))
	if voorgedaan:
		await r.bord.lees_voor(["stukjes", "woord"])
		if r.gestopt: return ""
		await r.zeg("nu_jij")
	if r.gestopt: return ""
	r.paneel.klank_weg()
	if r.paneel.tekst() == "" or r.paneel._gezegd != r.gevraagd: await r.zeg("nu_jij")
	if r.gestopt: return ""
	if not Oor.kan(): await r.zelf_lezen(zin)
	else: r.bord.wijs_rij(0.8)
	var stil: bool = r.stil_geroepen >= 2
	var hulp: Array = [] if stil else [["stukjes"]]
	var hoe := "hand"
	var stemmen := 0
	var al := 0                                              # zoveel woorden las het al
	while Oor.kan() and not r.gestopt:
		var u: Dictionary = await r._luister(["woord_" + zin, ids[al]] if al == 0 else [ids[al], "woord_" + zin], r.KORT_S if stil else r.BEURT_S, zin)
		if r.gestopt: return ""
		if u["soort"] == "goed" and u["wie"] == ids[al] and al < ids.size() - 1:
			r.bord.gelezen(al)
			al += 1
			r.hoor("ster")
			continue
		if u["soort"] == "goed" or u["soort"] == "stem" and stemmen > 0:
			hoe = u["soort"]
			break
		if u["soort"] == "weg":                              # het kind tikte op het bord: dat las voor, en nu mag het weer
			r.paneel.zeg_weer()
			continue
		if u["soort"] == "stem": stemmen += 1
		elif u["soort"] == "stil" and al >= 1:               # een stuk las het zelf, en dat is genoeg: het bord zegt de rest
			hoe = "goed"
			break
		elif u["soort"] == "stil" and not hulp.is_empty(): pass
		else:
			r.stil_geroepen += 1
			break
		await r.bord.lees_voor(PackedStringArray(hulp.pop_front() if u["soort"] == "stil" and not hulp.is_empty() else ["stukjes"]), al if al >= 1 else -1)
		if r.gestopt: return ""
		await r.zeg("nu_jij")
		if not r.gestopt: for k in al: r.bord.gelezen(k)
	return await r.gelezen(zin, hoe)
