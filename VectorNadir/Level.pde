// TEMA: 4. Malla triangulada con normales y UV de cada cara.
class Mesh {
  final ArrayList<float[]> faces = new ArrayList<float[]>();
  final ArrayList<Integer> colors = new ArrayList<Integer>();

  void triangle(float[] a, float[] b, float[] c, int paint) {
    faces.add(new float[]{a[0],a[1],a[2],b[0],b[1],b[2],c[0],c[1],c[2]});
    colors.add(paint);
  }
  void quad(float[] a, float[] b, float[] c, float[] d, int paint) {
    triangle(a,b,c,paint);
    triangle(a,c,d,paint);
  }

  PShape bake(PImage tex) { return bake(tex,false); }

  PShape bake(PImage tex,boolean aircraftUV) {
    PShape shape = createShape();
    shape.beginShape(TRIANGLES);
    shape.noStroke();
    shape.textureMode(NORMAL);
    shape.texture(tex);
    for (int i = 0; i < faces.size(); i++) {
      float[] t = faces.get(i);
      float ax = t[3]-t[0], ay = t[4]-t[1], az = t[5]-t[2];
      float bx = t[6]-t[0], by = t[7]-t[1], bz = t[8]-t[2];
      float nx = ay*bz-az*by, ny = az*bx-ax*bz, nz = ax*by-ay*bx;
      float inv = 1 / max(.001f, sqrt(nx*nx+ny*ny+nz*nz));
      shape.normal(nx*inv, ny*inv, nz*inv);
      shape.tint(colors.get(i));
      if (aircraftUV) {
        for (int j=0;j<9;j+=3)
          shape.vertex(t[j],t[j+1],t[j+2],.5f+t[j]/143f,(t[j+2]+65)/112f);
      } else {
        shape.vertex(t[0],t[1],t[2],0,0);
        shape.vertex(t[3],t[4],t[5],1,0);
        shape.vertex(t[6],t[7],t[8],.5f,1);
      }
    }
    shape.endShape();
    return shape;
  }
}

float[] v(float x, float y, float z) { return new float[]{x,y,z}; }

Mesh prism(float frontW, float backW, float frontH, float backH, float front, float back, int col) {
  Mesh m = new Mesh();
  float[] a=v(-frontW,-frontH,front), b=v(frontW,-frontH,front);
  float[] c=v(frontW,frontH,front), d=v(-frontW,frontH,front);
  float[] e=v(-backW,-backH,back), f=v(backW,-backH,back);
  float[] g=v(backW,backH,back), h=v(-backW,backH,back);
  m.quad(a,d,c,b,col);
  m.quad(e,f,g,h,col);
  m.quad(a,b,f,e,col);
  m.quad(d,h,g,c,lerpColor(col,DARK,.32f));
  m.quad(a,e,h,d,lerpColor(col,DARK,.18f));
  m.quad(b,c,g,f,lerpColor(col,DARK,.18f));
  return m;
}

void appendMesh(Mesh target, Mesh part, float x, float y, float z, float mirror) {
  for (int i = 0; i < part.faces.size(); i++) {
    float[] t = part.faces.get(i);
    float[] a = v(t[0]*mirror+x,t[1]+y,t[2]+z), b = v(t[3]*mirror+x,t[4]+y,t[5]+z);
    float[] c = v(t[6]*mirror+x,t[7]+y,t[8]+z);
    if (mirror < 0) target.triangle(a,c,b,part.colors.get(i));
    else target.triangle(a,b,c,part.colors.get(i));
  }
}

PShape optionalModel(String name) {
  if (!new File(dataPath(name)).isFile()) return null;
  try { return loadShape(name); }
  catch (RuntimeException error) {
    println("Modelo omitido: " + name + " / " + error.getMessage());
    return null;
  }
}

void exportObj(String name, Mesh mesh) {
  PrintWriter out = createWriter(new File(sketchPath("exports/" + name + ".obj")));
  out.println("# Vector Nadir — malla original, coordenadas del sketch");
  out.println("o " + name);
  for (float[] f : mesh.faces) for (int j = 0; j < 9; j += 3)
    out.println("v " + f[j] + " " + f[j+1] + " " + f[j+2]);
  out.println("vt 0 0\nvt 1 0\nvt 0.5 1");
  for (int i = 1; i <= mesh.faces.size()*3; i += 3)
    out.println("f " + i + "/1 " + (i+1) + "/2 " + (i+2) + "/3");
  out.close();
}

