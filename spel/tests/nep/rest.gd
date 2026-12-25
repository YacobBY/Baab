# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje dat op een tik wacht, en onthoudt welke stukken er klaargezet zijn. Voor test_straks.gd.

const STUKKEN := 9
static var gezet: Array = []

func speel(r: Regie) -> void:
	await r.begin("kade")
	r.stap("wacht")
	await r.tik("sloep", [])

static func vooruit() -> Array[Callable]:
	var uit: Array[Callable] = []
	for i in STUKKEN: uit.append(func(bij: Control) -> void:
		gezet.append(i)
		if i == 1: Reis.vooruit(["kade"])[-1].call(bij)      # een hele wereld: die is er al
		elif i == 2:
			var v := TekenVlak.new()
			v.size = Vector2(344, 352)
			bij.add_child(v)
			v.vraag("baa", "los", "gleuf"))
	return uit
