#define PROCESSING_TEXTURE_SHADER
#if __VERSION__ >= 130
#define NADIR_ATTRIBUTE in
#define NADIR_OUT out
#else
#define NADIR_ATTRIBUTE attribute
#define NADIR_OUT varying
#endif
uniform mat4 transform;
uniform mat4 texMatrix;
NADIR_ATTRIBUTE vec4 position;
NADIR_ATTRIBUTE vec4 color;
NADIR_ATTRIBUTE vec2 texCoord;
NADIR_OUT vec4 vertColor;
NADIR_OUT vec4 vertTexCoord;
void main() {
    gl_Position = transform * position;
    vertColor = color;
    vertTexCoord = texMatrix * vec4(texCoord,1.0,1.0);
}
