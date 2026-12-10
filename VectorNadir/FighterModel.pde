// TEMA: 4 y 9. Peregrino, caza original construido con secciones, perfiles alares y toberas.
class FighterModel {
  final int SHELL=0xffc9d8e4, ALLOY=0xff718da7, GRAPHITE=0xff263c52;
  final int STRIPE=0xffed8050, NICKEL=0xffa7b1bb, SAPPHIRE=0xff418cc3;
  final float nacelleX=21.5f, nacelleY=4, nozzleZ=39;
  final Mesh frameSource, glassSource, markingsSource;
  final PShape frame, glass, markings, pilotLights, flame, simplified, imported;

  FighterModel() {
    frameSource=airframe();
    glassSource=loft(new float[]{-38,-28,-13,0,10},new float[]{1.7,5.6,8.0,7.2,3.2},
      new float[]{1,4.2,6.2,5.1,1.4},new float[]{-7.1,-9.5,-10.8,-10.0,-6.8},18,SAPPHIRE,0xff1b3f64);
    markingsSource=decorations();
    frame=frameSource.bake(materials.metal,true);
    glass=glassSource.bake(materials.white,true);
    markings=markingsSource.bake(materials.white,true);
    pilotLights=positionLights().bake(materials.white);
    flame=exhaust().bake(materials.white);
    simplified=prism(3,18,3,9,-40,28,ICE).bake(materials.white);
    imported=optionalModel("player.obj");
  }

  Mesh airframe() {
    Mesh body=loft(new float[]{-64,-53,-42,-24,-6,16,31,39},
      new float[]{.55,3.4,7,11.7,14.8,14.1,11.7,8.3},
      new float[]{.55,2.9,5.2,7.4,9.2,8.6,7,4.4},
      new float[]{1.8,1.6,1.5,.8,.5,1.4,2,2.3},20,SHELL,GRAPHITE);
    Mesh canopyFrame=loft(new float[]{-42,-33,-21,-9,4,12,20},
      new float[]{2,5.5,8.5,10.5,9.6,5.3,2.1},new float[]{1.25,4.3,6.65,7.3,6.1,4,1.1},
      new float[]{-3.15,-4.15,-5,-5.1,-4.65,-4,-3.4},16,ALLOY,GRAPHITE);
    appendMesh(body,canopyFrame,0,0,0,1);
    Mesh wing=airfoil();
    Mesh engine=nacelle();
    Mesh fin=tailFin();
    Mesh gun=loft(new float[]{-20,-14,8,23},new float[]{1.1,2.8,3.2,1.9},
      new float[]{1,1.8,2.3,1.6},new float[]{0,0,0,0},10,NICKEL,GRAPHITE);
    for (int side=-1;side<=1;side+=2) {
      appendMesh(body,wing,0,0,0,side);
      appendMesh(body,engine,side*nacelleX,nacelleY,0,side);
      appendMesh(body,fin,side*15,0,0,side);
      appendMesh(body,gun,side*47,-1.4,0,side);
    }
    appendMesh(body,prism(2.2,3.1,1,1.4,-49,-24,ALLOY),0,-1.7,0,1);
    return body;
  }

  Mesh loft(float[] z,float[] width,float[] height,float[] center,int sides,int top,int bottom) {
    Mesh part=new Mesh();
    float[][][] rings=new float[z.length][sides][];
    for (int j=0;j<z.length;j++) for (int i=0;i<sides;i++) {
      float a=TWO_PI*i/sides;
      rings[j][i]=v(cos(a)*width[j],center[j]+sin(a)*height[j],z[j]);
    }
    for (int j=0;j<z.length-1;j++) for (int i=0;i<sides;i++) {
      int next=(i+1)%sides;
      float a=TWO_PI*(i+.5f)/sides;
      int paint=lerpColor(top,bottom,(sin(a)+1)*.5f*.70f);
      if (j==z.length-2) paint=lerpColor(paint,bottom,.38f);
      part.quad(rings[j][i],rings[j][next],rings[j+1][next],rings[j+1][i],paint);
    }
    closeLoft(part,rings[0],center[0],z[0],false,bottom);
    int end=z.length-1;
    closeLoft(part,rings[end],center[end],z[end],true,bottom);
    return part;
  }

