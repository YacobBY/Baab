# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/bakkerij/rijen.gd"
## De kleuren van de kamer van de wachter, naast die van de bakkerij: elke rij loopt in tien trappen van vol licht naar diepe schaduw. De zon staat laag: het licht is goud, en de schaduw paarsblauw.
const BLOKKEN: Array = [Color("#FFFBE6"), Color("#FFF3D0"), Color("#FBE7BC"), Color("#F2D7AC"), Color("#E3C2A0"), Color("#CBA697"), Color("#AC898E"), Color("#8B6F82"), Color("#6C5873"), Color("#524560")]      ## de ronde muur
const SCHELP: Array = [Color("#FFF4EC"), Color("#FFE0D2"), Color("#FDC6B6"), Color("#F5A99E"), Color("#E48E8C"), Color("#C9747D"), Color("#A65D6E"), Color("#824A5F"), Color("#623A4F"), Color("#492D40")]      ## het bed
const ZOMERLUCHT: Array = [Color("#F9E2B4"), Color("#FBE8BE"), Color("#FDEECB"), Color("#FFF3D6")]
const NAMIDDAGZEE: Array = [Color("#CFEDE6"), Color("#A6DBDA"), Color("#7FC6CE"), Color("#5FAFC0")]
const RAND := Color("#FFD27A")         ## het randje om een bord dat licht geeft
