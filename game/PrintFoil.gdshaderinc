// Tilt-driven print layers, after the radial glare and moving bands studied in
// Simon Goellner's pokemon-cards-css. Coordinates are fixed to the printed card.
uniform vec2 tilt = vec2(0.0);
uniform int finish = 0;
const int REVERSE = 1;
const int HOLO = 2;
const int ETCHED = 3;
const int SHINY = 4;
const int GOLD = 5;
const int SATIN = 6;

vec3 print_reflection(vec3 ink, vec2 uv, float mask) {
	if (finish == 0 || mask <= 0.0) { return ink; }
	vec2 lamp = vec2(.49, .55) + tilt * vec2(.82, .74);
	vec2 delta = (uv - lamp) * vec2(1., 1.398);
	float radius = length(delta);
	float hotspot = 1.0 - smoothstep(.04, .78, radius);
	float diagonal = delta.x + .73 * delta.y + .17*sin(TIME*.92);
	float band = exp(-diagonal * diagonal * 14.);
	vec3 reflected;
	float glare;
	if (finish == SATIN) {
		// Broad, neutral varnish on ordinary stock.
		float varnish=(.045*band+.085*hotspot)*mask;
		return ink+(1.-ink)*varnish;
	}
	if (finish == REVERSE) {
		// Soft-light radial field crossing a difference-blended diagonal.
		// The stamped ground and the inked emblem reflect at different strengths.
		float ring = smoothstep(.18,.66,radius);
		float field = abs(band - .52*ring);
		float soft = mix(field*field, sqrt(field), hotspot);
		reflected = mix(vec3(.68,.85,.94), vec3(.95,.81,.69),soft) * (.035 + .33*soft);
		glare = .10 * hotspot * hotspot;
	} else {
		float phase = uv.y*1.25 + uv.x*.38 - tilt.y*1.45 + tilt.x*.82;
		vec3 spectrum = .55 + .45*cos(6.28318*(phase + vec3(.0,.67,.33)));
		float pillars = .5 + .5*cos(28.*(uv.x - tilt.x*.63) + 4.*tilt.y);
		float groove = .5 + .5*cos(128.*(uv.x+.44*uv.y) + 3.*sin(uv.y*27.));
		if (finish == HOLO) {
			reflected = spectrum*(.20+.68*pillars*pillars)*(.24+.76*band);
		} else if (finish == GOLD) {
			reflected = mix(vec3(.95,.50,.10),vec3(1.,.90,.59),groove) * (.15+.71*band);
		} else {
			float facet = .5+.5*cos((uv.x+uv.y*.72)*42.+tilt.y*5.-tilt.x*6.);
			float stripe = smoothstep(.45,.9,facet);
			reflected = spectrum*(.12+.66*band)*(.42+.31*groove+.27*stripe);
			if (finish == SHINY) {
				float cross_band = exp(-30.*pow(abs(delta.x-.8*delta.y),2.));
				reflected += vec3(.20,.24,.30)*cross_band*(.3+.7*stripe);
			}
		}
		glare = .13*hotspot*hotspot;
	}
	// Bounded color dodge keeps detail in pale illustrations.
	vec3 headroom = 1. - ink;
	vec3 shine = ink / max(vec3(.22), 1.-reflected*headroom);
	shine += (1.-shine)*glare;
	return mix(ink,shine,mask);
}