  void closeLoft(Mesh part,float[][] ring,float y,float z,boolean rear,int paint) {
    float[] center=v(0,y,z);
    for (int i=0;i<ring.length;i++) {
      int next=(i+1)%ring.length;
      if (rear) part.triangle(center,ring[i],ring[next],paint);
      else part.triangle(center,ring[next],ring[i],paint);
    }
  }

  Mesh airfoil() {
    float[] span={10,19,33,47,58,63};
    float[] leading={-29,-22,-11,2,11,15}, trailing={24,35,42,36,28,24};
    float[] chord={0,.14f,.34f,.54f,.70f,.86f,1};
    Mesh part=new Mesh();
    float[][][] upper=new float[span.length][chord.length][];
    float[][][] lower=new float[span.length][chord.length][];
    for (int i=0;i<span.length;i++) for (int j=0;j<chord.length;j++) {
      float t=chord[j], x=span[i];
      float z=lerp(leading[i],trailing[i],t);
      float camber=(x-10)*.068f-1.3f*sin(PI*t);
      float thickness=.32f+lerp(3.4f,1.1f,i/(span.length-1f))*sin(PI*t);
      upper[i][j]=v(x,camber-thickness,z);
      lower[i][j]=v(x,camber+thickness,z);
    }
    for (int i=0;i<span.length-1;i++) for (int j=0;j<chord.length-1;j++) {
      int paint=i>=4 ? STRIPE : j==0 ? NICKEL : j>=5 ? ALLOY : SHELL;
      part.quad(upper[i][j],upper[i+1][j],upper[i+1][j+1],upper[i][j+1],paint);
      part.quad(lower[i][j],lower[i][j+1],lower[i+1][j+1],lower[i+1][j],GRAPHITE);
    }
    int end=span.length-1, back=chord.length-1;
    for (int i=0;i<end;i++) {
      part.quad(upper[i][0],lower[i][0],lower[i+1][0],upper[i+1][0],NICKEL);
      part.quad(upper[i][back],upper[i+1][back],lower[i+1][back],lower[i][back],ALLOY);
    }
    for (int j=0;j<back;j++) {
      part.quad(upper[end][j],lower[end][j],lower[end][j+1],upper[end][j+1],STRIPE);
      part.quad(upper[0][j],upper[0][j+1],lower[0][j+1],lower[0][j],GRAPHITE);
    }
    return part;
  }

  Mesh tailFin() {
    Mesh part=new Mesh();
    float[][] outer={v(2,-3,10),v(9,-20,22),v(9,-22,33),v(3,-1,40)};
    float[][] inner={v(-2,-3,10),v(7,-20,22),v(7,-22,33),v(-1,-1,40)};
    part.quad(outer[0],outer[1],outer[2],outer[3],SHELL);
    part.quad(inner[3],inner[2],inner[1],inner[0],ALLOY);
    for (int i=0;i<4;i++) {
      int j=(i+1)%4;
      part.quad(outer[j],outer[i],inner[i],inner[j],NICKEL);
    }
    part.quad(v(8.65f,-18.6f,22.4f),v(9.13f,-20,22),v(9.13f,-22,33),v(8.73f,-19.9f,33),STRIPE);
    return part;
  }

  Mesh nacelle() {
    Mesh part=loft(new float[]{-23,-18,-7,14,30},
      new float[]{6,7.7,9.2,8.4,7.5},new float[]{4.2,6.2,7.1,6.6,6},
      new float[]{0,0,0,0,0},16,ALLOY,GRAPHITE);
    annulus(part,-24,-25,6.8,5.1,4.9,3.1,NICKEL,false);
    annulus(part,-25,-25.7f,4.9,3.1,2.5,1.35f,0xff16273d,false);
    annulus(part,30,nozzleZ,7.5,6,8.2,6.6,GRAPHITE,true);
    annulus(part,nozzleZ,nozzleZ,8.2,6.6,6.7,5.1,NICKEL,true);
    annulus(part,nozzleZ,nozzleZ-2,6.7,5.1,4.8,3.35f,0xff233449,true);
    disc(part,nozzleZ-1,4.85f,3.4f,0xff3a8bb6,true);
    return part;
  }

