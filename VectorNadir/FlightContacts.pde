// TEMA: 3. Colisión continua de fuselaje y alas en el espacio de la escena.
class FlightContacts {
  final float[] startX=new float[3], startY=new float[3], startD=new float[3];
  final float[] endX=new float[3], endY=new float[3], endD=new float[3];
  final float[] halfWidth={24,26,26}, halfHeight={16,13,13}, halfDepth={52,33,33};

  void capture() { sample(startX,startY,startD); }

  void sample(float[] x,float[] y,float[] d) {
    float center=rail+PLANE;
    float roll=enabled(TRANSFORMS) ? player.rollAngle() : 0;
    float c=cos(roll),s=sin(roll);
    float worldX=level.curveX(center)+player.x,worldY=level.curveY(center)+player.y;
    for (int part=0;part<3;part++) {
      float lateral=part==0 ? 0 : part==1 ? -47 : 47;
      x[part]=worldX+lateral*c;
      y[part]=worldY+lateral*s;
      d[part]=center+(part==0 ? 13 : -15);
    }
  }

  void resolve() {
    sample(endX,endY,endD);
    float plane=rail+PLANE;
    for (Hazard rock:level.obstacles) if (rock.targetable() && abs(rock.d-plane)<190 &&
        touches(rock.x,rock.y,rock.d,rock.x,rock.y,rock.d,45,44,44)) {
      rock.live=false;
      particles.burst(rock.x,rock.y,rock.d,75,GOLD);
      debris.burst(rock.x,rock.y,rock.d,15);
      shockFx=max(shockFx,.85f);
      player.hitHull(100,true);
      return;
    }
    for (Enemy enemy:level.enemies) if (state==PLAY && enemy.targetable() && abs(enemy.d-plane)<205 &&
        touches(enemy.previousX,enemy.previousY,enemy.previousD,enemy.x,enemy.y,enemy.d,
          enemy.type==1 || enemy.type==3 ? 47 : 40,enemy.type==4 ? 31 : 23,enemy.type==2 ? 61 : 52)) {
      float side=player.x<enemy.x ? -1 : player.x>enemy.x ? 1 : player.vx<0 ? -1 : 1;
      enemy.die(false);
      player.vx=side*245;
      shockFx=max(shockFx,.36f);
      player.hitHull(enemy.type==2 ? 46 : 30,false);
    }
  }

  boolean touches(float x0,float y0,float d0,float x1,float y1,float d1,float rx,float ry,float rz) {
    float ax=level.curveX(d0)+x0, ay=level.curveY(d0)+y0;
    float bx=level.curveX(d1)+x1, by=level.curveY(d1)+y1;
    for (int part=0;part<3;part++) {
      float sx=rx+halfWidth[part],sy=ry+halfHeight[part],sz=rz+halfDepth[part];
      if (sweptContact((ax-startX[part])/sx,(ay-startY[part])/sy,(d0-startD[part])/sz,
                      (bx-endX[part])/sx,(by-endY[part])/sy,(d1-endD[part])/sz)) return true;
    }
    return false;
  }
}

// Distancia mínima del segmento de movimiento relativo a la esfera normalizada.
boolean sweptContact(float ax,float ay,float az,float bx,float by,float bz) {
  float dx=bx-ax,dy=by-ay,dz=bz-az;
  float length=sqr(dx)+sqr(dy)+sqr(dz);
  float t=length<.00001f ? 0 : constrain(-(ax*dx+ay*dy+az*dz)/length,0,1);
  return sqr(ax+dx*t)+sqr(ay+dy*t)+sqr(az+dz*t)<=1;
}
