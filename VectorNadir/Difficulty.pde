final int PILOTO=1;
final Difficulty[] difficulties={
  new Difficulty("cadete","CADETE","Más suministros y avisos largos para aprender la ruta.",
    0xff97e9d1,.72f,.82f,1.25f,1.20f,1.18f,.78f,0,0,3,3,3,7.2f),
  new Difficulty("piloto","PILOTO","La misión equilibrada, con dos pulsos y dos misiles.",
    0xff79d9f5,1,1,1,1,1,1,0,0,2,2,4,9),
  new Difficulty("veterano","VETERANO","Un enemigo extra por oleada y proyectiles más veloces.",
    0xffa7afff,1.17f,1.10f,.89f,.93f,.94f,1.10f,1,0,2,2,4,9.6f),
  new Difficulty("elite","ÉLITE","Más blindaje y menos tiempo para esquivar al Nexo.",
    0xffffc586,1.35f,1.19f,.77f,.84f,.84f,1.23f,1,1,1,2,5,10.4f),
  new Difficulty("leyenda","LEYENDA","Refuerzos constantes y recursos escasos.",
    0xffff8c94,1.54f,1.30f,.67f,.76f,.72f,1.38f,2,1,1,1,6,11.6f)
};

class Difficulty {
  final String id,name,description;
  final int accent,reinforcements,armor,bombs,missiles,supplyEvery;
  final float damage,projectileSpeed,attackInterval,waveSpacing,recovery,bossArmor,reload;

  Difficulty(String id,String name,String description,int accent,float damage,float projectileSpeed,
      float attackInterval,float waveSpacing,float recovery,float bossArmor,int reinforcements,
      int armor,int bombs,int missiles,int supplyEvery,float reload) {
    this.id=id;
    this.name=name;
    this.description=description;
    this.accent=accent;
    this.damage=damage;
    this.projectileSpeed=projectileSpeed;
    this.attackInterval=attackInterval;
    this.waveSpacing=waveSpacing;
    this.recovery=recovery;
    this.bossArmor=bossArmor;
    this.reinforcements=reinforcements;
    this.armor=armor;
    this.bombs=bombs;
    this.missiles=missiles;
    this.supplyEvery=supplyEvery;
    this.reload=reload;
  }

  int repair(int amount) { return round(amount*recovery); }
  float warning() { return .65f*sqrt(attackInterval); }
}

int selectedDifficulty=PILOTO, runDifficulty=PILOTO;
final int[] records=new int[difficulties.length];

Difficulty difficulty() { return difficulties[runDifficulty]; }
Difficulty menuDifficulty() { return difficulties[selectedDifficulty]; }
int runRecord() { return records[runDifficulty]; }

void loadRecords() {
  Arrays.fill(records,0);
  try {
    File file=recordFile();
    if (!file.isFile()) return;
    JSONObject data=loadJSONObject(file);
    records[PILOTO]=max(0,data.getInt("score",0));
    if (data.hasKey("records")) {
      JSONObject table=data.getJSONObject("records");
      for (int i=0;i<difficulties.length;i++)
        records[i]=max(records[i],table.getInt(difficulties[i].id,0));
    }
  } catch (RuntimeException e) { println("Récord omitido: " + e.getMessage()); }
}

void persistRecord() {
  if (score<=runRecord()) return;
  JSONObject table=new JSONObject();
  for (int i=0;i<difficulties.length;i++)
    table.setInt(difficulties[i].id,i==runDifficulty ? score : records[i]);
  JSONObject result=new JSONObject();
  result.setInt("score",table.getInt(difficulties[PILOTO].id));
  result.setJSONObject("records",table);
  try {
    if (result.save(recordFile(),"indent=2")) records[runDifficulty]=score;
    else println("No se pudo guardar el récord.");
  } catch (RuntimeException e) { println("No se pudo guardar el récord: " + e.getMessage()); }
}