  void annulus(Mesh part,float zA,float zB,float ax,float ay,float bx,float by,int paint,boolean rear) {
    for (int i=0;i<16;i++) {
      float a=TWO_PI*i/16,b=TWO_PI*(i+1)/16;
      float[] p=v(cos(a)*ax,sin(a)*ay,zA), q=v(cos(b)*ax,sin(b)*ay,zA);
      float[] r=v(cos(b)*bx,sin(b)*by,zB), s=v(cos(a)*bx,sin(a)*by,zB);
      int stripe=i%4==0 ? lerpColor(paint,GRAPHITE,.33f) : paint;
      // Entre radios iguales determina la orientación de pared; en el labio mira hacia fuera.
      boolean outward=rear && (zA==zB || bx>=ax);
      if (outward) part.quad(p,q,r,s,stripe);
      else part.quad(q,p,s,r,stripe);
    }
  }

  void disc(Mesh part,float z,float w,float h,int paint,boolean rear) {
    float[] o=v(0,0,z);
    for (int i=0;i<16;i++) {
      float a=TWO_PI*i/16,b=TWO_PI*(i+1)/16;
      float[] p=v(cos(a)*w,sin(a)*h,z), q=v(cos(b)*w,sin(b)*h,z);
      if (rear) part.triangle(o,p,q,paint);
      else part.triangle(o,q,p,paint);
    }
  }

  Mesh decorations() {
    Mesh part=new Mesh();
    Mesh rails=new Mesh();
    rails.quad(v(1.4,-9.95f,-37),v(5.3,-12.8f,-25),v(6,-11.9f,-24),v(2.1,-9.35f,-37),NICKEL);
    rails.quad(v(5.3,-12.8f,-25),v(7.1,-15.2f,-12),v(7.7,-14.2f,-12),v(6,-11.9f,-24),NICKEL);
    rails.quad(v(7.1,-15.2f,-12),v(6.3,-12.9f,2),v(6.9,-11.9f,2),v(7.7,-14.2f,-12),NICKEL);
    Mesh dorsal=new Mesh();
    dorsal.quad(v(12,-1.77f,-17),v(29,-3.67f,-9),v(29,-3.85f,-5),v(12,-2.32f,-12),STRIPE);
    for (int side=-1;side<=1;side+=2) {
      appendMesh(part,rails,0,2.7f,0,side);
      appendMesh(part,dorsal,0,.65f,-.6f,side);
      appendMesh(part,prism(1.15,1.15,.57f,.57f,-3,6,GRAPHITE),side*10,-6.3,14,1);
    }
    return part;
  }

  Mesh positionLights() {
    Mesh part=new Mesh();
    appendMesh(part,prism(1,1.45f,.55f,.6f,-3,4,0xfffc8180),-61,2.8,19,1);
    appendMesh(part,prism(1,1.45f,.55f,.6f,-3,4,0xff8affd1),61,2.8,19,1);
    appendMesh(part,prism(1,1,.4f,.4f,-1,3,PAPER),0,-7,38,1);
    return part;
  }

  Mesh exhaust() {
    Mesh part=new Mesh();
    disc(part,0,4.4,3.1,0xff74aaff,true);
    disc(part,.18f,3.4,2.6,0xff83f2ff,true);
    disc(part,.34f,1.8,1.3,0xffefffff,true);
    return part;
  }

  void draw(PGraphics g,float clock,boolean thrust) {
    boolean detailed=enabled(MODELS);
    if (detailed && imported!=null) g.shape(imported);
    else {
      shaders.beginMaterial(g);
      g.shape(detailed ? frame : simplified);
      if (detailed) g.shape(markings);
      shaders.endWorld(g);
      if (detailed) {
        shaders.beginCanopy(g);
        g.shape(glass);
        shaders.endWorld(g);
      }
    }
    if (detailed && imported==null) g.shape(pilotLights);
    if (imported==null) for (int side=-1;side<=1;side+=2) {
      g.pushMatrix();
      g.translate((detailed ? nacelleX : 7)*side,detailed ? nacelleY : 2,detailed ? nozzleZ-1 : 28);
      float pulse=.94f+.055f*sin(clock*39+side*1.3f)+(thrust ? .22f : 0);
      g.scale(pulse,pulse,1);
      g.shape(flame);
      g.popMatrix();
    }
  }

  Mesh exportMesh() {
    Mesh m=new Mesh();
    appendMesh(m,frameSource,0,0,0,1);
    appendMesh(m,glassSource,0,0,0,1);
    appendMesh(m,markingsSource,0,0,0,1);
    return m;
  }
}
