# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/strandpoort/rijen.gd"
## De kleuren van de zee: die van de strandpoort, en de rots, het gras, het zeildoek, de verf van de boot en twee soorten vlag.
const ROTS: Array = [Color("#F4EEE2"), Color("#DDD5CC"), Color("#C2B9B8"), Color("#A69DA5"), Color("#8B8291"), Color("#71697D"), Color("#5B5469"), Color("#484257"), Color("#383347"), Color("#2B2738")]
const WEI: Array = [Color("#F4F8B4"), Color("#DCEB93"), Color("#BBD978"), Color("#97C268"), Color("#76A85F"), Color("#5C8C59"), Color("#487054"), Color("#3A574C"), Color("#2F4342"), Color("#263337")]
const DOEK: Array = [Color("#FFFDF2"), Color("#FFF6E0"), Color("#F9E9CB"), Color("#EDD6B6"), Color("#D9BCA4"), Color("#BE9E95"), Color("#9E8188"), Color("#7E6779"), Color("#61506A"), Color("#4A3E58")]
const VERF: Array = [Color("#E2F6EF"), Color("#B5E5DC"), Color("#83CDC8"), Color("#58B0B4"), Color("#3F929D"), Color("#347787"), Color("#2D6072"), Color("#294C5E"), Color("#253B4C"), Color("#1F2C3B")]      ## de romp
const GRIJS: Array = [Color("#F3F4F4"), Color("#E3E6E8"), Color("#D0D5DA"), Color("#BAC1C9"), Color("#A2ABB6"), Color("#8892A0"), Color("#6F7A8A"), Color("#596374"), Color("#474F60"), Color("#383E4D")]
const VACHT: Array = [Color("#FFFFFA"), Color("#FBF6EC"), Color("#EFE7E0"), Color("#DCD1D2"), Color("#C2B5BF"), Color("#A496A7"), Color("#85778D"), Color("#695D73"), Color("#52485B"), Color("#3F3748")]
const BORD: Array = [Color("#A98468"), Color("#8F6E59"), Color("#7A5C4C"), Color("#6A4E43"), Color("#5F473D"), Color("#523C38"), Color("#463334"), Color("#3A2B2F"), Color("#30242A"), Color("#271D24")]      ## leeg hout waar letters op komen