final int HEAL = 0, TWIN = 1, BOMB = 2;
final String[] SECTORS = {"CINTURÓN ÍNDIGO", "CAÑÓN VESPER", "BASTIÓN NADIR", "UMBRAL AURORA"};
final float[] BORDERS = {0, 8600, 17800, 26900, 34800};
final int AURORA_SECTOR=3, BOSS_CHECKPOINT=SECTORS.length;

class Level {
  final int CHUNK = 690;
  final float SEG = 2000;
  final float[] px = {0, -65, 220, 480, 190, -400, -720, -350, 230, 732, 497, -65, -491, -140, 180, 0, -270, 155, 275, 0, 0, 0};
  final float[] py = {0, -20, 42, -43, 68, 95, 12, -55, 70, -25, -80, 17, 115, 8, -30, 11, -51, 40, 16, 0, 0, 0};
  final SectorArt art=new SectorArt();
  final PShape[][] terrain = new PShape[2][63];
  final Enemy[] enemies = new Enemy[54];
  final Hazard[] obstacles = new Hazard[22];
  final Pickup[] pods = new Pickup[18];
  final RingTrial rings = new RingTrial();
  final PShape asteroid, beam, fighterLite, relayPylon;
  final PShape[] fleet=new PShape[5], rocks=new PShape[9];
  final int[] fleetPaint={0xffffb36d,0xff80cfff,0xffff736a,0xff81e9ba,0xffe7a4ff};
  final Mesh fighterSource;
  final PShape fighterObj;
  final java.util.Random events = new java.util.Random(7816);
  int sector, previousSector, wave, waveUnit;
  float nextWave, sectorBlend, sectorEntered;
  boolean bossLaunched;

  Level() {
    for (int i = 0; i < enemies.length; i++) enemies[i] = new Enemy();
    for (int i = 0; i < obstacles.length; i++) obstacles[i] = new Hazard();
    for (int i = 0; i < pods.length; i++) pods[i] = new Pickup();
    for (int i=0;i<rocks.length;i++) rocks[i]=asteroidMesh(i).bake(materials.white);
    asteroid=rocks[0];
    beam = prism(1,1,1,1,-1,1,0xff808c9a).bake(materials.ceramic);
    fighterSource = raiderMesh(0,fleetPaint[0]);
    for (int i=0;i<fleet.length;i++) {
      Mesh model=i==0 ? fighterSource : raiderMesh(i,fleetPaint[i]);
      fleet[i]=model.bake(materials.metal);
    }
    relayPylon=prism(78,137,174,249,-45,45,0xff806aa4).bake(materials.metal);
    fighterLite = prism(6,23,4,7,-35,21,HOT).bake(materials.white);
    fighterObj = optionalModel("enemy.obj");
    for (int j = 0; j < terrain[0].length; j++) {
      if (j * CHUNK >= 5500 && j * CHUNK < 21400) terrain[0][j] = makeTerrain(j, true);
      if (j * CHUNK >= 14700 && j * CHUNK < BORDERS[AURORA_SECTOR]+440)
        terrain[1][j] = makeTerrain(j, false);
    }
  }

  void reset() {
    sector = previousSector = wave = 0;
    sectorBlend = 1;
    sectorEntered = 0;
    nextWave = 380;
    bossLaunched = false;
    events.setSeed(7816);
    for (Enemy e : enemies) e.live = false;
    for (Hazard o : obstacles) o.live = false;
    for (Pickup p : pods) p.live = false;
    rings.reset();
  }

  // TEMA: 5. Catmull–Rom interpola los puntos de control del riel.
  float catmull(float d, float[] a) {
    float k = constrain(d / SEG, 0, a.length - 1.001f);
    int i = (int)k;
    float t = k - i;
    float a0=a[max(0,i-1)], a1=a[i], a2=a[min(a.length-1,i+1)], a3=a[min(a.length-1,i+2)];
    return .5f * ((2*a1) + (a2-a0)*t + (2*a0-5*a1+4*a2-a3)*t*t + (-a0+3*a1-3*a2+a3)*t*t*t);
  }
  float curveX(float d) { return enabled(SPLINES) ? catmull(d, px) : 0; }
  float curveY(float d) { return enabled(SPLINES) ? catmull(d, py) : 0; }
  void attach(PGraphics g, float x, float y, float d) {
    g.translate(curveX(d) + x, curveY(d) + y, -d);
  }

