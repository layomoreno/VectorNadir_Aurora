class FlightGuide {
  final String[][] flight={
    {"WASD / FLECHAS","Mover la nave en el plano de vuelo"},
    {"ESPACIO","Disparar el cañón láser"},
    {"Q","Mantener para fijar y soltar para lanzar"},
    {"SHIFT","Girar y devolver disparos cercanos"},
    {"X","Mantener para acelerar"},
    {"B","Activar una bomba de pulso"},
    {"C","Cambiar entre las tres cámaras"}
  };
  final String[][] menus={
    {"P / ESC","Pausar o continuar"},
    {"G","Abrir o cerrar esta guía"},
    {"TAB","Abrir el panel y practicar una zona"},
    {"1–5 / ← →","Elegir dificultad en el menú"},
    {"H / K","Abrir el hangar o los créditos"},
    {"R / M","Reiniciar la misión o volver al menú"},
    {"ENTER","Despegar o volver a jugar"}
  };

  void draw() {
    noStroke();
    fill(5,11,26,226);
    rect(0,0,W,H);
    hud.border(0x885aadc0);
    hud.label("GUÍA DE VUELO",84,47,ICE);
    hud.font(hud.mainFont,45);
    fill(PAPER);
    text("Cómo jugar",81,91);
    hud.font(hud.textFont,19);
    fill(DIM);
    text("El Peregrino avanza solo. Atraviesa cuatro sectores y derrota al Nexo de Asedio.",84,135);
    column("VUELO Y COMBATE",flight,84,172,ICE);
    column("MENÚS Y PRÁCTICA",menus,574,172,MINT);

    hud.panel(84,463,950,116,0xee172131);
    hud.label("OBSTÁCULOS Y RECURSOS",101,485,GOLD);
    hud.font(hud.textFont,17);
    fill(PAPER);
    text("Esquiva o destruye los asteroides marcados. Un choque destruye el Peregrino.",101,518);
    text("Apártate de los cazas. Cruza aros verdes para recuperar misiles y reparar el casco al completar la serie.",101,549);
    hud.button(hud.GUIDE_BACK_X,hud.GUIDE_BACK_Y,165,37,"VOLVER   ESC",ICE,true);
  }

  void column(String title,String[][] rows,int x,int y,int tint) {
    hud.panel(x,y,460,267,0xde0d1729);
    hud.label(title,x+17,y+22,tint);
    for (int i=0;i<rows.length;i++) {
      float lineY=y+53+30*i;
      hud.label(rows[i][0],x+17,lineY,PAPER);
      hud.font(hud.textFont,15);
      fill(DIM);
      text(rows[i][1],x+159,lineY);
    }
  }
}
