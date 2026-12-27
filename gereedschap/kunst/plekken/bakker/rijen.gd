# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/strandpoort/rijen.gd"
## De kleuren van voor de bakker, naast die van de strandpoort: elke rij loopt in tien trappen van vol zonlicht naar diepe schaduw. Het licht kiest de trap.
const GEVEL: Array = [Color("#FFF6EA"), Color("#FDE8DA"), Color("#F7D6C8"), Color("#ECC1B5"), Color("#DBA9A3"), Color("#C29093"), Color("#A27783"), Color("#826073"), Color("#654C62"), Color("#4D3B50")]      ## de roze kalk van de bakker, zoals op het plein
const PAN: Array = [Color("#FFD9BC"), Color("#F9B794"), Color("#EC9573"), Color("#D8775C"), Color("#BC5E4F"), Color("#9B4B47"), Color("#7B3D41"), Color("#5F313A"), Color("#482731"), Color("#351E28")]      ## dakpannen en baksteen
const KORST: Array = [Color("#FFF0C2"), Color("#FBD992"), Color("#F0BA68"), Color("#DE994A"), Color("#C37A3C"), Color("#A35F36"), Color("#824A33"), Color("#65392F"), Color("#4C2B28"), Color("#372021")]      ## een goudbruine korst: brood, en de deur
const KRUIM: Array = [Color("#FFFDF0"), Color("#FFF6DB"), Color("#FCEBC2"), Color("#F3DAA8"), Color("#E3C292"), Color("#CBA47F"), Color("#AC8570"), Color("#8B6860"), Color("#6B4F52"), Color("#503C45")]      ## van binnen
const INKT: Array = [Color("#C3CDF0"), Color("#7F8CC0"), Color("#545F92"), Color("#3E4670"), Color("#313758"), Color("#292D48"), Color("#22253B"), Color("#1C1E30"), Color("#171826"), Color("#12131E")]      ## brood van inkt
const DEEG: Array = [Color("#FFFFF8"), Color("#FFFAEA"), Color("#F9EFDA"), Color("#EFE0C8"), Color("#DECBB4"), Color("#C5AF9F"), Color("#A6908A"), Color("#867275"), Color("#685860"), Color("#4E424E")]
const BINNEN: Array = [Color("#FFF3C9"), Color("#FFE3A2"), Color("#FBCB80"), Color("#EEAE66"), Color("#D69055"), Color("#B6734A"), Color("#925A43"), Color("#70463C"), Color("#543635"), Color("#3E292D")]      ## de bakkerij, door het luik en de deur: warm van het vuur
const VUUR: Array = [Color("#FFFBD6"), Color("#FFEFA3"), Color("#FFD465"), Color("#FFB043"), Color("#F98A3A"), Color("#E3653A"), Color("#BC4938"), Color("#8F3835"), Color("#652B2F"), Color("#452127")]
