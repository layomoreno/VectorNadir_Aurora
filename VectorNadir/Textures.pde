class TextureBank {
  PImage metal, turing, ceramic, white;
  TextureBank() {
    white = createImage(2, 2, RGB);
    white.loadPixels();
    Arrays.fill(white.pixels, -1);
    white.updatePixels();
    metal = makeHull(false);
    ceramic = makeHull(true);
    turing = reactionDiffusion(96, 440);
  }

  // TEMA: 9. Mapa difuso por UV, microestrías, juntas y remaches.
  PImage makeHull(boolean dark) {
    PImage img = createImage(128, 128, RGB);
    img.loadPixels();
    for (int y = 0; y < img.height; y++) for (int x = 0; x < img.width; x++) {
      float base = (dark ? 123 : 220) + 23 * noise(x * .047f, y * .19f) + 5 * sin(y * 2.1f);
      if (x % 32 < 2 || y % 32 < 2) base *= .71f;
      if ((x % 32 == 5 || x % 32 == 27) && (y % 32 == 5 || y % 32 == 27)) base *= .54f;
      img.pixels[y * img.width + x] = color(base, base + 6, base + 12);
    }
    img.updatePixels();
    return img;
  }

  // TEMA: 9. Modelo Gray–Scott con frontera periódica. A y B evolucionan en dos buffers.
  PImage reactionDiffusion(int n, int passes) {
    float[] a = new float[n*n], b = new float[n*n], nextA = new float[n*n], nextB = new float[n*n];
    Arrays.fill(a, 1);
    java.util.Random rng = new java.util.Random(614);
    for (int s = 0; s < 17; s++) {
      int cx = rng.nextInt(n), cy = rng.nextInt(n);
      for (int y = -3; y <= 3; y++) for (int x = -3; x <= 3; x++) {
        int i = ((cy + y + n) % n) * n + (cx + x + n) % n;
        a[i] = .48f;
        b[i] = .85f;
      }
    }
    for (int p = 0; p < passes; p++) {
      for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) {
        int i = y*n+x, l = y*n+(x+n-1)%n, r = y*n+(x+1)%n;
        int u = ((y+n-1)%n)*n+x, d = ((y+1)%n)*n+x;
        float react = a[i]*b[i]*b[i];
        nextA[i] = constrain(a[i] + .82f*(a[l]+a[r]+a[u]+a[d]-4*a[i])*.25f - react + .055f*(1-a[i]), 0, 1);
        nextB[i] = constrain(b[i] + .41f*(b[l]+b[r]+b[u]+b[d]-4*b[i])*.25f + react - .117f*b[i], 0, 1);
      }
      float[] swap = a; a = nextA; nextA = swap;
      swap = b; b = nextB; nextB = swap;
    }
    PImage img = createImage(n, n, RGB);
    img.loadPixels();
    for (int i = 0; i < n*n; i++) {
      img.pixels[i] = lerpColor(0xff503461, 0xffffd8ad, constrain(b[i] * 2.5f + .19f, 0, 1));
    }
    img.updatePixels();
    return img;
  }
}

// TEMA: 9. Cinta Verlet con punto anclado, viento y restricciones de longitud.
class Ribbon {
  final int N = 13;
  final float GAP = 4;
  float[] y = new float[N], z = new float[N], pastY = new float[N], pastZ = new float[N];
  Ribbon() { reset(); }
  void reset() {
    for (int i = 0; i < N; i++) {
      y[i] = pastY[i] = 0;
      z[i] = pastZ[i] = i * GAP;
    }
  }
  void update(float dt, float steer, float clock) {
    for (int i = 1; i < N; i++) {
      float oldY = y[i], oldZ = z[i];
      y[i] += .94f * (y[i] - pastY[i]) + (sin(clock * 14 - i * .47f) * 510 - steer * 320) * dt * dt;
      z[i] += .94f * (z[i] - pastZ[i]) + 420 * dt * dt;
      pastY[i] = oldY;
      pastZ[i] = oldZ;
    }
    for (int k = 0; k < 5; k++) for (int i = 1; i < N; i++) {
      float dy = y[i] - y[i-1], dz = z[i] - z[i-1];
      float factor = (1 - GAP / max(.001f, sqrt(dy*dy + dz*dz))) * (i == 1 ? 1 : .5f);
      y[i] -= dy * factor;
      z[i] -= dz * factor;
      if (i > 1) { y[i-1] += dy * factor; z[i-1] += dz * factor; }
    }
  }
  void draw(PGraphics g) {
    g.noStroke();
    g.beginShape(QUAD_STRIP);
    for (int i = 0; i < N; i++) {
      float w = 2.6f * (1 - i / (float)N);
      g.fill(i % 4 < 2 ? HOT : GOLD);
      g.vertex(-w, y[i], z[i]);
      g.vertex(w, y[i] + .6f, z[i]);
    }
    g.endShape();
  }
}
