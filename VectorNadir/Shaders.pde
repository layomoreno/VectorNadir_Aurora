class ShaderSuite {
  final PShader material, post;
  final PMatrix3D cameraMatrix=new PMatrix3D();
  final PVector point=new PVector(), cameraPoint=new PVector();
  final String[] lightPos={"burstPos0","burstPos1"};
  final String[] lightCol={"burstColor0","burstColor1"};
  float aimX=W*.5f,aimY=H*.5f;
  final PVector lockMarker=new PVector(), warningMarker=new PVector();

  ShaderSuite() {
    PGL gl=beginPGL();
    try {
      int version=nadirGlslVersion(gl.getString(PGL.SHADING_LANGUAGE_VERSION));
      String geometry=source("phong").replace("// @fog",source("fog"));
      material=compileShader(version,"material Phong","scene.vert",geometry);
      String composite=source("post").replace("// @aberration",source("aberration")).
        replace("// @glow",source("glow")).replace("// @shockwave",source("shockwave"));
      post=compileShader(version,"postproceso","post.vert",composite);
    } finally {
      endPGL();
    }
  }

  // El constructor de PShader con texto fuente requiere declarar el dialecto explícitamente.
  PShader compileShader(int version,String label,String vert,String fragment) {
    try {
      String vertex=join(loadStrings("shaders/"+vert),"\n");
      PShader program=new PShader(VectorNadir.this,nadirGlslSource(version,vertex),nadirGlslSource(version,fragment));
      program.init();
      return program;
    } catch (RuntimeException error) {
      println("Vector Nadir: "+label+" no disponible con GLSL "+version+". "+error.getMessage());
      return null;
    }
  }

  String source(String name) { return join(loadStrings("shaders/"+name+".glsl"),"\n"); }

  // TEMA: 7 y 8. Estado GLSL de la escena, niebla atmosférica y luces de explosión.
  void beginWorld(PGraphics g,float viewDistance) {
    if (material!=null) updateMaterialUniforms(g);
    if (state==PLAY) {
      projectAim(g,viewDistance);
      if (weapons.hasLockTarget()) project(g,weapons.lockX(),weapons.lockY(),weapons.lockD(),lockMarker);
      if (boss.charging) project(g,boss.warningX,boss.warningY,viewDistance+PLANE+115,warningMarker);
    }
    beginMaterial(g);
  }
  void updateMaterialUniforms(PGraphics g) {
    g.getMatrix(cameraMatrix);
    colorUniform("fogColor",level.fogColor(),1);
    material.set("fogDensity",enabled(EFFECTS) ? level.fogDensity() : 0f);
    material.set("lightOn",enabled(LIGHTING) ? 1f : 0f);
    material.set("textureOn",enabled(TEXTURES) ? 1f : 0f);
    for (int i=0;i<2;i++) {
      PulseLight light=particles.lights[(particles.lightHead+particles.lights.length-1-i)%particles.lights.length];
      point.set(level.curveX(light.d)+light.x,level.curveY(light.d)+light.y,-light.d);
      cameraMatrix.mult(point,cameraPoint);
      material.set(lightPos[i],cameraPoint.x,cameraPoint.y,cameraPoint.z);
      colorUniform(lightCol[i],light.paint,light.life);
    }
  }

  void projectAim(PGraphics g,float viewDistance) {
    float d=viewDistance+1060;
    float x=level.curveX(d)+player.x,y=level.curveY(d)+player.y;
    aimX=g.screenX(x,y,-d);
    aimY=g.screenY(x,y,-d);
  }
  void project(PGraphics g,float x,float y,float d,PVector dest) {
    float worldX=level.curveX(d)+x, worldY=level.curveY(d)+y;
    dest.set(g.screenX(worldX,worldY,-d),g.screenY(worldX,worldY,-d),0);
  }
  void colorUniform(String uniform,int paint,float gain) {
    material.set(uniform,red(paint)*gain/255f,green(paint)*gain/255f,blue(paint)*gain/255f);
  }
  void beginMaterial(PGraphics g) { applyMaterial(g,0); }
  void beginCanopy(PGraphics g) { applyMaterial(g,1); }

  void applyMaterial(PGraphics g,float glass) {
    if (material==null) return;
    g.shader(material);
    material.set("glassCoat",glass);
  }
  void endWorld(PGraphics g) { g.resetShader(); }

  void present() {
    hint(DISABLE_DEPTH_TEST);
    camera();
    perspective();
    noTint();
    if (post!=null && enabled(EFFECTS)) {
      post.set("pixel",1f/W,1f/H);
      post.set("damage",damageFx);
      post.set("shock",shockFx);
      boolean attract=state==MENU || state==HANGAR || state==CREDITS && creditReturn==MENU;
      int paint=attract ? level.art.accent[0] : level.sectorAccent();
      post.set("sectorAccent",(red(paint)-215)*.00032f,(green(paint)-215)*.00032f,(blue(paint)-215)*.00032f);
      post.set("drive",state==PLAY ? constrain((speed-CRUISE)/(BOOST-CRUISE),0,1) : 0f);
      shader(post);
    }
    image(scene,0,0,W,H);
    resetShader();
  }
}

// GLSL 1.50 para OpenGL core de macOS, con soporte para contextos de compatibilidad.
static int nadirGlslVersion(String driver) {
  if (driver==null) return 150;
  if (driver.contains("GLSL ES")) return 100;
  String[] parts=match(driver,"(\\d+)\\.(\\d{1,2})");
  if (parts==null) return 150;
  int major=Integer.parseInt(parts[1]),minor=Integer.parseInt(parts[2]);
  if (parts[2].length()==1) minor*=10;
  int value=major*100+minor;
  if (value>=150) return 150;
  if (value>=130) return 130;
  return value>=120 ? 120 : 110;
}

static String[] nadirGlslSource(int version,String body) {
  return split("#version "+version+"\n"+body,'\n');
}
