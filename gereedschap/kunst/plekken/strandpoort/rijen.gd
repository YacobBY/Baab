# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/markt/rijen.gd"
## De kleuren van de strandpoort, naast die van de markt: elke rij loopt in tien trappen van vol zonlicht naar diepe schaduw. Het licht kiest de trap.
const GEEL: Array = [Color("#FFFBD2"), Color("#FFEFA0"), Color("#FFDC6E"), Color("#FBC54E"), Color("#EBA844"), Color("#CD8842"), Color("#A56B44"), Color("#7E5142"), Color("#5E3E40"), Color("#462F3B")]      ## het hout van de poort
const KALK: Array = [Color("#FFFCEC"), Color("#FFF5DC"), Color("#FCEAC9"), Color("#F3DAB8"), Color("#E3C4A9"), Color("#CBA99C"), Color("#AC8D8F"), Color("#8B7280"), Color("#6D5B70"), Color("#54485E")]      ## de muur
const BLOK: Array = [Color("#FFF6DA"), Color("#FCE6BE"), Color("#F3D2A4"), Color("#E3B98D"), Color("#CB9C7D"), Color("#AC8072"), Color("#8B6769"), Color("#6D515F"), Color("#533F53"), Color("#3F3146")]      ## de stenen om de poort
const ZAND: Array = [Color("#FFFBE4"), Color("#FFF3CD"), Color("#FCE6B4"), Color("#F4D69C"), Color("#E5C08A"), Color("#CDA37C"), Color("#AD8472"), Color("#8A6868"), Color("#6A515C"), Color("#503E4E")]
const PETROL: Array = [Color("#DDF3F0"), Color("#AEDFE0"), Color("#7CC4CC"), Color("#52A5B4"), Color("#3B8799"), Color("#2F6D80"), Color("#295768"), Color("#264553"), Color("#223642"), Color("#1C2933")]      ## de theepot
const THEE: Array = [Color("#FFD9A0"), Color("#F5B26A"), Color("#E08A48"), Color("#C26A3C"), Color("#9E5136"), Color("#7C3F33"), Color("#5E3130"), Color("#46262B"), Color("#331D25"), Color("#24151D")]
const DRUP: Array = [Color("#F6FDFF"), Color("#CDEFFB"), Color("#97D9F2"), Color("#62BCE4"), Color("#4398CC"), Color("#3979AC"), Color("#345F89"), Color("#2F4A69"), Color("#28384F"), Color("#1F2838")]
