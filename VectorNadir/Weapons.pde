class Projectile {
  boolean live, ally;
  int kind, targetGeneration;
  Enemy target;
  boolean seekBoss;
  float x,y,d,oldD,vx,vy,vz,age,ttl;
  float sx,sy,tx,ty,bend,flight;
}

class Weapons {
  final Projectile[] pool=new Projectile[180];
  final int LASER=0, BOSS_SHOT=1, HOSTILE_MISSILE=2, SEEKER=3, REFLECTED=4;
  final int MAX_MISSILES=4;
  final float LOCK_TIME=.48f;
  int head, missileAmmo, missilesFired, shotsFired, laserHits, reflected;
  float reload, lockProgress;
  Enemy lockedEnemy;
  boolean lockedBoss, acquiring;
  int lockGeneration;
  Weapons() { for (int i=0;i<pool.length;i++) pool[i]=new Projectile(); }
  void reset() {
    head=missilesFired=shotsFired=laserHits=reflected=0;
    missileAmmo=difficulty().missiles;
    reload=0;
    cancelLock();
    for (Projectile p:pool) {
      p.live=false;
      p.target=null;
    }
  }
  void cancelLock() {
    lockProgress=0;
    acquiring=lockedBoss=false;
    lockedEnemy=null;
  }

  void refillMissile() {
    missileAmmo=min(MAX_MISSILES,missileAmmo+1);
    if (missileAmmo==MAX_MISSILES) reload=0;
  }

  boolean validEnemy(Enemy e,int generation) { return e!=null && e.targetable() && e.generation==generation; }

  boolean hasLockTarget() { return lockedBoss ? boss.active : validEnemy(lockedEnemy,lockGeneration); }
  float lockX() { return lockedBoss ? boss.x : lockedEnemy.x; }
  float lockY() { return lockedBoss ? boss.y : lockedEnemy.y; }
  float lockD() { return lockedBoss ? boss.d : lockedEnemy.d; }

  float candidateCost(float x,float y,float d) {
    float ahead=d-rail-PLANE;
    if (ahead<155 || ahead>1800) return 100;
    float radius=105+ahead*.047f;
    float center=sqr((x-player.x)/radius)+sqr((y-player.y)/(.79f*radius));
    return center<=1 ? center+ahead*.00022f : 100;
  }

  void updateLock(float dt) {
    if (missileAmmo<MAX_MISSILES) {
      reload+=dt;
      if (reload+1e-4f>=difficulty().reload) {
        reload=0;
        refillMissile();
      }
    }
    if (!held('q') || missileAmmo==0) {
      if (acquiring && missileAmmo>0 && lockProgress>=1 && hasLockTarget()
          && candidateCost(lockX(),lockY(),lockD())<100) deploySeeker();
      cancelLock();
      return;
    }
    acquiring=true;
    if (!hasLockTarget() || candidateCost(lockX(),lockY(),lockD())>=100) {
      float best=boss.active ? candidateCost(boss.x,boss.y,boss.d) : 100;
      lockedEnemy=null;
      lockedBoss=best<100;
      lockProgress=0;
      for (Enemy e:level.enemies) if (e.targetable()) {
        float cost=candidateCost(e.x,e.y,e.d);
        if (cost<best) {
          best=cost;
          lockedBoss=false;
          lockedEnemy=e;
          lockGeneration=e.generation;
        }
      }
    }
    if (hasLockTarget()) {
      float before=lockProgress;
      lockProgress=min(1,lockProgress+dt/LOCK_TIME);
      if (before<1 && lockProgress==1) synth.effect(4);
    }
  }

  void deploySeeker() {
    float lead=rail+PLANE;
    Projectile p=launch(player.x,player.y+7,lead+48,true,SEEKER);
    p.target=lockedEnemy;
    p.targetGeneration=lockGeneration;
    p.seekBoss=lockedBoss;
    p.vz=1510;
    missileAmmo--;
    missilesFired++;
    synth.effect(5);
  }

