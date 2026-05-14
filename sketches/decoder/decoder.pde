import processing.sound.*;
import java.util.Arrays;
SoundFile inputFile;
PitchDetector pitDet;
float currentPos = 0; //in seconds
ArrayList<Float> frequencies;
void setup() {
  inputFile = new SoundFile(this, "test.wav"); //Change test later to actually use names.
  frequencies = new ArrayList<>();
  pitDet = new PitchDetector(this, 0);
  pitDet.input(inputFile);
  //inputFile.amp(0);
  inputFile.play();
  //pitDet.input(new AudioIn(this, 0));
  noLoop();
}
void draw () {
  
  int num = 0;
  for (float i = 0; i < inputFile.duration(); i += 0.001) {
    float[] pitchConf = new float[2];
    inputFile.playFor(0.001, i);
    pitDet.analyze(pitchConf);
    println("Freq: " + pitchConf[0] + " Confidence: " + pitchConf[1]);
    frequencies.add(pitchConf[0]);
    if (pitchConf[0] != 440) {
      num++;
    }
  }
  println(num);
  //inputFile.playFor(0.3);
  //float[] pitchAndConfidence = new float[2];
  //pitDet.analyze(pitchAndConfidence);  
  //println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1]);
}
//boolean checkHeader() {
//  float[] pitchConf = new float[2];
//  inputFile.playFor(0.3);
//  currentPos += 0.3;
//  float[] pitchAndConfidence = new float[2];
//  pitDet.analyze(pitchAndConfidence);  
//  println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1]);
//  return false;
//}
