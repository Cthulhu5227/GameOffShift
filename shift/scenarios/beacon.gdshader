shader_type spatial;
// A soft column of light rising from a fate marker so it can be spotted across the city.
// Brightest at the base, fading out toward the top and at the column's edges.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.82, 0.4, 1.0);
uniform float height = 20.0; // must match the mesh height
uniform float strength = 0.75;
uniform float pulse_speed = 1.5;

varying float along; // 0 at the base, 1 at the top

void vertex() {
	along = VERTEX.y / height + 0.5;
}

void fragment() {
	float edge = pow(abs(dot(NORMAL, VIEW)), 1.5); // fade at the silhouette
	float fade = pow(1.0 - clamp(along, 0.0, 1.0), 2.5);
	float pulse = 0.85 + 0.15 * sin(TIME * pulse_speed);
	ALBEDO = color.rgb * fade * edge * strength * pulse;
}
