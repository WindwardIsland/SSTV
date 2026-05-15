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
  pitDet = new PitchDetector(this, 0);
  pitDet.input(inputFile);
  inputFile.play();
  s = new Sound(this);
  s.volume(0);
  frameRate(1000);
  startTime = millis();
}
void draw () {
  if (inputFile.percent() == 0.0 && !inputFile.isPlaying() && millis() >= startTime + 1000) {
     if (second == 0) {
       second++; 
     } else {
        exit(); 
     }
  }
  float[] pitchAndConfidence = new float[2];
  pitDet.analyze(pitchAndConfidence);  
  //println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1] + " Time: " + millis() + " Percent: "+ inputFile.percent());
  frequencies.add(pitchAndConfidence[0]);
  times.add(currPlayTime);
  currPlayTime += 0.001;
}
void removeLeadingZeros() {
  for (int i = 0; i < frequencies.size(); i++) {
    if (frequencies.get(i) == 0.0) {
       frequencies.remove(i);
       i--;
    }
  }
}
void getFrequencies() { //gets frequencies and removes the zeros
  float[] pitchAndConfidence = new float[2];
  float bounds = inputFile.duration(); //this what it should be, just one for testing
  //float bounds = 30;
  // for (float i = 0; i < bounds; i += 0.01) {
  //   pitDet.analyze(pitchAndConfidence);  
  //   println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1] + " Time: " + millis() + " Percent: "+ inputFile.percent());
  //   frequencies.add(pitchAndConfidence[0]);
  //   times.add(i);
  // }
  // for (int i = 0; i < frequencies.size(); i++) {
  //  if (frequencies.get(i) == 0.0) {
  //    //println("AAAAA");
  //     frequencies.remove(i);
  //     i--;
  //  }
  //}  
}
