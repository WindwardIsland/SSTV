import processing.sound.*;
import java.util.Arrays;

SoundFile inputFile;
FFT fft;
float currentPos = 0; //in seconds
ArrayList<float[]> frequencyArrs;
ArrayList<Float> frequencies;
ArrayList<Integer> times;
int second = 0;
int startTime;
int currSample = 0; 
int numBands = 2048;
float[] fileData;
float[] spec;

//default argument values:
String INPUTFILENAME = "input.wav";
String OUTPUTFILENAME = "decoded.png";

void setup() {
  size(320, 256); //max image resolution for SSTV Martin M1 operating mode encoding/decoding
  
  if (args == null) {
    println("no arguments provided");
    println("SSTV decoder flags: --input INPUTFILENAME --output OUTPUTFILENAME");
    return;
  }
  if (!parseArgs()) {
    println("Parsing argument error;");
    return;
  }
  
  inputFile = new SoundFile(this, INPUTFILENAME); //Change test later to actually use names.
  frequencyArrs = new ArrayList<>();
  frequencies = new ArrayList<>();
  times = new ArrayList<>();
  fileData = new float[inputFile.frames() * inputFile.channels()];
  println(inputFile.frames());
  inputFile.read(fileData);
  fillFreqArr(inputFile.frames());
  //checkHeader();
  //fft = new FFT(this, numBands);
  //fft.input(inputFile);
  //inputFile.play();
  //Sound.volume(0);
  //frameRate(1000);
  //startTime = millis();
  //spec = new float[numBands];
}

//Note: 44100 = 1 Sec
//4410 = 0.1 Sec
//441 = 0.01 Sec
//44.1 = 0.001 Sec
void fillFreqArr(int numFrames) {
  float oneMS[] = new float[64];
  float currTime = 0;
  for (int i = 0; i < numFrames; i += 44) {
    if (i + 44 > numFrames) break;
    inputFile.read(i, oneMS, 0, 44);
    //println("ORIG");
    //println(oneMS);
    float[] stretchCopy = new float[numBands];
    for (int j = 0; j < numBands; j++) {
      stretchCopy[j] = oneMS[j / (numBands/44)];
    }
    //println("NEW");
    //println(stretchCopy);
    float[] spec = new float[numBands];
    FFT.analyzeSample(stretchCopy,spec);
    //frequencies.add(spec);
    //times.add(currTime);
    println("Freq: " + (getHighestFreq(spec) )+ " Time: " + currTime);
    currTime += 0.01;
  }
  
}
//void draw () {
//  if (inputFile.percent() == 0.0 && !inputFile.isPlaying() && millis() >= startTime + 610) {
//    println("Started processing now.");   
//    noLoop();
//    convertFreqs();
//    removeLeadingZeros();
//    //startTime = times.get(0);
//    //if (!checkHeader()) exit();
//    checkHeader();
//    int VIS = checkVIS();
//  } else {
//    int currTime = millis();
//    fft.analyze(spec); //DO MORE RESEARCH
//    frequencies.add(getHighestFreq(spec));
//    //for (int i = 0; i < numBands / 2; i++) {// Freq = binIndex * sampleRate / (2*numBands)
//    //   float freq = (i * inputFile.sampleRate()) / (2*numBands);
//    //   println("Freq: " + freq + "  Amplitude: " + spec[i] + " Time: " + (millis() - startTime));
//    //}
//    println(frameRate);
//    times.add(millis() - startTime);
//    while (1 == 1) {
//       if (millis() >= currTime + 4)  break;
//    }
//  }
//}
void convertFreqs() {
 for (int i = 0; i < frequencyArrs.size(); i++) {
   //println(frequencyArrs.get(i));
    frequencies.add(getHighestFreq(frequencyArrs.get(i))); 
 }
}
void printFreqArr() {
   for (int i = 0; i < frequencies.size(); i++) {
       println("Frequency: " + frequencies.get(i) + " Time: " + times.get(i));
       //if (i == 700) break;
   }
}
float getHighestFreq (float[] arr) {
  float highestAmp = 0;
  float highestInd = 0;
  float secondHighest = 0;
  float secondInd = 0;
  for (int i = 0; i < numBands; i++) {
    //println(arr[i]);
      if (arr[i] > highestAmp) {
        secondHighest = highestAmp;
        secondInd = highestInd;
          highestAmp = arr[i];
          highestInd = i;
      }
  }
  if ((highestInd * inputFile.sampleRate()) / (2*numBands) < 500 || (highestInd * inputFile.sampleRate()) / (2*numBands) > 2000) return (secondInd * inputFile.sampleRate()) / (2*numBands);
  return (highestInd * inputFile.sampleRate()) / (2*numBands);
  //float freq = 0;
  //for (int i = 0; i < numBands; i++) {
  //    freq += ((i * inputFile.sampleRate()) / (2*numBands)) * arr[i];
  //}
  //return freq;
}
void removeLeadingZeros() {
  //printFreqArr();
  //exit();
  for (int i = 0; i < frequencies.size(); i++) {
    if (frequencies.get(i) > 1500 && frequencies.get(i) < 2500) {
      //println(getHighestFreq(frequencies.get(i)));
       break;
    } else {
      frequencies.remove(i);
      times.remove(i);
      i--;
    }
  }
}
float getAvgFreq(int amountTime, int startSample, float currTime, boolean useCurrSample) { //AmountTime = Amount of time to average, startSample = usually currSample, currTime = time to start from (usually times.get(currSample)), useCurrSample = if currSample is used. Basically, is it looking forward and not be saved, or increnting the counter?
  //println("New one");
  float avgFreq = 0;
  int numAdd = 0;
  while (times.get(startSample) < amountTime + currTime) {
    //println(" Time: " + (times.get(startSample)));
     numAdd++;
     avgFreq += frequencies.get(startSample);
     startSample++;
     if (useCurrSample) currSample++;
  }
  //println(numAdd);

  return avgFreq / numAdd;
}
int checkVIS() {
  int VIS = 0;
  float startBit = getAvgFreq(30, currSample, times.get(currSample), false);
  println(startBit);
  for (int i = 0; i < 8; i++) {
     float freq = getAvgFreq(30, currSample, times.get(currSample), true);
     println("VIS Bit " + i  + " Freq: " + freq);
  }
  return 0;
}
boolean checkHeader() {
  float avgH1 = getAvgFreq(300, currSample, times.get(currSample), true); //First Peak
  float avgMid = getAvgFreq(10, currSample, times.get(currSample), true);//Middle region
  float avgH2 = getAvgFreq(300, currSample, times.get(currSample), true);//Third Peak
  println(avgH1 + " " + avgMid + " " + avgH2);
  return false;
}

boolean parseArgs() {
  String debug = "";
  if (args != null) {
    for (int i = 0; i < args.length; i++) {
      debug = args[i];
      try {
        if (args[i].equals("--input")) {
          INPUTFILENAME=args[i+1];
        }

        if (args[i].equals("--output")) {
          OUTPUTFILENAME=args[i+1];
        }
      }
      catch(ArrayIndexOutOfBoundsException e) {
        println("Argument flag expected a second part, "+debug+" required mode afterwards.");
        //e.printStackTrace();//for debugging
        exit();
      }
    }
  }
  return true;
}
