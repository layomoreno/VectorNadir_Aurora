// Configuración general. Processing exige que la pestaña de entrada iguale la carpeta.
final int W = 1120, H = 680, FPS = 60;
final float STEP = 1f / FPS, CRUISE = 262, BOOST = 378;
final float PLANE = 330, LIMIT_X = 235, LIMIT_Y = 132, FAR = 8300;
final int MENU = 0, PLAY = 1, PAUSE = 2, LOST = 3, WON = 4, CREDITS = 5, HANGAR = 6, GUIDE = 7;
final int PARTICLES = 0, TRANSFORMS = 1, PHYSICS = 2, MODELS = 3, SPLINES = 4;
final int CAMERAS = 5, EFFECTS = 6, LIGHTING = 7, TEXTURES = 8, AUDIO = 9;
final int ICE = 0xff72e7ff, PAPER = 0xffe9f4ff, DIM = 0xff8aa6c1;
final int HOT = 0xffff775e, GOLD = 0xffffce70, DARK = 0xff081322;

PGraphics scene;
Player player;
Level level;
Boss boss;
CameraRig rig;
final FlightContacts contacts=new FlightContacts();
Weapons weapons;
ParticleField particles;
ReactorField reactors;
PhysicsWorld debris;
TextureBank materials;
ShaderSuite shaders;
GameAudio synth;
GameHUD hud;
FlightGuide guide;
DebugPanel debug;
final boolean[] topics = new boolean[10];
final boolean[] keys = new boolean[512];
int state = MENU, creditReturn = MENU, guideReturn = MENU, score, combo, kills, bestCombo;
float chain, time, rail, speed, accumulator, animation, entered, noticeUntil, damageFx, shockFx, hangarAngle;
long previous;
boolean boosting, rollingRequest, bombRequest, resultSaved, practice;
boolean guideKeyDown;
String notice = "", failureReason = "";
boolean enabled(int id) { return topics[id]; }

void settings() {
  size(W, H, P3D);
  pixelDensity(1);
  noSmooth();
}

void setup() {
  surface.setTitle("Vector Nadir — Aurora 1.2.1");
  // P3D ya inicia el animador a 60 FPS. Reiniciarlo durante setup puede bloquear JOGL.
  noiseSeed(9084);
  Arrays.fill(topics, true);
  scene = createGraphics(W, H, P3D);
  scene.smooth(2);
  materials = new TextureBank();
  shaders = new ShaderSuite();
  level = new Level();
  rig = new CameraRig();
  particles = new ParticleField();
  reactors = new ReactorField();
  debris = new PhysicsWorld();
  player = new Player();
  weapons = new Weapons();
  boss = new Boss();
  hud = new GameHUD();
  guide = new FlightGuide();
  loadRecords();
  debug = new DebugPanel(this);
  synth = new GameAudio(this);
  resetRun();
  previous = System.nanoTime();
  if (Boolean.getBoolean("nadir.verify")) runDiagnostics();
}

void resetRun() {
  score = combo = kills = bestCombo = 0;
  chain = time = rail = accumulator = damageFx = shockFx = 0;
  speed = CRUISE;
  notice = "";
  failureReason = "";
  noticeUntil = 0;
  resultSaved = practice = boosting = rollingRequest = bombRequest = false;
  Arrays.fill(keys, false);
  level.reset();
  rig.reset();
  player.reset();
  boss.reset();
  weapons.reset();
  particles.reset();
  reactors.reset();
  debris.reset();
  if (synth!=null) synth.resetEffects();
}

void transition(int next) {
  state = next;
  entered = animation;
  accumulator = 0;
  Arrays.fill(keys, false);
  rollingRequest = bombRequest = false;
  weapons.cancelLock();
  boolean finished = next == LOST || next == WON;
  if (finished && !resultSaved) {
    resultSaved = true;
    if (!practice) persistRecord();
  }
}

