// TEMA: 9. Cielos y cuerpos celestes dibujados por muestreo procedural, sin imágenes externas.
class SectorArt {
  final int[] accent={0xffa5c9ff,0xffffb489,0xff82efd9,0xffdfafff};
  final int[] zenith={0xff050817,0xff202742,0xff081224,0xff080e25};
  final int[] horizon={0xff202b59,0xffc87768,0xff315562,0xff523366};
  final int[] fog={0xff303567,0xffcb8a72,0xff3e6570,0xff775798};
  final float[] density={.00030f,.00052f,.00042f,.00039f};
  final PImage[] skies=new PImage[SECTORS.length], coronas=new PImage[SECTORS.length];
  final float[] discs={289,103,125,218};
  final float[] glowSizes={391,274,230,358};
  final int[] glowColors={0xff8fa5ff,0xffffab86,0xffa4ece8,0xffe5abfa};
  final PImage planet, moon, sun, auroraWorld;

  SectorArt() {
    for (int zone=0;zone<skies.length;zone++) {
      skies[zone]=bakeSky(zone);
      coronas[zone]=bakeCorona(glowColors[zone],discs[zone]/glowSizes[zone],zone==1 ? 124 : 71);
    }
    planet=bakeWorld(326,0xff1c214d,0xffa9bdf0,8);
    moon=bakeWorld(174,0xff193945,0xffb6e0df,73);
    sun=bakeSun();
    auroraWorld=bakeWorld(233,0xff311c57,0xffe9b7f4,42);
  }

  PImage bakeSky(int zone) {
    PImage img=createImage(776,468,RGB);
    img.loadPixels();
    int[] ridgeA=new int[img.width],ridgeB=new int[img.width],ridgeC=new int[img.width];
    for (int x=0;x<img.width;x++) {
      float u=x/(float)img.width;
      ridgeA[x]=round(img.height*(.70f-.13f*noise(u*7+13,zone*8+41)));
      ridgeB[x]=round(img.height*(.84f-.19f*noise(u*13+4,zone*8+60)));
      int block=x/11;
      ridgeC[x]=round(img.height*(.94f-.20f*noise(block*.38f+90,20)-.032f*(block%4)));
    }
    for (int y=0;y<img.height;y++) {
      float v=y/(float)img.height;
      for (int x=0;x<img.width;x++) {
        float u=x/(float)img.width;
        float grain=noise(x*.15f+21,y*.14f+84);
        float cloud=noise(5*u+zone*29,6.5f*v+121);
        float fold=noise(12*u+cloud*1.8f,9.8f*v+zone*18);
        int col;
        if (zone==0) {
          float band=sq(max(0,1-2.6f*abs(v-.73f+.35f*u+.075f*sin(TWO_PI*u))));
          float rift=band*constrain((cloud+fold*.63f-.57f)*1.67f,0,1);
          float blue=constrain((1-u)*.31f+rift*.45f+grain*.04f,0,1);
          col=lerpColor(zenith[zone],horizon[zone],blue);
          col=lerpColor(col,lerpColor(0xff345487,0xff9253a6,constrain(u*.47f+fold*.60f,0,1)),rift*.71f);
          float green=max(0,1-4*dist(u,v,.35f,.41f))*fold*.42f;
          col=lerpColor(col,0xff4eb4c2,green);
        } else if (zone==AURORA_SECTOR) {
          float ribbon=v-.40f-.18f*sin(u*5.9f)-.065f*sin(u*12.4f+1.3f);
          float crest=exp(-32*sqr(ribbon+.052f*fold));
          float edge=exp(-870*sqr(ribbon-.038f));
          col=lerpColor(zenith[zone],horizon[zone],.25f+crest*.57f);
          col=lerpColor(col,0xffe077bd,crest*cloud*.56f);
          col=lerpColor(col,0xff78d4dc,edge*(.18f+.41f*fold));
        } else {
          float light=max(0,1-1.8f*dist(u,v,zone==1 ? .74f : .64f,.70f));
          float haze=constrain(pow(v,1.26f)*.60f+light*.32f+cloud*.10f,0,1);
          col=lerpColor(zenith[zone],horizon[zone],haze);
          float sheet=max(0,(fold+.24f*cloud-.62f))*sin(PI*v)*.35f;
          col=lerpColor(col,zone==1 ? 0xffffa888 : 0xff6ebabe,sheet);
          if (y>ridgeA[x]) col=lerpColor(col,zone==1 ? 0xff704259 : 0xff1d4351,.52f);
          if (zone==1 && y>ridgeB[x]) col=lerpColor(col,0xff402b40,.67f);
          if (zone==2 && y>ridgeC[x]) {
            col=lerpColor(col,0xff111e35,.85f);
            if (x%11==4 && (y-ridgeC[x])%8==2 && (x/11+y/8)%3==0) col=0xff4a8c93;
          }
        }
        img.pixels[y*img.width+x]=lerpColor(col,0xffc2c7e6,grain*.022f);
      }
    }
    img.updatePixels();
    return img;
  }

