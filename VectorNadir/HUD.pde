class GameHUD {
  final PFont mainFont=new PFont(new java.awt.Font(java.awt.Font.SANS_SERIF,java.awt.Font.BOLD,66),true);
  final PFont textFont=createFont("SansSerif",20,true);
  final PFont monoFont=createFont("Monospaced",14,true);
  final int PANEL=0xcf081322;
  final int RULE=0x6670a3be;
  final int CARD_X=56, CARD_Y=420, CARD_W=91, CARD_GAP=7, CARD_H=62;
  final int MENU_BUTTON_Y=556, MENU_BUTTON_H=50;
  final int OPS_X=300, OPS_Y=419, OPS_W=160, OPS_GAP=20, OPS_H=30;
  final int PAUSE_X=W/2-53, PAUSE_Y=H-33, PAUSE_W=106, PAUSE_H=20;
  final int GUIDE_X=550, GUIDE_W=159, GUIDE_BACK_X=84, GUIDE_BACK_Y=613;
  final String[] results={"SEÑAL PERDIDA","CORREDOR LIBERADO"};

  void draw() {
    pushStyle();
    textAlign(LEFT,CENTER);
    if (state==MENU) menu();
    else if (state==CREDITS) credits();
    else if (state==HANGAR) hangar();
    else if (state==GUIDE) guide.draw();
    else {
      flight();
      if (state==PAUSE) pause();
      if (state==LOST || state==WON) outcome();
    }
    popStyle();
  }

  void font(PFont face,float size) { textFont(face); textSize(size); }
  void label(String line,float x,float y,int paint) {
    font(monoFont,13);
    fill(paint);
    text(line,x,y);
  }
  void panel(float x,float y,float w,float h,int background) {
    noStroke();
    fill(background);
    rect(x,y,w,h);
    stroke(RULE);
    strokeWeight(1);
    line(x,y,x+w,y);
    line(x,y,x,y+h);
    noStroke();
  }

  void border(int shade) {
    stroke(shade);
    strokeWeight(1);
    for (int i=0;i<4;i++) {
      pushMatrix();
      translate((i%2==0 ? 18 : W-18),(i<2 ? 18 : H-18));
      scale(i%2==0 ? 1 : -1,i<2 ? 1 : -1);
      line(0,0,26,0);
      line(0,0,0,26);
      popMatrix();
    }
    noStroke();
  }

  void menu() {
    Difficulty choice=menuDifficulty();
    noStroke();
    for (int x=0;x<790;x+=7) {
      fill(4,10,24,230*pow(1-x/790f,1.4f));
      rect(x,0,7,H);
    }
    border(0x885aadc0);
    noStroke();
    fill(choice.accent);
    rect(57,85,38,2);
    label("EDICIÓN AURORA 1.2.1",108,86,choice.accent);
    font(mainFont,96);
    fill(PAPER);
    text("VECTOR",49,161);
    fill(ICE);
    text("NADIR",49,250);
    font(textFont,18);
    fill(0xffbfd0e6);
    text("Cruza cuatro sectores y neutraliza el Nexo de Asedio.",56,332);

    label("ELIGE DIFICULTAD",56,383,PAPER);
    label("1–5 / ← →",432,383,DIM);
    for (int i=0;i<difficulties.length;i++) difficultyCard(i);
    font(textFont,16);
    fill(choice.accent);
    text(choice.description,56,510);

    button(56,MENU_BUTTON_Y,192,MENU_BUTTON_H,"DESPEGAR   ↵",choice.accent,true);
    button(260,MENU_BUTTON_Y,123,MENU_BUTTON_H,"HANGAR   H",choice.accent,false);
    button(395,MENU_BUTTON_Y,143,MENU_BUTTON_H,"CRÉDITOS   K",choice.accent,false);
    button(GUIDE_X,MENU_BUTTON_Y,GUIDE_W,MENU_BUTTON_H,"CÓMO JUGAR   G",choice.accent,false);
    label("RÉCORD "+choice.name+"  /  "+nf(records[selectedDifficulty],7),56,638,DIM);
  }

  void difficultyCard(int i) {
    float x=CARD_X+i*(CARD_W+CARD_GAP);
    Difficulty item=difficulties[i];
    boolean selected=i==selectedDifficulty;
    boolean hover=boxHit(mouseX,mouseY,(int)x,CARD_Y,CARD_W,CARD_H);
    panel(x,CARD_Y,CARD_W,CARD_H,selected ? 0xf01c344a : hover ? 0xea15293d : 0xd80b1629);
    if (selected) {
      noStroke();
      fill(item.accent);
      rect(x,CARD_Y,CARD_W,3);
    }
    label(item.name,x+9,CARD_Y+34,selected ? item.accent : PAPER);
    noStroke();
    for (int rank=0;rank<5;rank++) {
      fill(rank<=i ? item.accent : 0xff25374e);
      rect(x+9+rank*10,CARD_Y+48,6,3);
    }
  }

  boolean chooseDifficulty(int x,int y) {
    for (int i=0;i<difficulties.length;i++) {
      if (boxHit(x,y,CARD_X+i*(CARD_W+CARD_GAP),CARD_Y,CARD_W,CARD_H)) {
        selectedDifficulty=i;
        return true;
      }
    }
    return false;
  }

  boolean startButton(int x,int y) { return boxHit(x,y,56,MENU_BUTTON_Y,192,MENU_BUTTON_H); }
  boolean hangarButton(int x,int y) { return boxHit(x,y,260,MENU_BUTTON_Y,123,MENU_BUTTON_H); }
  boolean creditButton(int x,int y) { return boxHit(x,y,395,MENU_BUTTON_Y,143,MENU_BUTTON_H); }
  boolean menuGuideButton(int x,int y) { return boxHit(x,y,GUIDE_X,MENU_BUTTON_Y,GUIDE_W,MENU_BUTTON_H); }
  boolean pauseGuideButton(int x,int y) { return boxHit(x,y,W/2-86,462,172,31); }
  boolean guideBack(int x,int y) { return boxHit(x,y,GUIDE_BACK_X,GUIDE_BACK_Y,165,37); }
  boolean hangarBack(int x,int y) { return boxHit(x,y,56,570,185,46); }
  boolean creditsBack(int x,int y) { return boxHit(x,y,W/2-86,448,172,46); }
  boolean pauseButton(int x,int y) { return boxHit(x,y,PAUSE_X,PAUSE_Y,PAUSE_W,PAUSE_H); }

  int overlayAction(int x,int y) {
    for (int i=0;i<3;i++)
      if (boxHit(x,y,OPS_X+i*(OPS_W+OPS_GAP),OPS_Y,OPS_W,OPS_H)) return i;
    return -1;
  }

  void overlayButtons(String first,String second,int primary) {
    button(OPS_X,OPS_Y,OPS_W,OPS_H,first,primary,true);
    button(OPS_X+(OPS_W+OPS_GAP),OPS_Y,OPS_W,OPS_H,second,primary,false);
    button(OPS_X+2*(OPS_W+OPS_GAP),OPS_Y,OPS_W,OPS_H,"MENÚ   M",primary,false);
  }
  boolean boxHit(int x,int y,int x0,int y0,int w,int h) {
    return x>=x0 && x<=x0+w && y>=y0 && y<=y0+h;
  }

  void button(int x,int y,int w,int h,String title,int accent,boolean primary) {
    boolean hover=boxHit(mouseX,mouseY,x,y,w,h);
    panel(x,y,w,h,primary ? (hover ? PAPER : accent) : (hover ? 0xff1c3550 : PANEL));
    label(title,x+16,y+h*.50f,primary ? DARK : PAPER);
  }

  void flight() {
    if (state==PLAY && boosting && enabled(PARTICLES)) speedLines();
    border(RULE);
    panel(34,33,225,106,PANEL);
    label("INTEGRIDAD",49,51,DIM);
    label(nf(player.hp,3)+"%",204,51,PAPER);
    bar(49,69,194,8,player.hp*.01f,player.hp<29 ? HOT : ICE);
    label("PULSOS  "+player.bombs,49,94,GOLD);
    label(player.twin>0 ? "DOBLE "+ceil(player.twin)+"s" : "CAÑÓN SIMPLE",142,94,player.twin>0 ? ICE : DIM);
    label("MISILES [Q]",49,119,MINT);
    for (int i=0;i<weapons.MAX_MISSILES;i++)
      bar(153+i*22,115,16,6,i<weapons.missileAmmo ? 1 : i==weapons.missileAmmo ? weapons.reload/difficulty().reload : 0,MINT);

    panel(W-259,33,225,79,PANEL);
    label("PUNTAJE  /  "+difficulty().name,W-245,53,difficulty().accent);
    font(mainFont,25);
    fill(PAPER);
    text(nf(score,7),W-245,78);
    label("RÉCORD "+nf(practice ? runRecord() : max(score,runRecord()),7),W-245,101,DIM);

    if (state==PLAY || state==PAUSE) {
      if (rig.mode==1 && enabled(CAMERAS)) cockpitFrame();
      if (state==PLAY) {
        target(shaders.aimX,shaders.aimY);
        battleMarkers();
      }
    }

    if (combo>1 && chain>0) {
      panel(W-199,125,165,42,PANEL);
      label(combo+" BAJAS   ×"+(1+(combo-1)/4),W-184,140,GOLD);
      bar(W-184,153,135,3,chain*.25f,GOLD);
    }

    int sectorPaint=level.sectorAccent();
    float timeInSector=time-level.sectorEntered;
    boolean introducing=state==PLAY && !boss.active && timeInSector<2.25f;
    if (introducing) sectorEntry(timeInSector,sectorPaint);
    else centerLabel((practice ? "PRÁCTICA  /  " : "")+SECTORS[level.sector],W*.5f,47,sectorPaint);
    for (int i=0;i<SECTORS.length;i++) {
      float fraction=(rail-BORDERS[i])/(BORDERS[i+1]-BORDERS[i]);
      bar(W*.5f-151+i*77,67,72,4,constrain(fraction,0,1),level.art.accent[i]);
    }
    if (boss.active) {
      panel(W*.5f-178,84,356,46,PANEL);
      centerLabel("NEXO DE ASEDIO   /   FASE "+boss.phase+" DE 3",W*.5f,99,GOLD);
      bar(W*.5f-158,114,316,6,boss.hp/(float)boss.maxHp,HOT);
    }
    if (state==PLAY && time<noticeUntil && (!introducing || !notice.equals(SECTORS[level.sector]))) {
      float alpha=constrain((noticeUntil-time)*2,0,1);
      int transparent=((int)(alpha*240)<<24)|(ICE&0xffffff);
      centerLabel(notice,W*.5f,boss.active ? 151 : introducing ? 151 : 101,transparent);
    }
    panel(34,H-65,242,34,PANEL);
    label(boosting ? "IMPULSO" : "CRUCERO",49,H-48,boosting ? GOLD : DIM);
    label(nf(round(speed),3)+" u/s",159,H-48,PAPER);
    panel(W-288,H-65,254,34,PANEL);
    label(player.rollCooldown==0 ? "GIRO LISTO  [SHIFT]" : "RECARGANDO GIRO",W-273,H-48,player.rollCooldown==0 ? ICE : DIM);
    bar(W-273,H-37,224,2,1-player.rollCooldown/1.32f,ICE);
    RingTrial rings=level.rings;
    if (state==PLAY && rings.next<rings.gates.length) {
      panel(34,H-101,242,28,PANEL);
      label("AROS DEL SECTOR",49,H-87,DIM);
      for (int i=0;i<rings.gates.length;i++) {
        fill(rings.gates[i].collected ? MINT : i==rings.next ? PAPER : 0xff3b6270);
        circle(190+i*21,H-87,7);
      }
    }
    if (time<14 && state==PLAY) {
      centerLabel("WASD MOVER   ·   ESPACIO DISPARAR   ·   B PULSO   ·   X IMPULSO",
        W*.5f,H-91,PAPER);
      centerLabel("MANTÉN Q PARA FIJAR Y SUÉLTALA PARA LANZAR",W*.5f,H-77,MINT);
    }
    centerLabel("C  CÁMARA     TAB  DEPURACIÓN",W*.5f,H-49,DIM);
    if (state==PLAY) button(PAUSE_X,PAUSE_Y,PAUSE_W,PAUSE_H,"PAUSA  P",ICE,false);
  }

  void sectorEntry(float elapsed,int accent) {
    float alpha=min(constrain(elapsed*5,0,1),constrain((2.25f-elapsed)*3,0,1));
    float y=107+14*(1-alpha), cx=W*.5f;
    noStroke();
    fill(8,17,35,200*alpha);
    rect(cx-195,y-22,390,44,4);
    fill(accent,246*alpha);
    rect(cx-195,y-22,3,44);
    textAlign(CENTER,CENTER);
    font(mainFont,24);
    fill(accent,255*alpha);
    text(SECTORS[level.sector],cx,y-1);
    textAlign(LEFT,CENTER);
  }

  void speedLines() {
    strokeWeight(1.2f);
    for (int i=0;i<22;i++) {
      float angle=TWO_PI*i/22+.13f*sin(i*3);
      float t=(time*1.35f+i*.137f)%1;
      float r=.62f+t*.61f;
      float dx=cos(angle)*W*.56f, dy=sin(angle)*H*.58f;
      stroke(ICE,91*sin(t*PI));
      line(W*.5f+dx*r,H*.5f+dy*r,W*.5f+dx*(r+.085f),H*.5f+dy*(r+.085f));
    }
    noStroke();
  }

  void battleMarkers() {
    if (boss.charging) {
      PVector warning=shaders.warningMarker;
      float f=1-constrain(boss.clock/difficulty().warning(),0,1);
      float d=68+57*(1-f);
      noFill();
      stroke(HOT,148);
      strokeWeight(2);
      circle(warning.x,warning.y,d);
      arc(warning.x,warning.y,d+8,d+8,-HALF_PI,-HALF_PI+TWO_PI*f);
      noStroke();
      centerLabel("ATAQUE INMINENTE",warning.x,warning.y-d*.5f-14,HOT);
    }
    if (!weapons.acquiring) return;
    if (!weapons.hasLockTarget()) {
      centerLabel("BUSCANDO BLANCO",shaders.aimX,shaders.aimY+31,MINT);
      return;
    }
    PVector mark=shaders.lockMarker;
    float charged=weapons.lockProgress, radius=36-10*charged;
    pushMatrix();
    translate(mark.x,mark.y);
    rotate(QUARTER_PI);
    noFill();
    stroke(MINT,170+85*charged);
    strokeWeight(1.8f);
    rect(-radius,-radius,2*radius,2*radius,5);
    popMatrix();
    arc(mark.x,mark.y,121,121,-HALF_PI,-HALF_PI+TWO_PI*charged);
    noStroke();
    centerLabel(charged>=1 ? "SUELTA Q" : "FIJANDO",mark.x,mark.y+72,MINT);
  }

  void target(float x,float y) {
    noFill();
    stroke(0xbc7bd9ee);
    strokeWeight(1.35f);
    circle(x,y,29);
    line(x-23,y,x-11,y);
    line(x+11,y,x+23,y);
    line(x,y-19,x,y-11);
    line(x,y+11,x,y+19);
    noStroke();
    fill(ICE);
    circle(x,y,3);
  }
  // TEMA: 2 y 6. Geometría 2D acoplada al encuadre de la vista de cabina.
  void cockpitFrame() {
    fill(7,17,30,202);
    noStroke();
    quad(0,150,95,296,225,H,0,H);
    quad(W,150,W-95,296,W-225,H,W,H);
    stroke(ICE,87);
    strokeWeight(2);
    line(0,150,95,296); line(95,296,225,H);
    line(W,150,W-95,296); line(W-95,296,W-225,H);
    noStroke();
  }
  void bar(float x,float y,float w,float h,float value,int paint) {
    noStroke();
    fill(0xff22364d);
    rect(x,y,w,h);
    fill(paint);
    rect(x,y,w*constrain(value,0,1),h);
  }
  void centerLabel(String value,float x,float y,int paint) {
    textAlign(CENTER,CENTER);
    label(value,x,y,paint);
    textAlign(LEFT,CENTER);
  }
  void overlay() {
    noStroke();
    fill(3,8,18,188*constrain((animation-entered)*6+.18f,0,1));
    rect(0,0,W,H);
    panel(278,219,564,245,0xe0091728);
  }
  void heading(String t,int paint) {
    textAlign(CENTER,CENTER);
    font(mainFont,43);
    fill(paint);
    text(t,W*.5f,284);
    textAlign(LEFT,CENTER);
  }
  void pause() {
    overlay();
    heading("MISIÓN EN PAUSA",ICE);
    centerLabel(difficulty().name+"   /   "+SECTORS[level.sector],W*.5f,347,PAPER);
    centerLabel("TAB   PANEL DE DEPURACIÓN",W*.5f,382,DIM);
    overlayButtons("CONTINUAR  P","REINICIAR  R",ICE);
    button(W/2-86,462,172,31,"CÓMO JUGAR   G",ICE,false);
  }
  void outcome() {
    overlay();
    heading(results[state==WON ? 1 : 0],state==WON ? ICE : HOT);
    if (state==LOST && !failureReason.isEmpty()) centerLabel(failureReason,W*.5f,311,HOT);
    centerLabel("PUNTAJE "+nf(score,7)+"   /   BAJAS "+nf(kills,3)+"   /   RÉCORD "+nf(runRecord(),7),W*.5f,335,PAPER);
    int accuracy=weapons.shotsFired==0 ? 0 : round(100f*weapons.laserHits/weapons.shotsFired);
    centerLabel("PRECISIÓN "+accuracy+"%  /  COMBO MÁX. "+bestCombo+"  /  AROS "+level.rings.total,W*.5f,362,MINT);
    centerLabel(difficulty().name+"  /  MISILES "+weapons.missilesFired+"  /  DEVUELTOS "+weapons.reflected,W*.5f,385,DIM);
    centerLabel("BAJAS POR REACCIÓN EN CADENA "+reactors.collateral,W*.5f,405,GOLD);
    overlayButtons("NUEVA MISIÓN","CRÉDITOS  K",state==WON ? ICE : HOT);
  }
  void hangar() {
    noStroke();
    for (int x=0;x<501;x+=6) {
      fill(3,9,21,227*pow(1-x/501f,1.5f));
      rect(x,0,6,H);
    }
    border(0x885aadc0);
    label("HANGAR  /  NAVE DE RECONOCIMIENTO",56,94,ICE);
    font(mainFont,62);
    fill(PAPER);
    text("PEREGRINO",48,161);
    stroke(RULE);
    strokeWeight(1);
    line(56,216,305,216);
    noStroke();
    label("FUSELAJE",57,258,DIM);
    font(textFont,17);
    fill(PAPER);
    text("Aleación con alas en flecha",57,279);
    label("CABINA",57,324,DIM);
    font(textFont,17);
    fill(PAPER);
    text("Visor panorámico con reflejos",57,345);
    label("PROPULSIÓN",57,390,DIM);
    font(textFont,17);
    fill(PAPER);
    text("Dos motores con toberas independientes",57,411);
    label("← / →   GIRAR LA NAVE",56,510,ICE);
    button(56,570,185,46,"VOLVER   ESC",ICE,false);
  }

  void credits() {
    noStroke();
    fill(3,8,18,218);
    rect(0,0,W,H);
    panel(231,145,658,389,PANEL);
    heading("VECTOR NADIR",ICE);
    centerLabel("LAYO ANDRÉS MORENO CORTÉS",W*.5f,202,PAPER);
    centerLabel("VISUAL COMPUTING  ·  UNIVERSIDAD NACIONAL DE COLOMBIA",W*.5f,230,DIM);
    centerLabel("PROCESSING 4   /   P3D   /   GLSL",W*.5f,352,ICE);
    centerLabel("MINIM   /   CONTROLP5   /   BOX2D FOR PROCESSING",W*.5f,380,DIM);
    button(W/2-86,448,172,46,"VOLVER   ESC",ICE,false);
  }
}
