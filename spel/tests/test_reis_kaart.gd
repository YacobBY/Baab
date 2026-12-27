# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De kaart van de stad: van elke plaats waar het kind kan staan loopt het naar elke plek ernaast, en vandaar weer terug. Een uitgang naar een plek die er nog niet is
## telt nog niet mee: komt er een plek bij, dan loopt deze proef er vanzelf langs.

const Nep := preload("res://tests/nep/nepplekken.gd")
## Waar je eerst iets voor moet doen: dat is hier al gebeurd. Zolang de brug omhoog staat kan niemand naar de overkant (test_brug.gd kijkt daarnaar).
const AL_GEDAAN := {"brug/brug": "brug#neer", "brug/kloof": ""}
## Hier staat nooit het kind zelf: op de paal van Qamar, achter het tafeltje en de kist, in de boot, in het kamertje van de zomer, en op de rots in de boot, in de deur en in de mand. Daar loopt het dus ook niet heen.
const NIET_VOOR_JOU: Array[String] = ["steiger/qamar_paal", "steiger/nabil28", "steiger/nabil_sleutel", "steiger/boot_speler", "steiger/boot_maatje", "steiger/boot_qamar", "trapgat/baba_zomer", "rots/baba", "rots/wachter", "rots/mand"]

## Alle plekken zijn open. Liggen er twee uitgangen op een plaats (de poort op de kade: het plein of de heuvel), dan kent dit kind van die twee alleen waar het nu heen wil.
func _ken(r: Regie, er: Dictionary, plek: String, u: Dictionary) -> void:
	var tweeling: Array = Platen.plek(plek)["uitgangen"].filter(func(q: Dictionary) -> bool: return q["id"] != u["id"] and q["vlak"] == u["vlak"]).map(func(q: Dictionary) -> String: return q["naar"])
	r.plekken.clear()
	for p: String in er: if not p in tweeling: r.plekken[p] = func() -> void: pass

func test_overal_heen_en_terug() -> void:
	var er := Platen.plekken()
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var h := await hoofd(maat)
		h.speel(2)
		await _tot(h, func() -> bool: return h.regie.wachten.wacht_nu)
		Nep.ruim_op()                                        # vanaf hier de echte plekken
		var r: Regie = h.regie
		for d: String in AL_GEDAAN: if er.has(d.get_slice("/", 0)): r.beeld(d, AL_GEDAAN[d])
		for plek: String in er:
			for u: Dictionary in Platen.plek(plek)["uitgangen"]:
				_ken(r, er, plek, u)
				if er.has(u["id"]): gelijk(u.get("naar", ""), u["id"], "%s: de uitgang %s zegt waar hij heen gaat" % [plek, u["id"]])
				if not er.has(u.get("naar", "")): continue
				waar(u["naar"] in er[plek]["uitgangen"], "%s: de uitgang %s staat ook in plekken/index.json" % [plek, u["id"]])
				# de twee trappen van de grote trap heten anders dan waar ze heen gaan: die doet alleen het verhaal open, en je komt er niet langs terug
				if u["id"] == u["naar"]: waar(not r.reis._uitgang(u["naar"], plek).is_empty(), "van %s kun je terug naar %s" % [u["naar"], plek])
				for s: String in Platen.plek(plek)["staan"]:
					if Platen.plek(plek)["staan"][s].size() > 3 or "%s/%s" % [plek, s] in NIET_VOOR_JOU: continue      # daar zit of klimt iemand
					await r.reis.ga(plek)
					await r.wereld.loop("speler", s)
					var wat := "%s, van %s naar %s, op %s" % [plek, s, u["naar"], maat]
					if r.wereld.dier("speler") == null or r.wereld.dier("speler").voet().distance_to(Platen.op_plek(r.wereld.plek, Platen.plek(plek)["staan"][s][0], Platen.plek(plek)["staan"][s][1])) > 8.0:
						if not s.begins_with("stip_"): fout("%s: daar kan het kind niet komen" % wat)
						continue
					r.wereld.tik(r.wereld.vlakken()["uitgang:" + u["id"]].get_center())
					await _tot(h, func() -> bool: return r.reis.plek == u["naar"], wat)
					_kijk(r, wat)
		h.stop_verhaal()
		await beelden(2)
		ruim_op()
	Hoofd.boek = {}

