/**
 This decoder currently only works with SSTV Martin M1/M2 operating modes.
 When testing this with other online encoders (linked in our README.md), we found that decoding the encoded audio
 resulted in the following:
 
 - the decoder can't detect the VIS code as either Martin M1 or M2
 - the frequencies outputted are WAY too high (~4000 Hz) or WAY too low (~400-500 Hz) - they should ideally be between 1100 Hz and 2300 Hz
 - array index out of bounds errors
 
 Because of these, it's safe to assume that these encoders aren't compatible
 with our decoder, and it's STRONGLY ADVISED to use our encoder with our decoder
 as they are mostly compatible with each other (our encoder only works with Martin M1 FYI).
 
 We also tried directly reading from the audio file itself instead of in real-time, with no luck getting it to work properly.
 
 Commented-out code and testing code (encoder_testing_decoder sketch) is provided as proof.
 **/

import processing.sound.*;
import java.util.Arrays;

SoundFile inputFile;
FFT fft;
ArrayList<Float> frequencies;
ArrayList<Float> times;
int startTime;
int currSample = 0;
int numBands = 512;
//float[] fileData;
float[] spec;

//default argument values:
String INPUTFILENAME = "input/input.wav";
String OUTPUTFILENAME = "output/decoded.png";

PImage output;
boolean done = false;
float currentGlobalTime = 0;
int imgHeight, imgWidth;
float colorTime;

void setup() {
  size(320, 256); //max image resolution for SSTV Martin M1/M2 operating mode encoding/decoding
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
  inputFile.play();
  Sound.volume(0);
  frameRate(5000);
  startTime = millis();
  spec = new float[numBands];
  inputFile.rate(0.5);
}

