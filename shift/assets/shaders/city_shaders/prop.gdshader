// Flat-colour material for props, ground tiles and anything without its own shader.
// Every material in the city must curve, or it floats above the bent ground.
shader_type spatial;
#include "res://assets/shaders/city_shaders/eldrich_common.gdshaderinc"

uniform vec3 color : source_color = vec3(0.15, 0.15, 0.16);

void vertex() {
    curve_world(VERTEX, MODEL_MATRIX);
}

void fragment() {
    ALBEDO = color;
    ROUGHNESS = 0.9;
}
