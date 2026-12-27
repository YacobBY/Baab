# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/bakkerij/rijen.gd"
## De kleuren van de toren van binnen, naast die van de bakkerij: elke rij loopt in tien trappen van vol licht naar diepe schaduw. De steen is dezelfde als in ui/gatvlak.gd van het spel: blauw en paars.
const TOREN: Array = [Color("#E6E8F6"), Color("#C9CDE9"), Color("#A9AED6"), Color("#8C91C1"), Color("#7478AC"), Color("#5F6296"), Color("#4C4E7E"), Color("#3B3C67"), Color("#2C2C52"), Color("#1F1E3E")]      ## muur en vloer
const LEUNING: Array = [Color("#FFF0C4"), Color("#F8D898"), Color("#E5B974"), Color("#C89A5C"), Color("#A77D52"), Color("#85624B"), Color("#664A46"), Color("#4C3740"), Color("#372939"), Color("#271F31")]
const GRIJSLUCHT: Array = [Color("#E8ECF4"), Color("#D2D9E8"), Color("#B9C3DA"), Color("#9FABCA"), Color("#8693B8"), Color("#6F7CA4"), Color("#5B668D"), Color("#495274"), Color("#39405E"), Color("#2B304A")]      ## regen en mist
const ZOMER: Array = [Color("#FFFDE8"), Color("#FFF6CC"), Color("#FFEBAA"), Color("#FFDC8C"), Color("#F8C678"), Color("#E3A86C"), Color("#C18965"), Color("#996B5D"), Color("#735052"), Color("#523A45")]      ## het kamertje vol zon
const ZILVER: Array = [Color("#FFFFFF"), Color("#F1F6FF"), Color("#DCE7FA"), Color("#C3D3EF"), Color("#A7BADF"), Color("#8B9FCB"), Color("#7185B1"), Color("#5A6C94"), Color("#465576"), Color("#35415B")]
