#define PROCESSING_TEXTURE_SHADER
#if __VERSION__ >= 130
#define NADIR_ATTRIBUTE in
#define NADIR_OUT out
#else
#define NADIR_ATTRIBUTE attribute
#define NADIR_OUT varying
#endif
uniform mat4 transform;
uniform mat4 modelview;
uniform mat3 normalMatrix;
uniform mat4 texMatrix;
NADIR_ATTRIBUTE vec4 position;
NADIR_ATTRIBUTE vec4 color;
NADIR_ATTRIBUTE vec3 normal;
NADIR_ATTRIBUTE vec2 texCoord;
NADIR_OUT vec4 vColor;
NADIR_OUT vec2 vUV;
NADIR_OUT vec3 vNormal;
NADIR_OUT vec3 vEye;
void main() {
    gl_Position = transform * position;
    vEye = (modelview * position).xyz;
    vNormal = normalize(normalMatrix * normal);
    vColor = color;
    vUV = (texMatrix * vec4(texCoord, 1.0, 1.0)).xy;
}
