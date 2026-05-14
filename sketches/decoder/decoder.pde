import processing.sound.*;
import java.util.Arrays;
SoundFile inputFile;
PitchDetector pitDet;
float currentPos = 0; //in seconds
void setup() {
  inputFile = new SoundFile(this, "test.wav"); //Change test later to actually use names.
  ArrayList<Integer> frequencies = new ArrayList<>();
  pitDet = new PitchDetector(this, 0);
  pitDet.input(inputFile);
  //inputFile.play();
  //pitDet.input(new AudioIn(this, 0));
  //if (!checkHeader()) exit();
}
void draw () {
  inputFile.playFor(0.3);
  float[] pitchAndConfidence = new float[2];
  pitDet.analyze(pitchAndConfidence);  
  println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1]);
}
boolean checkHeader() {
  float[] pitchConf = new float[2];
  //inputFile.playFor(0.3, currentPos);
  inputFile.play();
  currentPos += 0.3;
  float[] pitchAndConfidence = new float[2];
  pitDet.analyze(pitchAndConfidence);  
  println(pitchAndConfidence[0]);
  return false;
}
