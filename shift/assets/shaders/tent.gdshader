shader_type spatial;
render_mode cull_back;

uniform vec3 base_color : source_color = vec3(0.04, 0.06, 0.03);
uniform vec3 rim_color : source_color = vec3(0.35, 0.55, 0.25);
uniform float rim_power = 3.0;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.25;
uniform float sway_amount = 0.4;
uniform float sway_speed = 1.2;
uniform float sway_waves = 1.5;
uniform float root_fade_end : hint_range(0.0, 1.0) = 0.35;
uniform float phase = 0.0;
uniform bool use_instance_custom = false;
uniform bool debug_gradient = false;

varying float grad;

void vertex() {
    grad = COLOR.r; // 0 at root, 1 at tip
    float p = phase;
    float amp_scale = 1.0;
    if (use_instance_custom) {
        p += INSTANCE_CUSTOM.r * 6.2831;
        amp_scale = 0.5 + INSTANCE_CUSTOM.g;
    }
    float w = grad * grad * sway_amount * amp_scale;
    float s = TIME * sway_speed + p - grad * sway_waves * 6.2831;
    VERTEX.x += sin(s) * w;
    VERTEX.z += cos(s * 0.8 + 1.3) * w;
}

void fragment() {
    if (debug_gradient) {
        ALBEDO = vec3(grad);
    } else {
        float fade = smoothstep(0.0, root_fade_end, grad);
        float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
        ALBEDO = base_color * fade;
        ROUGHNESS = roughness_val;
        SPECULAR = 0.6 * fade;
        EMISSION = rim_color * rim * fade * 0.6;
    }
}