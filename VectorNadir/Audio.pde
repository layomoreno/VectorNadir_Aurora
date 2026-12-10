// TEMA: 10. Secuenciador procedural y voces de Minim sin muestras.
public class GameAudio {
  Minim minim;
  AudioOutput line;
  Oscil bass, lead, pad, laser, lowHit, alarm, chime, signal;
  Noise grit;
  float gain=.49f;
  final float[] trigger={-100,-100,-100,-100,-100,-100};
  final int[][] melodies={
    {62,69,74,77,76,74,69,65,60,67,72,76,74,72,67,64},
    {57,60,64,69,67,64,62,60,53,57,60,65,64,60,57,55},
    {55,62,67,70,69,67,62,58,51,58,63,67,65,63,58,56},
    {57,64,69,76,72,71,67,64,53,60,65,72,71,65,60,55}
  };
  final int[][] bassLine={{38,41,36,43},{33,36,29,31},{31,34,27,30},{33,36,29,31}};
  final float[] bpm={110,124,138,148};
  boolean ready;

  GameAudio(PApplet parent) {
    try {
      minim=new Minim(parent);
      if (!Boolean.getBoolean("nadir.verify")) line=minim.getLineOut(Minim.STEREO,1024);
      if (line==null) return;
      bass=makeOsc(Waves.TRIANGLE);
      lead=makeOsc(Waves.SINE);
      pad=makeOsc(Waves.SINE);
      laser=makeOsc(Waves.TRIANGLE);
      lowHit=makeOsc(Waves.SINE);
      alarm=makeOsc(Waves.SINE);
      chime=makeOsc(Waves.TRIANGLE);
      signal=makeOsc(Waves.TRIANGLE);
      grit=new Noise(0,Noise.Tint.PINK);
      grit.patch(line);
      ready=true;
      parent.registerMethod("dispose",this);
    } catch (RuntimeException e) {
      if (line!=null) line.close();
      if (minim!=null) minim.stop();
      line=null;
      println("Audio no disponible: "+e.getMessage());
    }
  }

  Oscil makeOsc(Waveform wave) {
    Oscil voice=new Oscil(180,0,wave);
    voice.patch(line);
    return voice;
  }
  void resetEffects() { Arrays.fill(trigger,-100); }
  void effect(int i) {
    if (enabled(AUDIO)) trigger[i]=animation;
  }
  float frequency(int note) { return 440*pow(2,(note-69)/12f); }
  void update(int mode,int s,boolean useAudio) {
    if (!ready) return;
    float vol=useAudio ? gain : 0;
    boolean flying=mode==PLAY;
    float beat=(flying ? time : animation*.66f)*bpm[s]/60;
    int step=(int)(beat*2);
    float pulse=beat*2-step, measure=beat%4;
    float music=vol*(flying ? 1 : mode==PAUSE ? .18f : .42f);
    if (flying && boss.active) music*=1.12f;
    bass.setFrequency(frequency(bassLine[s][(int)(beat/4)%4]));
    bass.setAmplitude(music*.13f*exp(-3.7f*(beat%1)));
    lead.setFrequency(frequency(melodies[s][step%16]));
    lead.setAmplitude(music*.083f*min(1,pulse*21)*exp(-3.2f*pulse));
    pad.setFrequency(frequency(bassLine[s][(int)(beat/4)%4]+19));
    pad.setAmplitude(music*.047f*(.63f+.37f*cos(measure*HALF_PI)));

    float zap=animation-trigger[0], blast=animation-trigger[1];
    float hit=animation-trigger[2], bonus=animation-trigger[3];
    float fx=mode==PAUSE ? 0 : vol;
    laser.setFrequency(185+760*exp(-19*zap));
    laser.setAmplitude(zap<.18f ? fx*.16f*exp(-22*zap) : 0);
    lowHit.setFrequency(40+93*exp(-5*blast));
    lowHit.setAmplitude(blast<.78f ? fx*.23f*exp(-5.2f*blast) : 0);
    grit.amplitude.setLastValue(blast<.64f ? fx*.30f*exp(-8*blast) : 0);
    alarm.setFrequency(340+150*(1+sin(hit*31)));
    alarm.setAmplitude(hit<.60f ? fx*.14f*exp(-3.7f*hit) : 0);
    chime.setFrequency(bonus<.085f ? 659 : bonus<.17f ? 880 : 1175);
    chime.setAmplitude(bonus<.34f ? fx*.12f*exp(-5*bonus) : 0);
    boolean launch=trigger[5]>trigger[4];
    float ping=animation-trigger[launch ? 5 : 4];
    signal.setFrequency(launch ? 210+690*exp(-ping*14) : ping<.067f ? 940 : 1410);
    signal.setAmplitude(ping<.22f ? fx*.10f*exp(-ping*10) : 0);
  }

  public void dispose() {
    ready=false;
    if (line!=null) line.close();
    if (minim!=null) minim.stop();
  }
}
