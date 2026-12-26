# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het kind leest een bord met twee woorden (docs/VERHAAL-3.md, "Zo gaan twee woorden op één bord"). Hoort bij de regie; een hoofdstukje gebruikt `r`:
##   await r.toon_bord("man_anta", ["goud", ...])
##   await r.lees_twee("man_anta", 1)      het tweede woord is nieuw: dat doet het bord eerst voor (0 = het eerste, -1 = het kind kent ze allebei). Geeft "goed", "stem" of "hand", net als r.lees
## Zegt het kind alleen het eerste, dan blijft dat aan, hupt Stip over het gat, en wacht het oor op het tweede. Zegt het ze allebei, dan is het meteen goed. Daarna zegt het bord ze: eerst
## het ene, dan het andere, en dan samen.

var r: Regie

func _init(regie: Regie) -> void: r = regie

func lees(woord: String, nieuw := -1) -> String:
	if r.gestopt or r.bord == null: return ""
	var ids: Array = r.bord.woorden().map(func(q: Dictionary) -> String: return "woord_" + str(q["woord"]))
	if nieuw >= 0:
		await r.bord.lees_voor(["namen", "stukjes"], nieuw)
		if r.gestopt: return ""
		await r.zeg("nu_jij")
	if r.gestopt: return ""
	r.paneel.klank_weg()                                     # wat er net klonk hoeft het kind niet te lezen
	if r.paneel.tekst() == "" or r.paneel._gezegd != r.gevraagd: await r.zeg("nu_jij")
	if r.gestopt: return ""
	if not Oor.kan(): await r.zelf_lezen(woord)
	else: r.bord.wijs_rij(0.8)
	var stil: bool = r.stil_geroepen >= 2
	var hulp: Array = [] if stil else [["stukjes"]] if nieuw >= 0 else [["namen"], ["stukjes"]]
	var hoe := "hand"
	var stemmen := 0
	var al := 0                                              # zoveel van de twee las het al
	while Oor.kan() and not r.gestopt:
		var u: Dictionary = await r._luister(["woord_" + woord, ids[0]] if al == 0 else [ids[1], "woord_" + woord], r.KORT_S if stil else r.BEURT_S, woord)
		if r.gestopt: return ""
		if u["soort"] == "goed" and al == 0 and u["wie"] == ids[0]:
			al = 1
			r.bord.gelezen(0)
			r.hoor("ster")
			continue
		if u["soort"] == "goed" or u["soort"] == "stem" and stemmen > 0:
			hoe = u["soort"]
			break
		if u["soort"] == "weg":                              # het kind tikte op het bord: dat las voor, en nu mag het weer
			r.paneel.zeg_weer()
			continue
		if u["soort"] == "stem": stemmen += 1
		elif u["soort"] == "stil" and al == 1:               # de helft las het zelf, en dat is genoeg: het bord zegt de rest
			hoe = "goed"
			break
		elif u["soort"] == "stil" and not hulp.is_empty(): pass
		else:
			r.stil_geroepen += 1
			break
		await r.bord.lees_voor(PackedStringArray(hulp.pop_front() if u["soort"] == "stil" else ["stukjes"]), 1 if al == 1 else -1)
		if r.gestopt: return ""
		await r.zeg("nu_jij")
		if al == 1 and not r.gestopt: r.bord.gelezen(0)
	return await r.gelezen(woord, hoe)
