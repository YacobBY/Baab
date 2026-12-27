# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/strandpoort/rijen.gd"
## De kleuren van het hutje, naast die van de strandpoort: elke rij loopt in tien trappen van vol zonlicht naar diepe schaduw. Binnen is het schemerig: het licht kiest bijna overal een donkere trap.
const PLANK: Array = [Color("#D9EDE4"), Color("#B3D8D2"), Color("#8CBFC0"), Color("#6CA3AC"), Color("#568896"), Color("#487182"), Color("#3E5D70"), Color("#364B5F"), Color("#2E3C4F"), Color("#273041")]      ## de wand: van buiten is hij helder blauwgroen
const VLOERHOUT: Array = [Color("#FFF0D2"), Color("#F5DCB8"), Color("#E3C2A0"), Color("#CBA68C"), Color("#B08A7C"), Color("#93716E"), Color("#775B63"), Color("#5E4957"), Color("#493A4A"), Color("#382E3E")]
const DEKEN: Array = [Color("#F3F0FF"), Color("#D9DCFA"), Color("#B5C0F0"), Color("#929FE0"), Color("#7682C8"), Color("#6069AC"), Color("#4E548E"), Color("#404371"), Color("#343557"), Color("#2A2943")]      ## de deken
const LAKEN: Array = [Color("#FFFEF6"), Color("#FBF4E8"), Color("#F0E5DC"), Color("#DDCFD0"), Color("#C3B5C3"), Color("#A699B1"), Color("#887D9C"), Color("#6D6485"), Color("#55506D"), Color("#423F56")]
const UIL: Array = [Color("#FFF2D6"), Color("#F6DDB4"), Color("#E3BF92"), Color("#C99D76"), Color("#A97D63"), Color("#886255"), Color("#6B4C49"), Color("#533B3F"), Color("#402E36"), Color("#30232C")]
const GRIJS: Array = [Color("#FAF6F4"), Color("#E6E1E4"), Color("#CBC5CF"), Color("#ACA6B8"), Color("#8E889F"), Color("#736D86"), Color("#5C576E"), Color("#494559"), Color("#393647"), Color("#2C2A38")]
const LOOK: Array = [Color("#FFFEFA"), Color("#FBF3F0"), Color("#EFDFE4"), Color("#DDC4D2"), Color("#C4A5BC"), Color("#A6879F"), Color("#876C84"), Color("#6A556A"), Color("#524253"), Color("#3F3341")]      ## een bol knoflook
const AARDBEI: Array = [Color("#FFF1F3"), Color("#FFD5DD"), Color("#FDB1C1"), Color("#F28BA4"), Color("#DB6C8B"), Color("#B95575"), Color("#944662"), Color("#723A52"), Color("#562F42"), Color("#412635")]
const VANILLE: Array = [Color("#FFFEF2"), Color("#FFF8DA"), Color("#FFEDB8"), Color("#F8DB95"), Color("#E6BE7B"), Color("#C89C6A"), Color("#A57D60"), Color("#836256"), Color("#644B4B"), Color("#4B393E")]
const PISTACHE: Array = [Color("#F8FFEA"), Color("#E2F5CB"), Color("#C5E7AC"), Color("#A3D396"), Color("#83BA88"), Color("#689C7C"), Color("#55806F"), Color("#456662"), Color("#394F54"), Color("#2E3C44")]