  void update(float dt) {
    if (sector < BOSS_CHECKPOINT-1 && rail >= BORDERS[sector+1]) {
      previousSector = sector++;
      sectorBlend = 0;
      sectorEntered = time;
      announce(SECTORS[sector]);
      pod(HEAL, 0, 7, rail + 950);
    }
    sectorBlend = min(1, sectorBlend + dt * .65f);
    if (!bossLaunched && rail >= BORDERS[BOSS_CHECKPOINT]) {
      bossLaunched = true;
      boss.activate();
      announce("NEXO DE ASEDIO");
      pod(HEAL, -105, 15, rail + 880);
      pod(TWIN, 105, 15, rail + 1150);
    }
    while (!bossLaunched && rail >= nextWave && nextWave<BORDERS[BOSS_CHECKPOINT]-1400) scheduleWave();
    for (Enemy e : enemies) if (e.live && state==PLAY) e.update(dt);
    for (Hazard o : obstacles) if (o.live && state==PLAY) o.update(dt);
    if (state!=PLAY) return;
    updatePickups();
    if (!bossLaunched && rings.sector!=sector) rings.begin(sector,rail);
    rings.update();
  }

  void scheduleWave() {
    int pattern = wave % 7;
    waveUnit=0;
    Difficulty settings=difficulty();
    float spread = events.nextFloat() * 290 - 145;
    float height = events.nextFloat() * 116 - 58;
    int tier=min(2,sector);
    float d = rail + 1620 + 120 * tier;
    if (sector==AURORA_SECTOR && (pattern==0 || pattern==3 || pattern==5)) {
      queueEnemy(4,spread*.68f,-27+height*.65f,d);
      queueEnemy(1,-156+spread*.3f,48,d+155);
      queueEnemy(1,156+spread*.3f,48,d+155);
      if (settings.reinforcements>0 && pattern==5) queueEnemy(4,-spread*.8f,58,d+550);
    } else if (pattern == 2 || pattern == 6) {
      for (int i = -2; i <= 2; i++)
        queueEnemy(3, spread * .41f + i * 77, height + abs(i)*13, d + abs(i)*112);
    } else if (pattern == 3) {
      for (int i = 0; i <= tier; i++) queueEnemy(2, spread + i*35, -height, d + i*310);
    } else {
      int count = tier + 2;
      for (int i = 0; i < count; i++)
        queueEnemy(pattern % 2, constrain(spread + (i - (count-1)*.5f)*109, -229, 229), height, d + i*155);
    }
    for (int i=0;i<settings.reinforcements;i++) {
      float side=(wave+i)%2==0 ? -1 : 1;
      queueEnemy((pattern+i)%2,side*(146+i*48),-height*.8f,d+650+i*190);
    }
    if (wave % settings.supplyEvery == 1)
      pod((wave/settings.supplyEvery)%3,-spread,-height*.72f,d-440);
    if (pattern == 1 || pattern == 4) hazard(-spread, height + 45, d - 190);
    if (sector >= 1 && pattern == 5) hazard(spread, -73, d);
    wave++;
    nextWave += (1010-tier*130)*settings.waveSpacing;
  }

  void queueEnemy(int type,float x,float y,float d) {
    for (Enemy e : enemies) if (!e.live) {
      e.spawn(type, x, y, d);
      float side=type!=3 && abs(x)>44 ? (x<0 ? -1 : 1) : wave%2==0 ? -1 : 1;
      e.enter(side,min(.36f,waveUnit++*.055f));
      return;
    }
  }
  void hazard(float x, float y, float d) {
    for (Hazard o : obstacles) if (!o.live) {
      o.spawn(x,y,d);
      return;
    }
  }
  void pod(int kind, float x, float y, float d) {
    for (Pickup p : pods) if (!p.live) {
      p.live = true;
      p.kind = kind;
      p.x = x;
      p.y = y;
      p.d = d;
      return;
    }
  }
  void updatePickups() {
    for (Pickup p : pods) if (p.live) p.update();
  }
  void drawActors(PGraphics g) {
    for (Hazard o : obstacles) if (o.live) o.draw(g);
    for (Enemy e : enemies) if (e.live) e.draw(g);
  }
  void drawEnemySignals(PGraphics g) {
    g.pushStyle();
    g.strokeWeight(3);
    g.beginShape(POINTS);
    for (Enemy e:enemies) if (e.live) e.beacon(g);
    g.endShape();
    g.popStyle();
    for (Enemy e:enemies) e.drawSignal(g);
  }

