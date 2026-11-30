shader_type canvas_item;
// Darkens the screen edges and tints toward the theme's navy, so the 3D city
// sits behind the menu instead of competing with it.

uniform vec4 tint : source_color = vec4(0.03, 0.025, 0.1, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.85;
uniform float inner : hint_range(0.0, 1.5) = 0.35; // fully clear inside this radius
uniform float outer : hint_range(0.0, 2.0) = 1.05; // fully dark past this radius
uniform float base : hint_range(0.0, 1.0) = 0.2; // tint everywhere, even the centre

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.6, 1.0); // wider than tall, like the screen
	float edge = smoothstep(inner, outer, length(p) * 1.4);
	COLOR = vec4(tint.rgb, clamp(base + edge * strength, 0.0, 1.0));
}
