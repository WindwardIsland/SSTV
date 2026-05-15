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
int currSample = 0; 
void setup() {
  inputFile = new SoundFile(this, "testShort.wav"); //Change test later to actually use names.
  frequencies = new ArrayList<>();
  times = new ArrayList<>();
  pitDet = new PitchDetector(this, 0);
  pitDet.input(inputFile);
  inputFile.play();
  s = new Sound(this);
  s.volume(0);
  frameRate(1000);
  startTime = millis();
}
void draw () {
  if (inputFile.percent() == 0.0 && !inputFile.isPlaying() && millis() >= startTime + 610) {
    println("Started processing now.");   
    noLoop();
    //currPlayTime = 0;
    removeLeadingZeros();
    if (!checkHeader()) exit();
  } else {
     float[] pitchAndConfidence = new float[2];
    pitDet.analyze(pitchAndConfidence);  
    //println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1] + " Time: " + millis() + " Percent: "+ inputFile.percent());
    frequencies.add(pitchAndConfidence[0]);
    times.add((float)millis());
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
  int numAdd = 0;
  while (times.get(currSample) <= 710 + startTime) {
    println("Frequency: " + frequencies.get(currSample) + " Time: " + (times.get(currSample) - startTime));
    currSample++;
  }
  //while (times.get(currSample) <= 300 + startTime) {
  //  numAdd++;
  //  avgH1 += frequencies.get(currSample);
  //  println("Frequency: " + frequencies.get(currSample) + " Time: " + times.get(currSample));
  //  currSample++;
  //}
  //println(avgH1 / numAdd);
  //numAdd = 0;
  //while (times.get(currSample) <= 310 + startTime) {
  //  numAdd++;
  //  avgMid += frequencies.get(currSample);
  //  println("Frequency: " + frequencies.get(currSample) + " Time: " + times.get(currSample));
  //  currSample++;
  //}
  //println(avgMid / numAdd);
  //numAdd = 0;
  //while (times.get(currSample) <= 610 + startTime) {
  //  numAdd++;
  //  avgH2 += frequencies.get(currSample);
  //  //println("Frequency: " + frequencies.get(currSample) + " Time: " + times.get(currSample));
  //  currSample++;
  //}
  //println(avgH2 / numAdd);
  return false;
}
