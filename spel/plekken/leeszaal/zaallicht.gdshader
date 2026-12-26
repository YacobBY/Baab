// SPDX-License-Identifier: GPL-3.0-or-later
// De donkere laag over de leeszaal: alles wat eronder ligt maal `kleur`, behalve waar licht valt. zaallicht.gd vult alles in. Het licht gaat in treden met een stippelrand, net als in
// avond.gdshader: zo blijft het pixelwerk.
shader_type canvas_item;
render_mode blend_mul, unshaded;

uniform vec3 kleur = vec3(1.0);
uniform vec4 lichten[14];                  // x, y, straal in kunstpixels, en hoe sterk
uniform int aantal = 0;
uniform float deur = 0.0;                  // hoe vol het daglicht door de open deur naar binnen valt
uniform vec2 baan[4];                      // daar: vier hoeken, met de klok mee
uniform vec4 opening = vec4(0.0);         // en de deuropening zelf: links, boven, rechts, onder. Daar is het altijd dag

varying vec2 plaats;

void vertex() {
	plaats = VERTEX;
}

float binnen(vec2 p) {                     // zo ver van de rand van de baan, in kunstpixels; onder nul erbuiten
	float d = 1000.0;
	for (int i = 0; i < 4; i++) {
		vec2 a = baan[i];
		vec2 b = baan[(i + 1) % 4];
		vec2 l = normalize(b - a);
		d = min(d, dot(p - a, vec2(-l.y, l.x)));
	}
	return d;
}

void fragment() {
	vec2 p = floor(plaats) + 0.5;
	float l = 0.0;
	for (int i = 0; i < aantal; i++) {
		float d = 1.0 - length((p - lichten[i].xy) * vec2(1.0, 1.12)) / lichten[i].z;
		if (d > 0.0) l = max(l, lichten[i].w * min(1.0, d * 1.7));
	}
	if (deur > 0.0) {
		l = max(l, deur * clamp(binnen(p) / 9.0 + 0.5, 0.0, 1.0) * (p.y < opening.w ? 1.0 : 0.94 - (p.y - opening.w) * 0.0042));
		if (p.x > opening.x && p.x < opening.z && p.y > opening.y && p.y < opening.w) l = deur;
	}
	l = min(1.0, floor(l * 7.0 + mod(floor(p.x) + floor(p.y), 2.0) * 0.5) / 7.0);
	COLOR = vec4(mix(kleur, vec3(1.0), l), 1.0);
}
