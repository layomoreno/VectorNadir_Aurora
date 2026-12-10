class Player {
  final float SHIP_SCALE=1.12f;
  final FighterModel fighter=new FighterModel();
  final Ribbon ribbon = new Ribbon();
  float x,y,vx,vy,bank,pitch,rollTime,rollCooldown,immunity,fire,twin,trail;
  int hp,bombs,rollSide;

  void reset() {
    x=y=vx=vy=bank=pitch=rollTime=rollCooldown=immunity=fire=twin=trail=0;
    hp=100;
    bombs=difficulty().bombs;
    rollSide=1;
    ribbon.reset();
  }

  void update(float dt) {
    float dx=(held('d')||held(RIGHT) ? 1 : 0)-(held('a')||held(LEFT) ? 1:0);
    float dy=(held('s')||held(DOWN) ? 1 : 0)-(held('w')||held(UP) ? 1:0);
    float norm=dx!=0 && dy!=0 ? .7071f : 1;
    float easing=1-exp(-11*dt);
    vx=lerp(vx,dx*340*norm,easing);
    vy=lerp(vy,dy*260*norm,easing);
    x=constrain(x+vx*dt,-LIMIT_X,LIMIT_X);
    y=constrain(y+vy*dt,-LIMIT_Y,LIMIT_Y);
    bank=lerp(bank,vx/340*.58f,easing);
    pitch=lerp(pitch,-vy/260*.25f,easing);
    rollTime=max(0,rollTime-dt);
    rollCooldown=max(0,rollCooldown-dt);
    immunity=max(0,immunity-dt);
    twin=max(0,twin-dt);
    fire=max(0,fire-dt);
    if (rollingRequest && rollCooldown==0) {
      rollSide=vx<0 ? -1 : 1;
      rollTime=.68f;
      rollCooldown=1.32f;
      immunity=max(immunity,.68f);
    }
    rollingRequest=false;
    if (bombRequest && bombs>0) {
      bombs--;
      weapons.bomb();
    }
    bombRequest=false;
    if (held(' ') && fire<=0) {
      fire=twin>0 ? .113f : .133f;
      weapons.playerFire(twin>0);
      synth.effect(0);
    }
    trail-=dt;
    if (trail<0) {
      trail=.025f;
      if (fighter.imported==null) {
        float roll=enabled(TRANSFORMS) ? rollAngle() : 0;
        float c=cos(roll),s=sin(roll);
        boolean detailed=enabled(MODELS);
        float engineX=(detailed ? fighter.nacelleX : 7)*SHIP_SCALE;
        float engineY=(detailed ? fighter.nacelleY : 2)*SHIP_SCALE;
        float distance=rail+PLANE-(detailed ? fighter.nozzleZ : 28)*SHIP_SCALE;
        for (int side=-1;side<=1;side+=2)
          particles.thrust(x+engineX*c*side-engineY*s,y+engineX*s*side+engineY*c,distance);
      } else {
        particles.thrust(x-12,y+6,rail+PLANE-27);
        particles.thrust(x+12,y+6,rail+PLANE-27);
      }
    }
    if (enabled(TEXTURES)) ribbon.update(dt,bank,time);
  }

  void hit(int amount) {
    if (immunity>0 || state!=PLAY) return;
    applyImpact(max(1,round(amount*difficulty().damage)),"FUEGO ENEMIGO");
  }

  void hitHull(int amount,boolean asteroid) {
    if (state!=PLAY) return;
    applyImpact(asteroid ? hp : max(1,round(amount*difficulty().damage)),
      asteroid ? "IMPACTO CONTRA UN ASTEROIDE" : "COLISIÓN CON UN CAZA");
    if (state==PLAY) announce("COLISIÓN CON UN CAZA · CASCO DAÑADO");
  }

  void applyImpact(int amount,String cause) {
    hp=max(0,hp-amount);
    immunity=max(immunity,1);
    damageFx=.95f;
    rig.trauma=1;
    combo=0;
    chain=0;
    synth.effect(2);
    if (hp==0) {
      failureReason=cause;
      particles.burst(x,y,rail+PLANE,110,HOT);
      debris.burst(x,y,rail+PLANE,20);
      synth.effect(1);
      transition(LOST);
    }
  }

  void pickup(int kind) {
    if (kind==HEAL) { hp=min(100,hp+difficulty().repair(38)); announce("CASCO RESTAURADO"); }
    if (kind==TWIN) { twin=min(32,twin+22); announce("CAÑÓN DOBLE"); }
    if (kind==BOMB) { bombs=min(5,bombs+1); announce("BOMBA DE PULSO"); }
    award(130,false);
    synth.effect(3);
  }

  float rollAngle() {
    return bank+(rollTime>0 ? rollSide*TWO_PI*(1-rollTime/.68f) : 0);
  }

  // TEMA: 2. El fuselaje, la cabina y las toberas comparten el alabeo de la nave.
  void draw(PGraphics g,float d,float x,float y,boolean attract) {
    g.pushMatrix();
    level.attach(g,x,y,d+PLANE);
    if (enabled(TRANSFORMS)) {
      g.rotateZ(attract ? .22f*sin(animation*.9f)-.11f : rollAngle());
      g.rotateX(attract ? -.12f : pitch);
      if (attract) g.rotateY(-.53f+.13f*sin(animation*.68f));
    }
    g.scale(attract ? 1.47f : SHIP_SCALE);
    fighter.draw(g,attract ? animation : time,!attract && boosting);
    if (enabled(TEXTURES) && enabled(MODELS) && !attract && fighter.imported==null) {
      g.translate(-20,1,28);
      g.scale(.62f);
      ribbon.draw(g);
    }
    g.popMatrix();
  }

  Mesh exportMesh() { return fighter.exportMesh(); }
}
