// TEMA: 7. Filtro de altas luces y dispersión para bloom en un único pase.
vec3 extractLight(vec2 uv) {
    vec3 c = NADIR_SAMPLE(texMap,uv).rgb;
    return c * max(max(c.r,max(c.g,c.b))-0.70,0.0);
}
vec3 bloom(vec2 uv, vec2 pixel) {
    vec3 b = vec3(0.0);
    b += extractLight(uv + pixel * vec2( 3.0, 0.0));
    b += extractLight(uv + pixel * vec2(-3.0, 0.0));
    b += extractLight(uv + pixel * vec2( 0.0, 3.0));
    b += extractLight(uv + pixel * vec2( 0.0,-3.0));
    b += extractLight(uv + pixel * vec2( 8.0, 6.0)) * 0.65;
    b += extractLight(uv + pixel * vec2(-8.0, 6.0)) * 0.65;
    b += extractLight(uv + pixel * vec2( 8.0,-6.0)) * 0.65;
    b += extractLight(uv + pixel * vec2(-8.0,-6.0)) * 0.65;
    return b * 0.19;
}
