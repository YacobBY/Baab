// SPDX-License-Identifier: GPL-3.0-or-later
// Een keer per letter, in een eigen SubViewport van een kunstpixel per beeldpunt: hoe ver is elke pixel van de middellijn van de letter, en bij welk punt van
// de letter hoort hij? Rood = de afstand (255 is 64 pixels), groen en blauw = het nummer van het punt en wat erachter komt. tekenvlak.gdshader leest dit.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform vec2 maat;                         // van het vlak, in kunstpixels
uniform vec4 punt[160];                    // x, y in kunstpixels; het nummer; 1 = hier begint een streek
uniform int aantal = 0;
uniform float lus = 0.0;                   // kruist de streek zichzelf (Waaw, de oe-krul)? Dan zijn halve breedte. Een pixel op de kruising hoort bij de eerste keer dat
                                           // de streek er langskomt: anders mist er een hap uit het licht tot de vinger er voor de tweede keer is
const float SPRONG = 6.0;                  // zoveel punten verderop is het een volgende keer

void fragment() {
	vec2 p = UV * maat;
	float best = 1000.0;
	float waar = 0.0;
	float eerst = -1.0;
	float eerst_ver = 1000.0;
	float tot = 0.0;
	for (int i = 0; i < aantal; i++) {
		vec4 a = punt[i];
		vec4 b = a;
		if (i + 1 < aantal && punt[i + 1].w < 0.5) b = punt[i + 1];
		vec2 ab = b.xy - a.xy;
		float t = clamp(dot(p - a.xy, ab) / max(dot(ab, ab), 0.001), 0.0, 1.0);
		float d = distance(p, a.xy + ab * t);
		if (d < best) {
			best = d;
			waar = mix(a.z, b.z, t);
		}
		if (d < lus) {
			float nr = mix(a.z, b.z, t);
			if (eerst < 0.0 || nr < tot + SPRONG) {
				tot = nr;
				if (d < eerst_ver) {
					eerst_ver = d;
					eerst = nr;
				}
			}
		}
	}
	if (eerst >= 0.0) waar = eerst;
	COLOR = vec4(min(best / 64.0, 1.0), floor(waar) / 255.0, fract(waar), 1.0);
}