## Een tik op een uitgang, of op de deur die erin staat (de poort): is hij dicht dan zegt Stip iets, is hij open dan ga je erdoor.
func test_dicht_en_open() -> void:
	var er := Platen.plekken()
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	var h := await hoofd()
	h.speel(2)
	await _tot(h, func() -> bool: return h.regie.wachten.wacht_nu)
	Nep.ruim_op()
	var r: Regie = h.regie
	var gezegd := [""]
	var hoor := func(id: String) -> void: gezegd[0] = id
	Geluid.stem_klaar.connect(hoor)
	for plek: String in er:
		for u: Dictionary in Platen.plek(plek)["uitgangen"]:
			if not er.has(u.get("naar", "")): continue
			_ken(r, er, plek, u)
			await r.reis.ga(plek)
			var deuren: Array = r.wereld.vlakken().keys().filter(func(k: String) -> bool: return k.begins_with("ding:") and r.wereld.uitgang_van(k.trim_prefix("ding:")) == u["id"])
			for k: String in deuren + ["uitgang:" + u["id"]]:
				var wat := "%s: %s in de uitgang %s" % [plek, k, u["id"]]
				await r.reis.ga(plek)
				var waar_: Vector2 = r.wereld.vlakken()[k].get_center()
				await _tot(h, func() -> bool: return r._spreekt == "", wat)      # wat ze net zegt zegt ze niet nog eens
				r.sluit(u["naar"], "die_slapen_nog")
				gezegd[0] = ""
				r.wereld.tik(waar_)
				for i in 60: if gezegd[0] == "": await beelden()
				gelijk([gezegd[0], r.reis.plek], ["nl/die_slapen_nog", plek], wat + ", dicht")
				r.open(u["naar"])
				r.wereld.tik(waar_)
				await _tot(h, func() -> bool: return r.reis.plek == u["naar"], wat + ", open")
	Geluid.stem_klaar.disconnect(hoor)
	h.stop_verhaal()
	await beelden(2)
	ruim_op()
	Hoofd.boek = {}

## Elke plek laat zich vooraf klaarzetten, bij dag en bij nacht, met elk dier dat er is (`vooruit()` van een hoofdstukje).
func test_vooraf_klaarzetten() -> void:
	var h := await hoofd()
	var dieren: Array = Array(DirAccess.get_files_at("res://beeld/dieren")).filter(func(f: String) -> bool: return f.ends_with(".png") and not "@" in f).map(func(f: String) -> String: return f.get_basename())
	for plek: String in Platen.plekken():
		for nacht: bool in [false, true] if Platen.beeld(plek, "avond") != null else [false]:
			var bij := Control.new()
			bij.size = h.size
			h.add_child(bij)
			for f: Callable in Reis.vooruit([plek], dieren, nacht):
				f.call(bij)
				await beelden()
			waar(bij.get_children().any(func(k: Node) -> bool: return k is Scherm and k.plek["id"] == plek), "%s staat klaar" % plek)
			for d: String in dieren: waar(Platen._texturen.get("res://beeld/dieren/%s.png" % d) != null, "%s: en %s ook" % [plek, d])
			bij.free()
	Platen._blijft.clear()
	ruim_op()

func _tot(h: Hoofd, f: Callable, wat := "") -> void:
	for i in 300:
		await beelden()
		if h.regie.paneel != null and not h._wisselt and f.call(): return
	fout("%s: dat komt niet: %s" % [wat, h.regie.stand()])

## Jij en Stip staan er allebei, in beeld, en niet op dezelfde plaats.
func _kijk(r: Regie, wat: String) -> void:
	var zicht := Rect2(0, 0, r.wereld.size.x, r.paneel.position.y + 8.0)
	var voeten: Array[Vector2] = []
	for id: String in ["speler", "maatje"]:
		var n: Node2D = r.wereld.dier(id)
		if n == null: fout("%s: %s is er niet" % [wat, id])
		else:
			voeten.append(r.wereld.op_scherm(n.voet()))
			if not zicht.has_point(voeten[-1]): fout("%s: %s staat buiten beeld, op %s" % [wat, id, voeten[-1]])
	if voeten.size() == 2 and voeten[0].distance_to(voeten[1]) < 16.0: fout("%s: jij en Stip staan op dezelfde plaats" % wat)