  PImage bakeWorld(int size,int dark,int light,int seed) {
    PImage img=createImage(size,size,ARGB);
    img.loadPixels();
    boolean gasGiant=seed==8;
    final float[] craterX={.31f,.51f,.22f,.65f,-.10f};
    final float[] craterY={-.30f,.13f,.37f,-.41f,-.64f};
    final float[] craterR={.14f,.16f,.11f,.12f,.10f};
    for (int y=0;y<size;y++) for (int x=0;x<size;x++) {
      float nx=(2*(x+.5f)/size)-1, ny=(2*(y+.5f)/size)-1;
      float r2=nx*nx+ny*ny;
      if (r2>=1) continue;
      float nz=sqrt(1-r2);
      float az=atan2(nx,nz)/PI, lat=asin(ny)/PI;
      float cloud=noise(az*5+seed,lat*21+46,nz*5);
      float gust=noise(az*17+seed,lat*42+39,nz*14);
      float tide=sin(lat*104+cloud*8+az*2.8f);
      float terrain=.31f+cloud*.46f+gust*.13f;
      if (gasGiant) terrain+=tide*.14f;
      else {
        terrain+=noise(az*39+seed,lat*33+11)*.23f;
        for (int j=0;j<craterR.length;j++) {
          float dist=dist(nx,ny,craterX[j],craterY[j])/craterR[j];
          if (dist<1) terrain-=.21f*(1-dist*dist);
          if (dist<1.18f) terrain+=.16f*max(0,1-5.55f*abs(dist-1));
        }
      }
      terrain=constrain(terrain,0,1);
      float sun=constrain((.66f*nx-.52f*ny+.38f*nz+.06f)*1.5f,0,1);
      float rim=pow(1-nz,4)*sun;
      int col=lerpColor(dark,light,.06f+terrain*sun*.74f+rim*.13f);
      col=lerpColor(col,0xffd9eeff, rim*.58f);
      int a=round(255*constrain((1-sqrt(r2))*size*.5f,0,1));
      img.pixels[y*size+x]=(col&0xffffff)|(a<<24);
    }
    img.updatePixels();
    return img;
  }

  PImage bakeCorona(int ink,float edge,float strength) {
    int size=172;
    PImage img=createImage(size,size,ARGB);
    img.loadPixels();
    for (int y=0;y<size;y++) for (int x=0;x<size;x++) {
      float radius=dist(x+.5f,y+.5f,size*.5f,size*.5f)*2/size;
      float spread=constrain((radius-edge)/(1-edge),0,1);
      float halo=sq(1-spread)*exp(-2.4f*spread);
      int alpha=round(halo*strength);
      img.pixels[y*size+x]=(ink&0xffffff)|(alpha<<24);
    }
    img.updatePixels();
    return img;
  }

