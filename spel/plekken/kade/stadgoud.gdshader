// SPDX-License-Identifier: GPL-3.0-or-later
// De donkere stad, en waar het goud al was de gouden: twee platen uit hetzelfde vel. De rand van het goud loopt in een grote boog van het bord weg, met een stippelrand en een felle streep. stadgoud.gd vult alles in.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D goud : filter_nearest;
uniform vec2 schuif = vec2(0.0);           // van de donkere plaat naar de gouden, in het vel
uniform vec2 bord = vec2(57.0, 443.0);     // hier begint het
uniform float ver = 0.0;                   // zo ver is het goud, in kunstpixels

varying vec2 plaats;

void vertex() {
	plaats = VERTEX;
}

void fragment() {
	vec2 p = floor(plaats) + 0.5;
	vec4 k = COLOR;
	if (p.y > 121.0) {
		float d = ver - length((p - bord) * vec2(1.0, 1.15)) + 5.0 * sin(p.x * 0.21) + mod(floor(p.x) + floor(p.y), 2.0) * 5.0;
		if (d > 0.0) {
			vec4 g = texture(goud, UV + schuif);
			bool stad = p.y > 330.0 || (p.y > 286.0 && p.x > 76.0) || distance(g.rgb, k.rgb) > 0.02;      // over de lucht en de zee loopt er geen streep
			k.rgb = g.rgb;
			if (d < 9.0 && stad) k.rgb = mix(g.rgb, vec3(1.0, 0.86, 0.52), 0.45);
		}
	}
	COLOR = k;
}
