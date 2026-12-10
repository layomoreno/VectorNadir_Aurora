// TEMA: 7. Niebla exponencial cuadrática en coordenadas de vista.
float depthFog(float viewDepth, float density) {
    float d = max(0.0, viewDepth - 140.0) * density;
    return 1.0 - exp(-d * d);
}