  void guideSeeker(Projectile p,float dt) {
    if (p.seekBoss ? boss.active : validEnemy(p.target,p.targetGeneration)) {
      float x=p.seekBoss ? boss.x : p.target.x;
      float y=p.seekBoss ? boss.y : p.target.y;
      float targetD=p.seekBoss ? boss.d : p.target.d;
      float response=max(dt,(targetD-p.oldD-88)/p.vz);
      p.vx=constrain((x-p.x)/response,-620,620);
      p.vy=constrain((y-p.y)/response,-520,520);
    }
    p.x+=p.vx*dt;
    p.y+=p.vy*dt;
    if ((int)(p.age*60)%3==0) particles.sparks(p.x,p.y,p.d,2,MINT);
  }

  int activeCount() {
    int count=0;
    for (Projectile p:pool) if (p.live) count++;
    return count;
  }
  Projectile launch(float x,float y,float d,boolean ally,int kind) {
    Projectile p=pool[head++%pool.length];
    p.live=true;
    p.ally=ally;
    p.kind=kind;
    p.target=null;
    p.seekBoss=false;
    p.x=p.sx=x;
    p.y=p.sy=y;
    p.d=p.oldD=d;
    p.tx=x;
    p.ty=y;
    p.vx=p.vy=p.age=p.bend=0;
    p.flight=1;
    p.vz=ally ? 1480 : (kind==HOSTILE_MISSILE ? -310 : -525)*difficulty().projectileSpeed;
    p.ttl=ally ? 1.80f : 4.1f;
    return p;
  }
  void playerFire(boolean twin) {
    float origin=rail+PLANE+48;
    shotsFired+=twin ? 2 : 1;
    if (twin) {
      launch(player.x-16,player.y,origin,true,LASER);
      launch(player.x+16,player.y,origin,true,LASER);
    } else launch(player.x,player.y,origin,true,LASER);
    particles.sparks(player.x,player.y,origin,4,ICE);
  }
  void hostile(float x,float y,float d,float aimX,float aimY,int kind) {
    Projectile p=launch(x,y,d,false,kind);
    float arrival=max(.29f,(d-rail-PLANE)/(speed-p.vz));
    p.vx=(aimX-x)/arrival;
    p.vy=(aimY-y)/arrival;
  }
  // TEMA: 5. Misil guiado hacia una posición prevista; De Casteljau en cada eje.
  void missile(float x,float y,float d,int side) {
    Projectile p=launch(x,y,d,false,HOSTILE_MISSILE);
    p.flight=max(.58f,(d-rail-PLANE)/(speed-p.vz));
    p.tx=constrain(player.x+player.vx*.135f,-LIMIT_X,LIMIT_X);
    p.ty=constrain(player.y+player.vy*.135f,-LIMIT_Y,LIMIT_Y);
    p.bend=side*207;
  }

  void update(float dt) {
    updateLock(dt);
    for (Projectile p:pool) if (p.live && state==PLAY) {
      p.age+=dt;
      p.oldD=p.d;
      p.d+=p.vz*dt;
      if (p.kind==SEEKER) guideSeeker(p,dt);
      else if (p.kind==HOSTILE_MISSILE) {
        float f=constrain(p.age/p.flight,0,1);
        p.x=enabled(SPLINES) ? casteljau(p.sx,p.sx+p.bend,p.tx-p.bend*.29f,p.tx,f) : lerp(p.sx,p.tx,f);
        p.y=enabled(SPLINES) ? casteljau(p.sy,p.sy-112,p.ty+43,p.ty,f) : lerp(p.sy,p.ty,f);
        if ((int)(p.age*60)%3==0) particles.sparks(p.x,p.y,p.d,2,HOT);
      } else {
        p.x+=p.vx*dt;
        p.y+=p.vy*dt;
      }
      if (p.age>p.ttl || p.d<rail-190) { p.live=false; continue; }
      if (p.ally) hitEnemy(p);
      else if (abs(p.d-rail-PLANE)<36) {
        float distance=sqr(p.x-player.x)+sqr(p.y-player.y);
        if (player.rollTime>0 && distance<sqr(47)) reflect(p);
        else if (distance<sqr(p.kind==HOSTILE_MISSILE ? 29 : 23)) {
          p.live=false;
          player.hit(p.kind==HOSTILE_MISSILE ? 23 : p.kind==BOSS_SHOT ? 14 : 11);
        }
      }
    }
  }

