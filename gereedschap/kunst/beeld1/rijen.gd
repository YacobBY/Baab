# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleuren van de voordeur (titel). Elke rij loopt van vol lamplicht (room en goud) langs perzik naar schemer (lila en blauw), tien trappen; het licht kiest de trap.

const MUUR: Array = [Color("#FFF9E6"), Color("#FEEDCF"), Color("#FADFC0"), Color("#F3CDB3"), Color("#E7B9AC"), Color("#D3A4AC"), Color("#B990AC"), Color("#9B7FA6"), Color("#7E709B"), Color("#64618A")]
const STEEN: Array = [Color("#FFFDF2"), Color("#FCF4E2"), Color("#F5E8D5"), Color("#EAD8CB"), Color("#DAC4C4"), Color("#C4AEBA"), Color("#AB98B0"), Color("#9082A4"), Color("#766F95"), Color("#5E5B80")]
const DEUR: Array = [Color("#DDF6E4"), Color("#B4E8DA"), Color("#88D3D0"), Color("#63BAC8"), Color("#4A9FBC"), Color("#3C84AB"), Color("#356B96"), Color("#30567F"), Color("#2C4467"), Color("#283552")]
const GROEN: Array = [Color("#EFF5AC"), Color("#D3E892"), Color("#B0D784"), Color("#8CC27A"), Color("#6CA975"), Color("#558F73"), Color("#477671"), Color("#3E606B"), Color("#374C60"), Color("#303B52")]
const BLOEM: Array = [Color("#FFEDEE"), Color("#FFCFD9"), Color("#FDABC3"), Color("#F485AD"), Color("#E1659B"), Color("#C34F8B"), Color("#A0457C"), Color("#7D3E6C"), Color("#5F375D"), Color("#472F4D")]
const POT: Array = [Color("#FFE3BC"), Color("#FCC79B"), Color("#F2A981"), Color("#E08D70"), Color("#C77566"), Color("#AA6262"), Color("#8B535E"), Color("#6E4759"), Color("#563D51"), Color("#433146")]
const CITROEN: Array = [Color("#FFFCD6"), Color("#FFF2A4"), Color("#FEE06E"), Color("#F5C44F"), Color("#DFA34A"), Color("#BF854B"), Color("#9A6C50"), Color("#795653"), Color("#5F4551"), Color("#48384A")]
const GOUD: Array = [Color("#FFFDE8"), Color("#FFF2AE"), Color("#FFDB66"), Color("#F3B947"), Color("#D4943F"), Color("#AF733F"), Color("#885943"), Color("#674545"), Color("#4F3745"), Color("#3C2C3D")]
const IJZER: Array = [Color("#C6C1D6"), Color("#A6A0BD"), Color("#8883A5"), Color("#6E6A8C"), Color("#5A5776"), Color("#494764"), Color("#3D3C55"), Color("#333249"), Color("#2A293E"), Color("#232233")]
const VLOER: Array = [Color("#FFF7DC"), Color("#FDEACB"), Color("#F6DABD"), Color("#EAC7B4"), Color("#D8B2AE"), Color("#C09DA9"), Color("#A68AA5"), Color("#8B799D"), Color("#716990"), Color("#59587C")]
const DAK: Array = [Color("#FFE2C2"), Color("#FDC5A2"), Color("#F3A687"), Color("#E08975"), Color("#C6716A"), Color("#A75F66"), Color("#875162"), Color("#6A465C"), Color("#523C53"), Color("#3F3047")]
const GLAS: Array = [Color("#FFFDE8"), Color("#FFF4BE"), Color("#FFE58F"), Color("#FFD069"), Color("#F9B656"), Color("#E99C50")]      ## glas waar licht achter brandt: dat blijft altijd zo
