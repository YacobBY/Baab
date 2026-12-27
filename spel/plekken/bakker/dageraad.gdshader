// SPDX-License-Identifier: GPL-3.0-or-later
// De nacht over het pleintje voor de bakker: alles wat eronder ligt maal `kleur`, behalve waar licht valt. dageraad.gd vult alles in. Het licht gaat in treden met een stippelrand, net als in
// zaallicht.gdshader: zo blijft het pixelwerk.
shader_type canvas_item;
render_mode blend_mul, unshaded;

uniform vec3 kleur = vec3(1.0);            // het donker
uniform vec3 warm = vec3(1.0);             // en waar het licht van de oven valt
uniform vec4 lichten[12];                  // x, y, straal in kunstpixels, en hoe sterk
uniform int aantal = 0;
uniform vec4 vakken[2];                    // hier is het altijd licht: de opening van het luik, en die van de deur (links, boven, rechts, onder)
uniform vec4 streep = vec4(0.0);           // de streep licht onder het luik door: het midden, de bovenkant, halve breedte, hoe lang; met breedte 0 is hij er niet

varying vec2 plaats;

void vertex() {
	plaats = VERTEX;
}

void fragment() {
	vec2 p = floor(plaats) + 0.5;
	float l = 0.0;
	for (int i = 0; i < aantal; i++) {
		float d = 1.0 - length((p - lichten[i].xy) * vec2(1.0, 1.12)) / lichten[i].z;
		if (d > 0.0) l = max(l, lichten[i].w * min(1.0, d * 1.7));
	}
	if (streep.z > 0.0 && p.y > streep.y && p.y < streep.y + streep.w) {
		float ver = p.y - streep.y;
		float binnen = streep.z - ver * 0.06 - abs(p.x - streep.x);
		l = max(l, clamp(binnen / 7.0, 0.0, 1.0) * (0.95 - 0.55 * ver / streep.w));
	}
	l = min(1.0, floor(l * 7.0 + mod(floor(p.x) + floor(p.y), 2.0) * 0.5) / 7.0);
	for (int i = 0; i < 2; i++) if (p.x > vakken[i].x && p.x < vakken[i].z && p.y > vakken[i].y && p.y < vakken[i].w) l = 1.0;
	COLOR = vec4(mix(kleur, warm, l), 1.0);
}
