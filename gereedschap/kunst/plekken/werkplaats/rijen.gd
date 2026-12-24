# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://beeld1/rijen.gd"
## De kleuren van de werkplaats, naast die van de voordeur: elke rij loopt in tien trappen van vol licht naar de donkerste hoek van de kamer.

const VLOERTEGEL: Array = [Color("#FFF0D6"), Color("#FCDFBC"), Color("#F3C9A1"), Color("#E6B089"), Color("#D4987A"), Color("#BB8270"), Color("#9F6E6A"), Color("#825C65"), Color("#674D5E"), Color("#503F56")]
const HOUT: Array = [Color("#FFF0CC"), Color("#F6DCAE"), Color("#E6C28F"), Color("#D2A775"), Color("#B98B62"), Color("#9C7156"), Color("#7F5A4E"), Color("#654847"), Color("#4F3A41"), Color("#3C2E39")]
const BORD: Array = [Color("#A98468"), Color("#8F6E59"), Color("#7A5C4C"), Color("#6A4E43"), Color("#5F473D"), Color("#523C38"), Color("#463334"), Color("#3A2B2F"), Color("#30242A"), Color("#271D24")]
const TEAL: Array = [Color("#E0F6E6"), Color("#BDE9D5"), Color("#94D6C5"), Color("#6EBDB2"), Color("#54A3A0"), Color("#44888F"), Color("#3B6F7D"), Color("#345869"), Color("#2D4456"), Color("#273445")]
const BLAUW: Array = [Color("#EEF7FD"), Color("#CFE6F7"), Color("#A3CCEC"), Color("#77ACDC"), Color("#568CC6"), Color("#4471AC"), Color("#3A5B8E"), Color("#324872"), Color("#2B385A"), Color("#252B46")]
const KERS: Array = [Color("#FFEBC4"), Color("#F9CD97"), Color("#E3A56C"), Color("#C9824F"), Color("#AB6443"), Color("#8B4C3C"), Color("#6D3B39"), Color("#542E35"), Color("#402530"), Color("#2F1D29")]
const LAK: Array = [Color("#FFE9B8"), Color("#FFCB86"), Color("#F7A75E"), Color("#E5824A"), Color("#C96443"), Color("#A84D42"), Color("#863E43"), Color("#673342"), Color("#4F2B3C"), Color("#3C2434")]
const KOPER: Array = [Color("#FFF3D8"), Color("#FFD6A6"), Color("#F9B47C"), Color("#E89262"), Color("#CD7351"), Color("#AB594C"), Color("#884848"), Color("#683A43"), Color("#4F2F3C"), Color("#3C2634")]
const ROOD: Array = [Color("#FFE0D2"), Color("#FCB9A6"), Color("#F3907F"), Color("#E16E67"), Color("#C5555B"), Color("#A34655"), Color("#813B4F"), Color("#633247"), Color("#4B2A3D"), Color("#382332")]