void startRun() {
  runDifficulty=selectedDifficulty;
  resetRun();
  transition(PLAY);
  announce("ENTRADA AL CINTURÓN");
}

void practiceAt(int section) {
  startRun();
  practice=true;
  level.previousSector=level.sector=min(section,SECTORS.length-1);
  level.sectorBlend=1;
  rail=BORDERS[section]+(section<BOSS_CHECKPOINT ? 390 : 1);
  level.nextWave=rail+170;
  if (section==BOSS_CHECKPOINT) {
    level.bossLaunched=true;
    boss.activate();
    boss.d=rail+1460;
    player.twin=22;
    weapons.missileAmmo=weapons.MAX_MISSILES;
  }
  announce("PRÁCTICA · "+(section==BOSS_CHECKPOINT ? "NEXO DE ASEDIO" : SECTORS[section]));
}

void draw() {
  long now = System.nanoTime();
  float elapsed = min(.10f, (now - previous) * 1e-9f);
  previous = now;
  animation += elapsed;
  if (state == PLAY) {
    if (!focused && !Boolean.getBoolean("nadir.verify")) transition(PAUSE);
    accumulator += elapsed;
    while (accumulator >= STEP && state == PLAY) {
      accumulator -= STEP;
      simulate(STEP);
    }
  } else if (state==HANGAR) {
    int orbit=(held(RIGHT) ? 1 : 0)-(held(LEFT) ? 1 : 0);
    hangarAngle+=elapsed*(orbit==0 ? .26f : 1.6f*orbit);
  } else if (state == WON || state == LOST) {
    shockFx = max(0, shockFx - elapsed * .55f);
    damageFx = max(0, damageFx - elapsed * 2.4f);
    particles.update(elapsed);
    debris.update(elapsed);
    reactors.fade(elapsed);
  }
  synth.update(state==GUIDE && guideReturn==PAUSE ? PAUSE : state,level.sector,enabled(AUDIO));
  renderScene();
  shaders.present();
  hud.draw();
  debug.draw();
}

void simulate(float dt) {
  time += dt;
  chain = max(0, chain - dt);
  if (chain == 0) combo = 0;
  damageFx = max(0, damageFx - dt * 2.6f);
  shockFx = max(0, shockFx - dt * .55f);
  boosting = held('x');
  speed = lerp(speed, boosting ? BOOST : CRUISE, 1 - exp(-4 * dt));
  contacts.capture();
  rail += speed * dt;
  level.update(dt);
  if (state != PLAY) return;
  player.update(dt);
  contacts.resolve();
  if (state!=PLAY) return;
  boss.update(dt);
  weapons.update(dt);
  if (state==PLAY && !boss.defeated) reactors.update(dt);
  else reactors.fade(dt);
  particles.update(dt);
  debris.update(dt);
  rig.update(dt);
  if (boss.defeated && time > boss.victoryAt) transition(WON);
}

void renderScene() {
  boolean attract = state==MENU || state==HANGAR || state==CREDITS && creditReturn==MENU || state==GUIDE && guideReturn==MENU;
  float viewRail = attract ? 520 + 145 * sin(animation * .32f) : rail;
  scene.beginDraw();
  scene.background(DARK);
  level.drawSky(scene,attract ? animation : time,attract);
  if (state==HANGAR) {
    renderHangar(scene);
    scene.endDraw();
    return;
  }
  rig.apply(scene, viewRail, attract);
  shaders.beginWorld(scene, viewRail);
  level.drawWorld(scene, viewRail);
  if (!attract) {
    level.drawActors(scene);
    boss.draw(scene);
    shaders.endWorld(scene);
    level.art.drawFlightLights(scene,viewRail);
    level.drawPickups(scene);
    level.rings.draw(scene);
    weapons.draw(scene);
    level.drawEnemySignals(scene);
    level.drawHazardSignals(scene);
    reactors.draw(scene);
    debris.draw(scene);
    if (state != LOST && (rig.mode != 1 || !enabled(CAMERAS))) player.draw(scene, rail, player.x, player.y, false);
  } else {
    shaders.endWorld(scene);
    player.draw(scene, viewRail + 30 + 26 * sin(animation), 73 + 24 * sin(animation * .58f),
      -11 + 13 * cos(animation), true);
  }
  particles.draw(scene);
  scene.endDraw();
}

