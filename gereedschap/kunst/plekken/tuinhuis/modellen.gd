# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat er bij het tuinhuis staat, op naam. Hoe het getekend is staat in de bestanden ernaast; wat op meer plekken staat komt van het dak en uit beeld1/ (tuinspul.gd en dolfijn.gd).
const Lucht := preload("res://plekken/tuinhuis/lucht.gd")
const Stad := preload("res://plekken/tuinhuis/stad.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const Huis := preload("res://plekken/tuinhuis/huis.gd")
const Klimop := preload("res://plekken/tuinhuis/klimop.gd")
const Spul := preload("res://plekken/tuinhuis/spul.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const Daktoren := preload("res://plekken/dak/toren.gd")
const Dakstad := preload("res://plekken/dak/stad.gd")
const Tuinspul := preload("res://beeld1/tuinspul.gd")
const Dolfijn := preload("res://beeld1/dolfijn.gd")
const Eend := preload("res://beeld1/eend.gd")
const Art := preload("res://kern/art.gd")

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "ster": Lucht.ster, "glinster": Lucht.glinster,
		"stad": Stad.plaat, "letterlicht": Stad.letterlicht, "trapdeur": Dakstad.deurglimp, "toren": Toren.toren, "zwerm": Daktoren.zwerm,
		"huis": Huis.huis, "rook": Huis.rook, "deurtje": Huis.deurtje, "luiken": Huis.luiken, "bord": Huis.bord, "punt": Huis.punt,
		"klimop": Klimop.klimop, "muurtje": Klimop.muurtje, "haag": Klimop.haag,
		"paal": Spul.paal, "wegwijzer": Spul.wegwijzer, "brievenbus": Spul.brievenbus, "bankje": Spul.bankje, "lantaarn": Spul.lantaarn, "koffer": Spul.koffer, "cadeau": Spul.cadeau, "kring": Spul.kring,
		"verfpot": Dak.verfpot, "toeter": Spul.toeter, "leitje": Dak.leitje, "karretje": Tuinspul.karretje, "kleintje": Tuinspul.kleintje,
		"dana_springt": Dolfijn.springt, "dana_hangt": Dolfijn.hangt,
		"plas": Eend.plas, "yasmin": Eend.yasmin}
