# SPDX-License-Identifier: GPL-3.0-or-later
extends Letterproef
## In de werkplaats, waar de borden hoog hangen en jullie vooraan staan, en van dichtbij op het dak (zie letterproef.gd).

func test_bij_de_wand() -> void:
	await _bij(3, {"af": ["binnen"], "plek": "werkplaats", "thuis": VIER.slice(0, 3), "dieren": {"baba": {"plek": "werkplaats", "staplek": "rana", "houding": "staartwijs", "kijkt": 0}}}, ["baa", "alif", "noen"], "noen", "eerst_thee")

func test_bij_het_roepbord() -> void: await _bij(4, {}, ["baa", "alif"], "alif", "roepbord")
