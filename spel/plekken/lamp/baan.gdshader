// SPDX-License-Identifier: GPL-3.0-or-later
// De baan licht van de grote lamp (plekken/lamp/lamplicht.gd). De plek staat er in het donker (avond.png), en hier ligt dezelfde tekening overheen zoals ze er in het licht uitziet (achter.png): alleen waar
// de lamp nu schijnt zie je haar. Twee banen draaien rond, tegenover elkaar, zoals bij een echte vuurtoren. Wijst er een onze kant op, dan zie je hem buiten niet. Een beeldpunt per kunstpixel, in treden met
// stippen ertussen. Geen lussen over een lijst en maar een greep in een plaatje: dat kan elke telefoon.
shader_type canvas_item;
render_mode unshaded;

const vec2 MAAT = vec2(270.0, 360.0);
const float TREDEN = 5.0;

uniform float hoek = 0.0;                  // waar de ene baan heen wijst: 0 = naar rechts, een kwart slag = recht vooruit, naar de stad
uniform float aan = 0.0;                   // 0 = de lamp is uit, 1 = hij brandt
uniform vec2 bron = vec2(135.0, 143.0);    // hier komt het licht vandaan
uniform float zijwaarts = 230.0;           // zover reikt een baan opzij, in kunstpixels
uniform float rij = 148.0;                 // op deze hoogte komt hij aan de overkant
uniform float breed = 44.0;                // half zo breed als hij daar is
uniform vec2 vloer = vec2(135.0, 262.0);   // het midden van het licht binnen
uniform float straal = 0.0;                // en zo ver komt dat
uniform vec3 kleur : source_color = vec3(1.0, 0.93, 0.70);

float stip(vec2 s) {                       // een geruit patroon van vier bij vier
	vec2 a = mod(s, 2.0), b = floor(mod(s, 4.0) / 2.0);
	return (mod(a.x * 2.0 + a.y * 3.0, 4.0) * 4.0 + mod(b.x * 2.0 + b.y * 3.0, 4.0) + 0.5) / 16.0;
}

// Hoeveel van deze baan valt hier.
float baan(vec2 p, float h) {
	float ver = sin(h);
	vec2 eind = vec2(bron.x + zijwaarts * cos(h), rij - 8.0 * ver);
	vec2 v = eind - bron;
	float lang = max(1.0, length(v));
	vec2 r = v / lang;
	float langs = dot(p - bron, r) / lang;
	float opzij = abs((p.x - bron.x) * r.y - (p.y - bron.y) * r.x);
	float half_ = mix(4.0, breed, clamp(langs, 0.0, 1.0));
	float kegel = (1.0 - smoothstep(0.72, 1.0, opzij / half_)) * step(0.0, langs) * (1.0 - smoothstep(1.0, 1.12, langs));
	float vlek = 1.0 - smoothstep(0.78, 1.0, length((p - eind) / vec2(breed * 1.15, breed * 0.9)));
	return max(kegel, vlek) * smoothstep(-0.20, 0.22, ver);
}

void fragment() {
	vec2 s = floor(UV * MAAT);
	vec2 p = s + 0.5;
	vec3 licht = texture(TEXTURE, UV).rgb;
	float u = (p.x - 134.5) / 172.0;
	float bank = 232.0 + 42.0 * (1.0 - sqrt(max(0.0, 1.0 - u * u)));      // dezelfde boog als in gereedschap/kunst/plekken/lamp/maten.gd
	float d;
	if (p.y < bank) {
		d = max(baan(p, hoek), baan(p, hoek + PI)) * aan;
		float lucht = smoothstep(130.0, 60.0, p.y);
		licht = mix(licht, kleur, 0.10 + 0.16 * lucht);
		d *= 1.0 - 0.45 * lucht;
	} else {
		d = clamp(1.25 - length((p - vloer) * vec2(1.0, 1.7)) / max(1.0, straal), 0.0, 1.0) * step(1.0, straal);
	}
	d = min(1.0, floor(d * TREDEN + stip(s)) / TREDEN);
	COLOR = vec4(licht, d);
}
