class Fragment {
  Body body;
  float d, vd, ttl, scale;
}

// TEMA: 3. Cuerpos rígidos Box2D en un plano XY y desplazamiento visual en Z.
class PhysicsWorld {
  final float UNITS=28;
  final Fragment[] fragments=new Fragment[68];
  final java.util.Random rng=new java.util.Random(4001);
  Box2DProcessing box;
  int head;
  float carry;

  PhysicsWorld() {
    box=new Box2DProcessing(VectorNadir.this);
    box.createWorld();
    box.setGravity(0,-11);
    for (int i=0;i<fragments.length;i++) fragments[i]=new Fragment();
    BodyDef floor=new BodyDef();
    floor.position.set(0,-209/UNITS);
    Body base=box.createBody(floor);
    PolygonShape bounds=new PolygonShape();
    bounds.setAsBox(42,.33f);
    FixtureDef fd=new FixtureDef();
    fd.shape=bounds;
    fd.friction=.33f;
    fd.restitution=.66f;
    base.createFixture(fd);
  }
  void release(Fragment f) {
    if (f.body!=null) {
      box.destroyBody(f.body);
      f.body=null;
    }
  }
  void reset() {
    head=0;
    carry=0;
    rng.setSeed(4001);
    for (Fragment f:fragments) release(f);
  }
  int count() {
    int total=0;
    for (Fragment f:fragments) if (f.body!=null) total++;
    return total;
  }
  float sample(float lo,float hi) { return lo+(hi-lo)*rng.nextFloat(); }

  void burst(float x,float y,float d,int amount) {
    if (!enabled(PHYSICS)) return;
    for (int i=0;i<amount;i++) {
      Fragment f=fragments[head];
      head=(head+1)%fragments.length;
      release(f);
      f.scale=sample(.10f,.31f);
      f.d=d+sample(-50,50);
      f.vd=sample(-69,120);
      f.ttl=sample(.83f,2.6f);
      BodyDef def=new BodyDef();
      def.type=BodyType.DYNAMIC;
      def.position.set((x+sample(-30,30))/UNITS,-(y+sample(-24,24))/UNITS);
      def.angle=sample(-PI,PI);
      def.linearDamping=.19f;
      def.angularDamping=.28f;
      f.body=box.createBody(def);
      PolygonShape polygon=new PolygonShape();
      float radius=38*f.scale/UNITS;
      polygon.setAsBox(radius,radius*.72f);
      FixtureDef fd=new FixtureDef();
      fd.shape=polygon;
      fd.density=.79f;
      fd.friction=.26f;
      fd.restitution=.70f;
      f.body.createFixture(fd);
      f.body.setLinearVelocity(new Vec2(sample(-7,7),sample(1,10)));
      f.body.setAngularVelocity(sample(-11,11));
    }
  }

  void blast(float x,float y,float d,float strength) {
    if (!enabled(PHYSICS)) return;
    for (Fragment f:fragments) if (f.body!=null && abs(f.d-d)<820) {
      Vec2 pos=f.body.getWorldCenter();
      float dx=pos.x-x/UNITS, dy=pos.y+y/UNITS;
      float mag=max(.3f,sqrt(dx*dx+dy*dy));
      float force=260*strength/(1+.1f*mag*mag);
      f.body.applyForce(new Vec2(force*dx/mag,force*dy/mag),pos);
      f.vd+=strength*47;
    }
  }

  void update(float dt) {
    if (!enabled(PHYSICS)) return;
    carry+=dt;
    while (carry>=STEP-.000001f) {
      box.step();
      carry-=STEP;
    }
    for (Fragment f:fragments) if (f.body!=null) {
      f.ttl-=dt;
      f.d+=f.vd*dt;
      if (f.ttl<=0 || f.d<rail-155) release(f);
    }
  }

  void draw(PGraphics g) {
    if (!enabled(PHYSICS)) return;
    for (Fragment f:fragments) if (f.body!=null) {
      Vec2 position=f.body.getPosition();
      g.pushMatrix();
      level.attach(g,position.x*UNITS,-position.y*UNITS,f.d);
      g.rotateZ(-f.body.getAngle());
      g.rotateY(f.d*.019f);
      g.scale(f.scale);
      g.shape(level.asteroid);
      g.popMatrix();
    }
  }
}