void draw () {
  if ((inputFile.percent() == 0.0 && millis() >= startTime + 1000) || done) {
    if (!done) {
      //println("Started processing now.");
      noLoop();
      removeLeadingZeros();
      currentGlobalTime = times.get(0);
      //if (!checkHeader()) exit();
      checkHeader();
      int VIS = checkVIS();
      if (VIS != 40 && VIS != 44) {
        //println("Unsupported format. We support only Martin M1/M2");
        exit();
      } else if (VIS == 40) {
        imgHeight = 256;
        imgWidth = 320;
        colorTime = 73.216;
        println("Martin M2 recognized.");
      } else if (VIS == 44) {
        imgHeight =  256;
        imgWidth = 320;
        colorTime = 146.432;
        println("Martin M1 recognized.");
      }
      //Martin M2 Format:
      // Sync is 4.862 ms, G-B-R (in that order) is 73.216 ms respectively
      output = createImage(imgWidth, imgHeight, RGB); //Hard-coding Martin M2 size for now, will change
      output.loadPixels();
      //println("Time: " + currentGlobalTime);
      processScanLines();
      output.updatePixels();
      image(output, 0, 0);
      save(OUTPUTFILENAME);
      //for (int i = 0; i < output.height * output.width; i++) {
      //   println("Red: " + red(output.pixels[i]) + " Blue: " + blue(output.pixels[i]) + " Green: " + green(output.pixels[i]));
      //}
    }
  } else {
    fft.analyze(spec); //DO MORE RESEARCH
    int currPosFrame = inputFile.positionFrame();
    //println("BEFORE: " + currPosFrame);
    frequencies.add(getHighestFreq(spec) * 2);
    //System.out.printf("Freq: %.4f Time: %7f\n", (getHighestFreq(spec) * 2), currPosFrame / 44.1);
    times.add(currPosFrame / 44.1);
    //if (currPosFrame == inputFile.positionFrame()) println("TRUE");
  }
}
void processScanLines() {
  //Martin M2 Format:
  // Sync is 4.862 ms, G-B-R (in that order) is 73.216 ms respectively
  int currPixel = 0;
  //int lines = 0;
  while (currentGlobalTime < (inputFile.duration() * 1000.0)) {
    if (currentGlobalTime + (colorTime * 3) + 5 >= (inputFile.duration() * 1000.0)) break;
    float[] colors = new float[imgWidth * 3];
    float syncFreq = getAvgFreq(4.862, currSample, currentGlobalTime, true); //Advances past the Sync Freq

    for (int i = 0; i < 1000000; i++) { //Forces getting past Sync Freq (if it's there)
      float newFreq = getAvgFreq(0.001, currSample, currentGlobalTime, true);
      if (newFreq > 1300) break;
    }
	
    float porch = getAvgFreq(0.572, currSample, currentGlobalTime, true); //Advances past the Color Sep Freq
    //println("Time " + currentGlobalTime);
    for (int i = 0; i < 3; i++) { //R-G-B happens three times, for same time each
      for (int j = 0; j < imgWidth; j++) {
        float freq = getAvgFreq(colorTime/imgWidth, currSample, currentGlobalTime, true);
        //println(freq + " " + i + " Time: " + currentGlobalTime);
        colors[j + (i * imgWidth)] = (freq - 1500.0) * (256.0 / (2300.0-1500.0));
      }
      float colorSep = getAvgFreq(0.572, currSample, currentGlobalTime, true); //Advances past the Color Sep Freq
      //println("After One Color " + " Time: " + (currentGlobalTime - prevCurrentGT));
      //println("After colors Time: " + (currentGlobalTime - (prevCurrentGT + (73.79 * i))));
    }

    for (int i = 0; i < imgWidth; i++) {
      if (currPixel >= imgWidth * imgHeight) break;
      output.pixels[currPixel] = color(colors[(imgWidth * 2) + i], colors[i], colors[imgWidth + i]);
      //println("Red: " + red(output.pixels[currPixel]) + " Blue: " + blue(output.pixels[currPixel]) + " Green: " + green(output.pixels[currPixel]));
      currPixel++;
    }

    if (currentGlobalTime + (colorTime * 3) + 5 >= (inputFile.duration() * 1000.0)) break;
    boolean broken = false;
    boolean lineBreak = false;
    for (int i = 0; i < 2278; i++) { //Forces getting to Sync Freq (if it's there)
      float newFreq = getAvgFreq(0.01, currSample, currentGlobalTime, true);
      if (newFreq < 1500) {
        broken = true;
        break;
      }
    }

    if (currentGlobalTime + (colorTime * 3) + 5 >= (inputFile.duration() * 1000.0)) broken = true;
    if (!broken) {
      //println("NOT BROKEN");
      currentGlobalTime -= 30;

      while (times.get(currSample) >= currentGlobalTime) currSample--;
      for (int i = 0; i < 2278; i++) { //Forces getting past Sync Freq (if it's there)
        if (currSample >= times.size()) break;
        float newFreq = getAvgFreq(0.01, currSample, currentGlobalTime, true);
        if (i > 1000) lineBreak = true;
        if (newFreq < 1500) {
          //println("FOUND SYNC FREQ)");
          break;
        }
      }
    }
    if (currentGlobalTime + (colorTime * 3) + 5 >= (inputFile.duration() * 1000.0)) break;
    //println("Time: " + currentGlobalTime + " Diff: " + (currentGlobalTime - prev));
    if (lineBreak) currPixel += imgWidth;
    //lines++;
  }
  //println(lines);
}