  void drawHazardSignals(PGraphics g) {
    g.pushStyle();
    for (Hazard rock:obstacles) if (rock.targetable() && rock.d-rail-PLANE>70 && rock.d-rail-PLANE<1650) rock.drawSignal(g);
    g.popStyle();
  }
  void drawPickups(PGraphics g) {
    for (Pickup p : pods) if (p.live) p.draw(g);
  }

  int sectorAccent() { return lerpColor(art.accent[previousSector],art.accent[sector],sectorBlend); }
  int fogColor() { return lerpColor(art.fog[previousSector],art.fog[sector],sectorBlend); }
  float fogDensity() { return lerp(art.density[previousSector],art.density[sector],sectorBlend); }

  void drawSky(PGraphics g,float clock,boolean attract) {
    int from=attract ? 0 : previousSector;
    int to=attract ? 0 : sector;
    float blend=attract ? 1 : sectorBlend;
    float driftX=attract ? 9*sin(clock*.18f) : constrain(-rig.followX*.07f,-17,17);
    float driftY=attract ? 0 : -rig.followY*.065f;
    g.perspective();
    g.camera();
    g.hint(DISABLE_DEPTH_TEST);
    if (from==to || blend>=1) art.backdrop(g,to,255,driftX*.55f);
    else {
      art.backdrop(g,from,255,driftX*.55f);
      art.backdrop(g,to,255*blend,driftX*.55f);
    }
    if (enabled(PARTICLES)) particles.drawStars(g,clock,attract ? 0 : rail,-driftX*9,to);
    if (from!=to && blend<1) art.luminaries(g,from,255*(1-blend),clock,driftX,driftY);
    art.luminaries(g,to,255*blend,clock,driftX,driftY);
    g.hint(ENABLE_DEPTH_TEST);
  }

  void drawWorld(PGraphics g, float view) {
    int chunk = max(0, (int)(view/CHUNK) - 1);
    int end = min(terrain[0].length,chunk+12);
    for (int i = chunk; enabled(MODELS) && i < end; i++) {
      if (terrain[0][i] != null) g.shape(terrain[0][i]);
      if (terrain[1][i] != null) g.shape(terrain[1][i]);
    }

    int index = max(0, (int)view/550);
    for (int i = max(0,index-2); i < index + 11; i++) {
      float d = i*550 + 320;
      if (d < 6300) {
        int leftSize=3+i%4,rightSize=2+i%5;
        float left=max(690+390*noise(i*11.7f),LIMIT_X+140+75*leftSize);
        float right=max(710+340*noise(i*14.7f),LIMIT_X+140+75*rightSize);
        decoration(g,-left,250*sin(i*2.2f),d,leftSize,i);
        decoration(g,right,275*cos(i*1.8f),d+210,rightSize,-i);
      } else if (d>=BORDERS[AURORA_SECTOR]) {
        auroraRelay(g,d,i);
      } else if (d > 16900) {
        tower(g,-440,d);
        tower(g,440,d+220);
        if (i%4==0) {
          g.pushMatrix();
          attach(g,0,-350,d+105);
          g.scale(510,21,35);
          g.shape(beam);
          g.popMatrix();
        }
      }
    }
  }

  void auroraRelay(PGraphics g,float d,int index) {
    float gap=470+82*sin(index*.77f);
    for (int side=-1;side<=1;side+=2) {
      g.pushMatrix();
      attach(g,gap*side,164,d+side*56);
      g.rotateZ(side*.24f);
      g.shape(relayPylon);
      g.translate(side*62,-195,-12);
      g.scale(27,104,38);
      g.shape(beam);
      g.popMatrix();
    }
    if (index%3==0) {
      g.pushMatrix();
      attach(g,0,-431,d+83);
      g.scale(gap*.84f,21,34);
      g.shape(beam);
      g.popMatrix();
    }
  }

  void decoration(PGraphics g,float x,float y,float d,float size,int seed) {
    g.pushMatrix();
    attach(g,x,y,d);
    int variant=Math.floorMod(seed*7+2,rocks.length);
    if (enabled(TRANSFORMS)) {
      g.rotateY(seed*.63f+animation*(.024f+.008f*(variant%4)));
      g.rotateX(seed*.42f-animation*.017f*(1+variant%3));
    }
    g.scale(size);
    g.shape(rocks[variant]);
    g.popMatrix();
  }

