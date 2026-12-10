class Boss {
  final int BASE_HP=410;
  final Mesh bodySource, cannonSource, vaneSource;
  final PShape body, cannon, vane, lens, simple, imported;
  boolean active,defeated,charging;
  int maxHp,hp,phase,volley,breaks;
  float age,clock,x,y,d,opening,victoryAt,warningX,warningY,nextBreak;

  Boss() {
    bodySource=prism(94,74,53,70,-98,83,0xff8e7394);
    for (int side=-1;side<=1;side+=2) {
      appendMesh(bodySource,prism(28,41,34,54,-41,101,0xff807787),104*side,10,16,1);
      appendMesh(bodySource,prism(23,47,16,18,-130,44,0xffc98d7c),58*side,-49,4,1);
    }
    cannonSource=prism(22,31,19,29,-107,28,0xffaa9bb0);
    appendMesh(cannonSource,prism(9,15,8,11,-133,-63,0xffefa58b),0,0,0,1);
    vaneSource=new Mesh();
    float[] a=v(0,-24,-55),b=v(75,-95,18),c=v(132,-49,98),d=v(0,44,57),e=v(51,30,54);
    vaneSource.quad(a,b,c,d,0xff9e769d);
    vaneSource.triangle(a,e,b,0xff643f63);
    vaneSource.triangle(b,e,c,0xff755269);
    vaneSource.triangle(c,e,d,0xffb18183);
    vaneSource.triangle(d,e,a,0xff715b88);
    body=bodySource.bake(materials.turing);
    cannon=cannonSource.bake(materials.ceramic);
    vane=vaneSource.bake(materials.metal);
    lens=prism(41,67,25,42,-36,14,GOLD).bake(materials.white);
    simple=prism(114,130,78,85,-81,78,HOT).bake(materials.white);
    imported=optionalModel("boss.obj");
  }

  void reset() {
    active=defeated=charging=false;
    maxHp=round(BASE_HP*difficulty().bossArmor);
    hp=maxHp;
    phase=1;
    volley=breaks=0;
    age=x=y=d=opening=victoryAt=warningX=warningY=nextBreak=0;
    clock=1.8f*difficulty().attackInterval;
  }
  void activate() {
    active=true;
    d=rail+3700;
  }

  void update(float dt) {
    if (defeated) {
      if (breaks<4 && time>=nextBreak) breakApart();
      return;
    }
    if (!active) return;
    age+=dt;
    d=lerp(d,rail+1105+80*cos(age*.53f),1-exp(-1.65f*dt));
    int stage=hp>maxHp*.67f ? 1 : hp>maxHp*.34f ? 2 : 3;
    if (stage!=phase) {
      phase=stage;
      volley=0;
      charging=false;
      announce(phase==2 ? "NEXO · BATERÍAS GUIADAS" : "NEXO · NÚCLEO EXPUESTO");
      clock=1.5f*difficulty().attackInterval;
      particles.burst(x,y,d,45,GOLD);
      synth.effect(1);
    }
    x=sin(age*(.58f+.11f*phase))*(118+phase*18);
    y=sin(age*.68f+1)*40;
    opening=lerp(opening,phase==3 ? .74f : phase==2 ? .31f : .09f,.065f);
    clock-=dt;
    if (!charging && clock<=difficulty().warning() && age>1.4f) {
      charging=true;
      warningX=player.x;
      warningY=player.y;
      synth.effect(4);
    }
    if (clock<=0 && age>2) attack();
  }

  void attack() {
    float aimX=charging ? warningX : player.x;
    float aimY=charging ? warningY : player.y;
    charging=false;
    volley++;
    if (phase==1) {
      int wings=runDifficulty==difficulties.length-1 ? 3 : 2;
      for (int i=-wings;i<=wings;i++)
        weapons.hostile(x+(i%2)*92,y,d-50,aimX+i*68,aimY+i*11,weapons.BOSS_SHOT);
      clock=1.65f;
    } else if (phase==2) {
      for (int s=-1;s<=1;s+=2)
        weapons.missile(x+s*114,y-15,d-38,s);
      weapons.hostile(x,y,d-50,aimX,aimY,weapons.BOSS_SHOT);
      if (volley%3==0) level.pod(HEAL,volley%2==0 ? -174 : 174,35,rail+960);
      clock=1.98f;
    } else {
      for (int i=-2;i<=2;i++)
        weapons.hostile(x,y+i*13,d-75,aimX+i*56,aimY+(volley%2==0 ? i : -i)*29,weapons.BOSS_SHOT);
      if (volley%2==0) weapons.missile(x+110,y,d-35,1);
      if (volley%5==0) level.pod(TWIN,-130,0,rail+920);
      clock=1.13f;
    }
    clock*=difficulty().attackInterval;
    particles.sparks(x,y,d-60,10,GOLD);
  }

  boolean intersects(float a,float b,float px,float py) {
    if (!active || max(a,b)<d-137 || min(a,b)>d+137) return false;
    return sqr((px-x)/(phase==3 ? 132 : 147)) + sqr((py-y)/73) <= 1;
  }
  void hurt(int dmg) {
    if (!active) return;
    hp=max(0,hp-dmg);
    particles.sparks(x+sin(time*29)*52,y,d-58,8,GOLD);
    if (hp>0) return;
    active=charging=false;
    defeated=true;
    victoryAt=time+2.6f;
    nextBreak=time+.30f;
    player.immunity=max(player.immunity,3);
    weapons.clearHostile();
    particles.burst(x,y,d,93,HOT);
    debris.burst(x,y,d,18);
    debris.blast(x,y,d,2.1f);
    shockFx=1;
    rig.trauma=.9f;
    synth.effect(1);
    award(4000,true);
  }

  void breakApart() {
    float offset=(breaks%2==0 ? 1 : -1)*(119-breaks*19);
    particles.burst(x+offset,y+breaks*13,d+breaks*20,56,breaks%2==0 ? HOT : GOLD);
    debris.burst(x+offset,y+breaks*13,d+breaks*20,9);
    if (breaks==3) {
      shockFx=1;
      debris.blast(x,y,d,1.2f);
      synth.effect(1);
    }
    nextBreak+=.27f;
    breaks++;
  }

  // TEMA: 2. Transformación jerárquica de alas y cañones en torno al cuerpo del jefe.
  void draw(PGraphics g) {
    if (!active && (!defeated || breaks==4)) return;
    float falling=active ? 0 : max(0,time-(victoryAt-2.6f));
    g.pushMatrix();
    level.attach(g,x,y+falling*falling*105,d);
    g.rotateY(PI);
    if (enabled(TRANSFORMS)) {
      g.rotateY(sin(age*1.2f)*.13f+falling*.31f);
      g.rotateZ(sin(age*.96f)*.10f+falling*.51f);
    }
    if (enabled(MODELS) && imported!=null) {
      shaders.endWorld(g);
      g.shape(imported);
      shaders.beginMaterial(g);
    } else {
      g.shape(enabled(MODELS) ? body : simple);
      if (enabled(MODELS)) for (int side=-1;side<=1;side+=2) {
        g.pushMatrix();
        g.translate(side*118,2,17);
        g.scale(side,1,1);
        if (enabled(TRANSFORMS)) g.rotateZ(opening*(side < 0 ? .82f : 1));
        g.shape(vane);
        g.translate(13,-10,-18);
        if (enabled(TRANSFORMS)) {
          g.rotateY(side*(player.x-x)*.00042f);
          g.rotateX((player.y-y)*.001);
        }
        g.shape(cannon);
        g.popMatrix();
      }
    }
    shaders.endWorld(g);
    g.pushMatrix();
    g.translate(0,-8,91);
    g.scale(charging ? 1.14f+.16f*sin(age*32) : 1+.10f*sin(age*15));
    g.shape(lens);
    g.popMatrix();
    shaders.beginMaterial(g);
    g.popMatrix();
  }
  Mesh exportMesh() {
    Mesh result=new Mesh();
    appendMesh(result,bodySource,0,0,0,1);
    for(int s=-1;s<=1;s+=2) {
      appendMesh(result,vaneSource,s*118,2,17,s);
      appendMesh(result,cannonSource,s*131,-8,-1,s);
    }
    return result;
  }
}
