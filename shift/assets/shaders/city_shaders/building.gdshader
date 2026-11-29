// Turns a plain box into a building: procedural windows (some lit), a shopfront band with signs, roof variation, and a slow breathing swell.
shader_type spatial;
#include "res://assets/shaders/city_shaders/eldrich_common.gdshaderinc"

uniform vec3 wall_color : source_color = vec3(0.10, 0.11, 0.13);
uniform vec3 roof_color : source_color = vec3(0.07, 0.07, 0.08);
uniform vec3 shopfront_color : source_color = vec3(0.05, 0.06, 0.06);
uniform vec3 window_dark : source_color = vec3(0.02, 0.03, 0.04);
uniform vec3 window_lit : source_color = vec3(1.0, 0.55, 0.2);
uniform float window_glow = 1.5;
uniform float window_spacing = 1.0;
uniform float storey_height = 3.0;
uniform float ground_floor = 4.0; // height of the shopfront band
uniform float lit_chance : hint_range(0.0, 1.0) = 0.25;
uniform float breathe_amount = 0.06;// how far walls swell, as a fraction of width at the top
uniform float breathe_speed = 0.6; // radians per second: 0.6 is about one breath every 10 s
uniform float breathe_rise = 0.5; // roof also lifts by this fraction of the swell; reads well from above


varying vec3 rest_pos;
varying vec3 rest_normal;
varying flat vec2 centre;
varying flat float half_len;

// The horizontal axis that runs along a wall with this normal.
vec2 wall_tangent(vec3 n) {
    return abs(n.x) > abs(n.z) ? vec2(0.0, 1.0) : vec2(1.0, 0.0);
}

// 1 between a and b, 0 outside, with edges softened by w (about one pixel).
float band(float x, float a, float b, float w) {
    return smoothstep(a - w, a + w, x) - smoothstep(b - w, b + w, x);
}

void vertex() {
    centre = MODEL_MATRIX[3].xz;
    rest_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    rest_normal = MODEL_NORMAL_MATRIX * NORMAL;
    half_len = abs(dot(rest_pos.xz - centre, wall_tangent(rest_normal)));

    // Breathing: swell outward from the footprint centre, more toward the top
    float phase = hash(centre) * 6.2831;
    float breath = sin(TIME * breathe_speed + phase);
    breath = sign(breath) * pow(abs(breath), 0.6);
    float swell = breath * breathe_amount * (1.0 + eldritch * 4.0)
                * clamp(rest_pos.y / 10.0, 0.0, 1.0);
    VERTEX.xz *= 1.0 + swell;
    VERTEX.y += rest_pos.y * swell * breathe_rise / length(MODEL_MATRIX[1].xyz);

    curve_world(VERTEX, MODEL_MATRIX);
}

void fragment() {
    vec3 n = normalize(rest_normal);
    vec3 albedo = wall_color;
    vec3 emit = vec3(0.0);

    if (n.y > 0.5) {
        // Roof: slight per-metre variation so roofs aren't flat colour.
        albedo = roof_color * (0.85 + 0.3 * hash(floor(rest_pos.xz)));
    } else if (abs(n.y) < 0.5) {
        vec2 wall_seed = centre * 0.731 + round(n.xz) * 17.0;
        // Distance along the wall from its left corner.
        float u = dot(rest_pos.xz - centre, wall_tangent(n)) + half_len;
        float h = rest_pos.y;

        if (h < ground_floor) {
            // Shopfront band: dark glass, and a lit sign strip on about half the walls.
            albedo = shopfront_color;
            float sign_on = step(0.5, hash(wall_seed + 3.1));
            emit = window_lit * 0.6 * sign_on * band(h, 2.6, 3.0, fwidth(h));
        } else {
            // Fit a whole number of window columns into the wall so none cross a corner.
            float columns = max(1.0, floor(2.0 * half_len / window_spacing + 0.001));
            vec2 grid = vec2(u * columns / (2.0 * half_len), (h - ground_floor) / storey_height);
            vec2 f = fract(grid);
            vec2 w = fwidth(grid);
            // COLOR.r: paint vertex colour black in Blender to mask windows (parapets).
            float in_window = band(f.x, 0.2, 0.8, w.x) * band(f.y, 0.3, 0.85, w.y) * COLOR.r;

            float id = hash(floor(grid) + wall_seed);
            float lit = step(1.0 - lit_chance, id);
            float flicker = 0.85 + 0.15 * sin(TIME * 3.0 + id * 40.0);
            albedo = mix(wall_color, window_dark, in_window);
            emit = window_lit * (window_glow * flicker * lit * in_window);
        }
    }

    ALBEDO = albedo;
    EMISSION = emit;
    ROUGHNESS = 0.85;
}
