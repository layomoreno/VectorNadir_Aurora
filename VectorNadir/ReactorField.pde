class ReactorPulse {
  float x,y,d,age;
  int hop;
  boolean live,ignited;
}

// TEMA: 1 y 3. Destello, aro expansivo y daño en una región elipsoidal.
class ReactorField {
  final float IGNITION=.15f, DURATION=.53f, RADIUS_XY=152, RADIUS_DEPTH=192;
  final int MAX_HOPS=3;
  final ReactorPulse[] pool=new ReactorPulse[96];
  int head,collateral;

  ReactorField() {
    for (int i=0;i<pool.length;i++) pool[i]=new ReactorPulse();
  }

  void reset() {
    head=collateral=0;
    for (ReactorPulse p:pool) p.live=false;
  }

  void detonate(float x,float y,float d,int hop) {
    ReactorPulse p=pool[head];
    head=(head+1)%pool.length;
    p.x=x; p.y=y; p.d=d;
    p.age=0; p.hop=hop;
    p.live=true;
    p.ignited=false;
  }

  void fade(float dt) {
    for (ReactorPulse p:pool) if (p.live) {
      p.age+=dt;
      if (p.age>=DURATION) p.live=false;
    }
  }

  void update(float dt) {
    // Avanzar primero todos los relojes da la misma demora a cada eslabón.
    fade(dt);
    for (ReactorPulse p:pool) if (p.live && !p.ignited && p.age>=IGNITION) ignite(p);
  }

  void ignite(ReactorPulse p) {
    p.ignited=true;
    particles.burst(p.x,p.y,p.d,24,p.hop>0 ? ICE : GOLD);
    debris.blast(p.x,p.y,p.d,.29f);
    if (p.hop<0 || p.hop>=MAX_HOPS) return;
    int before=collateral;
    for (Enemy e:level.enemies) if (e.targetable() &&
        (sqr(e.x-p.x)+sqr(e.y-p.y))/sqr(RADIUS_XY)+sqr((e.d-p.d)/RADIUS_DEPTH)<1) {
      e.hurt(2,p.hop+1);
    }
    if (collateral>before) {
      award(120*(collateral-before),false);
      announce("REACCIÓN EN CADENA · +"+(collateral-before)+" BAJAS");
    }
  }

  void draw(PGraphics g) {
    if (!enabled(PARTICLES)) return;
    g.pushStyle();
    g.noFill();
    for (ReactorPulse p:pool) if (p.live) {
      float age=constrain((p.age-IGNITION)/(DURATION-IGNITION),0,1);
      float radius=p.age<IGNITION ? 18+28*p.age/IGNITION : lerp(45,168,1-sqr(1-age));
      g.pushMatrix();
      level.attach(g,p.x,p.y,p.d);
      g.stroke(p.hop>0 ? ICE : GOLD,211*sqr(1-age));
      g.strokeWeight(lerp(5.5f,1.1f,age));
      g.ellipse(0,0,radius*2,radius*2);
      g.stroke(PAPER,238*sqr(1-age));
      g.strokeWeight(1.4f);
      if (age<.3f) g.ellipse(0,0,radius,radius);
      g.popMatrix();
    }
    g.popStyle();
  }
}
