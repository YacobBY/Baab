# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Waar een plaatje niet doorzichtig is telt een tik. Dat komt uit het bestand en niet uit de grafische kaart, en moet voor elk plaatje precies hetzelfde zijn.

const Wereld := preload("res://schermen/wereld/wereld.gd")

func test_uit_het_bestand() -> void:
	var paden: Array[String] = []
	for p: String in Platen.plekken(): paden.append("res://plekken/%s/dingen.png" % p)
	for f in DirAccess.get_files_at("res://beeld/dieren"): if f.ends_with(".png"): paden.append("res://beeld/dieren/" + f)
	waar(paden.size() >= 3, "er is iets om na te kijken")
	for pad in paden:
		var t: Texture2D = load(pad)
		var bestand: Image = Wereld._uit_bestand(t)
		var kaart := t.get_image()
		waar(FileAccess.get_file_as_bytes((t as CompressedTexture2D).load_path).slice(56, 60).get_string_from_ascii() == "RIFF", pad + ": zit als webp in het bestand")
		gelijk(bestand.get_size(), kaart.get_size(), pad + ": even groot")
		var een := BitMap.new()
		var twee := BitMap.new()
		een.create_from_image_alpha(bestand, 0.5)
		twee.create_from_image_alpha(kaart, 0.5)
		waar(een.data == twee.data and een.get_true_bit_count() > 100, pad + ": dezelfde plekken zijn dicht")
