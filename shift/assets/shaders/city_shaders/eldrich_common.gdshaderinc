// Shared by every city shader.
global uniform vec3 focus_pos;// ground point the camera rig looks at: centre of the curve
global uniform vec3 cursor_pos;// ground point under the mouse (set by the rig; free for effects)
global uniform float eldritch; //0 = calm, 1 = full horror
global uniform float world_curve;// drop per metre² away from focus_pos

// Sin-free hash (Dave Hoskins)
float hash(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

// Bends the world away from the camera's focus like the surface of a planet.
void curve_world(inout vec3 vertex, mat4 model) {
    vec2 d = (model * vec4(vertex, 1.0)).xz - focus_pos.xz;
    vertex.y -= dot(d, d) * world_curve * (1.0 + eldritch) / length(model[1].xyz);
}
