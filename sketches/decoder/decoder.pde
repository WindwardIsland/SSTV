import processing.sound.*;
import java.util.Arrays;
SoundFile inputFile;
PitchDetector pitDir;
int currTime;
void setup() {
  inputFile = new SoundFile(this, "test.wav"); //Change test later to actually use names.
  ArrayList<Integer> frequencies = new ArrayList<>();
  pitDir.input(inputFile);
  if (!checkHeader()) exit();
}
boolean checkHeader() {
  currTime = millis();
  
  return false;
}