void openHangar() {
  hangarAngle=-.88f;
  transition(HANGAR);
}

void openCredits() {
  creditReturn=state;
  transition(CREDITS);
}

void openGuide() {
  guideReturn=state==MENU ? MENU : PAUSE;
  if (debug.visible) debug.toggle();
  transition(GUIDE);
}

void returnToMenu() {
  resetRun();
  transition(MENU);
}

void renderHangar(PGraphics g) {
  g.perspective(radians(43),(float)W/H,10,FAR);
  g.camera(0,-53,242,-36,-1,0,0,1,0);
  g.pushStyle();
  g.noFill();
  g.strokeWeight(1.2f);
  g.pushMatrix();
  g.translate(0,24,0);
  g.rotateX(HALF_PI);
  g.stroke(ICE,88);
  g.circle(0,0,171);
  g.stroke(ICE,44);
  g.circle(0,0,197);
  g.stroke(ICE,150);
  g.arc(0,0,178,178,animation*.75f,animation*.75f+.75f);
  g.popMatrix();
  g.popStyle();
  shaders.beginWorld(g,0);
  shaders.endWorld(g);
  g.pushMatrix();
  g.translate(0,-8+2*sin(animation*1.4f),0);
  g.rotateY(hangarAngle);
  g.rotateZ(-.09f);
  player.fighter.draw(g,animation,false);
  g.popMatrix();
}

boolean held(int c) { return c >= 0 && c < keys.length && keys[c]; }
void keyPressed() {
  int c = key == CODED ? keyCode : Character.toLowerCase(key);
  if (key == ESC) {
    key = 0;
    if (state==CREDITS) transition(creditReturn);
    else if (state==GUIDE) transition(guideReturn);
    else if (state==PLAY || state==PAUSE) transition(state==PLAY ? PAUSE : PLAY);
    else if (state!=MENU) returnToMenu();
    return;
  }
  if (c=='g') {
    if (guideKeyDown) return;
    guideKeyDown=true;
    if (state==GUIDE) transition(guideReturn);
    else if (state==MENU || state==PLAY || state==PAUSE) openGuide();
    return;
  }
  boolean fresh = !held(c);
  if (c >= 0 && c < keys.length) keys[c] = true;
  if (!fresh) return;
  if (state==GUIDE) {
    if (c==ENTER || c==RETURN) transition(guideReturn);
    return;
  }
  if (key == TAB) { debug.toggle(); return; }
  if (state==MENU) {
    if (c>='1' && c<'1'+difficulties.length) selectedDifficulty=c-'1';
    if (c==LEFT) selectedDifficulty=(selectedDifficulty+difficulties.length-1)%difficulties.length;
    if (c==RIGHT) selectedDifficulty=(selectedDifficulty+1)%difficulties.length;
    if (c=='h') { openHangar(); return; }
  }
  if (c == 'p' && (state == PLAY || state == PAUSE)) transition(state == PLAY ? PAUSE : PLAY);
  if (c == 'r') startRun();
  if (c=='m' && state!=MENU) returnToMenu();
  if (c=='h' && state==HANGAR) returnToMenu();
  if (c=='k' && (state==MENU || state==WON || state==LOST)) openCredits();
  if (c == ENTER || c == RETURN) {
    if (state == MENU || state == LOST || state == WON) startRun();
    else if (state == CREDITS) transition(creditReturn);
    else if (state == HANGAR) returnToMenu();
  }
  if (state == PLAY) {
    if (key == CODED && c == SHIFT) rollingRequest = true;
    if (c == 'b') bombRequest = true;
    if (c == 'c') rig.cycle();
  }
}
void keyReleased() {
  int c = key == CODED ? keyCode : Character.toLowerCase(key);
  if (c=='g') guideKeyDown=false;
  if (c >= 0 && c < keys.length) keys[c] = false;
}
void mousePressed() {
  if (debug.visible && debug.contains(mouseX,mouseY)) return;
  switch(state) {
    case MENU:
      if (hud.chooseDifficulty(mouseX,mouseY)) return;
      if (hud.startButton(mouseX,mouseY)) startRun();
      else if (hud.hangarButton(mouseX,mouseY)) openHangar();
      else if (hud.creditButton(mouseX,mouseY)) openCredits();
      else if (hud.menuGuideButton(mouseX,mouseY)) openGuide();
      break;
    case HANGAR:
      if (hud.hangarBack(mouseX,mouseY)) returnToMenu();
      break;
    case CREDITS:
      if (hud.creditsBack(mouseX,mouseY)) transition(creditReturn);
      break;
    case GUIDE:
      if (hud.guideBack(mouseX,mouseY)) transition(guideReturn);
      break;
    case PLAY:
      if (hud.pauseButton(mouseX,mouseY)) transition(PAUSE);
      break;
    case PAUSE:
    case LOST:
    case WON:
      if (state==PAUSE && hud.pauseGuideButton(mouseX,mouseY)) { openGuide(); break; }
      int action=hud.overlayAction(mouseX,mouseY);
      if (action==0) {
        if (state==PAUSE) transition(PLAY);
        else startRun();
      } else if (action==1) {
        if (state==PAUSE) startRun();
        else openCredits();
      } else if (action==2) returnToMenu();
      break;
  }
}