float getHighestFreq (float[] arr) {
  float highestAmp = 0;
  float highestInd = 0;
  float secondHighest = 0;
  float secondInd = 0;

  float highLeftAmp = 0;
  int highLeftInd = 0;
  float highRightAmp = 0;
  int highRightInd = 0;

  float secondHighLeftAmp = 0;
  int secondHighLeftInd = 0;
  float secondHighRightAmp = 0;
  int secondHighRightInd = 0;

  float interpolatedFreqInd = 0;
  float secondInterFreqInd = 0;

  for (int i = 0; i < numBands - 1; i++) {
    //println(arr[i]);
    if (arr[i] > highestAmp) {
      secondHighest = highestAmp;
      secondInd = highestInd;

      secondHighLeftInd = (int)max(0, secondInd - 1);
      secondHighLeftAmp = arr[secondHighLeftInd];

      secondHighRightInd = (int)min(arr.length - 1, secondInd + 1);
      secondHighRightAmp = arr[secondHighRightInd];

      //------------------------//

      highestAmp = arr[i];
      highestInd = i;

      highLeftInd = max(0, i - 1);
      highLeftAmp = arr[highLeftInd];

      highRightInd = min(arr.length - 1, i + 1);
      highRightAmp = arr[highRightInd];
    }
  }


  float highestAmpSum = highLeftAmp + highestAmp + highRightAmp;
  if (highestAmpSum == 0) interpolatedFreqInd = 0;

  interpolatedFreqInd = ((highRightAmp - highLeftAmp) / highestAmpSum) + highestInd;

  //---------------------------------//

  float secondHighAmpSum = secondHighLeftAmp + secondHighest + secondHighRightAmp;
  if (secondHighAmpSum == 0) secondInterFreqInd = 0;

  secondInterFreqInd = ((secondHighRightAmp - secondHighLeftAmp) / secondHighAmpSum) + secondInd;

  int sr = inputFile.sampleRate();

  float interpolatedFreq = (interpolatedFreqInd * sr) / (numBands * 2);
  float secondInterFreq = (secondInterFreqInd * sr) / (numBands * 2);

  if (interpolatedFreq < 1100 || interpolatedFreq > 2400) return secondInterFreq;
  return interpolatedFreq;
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
    if (frequencies.get(i) > 1800 && frequencies.get(i) < 2000) {
      //println(getHighestFreq(frequencies.get(i)));
      break;
    } else {
      frequencies.remove(i);
      times.remove(i);
      i--;
    }
  }
}

float getAvgFreq(float amountTime, int startSample, float currTime, boolean updateCurrSample) {
  //AmountTime = Amount of time to average
  //startSample = usually currSample
  //currTime = time to start from (usually times.get(currSample))
  //updateCurrSample = if currSample is used. Basically, is it looking forward and not being updated, or updating the counter?
  //println("New one");
  float freqSum = 0;
  int totalNumFreqs = 0;
  //println(times.get(startSample));
  while (times.get(startSample) <= amountTime + currTime) {
    //println(" Time: " + (times.get(startSample)));
    totalNumFreqs++;
    freqSum += frequencies.get(startSample);
    startSample++;
    if (updateCurrSample) currSample++;
    //println("RAN");
  }
  currentGlobalTime += amountTime;
  if (totalNumFreqs == 0) return frequencies.get(startSample);
  //println(numAdd);
  return freqSum / totalNumFreqs;
}

int checkVIS() {
  int VIS = 0;
  float startBit = getAvgFreq(30, currSample, currentGlobalTime, false);
  //println(startBit);
  for (int i = 0; i < 8; i++) {
    float freq = getAvgFreq(30, currSample, currentGlobalTime, true);
    //println("VIS Bit " + i  + " Freq: " + freq);
    if (freq < 1200 && i != 7) {
      VIS += Math.pow(2, i);
      //println(Math.pow(2, i));
    }
  }
  return VIS;
}

boolean checkHeader() {
  float avgH1 = getAvgFreq(300, currSample, currentGlobalTime, true); //First Peak
  //println("SEP");
  float avgMid = getAvgFreq(10, currSample, currentGlobalTime, true);//Middle region
  //println("SEP");
  float avgH2 = getAvgFreq(300, currSample, currentGlobalTime, true);//Third Peak
  //println(avgH1 + " " + avgMid + " " + avgH2);
  //println(currentGlobalTime);
  while (true) { //Get rid of overhang of header on VIS (if it's there)
    float newFreq = getAvgFreq(1, currSample, currentGlobalTime, true);
    if (newFreq < 1400) break;
  }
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
        //println("Argument flag expected a second part, "+debug+" required mode afterwards.");
        //e.printStackTrace();//for debugging
        exit();
      }
    }
  }
  return true;
}
