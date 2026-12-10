// TEMA: 5. Evaluación cúbica de Bézier mediante tres niveles de interpolación.
float casteljau(float a,float b,float c,float d,float t) {
  float ab=lerp(a,b,t), bc=lerp(b,c,t), cd=lerp(c,d,t);
  return lerp(lerp(ab,bc,t),lerp(bc,cd,t),t);
}

class Enemy {
  boolean live, fired;
  final int SENTINEL=4;
  final float ENTRY_TIME=2.55f;
  int type, hp, generation;
  float x,y,d,homeX,homeY,age,bank,clock,aimX,aimY;
  float previousX,previousY,previousD;
  float entryLeft,entrySide,entryStartD,entryEndD;
  void spawn(int kind,float x,float y,float d) {
    generation++;
    type=kind;
    hp=(kind==SENTINEL ? 3 : kind==3 || kind==2 ? 2 : 1+level.sector/2)+difficulty().armor;
    this.x=homeX=x;
    this.y=homeY=y;
    this.d=d;
    previousX=x; previousY=y; previousD=d;
    fired=false;
    aimX=aimY=0;
    age=bank=0;
    entryLeft=entrySide=0;
    clock=(.7f+abs(sin(d*.019f))*1.25f)*difficulty().attackInterval;
    live=true;
  }

  void enter(float side,float spacing) {
    entrySide=side;
    entryLeft=ENTRY_TIME+spacing;
    entryStartD=d+4050;
    entryEndD=d+555;
    positionEntry(0);
    previousX=x; previousY=y; previousD=d;
  }

  boolean targetable() { return live && entryLeft<=0; }

  float entryFraction() { return constrain(1-entryLeft/ENTRY_TIME,0,1); }

  void positionEntry(float progress) {
    float blend=progress*progress*(3-2*progress);
    d=lerp(entryEndD,entryStartD,sqr(1-progress));
    x=homeX+(1-blend)*entrySide*340;
    y=homeY-(1-blend)*160;
  }

  void update(float dt) {
    previousX=x; previousY=y; previousD=d;
    float approach=type==2 ? 198 : type==3 ? 99 : type==SENTINEL ? 82 : 125;
    if (entryLeft>0) {
      entryLeft=max(0,entryLeft-dt);
      positionEntry(entryFraction());
      return;
    }
    d-=(approach + level.sector*27)*dt;
    age+=dt;
    float phase=min(1,age/3.1f);
    if (type==1) {
      if (enabled(SPLINES)) {
        float t=.5f-.5f*cos(age*.42f*TWO_PI);
        x=casteljau(homeX,homeX-168,homeX+168,homeX,t);
        y=casteljau(homeY,homeY-96,homeY+71,homeY,t);
      } else {
        x=homeX+sin(age*3.9f)*47;
        y=homeY+sin(age*2.3f)*12;
      }
    } else if (type==2) {
      if (!fired && phase>.26f) {
        fired=true;
        aimX=player.x;
        aimY=player.y;
      }
      float t=constrain((phase-.26f)*1.65f,0,1);
      if (fired) {
        x=enabled(SPLINES) ? casteljau(homeX,homeX+180,aimX-29,aimX,t) : lerp(homeX,aimX,t);
        y=enabled(SPLINES) ? casteljau(homeY,homeY-130,aimY+38,aimY,t) : lerp(homeY,aimY,t);
      }
    } else if (type==3) {
      x=homeX+sin(age*1.8f)*23;
      y=homeY+sin(age*1.2f)*9;
    } else if (type==SENTINEL && !fired) {
      x=homeX+sin(age*1.9f)*44;
      y=homeY+sin(age*2.2f)*23;
    }
    bank=lerp(bank,constrain((x-previousX)*.18f,-.64f,.64f),.14f);
    float delta=d-rail-PLANE;
    if (type==SENTINEL) sentinelFire(dt,delta);
    else clock-=dt;
    if (type!=2 && type!=SENTINEL && clock<=0 && delta>380 && delta<1160) {
      float aim=type==3 ? .44f : .77f;
      weapons.hostile(x,y,d,lerp(x,player.x,aim),lerp(y,player.y,aim),0);
      clock=max(1.45f,2.65f-level.sector*.32f)*difficulty().attackInterval;
    }
    if (delta<-340) live=false;
  }

  void sentinelFire(float dt,float delta) {
    if (delta<510 || delta>1530) { fired=false; return; }
    clock-=dt;
    if (!fired && clock<=0) {
      fired=true;
      aimX=player.x;
      aimY=player.y;
      clock=.83f*sqrt(difficulty().attackInterval);
      synth.effect(4);
    } else if (fired && clock<=0) {
      for (int side=-1;side<=1;side+=2)
        weapons.hostile(x+side*28,y,d,aimX+side*19,aimY,weapons.BOSS_SHOT);
      clock=1.60f*difficulty().attackInterval;
      fired=false;
    }
  }

  void drawSignal(PGraphics g) {
    if (!live || type!=SENTINEL || !fired) return;
    g.pushStyle();
    g.pushMatrix();
    level.attach(g,aimX,aimY,rail+PLANE+83);
    g.noFill();
    g.stroke(GOLD,180+60*sin(time*30));
    g.strokeWeight(2);
    float radius=lerp(32,63,constrain(clock,0,1));
    g.ellipse(0,0,radius*2,radius*2);
    g.line(-radius-10,0,-radius+7,0);
    g.line(radius-7,0,radius+10,0);
    g.popMatrix();
    g.popStyle();
  }

  void hurt(int damage) {
    hurt(damage,0);
  }

  void hurt(int damage,int hop) {
    hp-=damage;
    if (hp<=0) die(true,hop);
    else particles.sparks(x,y,d,7,GOLD);
  }

  void die(boolean reward) {
    die(reward,-1);
  }

  void die(boolean reward,int hop) {
    if (!live) return;
    live=false;
    particles.burst(x,y,d,44,type==2 || type==SENTINEL ? GOLD : HOT);
    debris.burst(x,y,d,7);
    reactors.detonate(x,y,d,hop);
    synth.effect(1);
    if (reward) {
      if (hop>0) reactors.collateral++;
      award(type==SENTINEL ? 310 : type==2 ? 230 : type==3 ? 180 : 150,true);
      if (kills%8==0) level.pod((kills/8)%3,x,y,max(d,rail+PLANE+155));
    }
  }
  void draw(PGraphics g) {
    float progress=entryFraction();
    g.pushMatrix();
    level.attach(g,x,y,d);
    g.rotateY(PI);
    if (enabled(TRANSFORMS)) g.rotateZ(bank+sin(age*2)*.07f+entrySide*.36f*(1-progress));
    if (enabled(MODELS) && level.fighterObj!=null) {
      shaders.endWorld(g);
      g.shape(level.fighterObj);
      shaders.beginMaterial(g);
    } else {
      g.shape(enabled(MODELS) ? level.fleet[type] : level.fighterLite);
    }
    g.popMatrix();
  }

  void beacon(PGraphics g) {
    float p=entryFraction();
    if (p<=0 || p>=1) return;
    int ink=level.fleetPaint[type];
    float opacity=min(1,p*7)*(1-p)*(.69f+.31f*sin(time*16+generation));
    g.stroke(ink,225*opacity);
    g.vertex(level.curveX(d)+x,level.curveY(d)+y-22,-d);
  }
}
