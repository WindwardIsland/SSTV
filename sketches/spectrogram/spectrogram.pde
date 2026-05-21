import processing.sound.*;
import java.util.Arrays;
SoundFile inputFile;
FFT fft;
Sound s;
float currentPos = 0; //in seconds
ArrayList<float[]> frequencies;
ArrayList<Integer> times;
int second = 0;
int startTime;
int currSample = 0; 
int numBands = 2048;

void setup() {
  inputFile = new SoundFile(this, "testShort.wav"); //Change test later to actually use names.
  frequencies = new ArrayList<>();
  times = new ArrayList<>();
  fft = new FFT(this, numBands);
  fft.input(inputFile);
  inputFile.play();
  s = new Sound(this);
  s.volume(0);
  frameRate(1000);
  startTime = millis();
}
