// TEMA: 4. Cinco siluetas procedurales con casco, cabina, alas y armamento modular.
Mesh raiderMesh(int role,int signal) {
  float[] widths={20,15,22,24,25};
  float[] lengths={56,46,70,47,51};
  float[] spans={52,74,48,66,62};
  int[] alloy={0xffa97867,0xff586b9a,0xffa94e54,0xff4d8c82,0xff79619f};
  float half=widths[role], nose=lengths[role], span=spans[role];
  int armor=alloy[role];
  Mesh hull=prism(3,half,3,13,-nose,20,armor);
  appendMesh(hull,prism(half,half*.71f,13,8,20,45,armor),0,0,0,1);
  appendMesh(hull,prism(4,half*.56f,2,6,-nose*.58f,10,0xff21304a),0,-12,0,1);
  appendMesh(hull,prism(2,half*.36f,2,3,-nose*.48f,-5,signal),0,-15,0,1);

  for (int side=-1;side<=1;side+=2) {
    float sweep=role==1 ? -28 : role==2 ? 34 : role==3 ? -14 : 7;
    float tipY=role==1 ? -18 : role==3 ? -10 : 1;
    Mesh wing=new Mesh();
    float[] root=v(half*.61f,0,-22), knuckle=v(span*.68f,-7,sweep-15);
    float[] tip=v(span,tipY,sweep), rear=v(half*.70f,3,42), keel=v(span*.60f,7,sweep+9);
    wing.triangle(root,knuckle,tip,lerpColor(armor,signal,.30f));
    wing.triangle(root,tip,rear,armor);
    wing.triangle(root,keel,knuckle,lerpColor(armor,DARK,.28f));
    wing.triangle(knuckle,keel,tip,lerpColor(armor,signal,.38f));
    wing.triangle(tip,keel,rear,lerpColor(armor,DARK,.25f));
    wing.triangle(rear,keel,root,lerpColor(armor,DARK,.36f));
    appendMesh(hull,wing,0,0,0,side);
    float pod=role==4 ? span*.69f : span*.44f;
    float gun=role==2 ? 60 : role==4 ? 43 : 25;
    appendMesh(hull,prism(4,9,4,7,-gun,27,lerpColor(armor,0xffbbbed0,.34f)),pod*side,4,0,1);
    appendMesh(hull,prism(4,5,3,4,-10,1,signal),pod*side,3,-gun+1,1);
    if (role==3 || role==4) {
      Mesh fin=new Mesh();
      float[] a=v(6,0,-9), b=v(12,-29,15), c=v(5,0,24), d=v(0,-4,12);
      fin.triangle(a,b,c,armor);
      fin.triangle(a,d,b,signal);
      fin.triangle(b,d,c,lerpColor(armor,signal,.24f));
      fin.triangle(c,d,a,armor);
      appendMesh(hull,fin,side*pod,-5,17,side);
    }
  }
  return hull;
}

// Las geometrías quedan retenidas en memoria. Bandas, cráteres y vetas salen de una semilla fija.
Mesh asteroidMesh(int variant) {
  int family=variant%3, form=variant/3;
  int[] shadow={0xff28364e,0xff564241,0xff2b3b48};
  int[] ridge={0xff687a98,0xffb28668,0xff426a78};
  int[] mineral={0xffadc5ef,0xfff5ba79,0xff7fd8da};
  java.util.Random rng=new java.util.Random(493+variant*97);
  int segments=10+form*2;
  float[][][] bands=new float[4][segments][];
  float[] height={-37,-14,13,34};
  float[] breadth={.64f,1,.91f,.56f};
  float stretchX=form==1 ? .78f : form==2 ? 1.16f : 1;
  float stretchY=form==1 ? 1.37f : form==2 ? .69f : .95f;
  float stretchZ=form==1 ? .77f : 1;
  for (int row=0;row<bands.length;row++) for (int i=0;i<segments;i++) {
    float angle=TWO_PI*(i+.26f*(row%2))/segments;
    float radius=(37+14*rng.nextFloat())*breadth[row]*(.89f+.16f*sin(angle*3+variant));
    bands[row][i]=v(stretchX*cos(angle)*radius,
      stretchY*(height[row]+(rng.nextFloat()-.5f)*11),stretchZ*sin(angle)*radius);
  }
  Mesh mesh=new Mesh();
  float[] crater=v(7,(-27-form*2)*stretchY,-7);
  float[] base=v(-9,44*stretchY,5);
  for (int i=0;i<segments;i++) {
    int j=(i+1)%segments;
    int pit=lerpColor(shadow[family],ridge[family],.09f+.32f*rng.nextFloat());
    mesh.triangle(crater,bands[0][i],bands[0][j],pit);
    mesh.triangle(base,bands[3][j],bands[3][i],pit);
    for (int row=0;row<bands.length-1;row++) {
      float[] a=bands[row][i], b=bands[row+1][i], c=bands[row+1][j], d=bands[row][j];
      float shade=.14f+.54f*rng.nextFloat();
      mesh.triangle(a,b,c,lerpColor(shadow[family],ridge[family],shade));
      mesh.triangle(a,c,d,lerpColor(shadow[family],ridge[family],shade*.79f));
      if (row==(variant+i/3)%3 && i%3!=0) {
        float[] start=mineralPoint(a,b,c,.68f,.16f);
        float[] end=mineralPoint(a,b,c,.07f,.10f);
        float[] edge=mineralPoint(a,b,c,.22f,.04f);
        mesh.triangle(start,end,edge,lerpColor(ridge[family],mineral[family],.56f));
      }
    }
  }
  return mesh;
}

float[] mineralPoint(float[] a,float[] b,float[] c,float u,float vWeight) {
  float w=1-u-vWeight;
  return v(1.025f*(a[0]*u+b[0]*vWeight+c[0]*w),1.025f*(a[1]*u+b[1]*vWeight+c[1]*w),
    1.025f*(a[2]*u+b[2]*vWeight+c[2]*w));
}
