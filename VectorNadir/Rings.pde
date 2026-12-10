// TEMA: 2 y 4. Tres aros de recuperación por sector, con malla anular y luces en el borde.
final int MINT = 0xff6cf3bb;

class RelayGate {
  float x,y,d;
  boolean collected;
}

class RingTrial {
  final float RADIUS=65;
  final float[][] lanes={{0,-112,119},{-145,14,138},{153,-130,0},{-124,133,0}};
  final float[][] heights={{0,-41,31},{29,-68,15},{-61,53,7},{58,-48,-12}};
  final RelayGate[] gates={new RelayGate(),new RelayGate(),new RelayGate()};
  int sector,next,streak,total,completed;

  void reset() {
    sector=-1;
    next=gates.length;
    streak=total=completed=0;
  }

  void begin(int zone,float origin) {
    sector=zone;
    next=streak=0;
    for (int i=0;i<gates.length;i++) {
      RelayGate gate=gates[i];
      gate.x=lanes[zone][i];
      gate.y=heights[zone][i];
      gate.d=origin+1340+i*730;
      gate.collected=false;
    }
  }

  void update() {
    if (next==gates.length) return;
    RelayGate gate=gates[next];
    float ahead=gate.d-rail-PLANE;
    if (abs(ahead)<=26 && sqr(player.x-gate.x)+sqr(player.y-gate.y)<=sqr(RADIUS-3)) {
      gate.collected=true;
      total++;
      streak++;
      next++;
      award(110,false);
      weapons.refillMissile();
      synth.effect(3);
      particles.sparks(gate.x,gate.y,gate.d,26,MINT);
      if (next==gates.length && streak==gates.length) {
        completed++;
        int repair=min(100-player.hp,difficulty().repair(25));
        player.hp+=repair;
        boolean bonusPulse=player.bombs<5;
        if (bonusPulse) player.bombs++;
        award(530,false);
        String rewardText=repair>0 ? " · +"+repair+" CASCO" : "";
        announce("RUTA COMPLETA"+rewardText+(bonusPulse ? " · +1 PULSO" : ""));
      } else {
        announce("ARO RECUPERADO · +1 MISIL");
      }
    } else if (ahead < -36) {
      next++;
    }
  }

  void draw(PGraphics g) {
    for (int i=next;i<gates.length;i++) {
      RelayGate gate=gates[i];
      if (gate.d-rail>3000) continue;
      boolean current=i==next;
      g.pushMatrix();
      level.attach(g,gate.x,gate.y,gate.d);
      g.noStroke();
      float pulse=.72f+.28f*sin(time*6+i);
      int metal=current ? 0xff174d44 : 0xff203945;
      g.fill(metal);
      g.beginShape(QUAD_STRIP);
      for (int j=0;j<=36;j++) {
        float a=TWO_PI*j/36;
        g.vertex(cos(a)*(RADIUS+9),sin(a)*(RADIUS+9),10);
        g.vertex(cos(a)*(RADIUS+3),sin(a)*(RADIUS+3),-8);
      }
      g.endShape();
      g.strokeWeight(current ? 3 : 1.7f);
      g.beginShape(LINES);
      for (int j=0;j<36;j++) {
        float a=TWO_PI*j/36,b=TWO_PI*(j+1)/36;
        g.stroke(current ? lerpColor(0xff28836e,MINT,pulse) : 0xff4a8581);
        g.vertex(cos(a)*RADIUS,sin(a)*RADIUS,-9);
        g.vertex(cos(b)*RADIUS,sin(b)*RADIUS,-9);
        if (j%6==0) {
          g.stroke(current ? PAPER : DIM);
          g.vertex(cos(a)*(RADIUS+3),sin(a)*(RADIUS+3),7);
          g.vertex(cos(a)*(RADIUS+16),sin(a)*(RADIUS+16),7);
        }
      }
      g.endShape();
      g.popMatrix();
    }
  }
}
