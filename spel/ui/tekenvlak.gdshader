// SPDX-License-Identifier: GPL-3.0-or-later
// Het licht van het tekenvlak, en de gleuf waar het in stroomt. Alles op hele kunstpixels. ui/tekenvlak.gd zet de knoppen.
// Twee keer gebruikt: over de letter (gleuf, licht dat erin loopt, en straks goud), en met `inkt` voor de lijn van licht die het kind zelf schrijft.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 maat;                         // van het vlak, in kunstpixels
uniform float tijd = 0.0;
uniform vec2 vinger = vec2(-1000.0);       // daar is het licht wit van de hitte ...
uniform float heet = 0.0;                  // ... zo heet

uniform bool inkt = false;                 // TEXTURE: rood = hoe dicht bij het midden van de lijn, groen = hoe ver langs de lijn
uniform sampler2D waas : filter_linear;    // dezelfde lijn, vier keer zo klein: de gloed eromheen
uniform float rijp = 0.0;                  // van 0 naar 1 als de romp er staat: de lijn wordt even wit en dan goudgeel
uniform float helder = 1.0;                // minder dan 1: een zachte lijn van licht; 0 = weg

uniform sampler2D veld : filter_nearest;   // tekenvlak_veld.gdshader
uniform sampler2D stand : filter_linear;   // per punt van de letter: rood = 1 min hoe ver het licht nog weg is (in drie keer `straal`), groen = hoe vers het is
uniform float straal = 15.0;               // halve breedte van de gleuf
uniform float gat = 17.0;                  // straal van het gat van een puntje
uniform float gaten = 1.0;                 // zo goed zijn de gaten van de puntjes te zien
uniform float vanaf = 1000.0;              // vanaf dit nummer zijn het puntjes
uniform float stap = 3.0;                  // pixels van punt naar punt
uniform float gleuf = 1.0;                 // is de gleuf te zien?
uniform float schim = 0.0;                 // de hele letter licht op
uniform float schijn = 1.0;                // hoe sterk de gloed eromheen is
uniform float goud = -20.0;                // zo ver is het goud al, vanaf `midden`
uniform vec2 midden;
uniform vec3 bodem : source_color;         // de kleuren van de gleuf
uniform vec3 schaduw : source_color;
uniform vec3 lip : source_color;

const vec3 WIT = vec3(1.0, 0.992, 0.93);
const vec3 LICHT = vec3(1.0, 0.925, 0.60);
const vec3 VOL = vec3(1.0, 0.80, 0.30);
const vec3 DIEP = vec3(0.94, 0.60, 0.14);
const vec3 RAND = vec3(0.71, 0.38, 0.11);
const vec3 GLOED = vec3(1.0, 0.72, 0.30);

/** Licht dat stroomt. t: 0 in het midden, 1 aan de rand. s: pixels langs de lijn. */
vec3 stroom(float t, float s, float vers) {
	float g = t + (0.13 * sin(s * 0.22 - tijd * 5.0) + 0.10 * sin(s * 0.47 - tijd * 7.3 + t * 5.0)) * (1.0 - t * t) - vers * 0.8;
	return g < 0.18 ? WIT : g < 0.52 ? LICHT : g < 0.82 ? VOL : g < 0.94 ? DIEP : RAND;
}

float ver(vec2 p) { return texture(veld, p / maat).r * 64.0; }

float lot(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 p = floor(UV * maat) + 0.5;
	float vuur = heet * exp(-dot(p - vinger, p - vinger) / 500.0);
	vec3 c = vec3(0.0);
	float dicht = 0.0;
	float gloed = 0.0;
	if (inkt) {
		vec2 v = texture(TEXTURE, p / maat).rg;
		for (int i = 0; i < 8; i++) {
			vec2 u = vec2(cos(float(i) * 0.785), sin(float(i) * 0.785)) / maat;
			gloed += texture(waas, p / maat + u * 5.0).r * 0.28 + texture(waas, p / maat + u * 10.0).r * 0.14;
		}
		gloed = min(gloed, 1.0);
		if (v.r > 0.0) {
			dicht = 1.0;
			c = stroom((1.0 - v.r) * mix(0.8, 1.0, rijp), v.g * 255.0, vuur + 2.4 * rijp * (1.0 - rijp) - 0.15 * rijp);
		}
	} else {
		vec4 v = texture(veld, p / maat);
		float nr = v.g * 255.0 + v.b;
		bool punt = nr > vanaf - 0.5;
		float d = v.r * 64.0;
		float r = punt ? gat : straal;
		vec2 st = texture(stand, vec2((nr + 0.5) / 256.0, 0.5)).rg;
		// de gleuf: het licht in de kamer komt van linksboven, dus daar valt de schaduw naar binnen
		vec2 n = vec2(ver(p + vec2(1.0, 0.0)) - ver(p - vec2(1.0, 0.0)), ver(p + vec2(0.0, 1.0)) - ver(p - vec2(0.0, 1.0)));
		float kant = dot(n, vec2(-0.55, -0.83)) / max(length(n), 0.001);
		if (d < r) {
			dicht = gleuf * (punt ? gaten : 1.0);
			c = d > r - 5.0 * max(kant, 0.0) ? schaduw : bodem;
			if (kant < -0.3 && d > r - 1.2) c = mix(bodem, lip, 0.3);
		} else if (d < r + 1.3 && kant < 0.1) {
			dicht = gleuf * (punt ? gaten : 1.0) * clamp(0.3 - kant, 0.0, 1.0);
			c = lip;
		}
		// het licht dat erin staat: zo ver is deze pixel van het dichtste licht
		float ls = (1.0 - st.r) * 3.0 * straal;
		float weg = punt ? 1000.0 : sqrt(d * d + ls * ls);
		if (weg < straal) {
			dicht = 1.0;
			c = stroom(weg / straal, nr * stap, max(vuur, st.g * 0.7));
		} else if (st.r > 0.0) gloed = exp(-(weg - straal) / 8.0) * smoothstep(0.0, 0.3, st.r);
		if (schim > 0.0) {
			if (d < r) {
				dicht = schim;
				c = stroom(d / r, nr * stap, 0.2);
			} else gloed = schim * exp(-(d - r) / 8.0);
		}
		// goud: van binnen naar buiten
		float rest = distance(p, midden) - goud;
		if (rest < 0.0 && !punt) {
			gloed = 0.8 * exp(-max(d - straal, 0.0) / 9.0);
			if (d < straal) {
				dicht = 1.0;
				c = d > straal - 1.0 ? RAND : ver(p + vec2(0.0, 1.0)) < straal - 2.0 ? VOL : DIEP;
				if (ver(p + vec2(straal / 6.0, straal / 4.0)) < straal * 0.5 - 1.0) c = LICHT;
				if (lot(p) > 0.985 && sin(tijd * 3.0 + lot(p.yx) * 40.0) > 0.2) c = WIT;
			}
		}
		if (goud > 0.0 && d < r + 3.0) c = mix(c, WIT, exp(-abs(rest) / 5.0));
	}
	vec2 zoom = min(p, maat - p);                                        // naar de rand van het vlak loopt de gloed uit
	gloed *= clamp(min(zoom.x, zoom.y) / 14.0, 0.0, 1.0);
	gloed = floor(gloed * 14.0 + 0.5) / 14.0;                            // in trapjes, dat past bij de pixels
	COLOR = vec4(c * dicht + GLOED * gloed * 0.55 * schijn * (1.0 - dicht), dicht);
	if (helder < 1.0) COLOR = vec4(COLOR.rgb * helder * vec3(1.0, 0.78, 0.55), 0.0);             // half licht telt op bij het hout eronder
}
