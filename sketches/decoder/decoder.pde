import processing.sound.*;
import java.util.Arrays;
SoundFile inputFile;
PitchDetector pitDet;
Sound s;
float currentPos = 0; //in seconds
ArrayList<Float> frequencies;
ArrayList<Integer> times;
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
    removeLeadingZeros();
    startTime = times.get(0);
    if (!checkHeader()) exit();
  } else {
     float[] pitchAndConfidence = new float[2];
    pitDet.analyze(pitchAndConfidence);  
    //println("Freq: " + pitchAndConfidence[0] + " Confidence: " + pitchAndConfidence[1] + " Time: " + millis() + " Percent: "+ inputFile.percent());
    frequencies.add(pitchAndConfidence[0]);
    times.add(millis());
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
float getAvgFreq(int amountTime, int startSample, float currTime, boolean useCurrSample) { //AmountTime = Amount of time to average, startSample = usually currSample, currTime = time to start from (usually times.get(currSample)), useCurrSample = if currSample is used. Basically, is it looking forward and not be saved, or increnting the counter?
  float avgFreq = 0;
  int numAdd = 0;
  while (times.get(startSample) <= amountTime + currTime) {
     numAdd++;
     avgFreq += frequencies.get(startSample);
     startSample++;
     if (useCurrSample) currSample++;
  }
  println(numAdd);
  return avgFreq / numAdd;
}
boolean checkHeader() {
  float avgH1 = 0; //First Peak
  float avgMid = 0;//Middle region
  float avgH2 = 0;//Third Peak
  int numAdd = 0;
  println("FIRST");
  println(getAvgFreq(300, currSample, times.get(currSample), false));
  while (times.get(currSample) <= 300 + startTime) {
    numAdd++;
    avgH1 += frequencies.get(currSample);
    //println("Frequency: " + frequencies.get(currSample) + " Time: " + times.get(currSample));
    currSample++;
  }
  println(numAdd);
  println(avgH1 / numAdd);
  println("SECOND");
  println(getAvgFreq(10, currSample, times.get(currSample), false));
  numAdd = 0;
  while (times.get(currSample) <= 310 + startTime) {
    numAdd++;
    avgMid += frequencies.get(currSample);
    //println("Frequency: " + frequencies.get(currSample) + " Time: " + times.get(currSample));
    currSample++;
  }
  println(numAdd);
  println(avgMid / numAdd);
  println("THIRD");
  println(getAvgFreq(300, currSample, times.get(currSample), false));
  numAdd = 0;
  while (times.get(currSample) <= 610 + startTime) {
    numAdd++;
    avgH2 += frequencies.get(currSample);
    //println("Frequency: " + frequencies.get(currSample) + " Time: " + times.get(currSample));
    currSample++;
  }
  println(numAdd);
  println(avgH2 / numAdd);
  return false;
}
