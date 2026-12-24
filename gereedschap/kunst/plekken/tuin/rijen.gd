# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://beeld1/rijen.gd"
## De kleuren van de tuin, naast die van de voordeur: elke rij loopt in tien trappen van vol zonlicht naar diepe schaduw. Het licht kiest de trap (licht.gd).

const GRAS: Array = [Color("#EEF6B4"), Color("#D9EC9C"), Color("#C0DF8B"), Color("#A5D07F"), Color("#8ABF79"), Color("#70AA74"), Color("#5B9570"), Color("#4A7F6C"), Color("#3E6965"), Color("#355459")]
const AARDE: Array = [Color("#E6C49C"), Color("#CFA680"), Color("#B4886A"), Color("#986D59"), Color("#7E584E"), Color("#664745"), Color("#52393F"), Color("#412E38"), Color("#342532"), Color("#291D2B")]
const DROOG: Array = [Color("#FBE9C8"), Color("#F0D6B0"), Color("#E1BF99"), Color("#CCA585"), Color("#B38B75"), Color("#987369"), Color("#7D5F5F"), Color("#654E56"), Color("#50404D"), Color("#3E3444")]      ## aarde die dorst heeft
const DOR: Array = [Color("#FFF7BE"), Color("#F5E592"), Color("#E6CE70"), Color("#D2B45C"), Color("#B99852"), Color("#9D7E4E"), Color("#81684D"), Color("#68564A"), Color("#524647"), Color("#403843")]       ## blad dat dorst heeft
const KLIMOP: Array = [Color("#E0F0AE"), Color("#BCDC92"), Color("#95C583"), Color("#72AC78"), Color("#57936F"), Color("#457B69"), Color("#396562"), Color("#30525A"), Color("#294250"), Color("#233546")]
const VER: Array = [Color("#DDEBD0"), Color("#C6DEC6"), Color("#AFD0BE"), Color("#99C0B5"), Color("#85AFAC"), Color("#749DA4"), Color("#668B9A"), Color("#5A798D"), Color("#50677E"), Color("#46576E")]      ## bomen achter de muur, in de nevel
const DEURGROEN: Array = [Color("#DDF5CC"), Color("#B8E4AF"), Color("#8ED098"), Color("#69B884"), Color("#4C9E75"), Color("#3B8369"), Color("#316A5E"), Color("#2A5353"), Color("#254048"), Color("#20303D")]
const HOUT: Array = [Color("#FFF0CC"), Color("#F9DCAB"), Color("#EDC18B"), Color("#D9A371"), Color("#BE855D"), Color("#9D6A50"), Color("#7D5447"), Color("#614240"), Color("#4A3439"), Color("#372831")]
const STAM: Array = [Color("#F0DDBE"), Color("#D9BF9F"), Color("#BEA086"), Color("#A28473"), Color("#876C66"), Color("#6E585B"), Color("#584750"), Color("#453946"), Color("#362D3B"), Color("#292330")]      ## de bast van de oude boom
const WIT: Array = [Color("#FFFEF4"), Color("#FFF9E6"), Color("#FBEFDC"), Color("#EFE0D3"), Color("#DCCBCB"), Color("#C3B2C0"), Color("#A797B1"), Color("#897DA0"), Color("#6C658C"), Color("#535076")]
const KEI: Array = [Color("#FFF8E8"), Color("#F3E9DA"), Color("#E0D4CB"), Color("#CABDBD"), Color("#B1A4AF"), Color("#968BA0"), Color("#7C738D"), Color("#635D78"), Color("#4E4A64"), Color("#3C3A50")]
const LILA: Array = [Color("#F8EEFF"), Color("#E6D5F8"), Color("#CDB6EC"), Color("#B196DB"), Color("#957BC5"), Color("#7C66AC"), Color("#665593"), Color("#53477A"), Color("#423A62"), Color("#332E4C")]
const PAARS: Array = [Color("#C79BD0"), Color("#A070B4"), Color("#7C5098"), Color("#5E3B7C"), Color("#482D63"), Color("#38234E"), Color("#2C1C3E"), Color("#231732"), Color("#1C1328"), Color("#160F20")]       ## rijpe moerbeien
const KORAAL: Array = [Color("#FFE6DA"), Color("#FFC7B4"), Color("#FBA48F"), Color("#EE8073"), Color("#D86463"), Color("#B94F5A"), Color("#974050"), Color("#763346"), Color("#58293B"), Color("#3F202F")]
const ROS: Array = [Color("#FFE9CC"), Color("#FBD2A2"), Color("#F0B47C"), Color("#DC9561"), Color("#BF7750"), Color("#9F5F47"), Color("#7F4B40"), Color("#623A39"), Color("#4A2C31"), Color("#372128")]      ## de vacht van Rana
const BLAUW: Array = [Color("#EEF7FD"), Color("#CFE6F7"), Color("#A3CCEC"), Color("#77ACDC"), Color("#568CC6"), Color("#4471AC"), Color("#3A5B8E"), Color("#324872"), Color("#2B385A"), Color("#252B46")]
const ZEE: Array = [Color("#F2FBF4"), Color("#C9ECEA"), Color("#9DDAE0"), Color("#79C4D6"), Color("#5FADC9"), Color("#4C95B8"), Color("#3F7DA3"), Color("#36678A"), Color("#2F5371"), Color("#29425A")]
const LUCHT: Array = [Color("#8CC6EE"), Color("#9FD1F1"), Color("#B4DDF4"), Color("#CAE8F4"), Color("#DFF0EE"), Color("#F1F3E2"), Color("#FCF0D8")]      ## hetzelfde als kern/palet.gd, "dag"
