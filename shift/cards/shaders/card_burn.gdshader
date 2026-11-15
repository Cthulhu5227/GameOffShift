shader_type canvas_item;

// Burns a card away. Animate `burn` from 0 (whole) to 1 (gone).
// Shared by the card's Panel, FullArt and Outline: the pattern uses each node's
// local position (not UV), so all three line up and burn as one card.

uniform float burn : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform vec2 noise_offset = vec2(0.0); // randomised per card so they don't all burn the same
uniform vec2 card_size = vec2(110.0, 160.0);
uniform float edge_width = 0.1; // how wide the glowing/charred band is
uniform float bottom_bias = 0.35; // 0 = pure noise, 1 = straight line from the bottom up
uniform vec4 ember_color : source_color = vec4(1.0, 0.55, 0.12, 1.0);
uniform vec4 char_color : source_color = vec4(0.12, 0.04, 0.02, 1.0);

varying vec2 local_uv;

void vertex() {
	local_uv = VERTEX / card_size;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;

	// Lower values burn first: noisy, but leaning towards the bottom of the card.
	float n = texture(noise_tex, local_uv * 0.8 + noise_offset).r;
	float h = mix(n, 1.0 - local_uv.y, bottom_bias);

	// Burn line sweeps from just below 0 to just above 1.
	float line = mix(-edge_width, 1.0 + 0.01, burn);
	if (h < line) {
		discard;
	}

	float near = 1.0 - smoothstep(line, line + edge_width, h); // 1 at the line, 0 well inside
	float glow = 1.0 - smoothstep(line, line + edge_width * 0.35, h); // thin bright rim
	c.rgb = mix(c.rgb, char_color.rgb, near * 0.85);
	c.rgb += ember_color.rgb * glow * 1.6;
	COLOR = c;
}
