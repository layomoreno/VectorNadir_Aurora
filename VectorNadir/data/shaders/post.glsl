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
uniform vec2 pixel;
uniform float damage;
uniform float shock;
uniform vec3 sectorAccent;
uniform float drive;
NADIR_IN vec4 vertTexCoord;
NADIR_IN vec4 vertColor;
// @aberration
// @glow
// @shockwave
void main() {
    vec2 uv = vertTexCoord.st;
    vec2 fromCenter = uv - vec2(0.5);
    uv = warpShock(uv,shock);
    vec3 base = separated(uv,fromCenter,damage);
    base += bloom(uv,pixel);
    float edge = dot(fromCenter,fromCenter);
    base *= 1.0 - 0.50 * edge;
    base += base * sectorAccent;
    base += vec3(0.026,0.061,0.090) * drive * smoothstep(0.07,0.48,edge);
    base += vec3(0.33,0.039,0.019) * damage * smoothstep(0.10,0.49,edge);
    NADIR_FRAG_COLOR = vec4(base,1.0) * vertColor;
}
