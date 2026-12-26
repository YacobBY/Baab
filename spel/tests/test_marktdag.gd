# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## De markt gaat open, weer dicht, en het doek glijdt van de dadelkraam (plekken/markt/marktdag.gd). De reis onthoudt hoe het erbij staat.

const HOE := {
	"dicht": {"luik": "luik#dicht", "huisluiken": "huisluiken#dicht", "scherm_vis": "scherm_vis#op", "scherm_dadel": "scherm_dadel#op", "doek": "doek#ligt", "luik_dadel": "luik_dadel#dicht"},
	"open": {"luik": "luik#open", "huisluiken": "huisluiken#open", "scherm_vis": "scherm_vis#uit", "scherm_dadel": "scherm_dadel#uit", "doek": "doek#ligt", "luik_dadel": "luik_dadel#dicht"},
	"luipaard": {"luik": "luik#dicht", "huisluiken": "huisluiken#dicht", "scherm_vis": "scherm_vis#uit", "scherm_dadel": "scherm_dadel#uit", "doek": "doek#ligt", "luik_dadel": "luik_dadel#dicht"},
	"dadels": {"luik": "luik#open", "huisluiken": "huisluiken#open", "scherm_vis": "scherm_vis#uit", "scherm_dadel": "scherm_dadel#uit", "doek": "niets", "luik_dadel": "luik_dadel#open"},
}

func _regie() -> Regie:
	var h := await hoofd()
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 3
	await r.begin("markt", {"staplek": "speler"}, func() -> void: Marktdag.geluid(r))
	return r

func _staat(r: Regie, hoe: String) -> void:
	for d: String in HOE[hoe]: gelijk(r.wereld.ding(d)["naam"], HOE[hoe][d], "%s: %s" % [hoe, d])

func test_open_dicht_en_dadels() -> void:
	var r := await _regie()
	_staat(r, "dicht")
	waar(not Marktdag.is_open(r), "eerst is alles dicht")
	await Marktdag.open(r)
	_staat(r, "open")
	waar(Marktdag.is_open(r) and str(r.wereld.ding("slingers")["naam"]).begins_with("slingers#waai"), "open, met slingers")
	await Marktdag.dicht(r)
	_staat(r, "luipaard")
	waar(not Marktdag.is_open(r), "en weer dicht")
	var kijkt := [0]
	await Marktdag.doek_eraf(r, func() -> void: kijkt[0] += 1)
	await Marktdag.open(r)
	_staat(r, "dadels")
	gelijk(kijkt[0], 1, "een keer kijk je erin")
	# zegt de haan daarna weer luipaard, dan gaat de dadelkraam mee dicht, en het doek blijft weg
	await Marktdag.dicht(r)
	gelijk([r.wereld.ding("luik_dadel")["naam"], r.wereld.ding("doek")["naam"]], ["luik_dadel#dicht", "niets"], "ook het luik van de dadelkraam")
	await Marktdag.open(r)
	_staat(r, "dadels")
	r.stop()
	ruim_op()

## Wat er in hoofdstukje 3 van verhaal 3 op de markt gebeurt kan ook echt: twee bootjes leggen aan, de mand komt naast de haan te staan, en Nabil loopt met zijn kist langs de borden, en
## achter de kramen het beeld uit.
func test_bootjes_en_nabil() -> void:
	var r := await _regie()
	r.zet_bootje("jaa", "viskist", 0, false)
	r.zet_bootje("waaw", "mand", 1, false)
	await beelden(2)
	for q: Array in [["jaa", "viskist"], ["waaw", "mand"]]: waar(Platen.heeft("bootjes", "boot/%s#0" % q[1]), "%s ligt aan dek" % q[1])
	var b := await r.vaart_binnen("jaa", 0, 0.0)
	waar(b != null and b.position.distance_to(Vector2(92, 160)) < 2.0, "Jaa ligt aan de kade")
	var c := await r.vaart_binnen("waaw", 1, 0.0)
	gelijk(r.wereld.ding("mand")["naam"], "niets", "de mand is nog aan boord")
	await r.uitladen(c, "mand")
	gelijk([r.wereld.ding("mand")["naam"], c.lading], ["mand", "leeg"], "en dan staat hij naast de haan")
	b.lading = "leeg"
	r.zet("nabil", "nabil_boot", {"plaat": "nabil@kist"})
	await beelden(1)
	for s: String in ["nabil_vis", "nabil_dadel", "nabil_boot", "nabil_rechts", "nabil_midden", "nabil_links"]:
		await r.loopt("nabil", s)
		var hoort := Platen.op_plek(r.wereld.plek, r.wereld.staplek(s).x, r.wereld.staplek(s).y)
		waar(r.wereld.dier("nabil").voet().distance_to(hoort) < 6.0, "Nabil komt bij %s: %s, het hoort %s" % [s, r.wereld.dier("nabil").voet(), hoort])
	r.weg("nabil")
	r.zet("rana", "rana_dadels", {"plaat": "rana@zak"})
	await r.loopt("rana", "grotetrap")
	waar(r.wereld.dier("rana") == null, "Rana is het beeld uit, met de zak dadels")
	r.stop()
	ruim_op()
