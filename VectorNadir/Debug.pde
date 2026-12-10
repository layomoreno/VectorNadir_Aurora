class DebugPanel {
  final ControlP5 controls;
  final Toggle[] boxes=new Toggle[10];
  final Slider volume;
  final int X=W-319, Y=114;
  final String[] labels={
    "Partículas y parallax","Transformaciones animadas","Física Box2D","Mallas de las naves",
    "Splines Catmull–Rom y Bézier","Cámara dinámica","Niebla y postproceso","Iluminación Phong",
    "Texturas, bump y tela","Audio de Minim"
  };
  boolean visible;
  float fps;
  DebugPanel(PApplet parent) {
    controls=new ControlP5(parent);
    controls.setAutoDraw(false);
    parent.unregisterMethod("keyEvent",controls.getWindow());
    controls.setColorForeground(0xff3b6d8a);
    controls.setColorBackground(0xff243950);
    controls.setColorActive(ICE);
    controls.setColorCaptionLabel(PAPER);
    for (int i=0;i<boxes.length;i++) {
      boxes[i]=controls.addToggle("nadirToggle"+i)
        .setPosition(X+226,Y+60+i*25).setSize(48,14).setMode(ControlP5.SWITCH).setValue(true);
      boxes[i].getCaptionLabel().setVisible(false);
    }
    volume=controls.addSlider("nadirVolume")
      .setPosition(X+20,Y+337).setSize(254,16).setRange(0,1).setValue(.49f);
    volume.getCaptionLabel().setVisible(false);
    Button export=controls.addButton("nadirExport")
      .setPosition(X+20,Y+368).setSize(254,25).setLabel("EXPORTAR LAS TRES MALLAS OBJ");
    export.addListener(new ControlListener() {
      public void controlEvent(ControlEvent event) {
        exportObj("nadir-nave",player.exportMesh());
        exportObj("nadir-interceptor",level.fighterSource);
        exportObj("nadir-nexo",boss.exportMesh());
        announce("MALLAS GUARDADAS EN EXPORTS/");
        exportedAt=animation;
      }
    });
    String[] checkpoints={"ÓRBITA","CAÑÓN","BASE","AURORA","NEXO"};
    for (int i=0;i<checkpoints.length;i++) {
      final int section=i;
      controls.addButton("nadirPractice"+i).setPosition(X+20+i*51,Y+419)
        .setSize(48,23).setLabel(checkpoints[i]).addListener(new ControlListener() {
          public void controlEvent(ControlEvent event) {
            practiceAt(section);
            toggle();
          }
        });
    }
    controls.hide();
  }
  float exportedAt=-20;

  boolean contains(int x,int y) { return hud.boxHit(x,y,X,Y,294,519); }

  void toggle() {
    visible=!visible;
    if (visible) controls.show();
    else controls.hide();
  }

  void draw() {
    fps=fps==0 ? frameRate : lerp(fps,frameRate,.07f);
    if (!visible) return;
    for (int i=0;i<topics.length;i++) {
      boolean next=boxes[i].getState();
      if (i==PHYSICS && topics[i] && !next) debris.reset();
      topics[i]=next;
    }
    synth.gain=volume.getValue();
    pushStyle();
    hud.panel(X,Y,294,519,0xf20a1424);
    hud.label("DEPURACIÓN  /  TEMAS DEL CURSO",X+20,Y+24,ICE);
    for (int i=0;i<labels.length;i++) hud.label(labels[i],X+20,Y+66+i*25,PAPER);
    hud.label("VOLUMEN",X+20,Y+321,DIM);
    hud.label("FPS "+nf(fps,2,1)+"  /  FX "+particles.count()+"  /  BDY "+debris.count(),X+20,Y+461,GOLD);
    String line=animation-exportedAt<3 ? "OBJ GUARDADOS EN EXPORTS/" : "PROYECTILES "+weapons.activeCount()+"  /  RIEL "+round(rail);
    hud.label(line,X+20,Y+486,DIM);
    popStyle();
    controls.draw();
  }
}