  PImage bakeSun() {
    int size=132;
    PImage img=createImage(size,size,ARGB);
    img.loadPixels();
    for (int y=0;y<size;y++) for (int x=0;x<size;x++) {
      float radius=dist(x+.5f,y+.5f,size*.5f,size*.5f)*2/size;
      float light=constrain(.94f-.74f*pow(radius,3)+.10f*noise(x*.14f+29,y*.14f),0,1);
      int paint=lerpColor(0xffffa46e,0xffffe5bd,light);
      int alpha=round(255*constrain((1-radius)*size*.5f,0,1));
      img.pixels[y*size+x]=(paint&0xffffff)|(alpha<<24);
    }
    img.updatePixels();
    return img;
  }

  void backdrop(PGraphics g,int zone,float alpha,float drift) {
    g.tint(255,alpha);
    g.image(skies[zone],-21+drift,-11,W+42,H+22);
    g.noTint();
  }

  void luminaries(PGraphics g,int zone,float alpha,float clock,float driftX,float driftY) {
    if (alpha<=0) return;
    float x=W*(zone==1 ? .74f : .787f)+driftX-9*sin(clock*.12f);
    float y=H*(zone==1 ? .51f : zone==2 ? .24f : .358f)+driftY;
    float disk=discs[zone], glow=glowSizes[zone];
    g.tint(255,alpha);
    g.image(coronas[zone],x-glow*.5f,y-glow*.5f,glow,glow);
    g.noTint();
    if (zone==0) ringsAround(g,x,y,alpha,false);
    g.tint(255,alpha);
    PImage world=zone==0 ? planet : zone==1 ? sun : zone==AURORA_SECTOR ? auroraWorld : moon;
    g.image(world,x-disk*.5f,y-disk*.5f,disk,disk);
    g.noTint();
    if (zone==0) ringsAround(g,x,y,alpha,true);
    g.noStroke();
  }

  void ringsAround(PGraphics g,float x,float y,float alpha,boolean front) {
    g.pushMatrix();
    g.translate(x,y);
    g.rotate(-.27f);
    g.noFill();
    for (int i=0;i<6;i++) {
      float width=391+i*13, height=101+i*3.5f;
      g.stroke(i%2==0 ? 0xff98c9fa : 0xff8894d2,alpha*(front ? .29f : .20f)*(1-i*.065f));
      g.strokeWeight(i==2 ? 3 : 1.4f);
      g.arc(0,0,width,height,front ? 0 : PI,front ? PI : TWO_PI);
    }
    g.popMatrix();
  }

  // TEMA: 2. Luces de navegación proyectadas sobre el mismo riel que la aeronave.
  void drawFlightLights(PGraphics g,float view) {
    int index=max(13,floor(view/280));
    int limit=min(index+22,157);
    if (index>=limit) return;
    g.strokeWeight(2.3f);
    g.beginShape(LINES);
    for (int i=index;i<limit;i++) {
      float d=i*280;
      if (d<5500) continue;
      boolean base=d>=BORDERS[2], aurora=d>=BORDERS[AURORA_SECTOR];
      int ink=aurora ? 0xffdfa3ff : base ? 0xff62eed0 : 0xffffb483;
      int pulse=(int)(125+100*(.5f+.5f*sin(time*8-i*.71f)));
      g.stroke(ink,pulse);
      for (int side=-1;side<=1;side+=2) {
        float lane=(aurora ? 333 : base ? 273 : 332)*side;
        lightPoint(g,lane,195,d);
        lightPoint(g,lane,195,d+(base ? 86 : 42));
        if (i%4==0) {
          lightPoint(g,lane,195,d);
          lightPoint(g,lane+side*17,151,d);
        }
      }
      if (base && i%5==0) {
        g.stroke(0xffbdecf4,141);
        lightPoint(g,-112,196,d);
        lightPoint(g,112,196,d);
      }
    }
    g.endShape();
    g.noStroke();
  }

  void lightPoint(PGraphics g,float x,float y,float d) {
    g.vertex(level.curveX(d)+x,level.curveY(d)+y,-d);
  }
}