  void reflect(Projectile p) {
    p.ally=true;
    p.kind=REFLECTED;
    p.age=0;
    p.ttl=1.4f;
    p.vz=1420;
    p.vx*=.42f;
    p.vy*=.42f;
    reflected++;
    award(90,false);
    particles.sparks(p.x,p.y,p.d,15,MINT);
    synth.effect(4);
    announce("DISPARO DEVUELTO");
  }

  void hitEnemy(Projectile p) {
    if (boss.intersects(p.oldD,p.d,p.x,p.y)) {
      boss.hurt(p.kind==SEEKER ? 31 : p.kind==REFLECTED ? 9 : 4);
      hitConfirmed(p);
      return;
    }
    for (Enemy e:level.enemies) if (e.targetable() && p.d>=e.d-48 && p.oldD<=e.d+48 &&
        sqr(e.x-p.x)+sqr(e.y-p.y)<sqr(39)) {
      e.hurt(p.kind==SEEKER ? 4 : p.kind==REFLECTED ? 2 : 1);
      hitConfirmed(p);
      return;
    }
    for (Hazard o:level.obstacles) if (o.targetable() && p.d>=o.d-47 && p.oldD<=o.d+47 &&
        sqr(o.x-p.x)+sqr(o.y-p.y)<sqr(41)) {
      o.live=false;
      hitConfirmed(p);
      particles.burst(o.x,o.y,o.d,19,GOLD);
      debris.burst(o.x,o.y,o.d,7);
      award(60,false);
      return;
    }
  }

  void hitConfirmed(Projectile p) {
    p.live=false;
    if (p.kind==LASER) laserHits++;
    if (p.kind==SEEKER) {
      particles.burst(p.x,p.y,p.d,26,MINT);
      synth.effect(1);
    }
  }

  void clearHostile() { for (Projectile p:pool) if (!p.ally) p.live=false; }

  void bomb() {
    clearHostile();
    particles.burst(player.x,player.y,rail+PLANE+290,96,ICE);
    shockFx=max(shockFx,.84f);
    rig.trauma=max(rig.trauma,.56f);
    for (Enemy e:level.enemies) if (e.targetable() && e.d-rail<2200) e.die(true);
    for (Hazard o:level.obstacles) if (o.targetable() && o.d-rail<1800) {
      o.live=false;
      debris.burst(o.x,o.y,o.d,9);
      particles.burst(o.x,o.y,o.d,17,GOLD);
    }
    if (boss.active) boss.hurt(62);
    debris.blast(player.x,player.y,rail+PLANE,1.5f);
    synth.effect(1);
    announce("PULSO LIBERADO");
  }

  // TEMA: 1. Láseres dibujados en lotes de líneas con núcleo y halo.
  void draw(PGraphics g) {
    for (int pass=enabled(PARTICLES) ? 0 : 1;pass<2;pass++) {
      g.strokeWeight(pass==0 ? 7 : 2);
      g.beginShape(LINES);
      for (Projectile p:pool) if (p.live) {
        int shade=p.ally ? (p.kind==LASER ? ICE : MINT) : p.kind==HOSTILE_MISSILE ? HOT : GOLD;
        g.stroke(pass==0 ? (shade&0xffffff)|0x44000000 : lerpColor(shade,PAPER,.67f));
        float tail=p.d+(p.kind==SEEKER ? -73 : p.ally ? -39 : 27);
        g.vertex(level.curveX(p.d)+p.x,level.curveY(p.d)+p.y,-p.d);
        g.vertex(level.curveX(tail)+p.x-p.vx*.018f,level.curveY(tail)+p.y-p.vy*.018f,-tail);
      }
      g.endShape();
    }
  }
}
