# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een hoofdstukje dat meteen uit is terwijl er nog een lus van loopt, zoals _lokt() als het kind precies dan weggaat (tests/test_losse_lus.gd).

static var geteld := 0
var _keer := 3                         ## van dit script zelf: is het weg, dan is dit er ook niet meer

static func vooruit() -> Array[Callable]: return []

func speel(r: Regie) -> void: _lokt(r)

func _lokt(r: Regie) -> void:
	while _keer > 0:
		await r.get_tree().process_frame
		_keer -= 1
		geteld += 1
