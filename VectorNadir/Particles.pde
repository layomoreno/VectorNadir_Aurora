class Spark {
  float x,y,d,vx,vy,vd,life,full,grav;
  int kind,col;
}

class PulseLight {
  float x,y,d,life;
  int paint;
}

// TEMA: 1. Pool fijo, emisión por tipo y sprites de puntos en cuatro lotes.
class ParticleField {
  final Spark[] pool=new Spark[1550];
  final PulseLight[] lights={new PulseLight(),new PulseLight(),new PulseLight(),new PulseLight()};
  final float[] sx=new float[310], sy=new float[310], twinkle=new float[310];
  final java.util.Random rng=new java.util.Random();
  int head,lightHead;
  ParticleField() {
    for (int i=0;i<pool.length;i++) pool[i]=new Spark();
    rng.setSeed(289);
    for (int i=0;i<sx.length;i++) {
      sx[i]=rng.nextFloat()*W;
      sy[i]=rng.nextFloat()*H;
      twinkle[i]=rng.nextFloat()*TWO_PI;
    }
  }
  void reset() {
    head=lightHead=0;
    rng.setSeed(1953);
    for (Spark p:pool) p.life=0;
    for (PulseLight p:lights) p.life=0;
  }
  int count() {
    int count=0;
    for (Spark p:pool) if (p.life>0) count++;
    return count;
  }
  float range(float a,float b) { return a+(b-a)*rng.nextFloat(); }

  Spark start(float x,float y,float d,int kind,int paint,float ttl) {
    Spark p=pool[head];
    head=(head+1)%pool.length;
    p.x=x; p.y=y; p.d=d;
    p.kind=kind;
    p.col=paint;
    p.life=p.full=ttl;
    return p;
  }

  void thrust(float x,float y,float d) {
    if (!enabled(PARTICLES)) return;
    Spark p=start(x+range(-2,2),y+range(-2,2),d,0,ICE,range(.18f,.39f));
    p.vx=-player.vx*.16f+range(-18,18);
    p.vy=-player.vy*.09f+range(-15,15);
    p.vd=-180;
    p.grav=-14;
  }

  void burst(float x,float y,float d,int n,int paint) {
    PulseLight light=lights[lightHead];
    lightHead=(lightHead+1)%lights.length;
    light.x=x; light.y=y; light.d=d; light.paint=paint; light.life=1;
    if (!enabled(PARTICLES)) return;
    for (int i=0;i<n;i++) {
      int kind=i%4==0 ? 2 : i%5==0 ? 3 : 1;
      Spark p=start(x+range(-15,15),y+range(-12,12),d+range(-24,24),kind,paint,
        kind==2 ? range(.58f,1.4f) : range(.23f,.85f));
      float angle=range(0,TWO_PI), vel=range(25,kind==2 ? 94 : 248);
      p.vx=cos(angle)*vel;
      p.vy=sin(angle)*vel;
      p.vd=range(-132,145);
      p.grav=kind==2 ? -39 : kind==3 ? 215 : 65;
    }
  }
  void sparks(float x,float y,float d,int n,int paint) {
    if (!enabled(PARTICLES)) return;
    for (int i=0;i<n;i++) {
      Spark p=start(x,y,d,3,paint,range(.12f,.34f));
      p.vx=range(-142,142);
      p.vy=range(-112,112);
      p.vd=range(-160,82);
      p.grav=155;
    }
  }

  void update(float dt) {
    for (PulseLight l:lights) l.life=max(0,l.life-2.4f*dt);
    for (Spark p:pool) if (p.life>0) {
      p.life-=dt;
      p.vy+=p.grav*dt;
      p.x+=p.vx*dt;
      p.y+=p.vy*dt;
      p.d+=p.vd*dt;
    }
  }
  void draw(PGraphics g) {
    if (!enabled(PARTICLES)) return;
    g.strokeCap(ROUND);
    for (int kind=2;kind>=-1;kind--) batch(g,kind);
  }
  void batch(PGraphics g,int batch) {
    int kind=batch<0 ? 3 : batch;
    g.strokeWeight(kind==2 ? 16 : kind==1 ? 7 : kind==0 ? 5 : 2.5f);
    g.beginShape(POINTS);
    for (Spark p:pool) if (p.life>0 && p.kind==kind) {
      float age=1-p.life/p.full;
      int paint=kind==2 ? lerpColor(0xff62526a,0xff26374c,age) :
        lerpColor(lerpColor(PAPER,p.col,.47f),kind==0 ? 0xff3764d8 : HOT,age);
      int alpha=(int)(sqr(1-age)*(kind==2 ? 119 : 242));
      g.stroke((paint&0xffffff)|(alpha<<24));
      g.vertex(level.curveX(p.d)+p.x,level.curveY(p.d)+p.y,-p.d);
    }
    g.endShape();
  }

  void drawStars(PGraphics g,float clock,float scroll,float parallax,int zone) {
    g.beginShape(POINTS);
    g.strokeWeight(1);
    for (int i=0;i<sx.length;i++) {
      float plane=(1+i%4)*.34f;
      float x=(sx[i]-parallax*.19f*plane+W*2)%W;
      float y=(sy[i]+scroll*.0012f*plane)%H;
      if (zone>0 && y>H*.57f) continue;
      float a=(zone==1 ? 51 : zone==2 ? 115 : 172)*(.61f+.39f*sin(twinkle[i]+clock*.56f));
      g.stroke(152+i%99,192+i%64,255,a);
      g.vertex(x,y);
    }
    g.endShape();
  }
}
