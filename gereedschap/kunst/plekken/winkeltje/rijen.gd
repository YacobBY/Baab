# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/strandpoort/rijen.gd"
## De kleuren van het winkeltje, naast die van de strandpoort: elke rij loopt in tien trappen van vol zonlicht naar diepe schaduw. Het licht kiest de trap.
const WAND: Array = [Color("#F7F8E4"), Color("#EAF2DC"), Color("#D9E9D6"), Color("#C4DCD0"), Color("#AECCCB"), Color("#96B8C1"), Color("#7E9FB2"), Color("#68849D"), Color("#546A85"), Color("#42526C")]      ## de planken achter de toonbank, zacht groen
const KERS: Array = [Color("#FFD9CF"), Color("#FBA99E"), Color("#EB6F70"), Color("#D24C5A"), Color("#B03A50"), Color("#8E2F48"), Color("#6E2840"), Color("#532337"), Color("#3E1D2D"), Color("#2D1723")]
const OLIJF: Array = [Color("#F1F3BE"), Color("#D9DF8E"), Color("#B9C368"), Color("#98A552"), Color("#7A8A48"), Color("#617042"), Color("#4D5A3D"), Color("#3D4738"), Color("#303732"), Color("#252A2A")]
const POTGLAS: Array = [Color("#FBFFFA"), Color("#E9F6F1"), Color("#D2E9E8"), Color("#B9D8DE"), Color("#9EC2CF"), Color("#84A9BB"), Color("#6C8EA4"), Color("#57738A"), Color("#455B70"), Color("#364657")]
const KNIKKER: Array = [Color("#F2FCFF"), Color("#B9ECF7"), Color("#6FD0EC"), Color("#38AEDD"), Color("#2C88C4"), Color("#2A69A2"), Color("#294F7E"), Color("#273B5E"), Color("#212C45"), Color("#1A2033")]
const BAAN: Array = [Color("#E8BE86"), Color("#D3A66D"), Color("#BC8B58"), Color("#A6764A"), Color("#8F6340"), Color("#764F35"), Color("#5F3C2A"), Color("#4D3024"), Color("#341F1A"), Color("#24150F")]      ## het zachte hout van de knikkerbaan: dezelfde kleuren als de grote plank waar het kind op schrijft (ui/knikkervlak.gd)
const KOPER: Array = [Color("#FFF3D8"), Color("#FFD6A6"), Color("#F9B47C"), Color("#E89262"), Color("#CD7351"), Color("#AB594C"), Color("#884848"), Color("#683A43"), Color("#4F2F3C"), Color("#3C2634")]      ## en dezelfde koperen pan
const PLANK: Array = [Color("#FFF7DD"), Color("#FCEBC4"), Color("#F5DBA8"), Color("#E9C78E"), Color("#D3AB78"), Color("#B58D69"), Color("#94705D"), Color("#745653"), Color("#584147"), Color("#41303A")]      ## het hout van de vloer
