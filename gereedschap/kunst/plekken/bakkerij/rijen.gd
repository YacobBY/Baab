# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/beerhut/rijen.gd"
## De kleuren van de bakkerij, naast die van de strandpoort en het hutje: elke rij loopt in tien trappen van vol licht naar diepe schaduw. Het is er warm: ook de schaduw is roodbruin.
const STUC: Array = [Color("#FFF6DC"), Color("#FFECC6"), Color("#FCDCAE"), Color("#F3C799"), Color("#E3AF89"), Color("#CB957C"), Color("#AC7C72"), Color("#8B6467"), Color("#6C4F5B"), Color("#523E4D")]      ## de wand
const BAKSTEEN: Array = [Color("#FFDDB4"), Color("#FBBE8E"), Color("#EC9E72"), Color("#D67F5F"), Color("#BA6654"), Color("#9A514D"), Color("#7B4149"), Color("#5F3443"), Color("#48293A"), Color("#351F2E")]      ## de oven
const GLOED: Array = [Color("#FFFBE0"), Color("#FFEFA6"), Color("#FFD968"), Color("#FFBA4A"), Color("#FA9540"), Color("#E96F3E"), Color("#C64F3E"), Color("#9A3A3C"), Color("#6B2A36"), Color("#44202E")]      ## het vuur
const DEEG: Array = [Color("#FFFDF3"), Color("#FFF8E6"), Color("#FBEED6"), Color("#F1DDC3"), Color("#DFC5B0"), Color("#C6A9A0"), Color("#A78B90"), Color("#876F7D"), Color("#68566A"), Color("#4E4257")]
const KORST: Array = [Color("#FFF0C2"), Color("#FFDC98"), Color("#F8C06E"), Color("#E89F52"), Color("#CF8044"), Color("#B0643D"), Color("#8E4D3A"), Color("#6D3C37"), Color("#522E33"), Color("#3C232C")]      ## gebakken
const BLIK: Array = [Color("#D9DCEA"), Color("#B6BACF"), Color("#9397B3"), Color("#757898"), Color("#5E6080"), Color("#4D4E6B"), Color("#3F3F58"), Color("#333347"), Color("#292938"), Color("#20202C")]      ## de bakplaat
const JUTE: Array = [Color("#FFF7E0"), Color("#F9E9C8"), Color("#EDD5AC"), Color("#DBBD93"), Color("#C2A07E"), Color("#A48370"), Color("#856864"), Color("#695259"), Color("#51404C"), Color("#3D3140")]
const TEGELS: Array = [Color("#FFEFD0"), Color("#FADDB6"), Color("#EFC59B"), Color("#DFA985"), Color("#C98D75"), Color("#AD7369"), Color("#8E5C60"), Color("#704956"), Color("#56394A"), Color("#402C3B")]      ## de vloer
