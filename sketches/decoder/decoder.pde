import processing.sound.*;
import java.util.Arrays;

SoundFile inputFile;
FFT fft;
float currentPos = 0; //in seconds
ArrayList<float[]> frequencyArrs;
ArrayList<Float> frequencies;
ArrayList<Float> times;
int second = 0;
int startTime;
int currSample = 0; 
int numBands = 2048;
float[] fileData;
float[] spec;

//default argument values:
String INPUTFILENAME = "input.wav";
String OUTPUTFILENAME = "decoded.png";

PImage output;
boolean done = false;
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
  //fileData = new float[inputFile.frames() * inputFile.channels()];
  //println(inputFile.frames());
  //inputFile.read(fileData);
  //fillFreqArr(inputFile.frames());
  //removeLeadingZeros();
  //if (!checkHeader()) {
  //   println("Error. No headers found");
  //}
  //int vis = checkVIS();
  //if (vis != 44) {
  // println("Unsupported format. We support only Martin 2"); 
  //}
  ////Martin M2 Format:
  //// Sync is 4.862 ms, G-B-R (in that order) is 73.216 ms respectively
  //output = createImage(160,256,RGB); //Hard-coding Martin M2 size for now, will change
  //output.loadPixels();
  //processScanLines();
  //output.updatePixels();
  //Note: This code is old, will possibly be removed
  fft = new FFT(this, numBands);
  fft.input(inputFile);
  inputFile.play(); //not necessary for not real-time decoding
  Sound.volume(0);
  frameRate(2000);
  startTime = millis();
  spec = new float[numBands];
  
  
  /*Below is for testing Encoder*/
  //Tradeoffs of numBands? Resolution? Num of samples?
  
  
}
void draw () {
  if ((inputFile.percent() == 0.0 && millis() >= startTime + 610) || done) {
    if (!done) {
      println("Started processing now.");   
    //noLoop();
    removeLeadingZeros();
    //startTime = times.get(0);
    //if (!checkHeader()) exit();
    checkHeader();
    int VIS = checkVIS();
    if (VIS != 44) {
       println("Unsupported format. We support only Martin 2"); 
    }
  //Martin M2 Format:
  // Sync is 4.862 ms, G-B-R (in that order) is 73.216 ms respectively
  output = createImage(160,256,RGB); //Hard-coding Martin M2 size for now, will change
  output.loadPixels();
  processScanLines();
  output.updatePixels();
  done = true;
    }
  } else {
    fft.analyze(spec); //DO MORE RESEARCH
    int currPosFrame = inputFile.positionFrame();
    //println("BEFORE: " + currPosFrame);
    frequencies.add(getHighestFreq(spec));
    System.out.printf("Freq: %.4f Time: %7f\n",  (getHighestFreq(spec)), inputFile.positionFrame() / 44.1);
    times.add(inputFile.positionFrame() / 44.1);
    while (1 == 1){
      try {
        Thread.sleep(0,100);
      } catch (Exception e) {     
      }
      if (currPosFrame != inputFile.positionFrame()) break;
    }
    //println("AFTER: " + inputFile.positionFrame());
  }
}
//Note: 44100 = 1 Sec
//4410 = 0.1 Sec
//441 = 0.01 Sec
//44.1 = 0.001 Sec
void fillFreqArr(int numFrames) {
  //PLACEHOLDER CODE. WILL CHANGE LATER BECAUSE THIS DOESN't WORK
  //float[] sample = new float[numBands];
  //float currTime = 0;
  //for (int i = 0; i < numFrames; i += numBands) {
  //  if (i + numBands > numFrames) break;
  //  float[] newArr = new float[numBands];
  //  for (int j = 0; j < numBands; j++) {
  //    newArr[j] = fileData[i + j];      
  //  }
  //  float[] spec = new float[numBands];
  //  FFT.analyzeSample(newArr,spec);
  //  println("Freq: " + (getHighestFreq(spec))+ " Time: " + currTime);
  //  frequencies.add(getHighestFreq(spec));
  //  times.add(currTime);
  //  currTime += 1 / (44100.0 / numBands) * 1000;
  //}
  //Old code: takes one ms and stretches it out for extra data. May just remove.
    float oneMS[] = new float[numBands];
  float currTime = 0;
  for (int i = 0; i < numFrames; i += 1) {
    if (i + numBands > numFrames) break;
    inputFile.read(i, oneMS, 0, numBands);
    float[] stretchCopy = new float[numBands];
    for (int j = 0; j < numBands; j++) {
      stretchCopy[j] = fileData[i + j];
    }
    float[] spec = new float[numBands];
    FFT.analyzeSample(stretchCopy,spec);
    System.out.printf("Freq: %.4f Time: %7f",  (getHighestFreq(spec)), currTime);
    //println("Freq: " + (getHighestFreq(spec))+ " Time: " + currTime);
    currTime += (1 / 44100.0) * 1000.0;
  }
}
void processScanLines() {
  //Martin M2 Format:
  // Sync is 4.862 ms, G-B-R (in that order) is 73.216 ms respectively
  int currPixel = 0;
    while (times.get(currSample) < (inputFile.duration() * 1000.0)) {
      if (times.get(currSample) + 250 >= (inputFile.duration() * 1000.0)) break;
      float[] colors = new float[160 * 3];
      float syncFreq = getAvgFreq(4.862, currSample, times.get(currSample), true); //Advances past the Sync Freq
      for (int i = 0; i < 3; i++) { //R-G-B happens three times, for same time each
        for (int j = 0; j < 160; j++) {
          float freq = getAvgFreq(73.216/160, currSample, times.get(currSample), true);
          println(freq + " " + i + " Time: " + times.get(currSample));
          colors[j + (i * 160)] = (freq - 1500) * (256 / (2300-1500));
        }
        float colorSep = getAvgFreq(0.572, currSample, times.get(currSample), true); //Advances past the Color Sep Freq
      }
      for (int i = 0; i < 160; i++) {
        output.pixels[currPixel] = color(colors[(160 * 2) + i], colors[i], colors[160 + i]); 
        currPixel++;
      }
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
    if (frequencies.get(i) > 500 && frequencies.get(i) < 2000) {
      //println(getHighestFreq(frequencies.get(i)));
       break;
    } else {
      frequencies.remove(i);
      times.remove(i);
      i--;
    }
  }
}
float getAvgFreq(float amountTime, int startSample, float currTime, boolean useCurrSample) { //AmountTime = Amount of time to average, startSample = usually currSample, currTime = time to start from (usually times.get(currSample)), useCurrSample = if currSample is used. Basically, is it looking forward and not be saved, or increnting the counter?
  //println("New one");
  float avgFreq = 0;
  int numAdd = 0;
  while (times.get(startSample) <= amountTime + currTime) {
    //println(" Time: " + (times.get(startSample)));
     numAdd++;
     avgFreq += frequencies.get(startSample);
     startSample++;
     if (useCurrSample) currSample++;
  }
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
