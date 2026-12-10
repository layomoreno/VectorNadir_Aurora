class CameraRig {
  int mode;
  float followX, followY, trauma, fov;

  void reset() {
    mode = 0;
    followX = followY = trauma = 0;
    fov = radians(57);
  }

  void cycle() {
    mode = (mode + 1) % 3;
    announce(mode == 0 ? "CÁMARA DE SEGUIMIENTO" : mode == 1 ? "VISTA DE CABINA" : "CÁMARA AMPLIA");
  }

  // TEMA: 6. Cámara corriendo sobre el riel, seguimiento, shake y FOV dinámico.
  void update(float dt) {
    float smooth = 1 - exp(-6 * dt);
    followX = lerp(followX, player.x, smooth);
    followY = lerp(followY, player.y, smooth);
    fov = lerp(fov, radians(boosting ? 66 : 57), smooth);
    trauma = max(0, trauma - dt * 1.7f);
  }

  void apply(PGraphics g, float d, boolean attract) {
    float x = level.curveX(d), y = level.curveY(d);
    float sx = enabled(CAMERAS) ? sqr(trauma) * 13 * sin(time * 77) : 0;
    float sy = enabled(CAMERAS) ? sqr(trauma) * 9 * cos(time * 61) : 0;
    g.perspective(enabled(CAMERAS) ? fov : radians(57), (float)W/H, 12, FAR);
    if (attract) {
      g.camera(x + 110, y - 42, -d + 15, level.curveX(d + 590) - 85,
        level.curveY(d + 590) + 12, -d - 590, 0, 1, 0);
    } else if (mode == 1 && enabled(CAMERAS)) {
      float s = d + PLANE - 8;
      g.camera(level.curveX(s) + player.x + sx, level.curveY(s) + player.y - 9 + sy, -s + 38,
        level.curveX(s + 650) + player.x, level.curveY(s + 650) + player.y - 9, -s - 650, 0, 1, 0);
    } else {
      float retreat = enabled(CAMERAS) && mode == 2 ? 158 : 0;
      float trackX = enabled(CAMERAS) ? followX : 0;
      float trackY = enabled(CAMERAS) ? followY : 0;
      g.camera(x + trackX * .30f + sx, y - 27 - retreat * .16f + trackY * .27f + sy, -d + retreat,
        level.curveX(d + 1000) + trackX * .13f, level.curveY(d + 1000) + trackY * .10f,
        -d - 1000, 0, 1, 0);
    }
  }
}
