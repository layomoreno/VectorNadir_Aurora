// TEMA: 7. Separación radial de canales RGB durante la señal de daño.
vec3 separated(vec2 uv, vec2 direction, float amount) {
    vec2 offset = direction * (0.012 * amount);
    vec3 mainSample = NADIR_SAMPLE(texMap,uv).rgb;
    if (amount < 0.001) return mainSample;
    return vec3(NADIR_SAMPLE(texMap,uv+offset).r,mainSample.g,NADIR_SAMPLE(texMap,uv-offset).b);
}
