// TEMA: 7. Onda anular de choque con desplazamiento radial dependiente del tiempo.
vec2 warpShock(vec2 uv, float amount) {
    vec2 p = uv - vec2(0.5);
    p.x *= 1.647;
    float r = length(p);
    float ring = r - mix(0.04,1.03,1.0-amount);
    float envelope = exp(-abs(ring)*43.0);
    return uv + (uv - vec2(0.5)) * sin(ring*104.0) * envelope * amount * 0.23;
}
