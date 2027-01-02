# SPDX-License-Identifier: GPL-3.0-or-later
class_name Tekst
extends RefCounted
## Een stukje tekst (de zesde deur, docs/REEKS.md): de zinnen die het kind al las staan op een blad onder elkaar, en de stem leest ze achter elkaar voor. De zin die klinkt licht op.
##   var t := Tekst.new(r)
##   await t.lees_voor(["dachalat_ranaa_l_bajt", "thoemma_charadjat"])      geeft false als het verhaal gestopt is

const TUSSEN_S := 0.5                  ## zo lang is het stil tussen twee zinnen: aan het eind van een zin stop je

var r: Regie
var blad: Blad

func _init(regie: Regie) -> void: r = regie

func lees_voor(zinnen: Array) -> bool:
	if r.gestopt: return false
	blad = Blad.new()
	r._boven.add_child(blad)
	var boven: float = Hoofd.randen[1] + 12.0            # het blad mag de hele plek bedekken: zes zinnen hebben de ruimte nodig
	var onder: float = r.paneel.global_position.y - 12.0 if is_instance_valid(r.paneel) else r._boven.size.y * 0.6
	blad.position = Vector2(12.0, boven) - r._boven.global_position
	blad.size = Vector2(r._boven.size.x - 24.0, maxf(80.0, onder - boven))
	blad.zet(zinnen)
	blad.modulate.a = 0.0
	blad.create_tween().tween_property(blad, "modulate:a", 1.0, 0.0 if Hoofd.rust else 0.3)
	r.hoor("papier")
	await r.pauze(0.7)
	for i in zinnen.size():
		if r.gestopt or not is_instance_valid(blad): break
		blad.licht(i)
		Geluid.stem("ar/woord_" + str(zinnen[i]))
		await r.pauze(0.2)
		await r.pauze(maxf(0.8, Geluid.stem_duur()) + TUSSEN_S)
	if is_instance_valid(blad):
		blad.licht(-1)
		await r.pauze(0.8)
	if is_instance_valid(blad):
		var weg := blad
		blad = null
		var tw := weg.create_tween()
		tw.tween_property(weg, "modulate:a", 0.0, 0.0 if Hoofd.rust else 0.25)
		tw.tween_callback(weg.queue_free)
	return not r.gestopt