void announce(String value) { notice = value; noticeUntil = time + 2.5f; }

void award(int points, boolean destroyed) {
  if (destroyed) {
    kills++;
    combo = min(20, combo + 1);
    bestCombo = max(bestCombo,combo);
    chain = 4;
  }
  score += points * (1 + max(0, combo - 1) / 4);
}

File recordFile() { return new File(sketchPath("record-aurora.json")); }
float sqr(float n) { return n * n; }

void runDiagnostics() {
  // Se ejecuta solo con -Dnadir.verify=true. No modifica archivos ni récord.
  if (dist(level.curveX(0), level.curveY(0), level.px[0], level.py[0]) > .01f)
    throw new IllegalStateException("Extremo Catmull–Rom");
  if (abs(casteljau(2, 4, 6, 8, .5f) - 5) > .01f)
    throw new IllegalStateException("Punto medio Bézier");
  startRun();
  rollingRequest = true;
  player.update(STEP);
  int hull = player.hp;
  player.hit(10);
  if (player.hp != hull || player.rollTime <= 0) throw new IllegalStateException("Barrel roll");
  level.pod(HEAL, 0, 0, rail + PLANE);
  player.hp = 52;
  level.updatePickups();
  if (player.hp <= 52) throw new IllegalStateException("Power-up de vida");
  debris.burst(0, 0, 600, 8);
  debris.update(STEP);
  if (debris.count() != 8) throw new IllegalStateException("Cuerpos Box2D");
  boss.activate();
  boss.hurt(round(boss.maxHp*.36f));
  boss.update(STEP);
  if (boss.phase != 2) throw new IllegalStateException("Fase 2");
  boss.hurt(round(boss.maxHp*.32f));
  boss.update(STEP);
  if (boss.phase != 3) throw new IllegalStateException("Fase 3");
  boss.hurt(1000);
  if (!boss.defeated || shockFx <= 0) throw new IllegalStateException("Final del jefe");
  resetRun();
  transition(PLAY);
  if (debris.count() != 0 || weapons.activeCount() != 0 || boss.active || score != 0)
    throw new IllegalStateException("Reinicio");
  println("VECTOR NADIR | comprobaciones de simulación correctas");
}
