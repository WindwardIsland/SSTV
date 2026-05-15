import processing.sound.*;
import java.util.Arrays;
SoundFile inputFile;
PitchDetector pitDet;
Sound s;
float currentPos = 0; //in seconds
ArrayList<Float> frequencies;
ArrayList<Float> times;
int second = 0;
int startTime;
float currPlayTime;
void setup() {
  inputFile = new SoundFile(this, "test.wav"); //Change test later to actually use names.
  frequencies = new ArrayList<>();
  times = new ArrayList<>();
  pitDet = new PitchDetector(this, 0.95);
  pitDet.input(inputFile);
  inputFile.play();
  s = new Sound(this);
  s.volume(0);
  frameRate(1000);
  startTime = millis();
}
void draw () {
  if (inputFile.percent() == 0.0 && !inputFile.isPlaying() && millis() >= startTime + 1000) {
       noLoop();
       currPlayTime = 0;
       removeLeadingZeros();
       if (!checkHeader()) exit();
  } else {
     float[] pitchAndConfidence = new float[2];
    pitDet.analyze(pitchAndConfidence);  
    println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1] + " Time: " + millis() + " Percent: "+ inputFile.percent());
    frequencies.add(pitchAndConfidence[0]);
    times.add(currPlayTime);
    currPlayTime += 0.001;
  }
}
void removeLeadingZeros() {
  for (int i = 0; i < frequencies.size(); i++) {
    if (frequencies.get(i) == 0.0 || frequencies.get(i) == 440.0) {
       frequencies.remove(i);
       times.remove(i);
       i--;
    } else {
      break;
    }
  }
}
boolean checkHeader() {
  float avgH1 = 0; //First Peak
  float avgMid = 0;//Middle region
  float avgH2 = 0;//
  for (int i = 0; i < 300; i++) {
     avgH1 += frequencies.get(i); 
  }
  println(avgH1/300);
  for (int i = 300; i < 310; i++) {
     avgMid += frequencies.get(i); 
  }
  println(avgMid/10);
  for (int i = 310; i < 610; i++) {
     avgH2 += frequencies.get(i); 
  }
  println(avgH2/300);
  return false;
}
