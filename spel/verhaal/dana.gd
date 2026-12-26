# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dana, de dolfijn die de letter Daal is (docs/ONTWERP.md, "Drie dieren die een letter zijn"). Ze is klein leven: een ding op de plek, zonder stem. Het ding heet `dana`, en is er pas als het kind
## haar kent. De beelden: dana#0 tot #5 (een sprong), dana#weg (ze zwemt onder water), en bij het tuinhuis dana#kop, #half, #hangt en #plons.
##   Dana.is_er(r)              in de functie van de plek: is Daal thuis, dan springt ze bij een tik op de zee. Stip zegt haar naam, en bij nog een tik komt haar bordje
##   Dana.is_er(r, HAVEN)       hetzelfde, met haar waterlijn daar (kunstpixels): voor de bootjes die binnen liggen, anders verdwijnt ze achter hun zeilen
##   await Dana.springt(r)      een boog uit zee, `hoog` kunstpixels hoger dan gewoon, en `opzij` naar rechts

const BEELD_S := 0.13
const HAVEN := Vector2(111, 168)       ## bij het tuinhuis: net voor de rij bootjes, en achter de daken

static func is_er(r: Regie, waar := Vector2.INF) -> void:
	if not Staat.is_thuis("daal"): return
	r.beeld("dana", "dana#weg")
	r.naamdier(r.reis.plek + "/dana", "daanaa", "dana_naam")
	if not waar.is_finite() or not r.op_plek(): return
	var d: Dictionary = r.wereld.ding("dana")
	if d.is_empty(): return
	d["px"] = waar
	d["s"].z_index = r.wereld.laag(waar + Vector2(0, 8))
	r.wereld.schuif_op(d)

static func springt(r: Regie, hoog := 0.0, geluid := "plonsje", opzij := 0.0) -> void:
	if not r.op_plek(): return
	var w := r.wereld
	var d: Dictionary = w.ding("dana")
	if d.is_empty() or d["bezig"]: return
	d["bezig"] = true
	r.hoor(geluid)
	for i: int in range(6) if not Hoofd.rust else [2]:
		w.laat_zien(d, "dana#%d" % i)
		w.schuif_op(d, Vector2(opzij, -roundf(hoog * [0.0, 0.0, 1.0, 1.0, 0.0, 0.0][i])))      # hoger als ze los is van het water
		await r.pauze(BEELD_S if not Hoofd.rust else BEELD_S * 6.0)
		if not is_instance_valid(w): return
	w.schuif_op(d)
	d["bezig"] = false
	w.laat_zien(d)
