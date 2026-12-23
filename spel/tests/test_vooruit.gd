# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er klaargezet wordt terwijl het spel nog laadt (Hoofd._laad_vooruit). Dat gebeurt alleen in de browser: hier draait elk stuk een keer, en het laat niets achter.
func test_elk_stuk_lukt_en_laat_niets_achter() -> void:
	var h := await hoofd()
	var voor := JSON.stringify(Staat.gegevens)
	var onder := Control.new()
	onder.size = h.size
	h.add_child(onder)
	for stuk: Callable in load("res://verhaal/hoofdstuk1.gd").vooruit():
		var had := onder.get_child_count()
		stuk.call(onder)
		await beelden(2)
		waar(onder.get_child_count() >= had, "er verdween iets")
	waar(onder.get_child_count() >= 12, "er hing maar weinig onder de titel: %d" % onder.get_child_count())
	onder.free()
	await beelden(2)
	gelijk(JSON.stringify(Staat.gegevens), voor, "wat het spel onthoudt")
	gelijk(h.naam, "titel", "scherm")
	gelijk(Geluid._plek_laag, "", "de zee klinkt nog niet")
	gelijk(Geluid.mist, [], "geluiden die er niet zijn")
	gelijk(h.regie, null, "er loopt nog geen verhaal")
	ruim_op()

## start.gd haalt het spel in stukken binnen. Een stuk dat er niet meer is zou alleen de browser merken.
func test_de_stukken_van_het_begin() -> void:
	var stukken: Array[String] = load("res://start.gd").STUKKEN
	for pad in stukken: waar(ResourceLoader.exists(pad), pad + " is er")
	gelijk(ProjectSettings.get_setting("application/run/main_scene"), "res://start.tscn", "het spel begint hier")
	waar(ResourceLoader.exists("res://start.tscn"), "start.tscn is er")
