import processing.sound.*;
import java.util.Arrays;
SoundFile inputFile;
PitchDetector pitDet;
float currentPos = 0; //in seconds
ArrayList<Float> frequencies;
ArrayList<Integer> times;
void setup() {
  inputFile = new SoundFile(this, "test.wav"); //Change test later to actually use names.
  frequencies = new ArrayList<>();
  times = new ArrayList<>();
  pitDet = new PitchDetector(this, 0);
  pitDet.input(inputFile);
  //inputFile.amp(0);
  inputFile.play();
  //pitDet.input(new AudioIn(this, 0));
  //noLoop();
  frameRate(1000);
}
void draw () {
  if (inputFile.isPlaying()) {
    float[] pitchAndConfidence = new float[2];
  pitDet.analyze(pitchAndConfidence);  
  int mills = millis();
  //println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1] + " Time: " + millis());
  frequencies.add(pitchAndConfidence[0]);
  times.add(mills);
  } else {
    for (float i = 0; i < inputFile.duration(); i += 0.001) {
            println("Freq: " + frequencies.get((int)(i*1000)) + " Confidence: " + times.get((int)(i*1000)) + " Time: " + millis());
    }
  }
  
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