  void tower(PGraphics g,float x,float d) {
    g.pushMatrix();
    attach(g,x,35,d);
    for (int i=0;i<3;i++) {
      g.pushMatrix();
      g.translate(i*24 * (x < 0 ? 1 : -1),-i*71,i*24);
      g.scale(92-i*22, 220-i*15, 148-i*32);
      g.shape(beam);
      g.popMatrix();
    }
    g.popMatrix();
  }

  // TEMA: 4. Relieve procedural por Perlin y geometría retenida por sector.
  PShape makeTerrain(int tile, boolean canyon) {
    Mesh mesh = new Mesh();
    int cols=14, rows=7;
    float[][][] vertices = new float[rows+1][cols+1][];
    for (int j=0;j<=rows;j++) for (int i=0;i<=cols;i++) {
      float x = (i-cols/2f) * 190;
      float d = tile*CHUNK + j*CHUNK/(float)rows;
      float wall = canyon ? constrain((abs(x)-292) / 660, 0, 1) : 0;
      float y = 225 - 720 * pow(wall,.70f) * (.64f + .56f * noise(i*.3f,d*.0014f));
      if (canyon) y += 115 * (noise(i*.42f,d*.0065f) - .53f);
      else y += (i == 5 || i == 9) ? 25 : 0;
      // El relieve principal sigue los puntos de control; el plano de vuelo queda libre.
      vertices[j][i] = v(catmull(d,px) + x,catmull(d,py) + y,-d);
    }
    for (int j=0;j<rows;j++) for (int i=0;i<cols;i++) {
      float grain = noise(i*.78f,tile*.33f+j*.16f);
      int shade = canyon ? lerpColor(0xff552c45,0xffd5916d,grain) :
        (i==6 || i==7 ? 0xff647383 : lerpColor(0xff303546,0xff606b79,grain));
      mesh.quad(vertices[j][i],vertices[j+1][i],vertices[j+1][i+1],vertices[j][i+1],shade);
    }
    return mesh.bake(canyon ? materials.turing : materials.ceramic);
  }

}

class Hazard {
  float x,y,d, rotation,arrival;
  int variant;
  boolean live;
  void spawn(float x,float y,float d) {
    this.x=x;
    this.y=y;
    this.d=d;
    rotation=d*.0039f;
    variant=Math.floorMod(round(d*.173f+x*.32f+y*.73f),level.rocks.length);
    arrival=0;
    live=true;
  }
  void update(float dt) {
    arrival=min(1,arrival+dt*1.4f);
    rotation += dt*(.29f+.12f*(variant%4));
    float dz = d - rail - PLANE;
    if (dz < -300) live=false;
  }
  boolean targetable() { return live && arrival>=1; }

  void drawSignal(PGraphics g) {
    g.pushMatrix();
    level.attach(g,x,y,d-57);
    g.noFill();
    g.stroke(GOLD,155+54*sin(time*6+d*.01f));
    g.strokeWeight(2.2f);
    for (int side=-1;side<=1;side+=2) {
      g.line(-62,side*58,-39,side*58);
      g.line(39,side*58,62,side*58);
      g.line(side*62,-58,side*62,-37);
      g.line(side*62,37,side*62,58);
    }
    g.popMatrix();
  }

  void draw(PGraphics g) {
    float blend=arrival*arrival*(3-2*arrival);
    g.pushMatrix();
    level.attach(g,x,y,d+1300*(1-blend));
    if (enabled(TRANSFORMS)) { g.rotateX(rotation); g.rotateY(rotation*.61f); }
    g.scale(lerp(.08f,.87f,blend));
    g.shape(enabled(MODELS) ? level.rocks[variant] : level.beam);
    g.popMatrix();
  }
}

class Pickup {
  float x,y,d;
  int kind;
  boolean live;
  void update() {
    float dz = d - rail - PLANE;
    if (dz < -170) live=false;
    float drift = sin(time*3+d)*6;
    if (abs(dz) < 67 && sqr(x-player.x)+sqr(y+drift-player.y) < sqr(54)) {
      live=false;
      player.pickup(kind);
      particles.burst(x,y,d,14,ICE);
    }
  }
  void draw(PGraphics g) {
    g.pushMatrix();
    level.attach(g,x,y+sin(time*3+d)*6,d);
    g.rotateZ(time * 1.5f);
    int tint=kind==HEAL ? ICE : kind==TWIN ? GOLD : HOT;
    g.noFill();
    g.stroke(tint);
    g.strokeWeight(2);
    g.box(27);
    g.noStroke();
    g.fill(tint);
    g.box(11);
    g.popMatrix();
  }
}
