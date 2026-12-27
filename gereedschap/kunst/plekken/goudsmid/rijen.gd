# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/winkeltje/rijen.gd"
## De kleuren van de winkel van de goudsmid, naast die van het winkeltje: elke rij loopt in tien trappen van vol zonlicht naar diepe schaduw. Het licht kiest de trap.
## Het goud is warmer en doffer dan een lichtje: anders telt een kind die mee (VERHAAL-5, "Waar je bij het bouwen op let").
const OUDGOUD: Array = [Color("#FFF0C2"), Color("#FCD98B"), Color("#F2BB56"), Color("#DD9A3C"), Color("#BC7A35"), Color("#965C35"), Color("#734535"), Color("#563331"), Color("#3F262A"), Color("#2C1C21")]
const WINKELWAND: Array = [Color("#EEF0FA"), Color("#DBE0F3"), Color("#C4CCE8"), Color("#ABB5DB"), Color("#929CCA"), Color("#7B84B5"), Color("#666D9C"), Color("#535882"), Color("#42456A"), Color("#323351")]      ## de wand van de winkel: zacht paarsblauw, daar glimt goud het best op
const FLUWEEL: Array = [Color("#F9D3DC"), Color("#EBA8BA"), Color("#D67F9A"), Color("#BC5E80"), Color("#9D496C"), Color("#803A5B"), Color("#662F4C"), Color("#4E263D"), Color("#3A1D2F"), Color("#2A1623")]      ## het kleed over de tafel, en de banen van het zonnescherm
const PAPIER: Array = [Color("#FFFDF2"), Color("#FBF1DA"), Color("#F0DFC0"), Color("#DEC6A6"), Color("#C4A78E"), Color("#A3877A"), Color("#82696A"), Color("#64505A"), Color("#4B3C48"), Color("#362C38")]
const OPGEGRAVEN: Array = [Color("#FBEFC9"), Color("#F3DEAE"), Color("#E6C88F"), Color("#D6B27A"), Color("#CBA466"), Color("#AE8556"), Color("#8C694C"), Color("#6B5044"), Color("#4D3A38"), Color("#35292B")]      ## opgegraven zand, zo geel als het hoopje van goudsmid@hoopje
const NEUS: Array = [Color("#FFD9D6"), Color("#FBB6B8"), Color("#EE8F9A"), Color("#D26F82"), Color("#AC566D"), Color("#874459"), Color("#663548"), Color("#4C2938"), Color("#381F2B"), Color("#28171F")]
const VACHT: Array = [Color("#B9A9B4"), Color("#A08E9E"), Color("#877488"), Color("#6F5D73"), Color("#5B4A60"), Color("#493B4F"), Color("#3A2F40"), Color("#2D2533"), Color("#221C27"), Color("#18141C")]
