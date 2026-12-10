#ifdef GL_ES
precision mediump float;
precision mediump int;
#endif
#define PROCESSING_TEXTURE_SHADER
#if __VERSION__ >= 130
#define NADIR_IN in
#define NADIR_SAMPLE texture
#define NADIR_FRAG_COLOR nadirColor
out vec4 nadirColor;
#else
#define NADIR_IN varying
#define NADIR_SAMPLE texture2D
#define NADIR_FRAG_COLOR gl_FragColor
#endif
uniform sampler2D texMap;
uniform vec3 fogColor;
uniform float fogDensity;
uniform float lightOn;
uniform float textureOn;
uniform float glassCoat;
uniform vec3 burstPos0;
uniform vec3 burstPos1;
uniform vec3 burstColor0;
uniform vec3 burstColor1;
NADIR_IN vec4 vColor;
NADIR_IN vec2 vUV;
NADIR_IN vec3 vNormal;
NADIR_IN vec3 vEye;
// @fog
// TEMA: 8. Ambiente, difusión de Lambert y término especular de Phong.
vec3 pointLight(vec3 source, vec3 tint, vec3 n, vec3 view, vec3 base) {
    vec3 span = source - vEye;
    float d = length(span);
    vec3 l = span / max(0.01, d);
    float falloff = 1.0 / (1.0 + pow(d / 270.0, 2.0));
    float diffuse = max(dot(n,l), 0.0);
    float specular = pow(max(dot(reflect(-l,n),view),0.0),18.0);
    return tint * (base * diffuse * 0.67 + specular * 0.22 + 0.07 * base) * falloff;
}
void main() {
    vec3 albedo = NADIR_SAMPLE(texMap,vUV).rgb;
    vec3 base = vColor.rgb * mix(vec3(1.0),albedo,textureOn);
    vec3 n = normalize(vNormal);
    // TEMA: 9. Bump simulado con derivadas analíticas de microestrías en UV.
    vec3 normalBump = vec3(sin(vUV.x * 102.0), cos(vUV.y * 121.0), 0.0) * 0.060;
    n = normalize(n + normalBump * textureOn * (1.0 - glassCoat));
    vec3 view = normalize(-vEye);
    vec3 sun = normalize(vec3(-0.44,-0.71,0.55));
    float diffuse = max(dot(n,sun),0.0);
    float specular = pow(max(dot(reflect(-sun,n),view),0.0),25.0) * step(0.01,diffuse);
    float rim = pow(1.0 - max(dot(n,view),0.0),3.0);
    vec3 lit = base * (0.46 + 0.66 * diffuse) + specular * vec3(0.23,0.28,0.34) + rim * vec3(0.025,0.045,0.075);
    lit += pointLight(burstPos0,burstColor0,n,view,base);
    lit += pointLight(burstPos1,burstColor1,n,view,base);
    float fresnel = pow(1.0 - clamp(dot(n,view),0.0,1.0),2.8);
    vec3 reflected = reflect(-view,n);
    float horizonFade = smoothstep(-0.73,0.46,-reflected.y);
    vec3 skyGlass = mix(vec3(0.08,0.16,0.27),vec3(0.52,0.75,0.93),horizonFade);
    float glint = pow(max(dot(reflected,sun),0.0),42.0);
    vec3 glazing = base * 0.47 + skyGlass * (0.40 + 0.33 * fresnel) + vec3(0.86,0.90,1.0) * glint * 0.59;
    vec3 radiance = mix(base,mix(lit,glazing,glassCoat),lightOn);
    NADIR_FRAG_COLOR = vec4(mix(radiance,fogColor,depthFog(-vEye.z,fogDensity)),vColor.a);
}
