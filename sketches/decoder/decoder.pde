import processing.sound.*;
import java.util.Arrays;

SoundFile inputFile;
FFT fft; //FFT is used to listen to audio and detect which frequency is playing
float currentPos = 0; //current playback position in seconds
ArrayList<Float> frequencies; //stores every frequency detected over time (grows) (# represented in Hz)
ArrayList<Float> times; //stores the exact timestamp for each detected frequency (grows) (# represented in ms)
int startTime; //start time in ms processing started running the sketch
int currSample = 0; //audio sample that is currently being decoded (sample is a specific point in time where freq + amplitude can be measured)
//in our code this basically acts as an index (for both frequencies and times)

int numBands = 2048; //a band in audio is a range of frequencies from a specific part of the frequency spectrum (bass, sub-bass, treble, etc)
float[] spec; //spec is short for spectrum range, and this array basically stores the amplitude of each band, for however many of them there are
//this array needs to be passed into the FFT analyze function for audio processing

//default argument values:
String INPUTFILENAME = "input.wav";
String OUTPUTFILENAME = "decoded.png";

PImage output;
boolean done = false;
float currentGlobalTime = 0; //stores global time in ms while decoding
int imgHeight,imgWidth;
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
  frequencies = new ArrayList<>();
  times = new ArrayList<>();
  fft = new FFT(this, numBands);
  fft.input(inputFile);
  inputFile.play();
  Sound.volume(0);
  frameRate(5000); //arbitrary, set to a high number to process as quickly as possible
  startTime = millis();
  spec = new float[numBands];
}

void draw() {
  if (inputFile.percent() == 0.0 && millis() >= startTime + 1000) { // check to see if the audio file has finished playing / processing
    done = true;
  }

  if (done) { // audio has finished playing and processing
    println("Started processing now."); // now processing THE DATA instead of audio now (frequencies, times, etc)
    noLoop();
    removeLeadingZeros();
    currentGlobalTime = times.get(0);
    //if (!checkHeader()) exit();
    checkHeader();
    int VIS = checkVIS();
    if (VIS != 44) {
       println("Unsupported format. We support only Martin M1"); 
       exit();
    } else {
      imgHeight = 256;
      imgWidth = 320;
       println("Martin M1 recognized."); 
    }
  //Martin M2 Format:
  // Sync is 4.862 ms, G-B-R (in that order) is 73.216 ms respectively
  output = createImage(imgWidth,imgHeight,RGB); //Hard-coding Martin M2 size for now, will change
  output.loadPixels();
  println("Time: " + currentGlobalTime);
  processScanLines();
  output.updatePixels();
  image(output,0,0);
  save(OUTPUTFILENAME);
  //for (int i = 0; i < output.height * output.width; i++) {
  //   println("Red: " + red(output.pixels[i]) + " Blue: " + blue(output.pixels[i]) + " Green: " + green(output.pixels[i]));
  //}
    }
  } else {
    fft.analyze(spec); //DO MORE RESEARCH
    int currPosFrame = inputFile.positionFrame();
    //println("BEFORE: " + currPosFrame);
    frequencies.add(getHighestFreq(spec));
    //System.out.printf("Freq: %.4f Time: %7f\n",  (getHighestFreq(spec)), inputFile.positionFrame() / 44.1);
    times.add(inputFile.positionFrame() / 44.1);
    //if (currPosFrame == inputFile.positionFrame()) println("TRUE");
  }
}

void processScanLines() {
<<<<<<< HEAD
  //Martin M1/M2 Format:
  //Horizontal sync pulse is 4.862 ms, 1200 Hz
  //Scanlines are decoded G-B-R (in that order)
  //(M1) Each scanline channel is 146.432 ms respectively
  //(M2) Each scanline channel is 73.216 ms respectively
  int currPixel = 0;
  int numScanlinePixels = 320;
  float[] colors = new float[320 * 3]; // One scanline is 320 pixels; 3 for RGB (Martin M1/M2)
  float horizSync = 4.862;
  float syncPorch = 0.572;
  float M1ChannelLen = 146.432;
  float channelSepLen = 0.572;
  
  float scanlineLen = horizSync + syncPorch + (M1ChannelLen * 3) + (channelSepLen * 3);
  float totalTime = inputFile.duration() * 1000.0; // duration method returns secs by default; get ms when * 1000
  
  while (currentGlobalTime < totalTime) { 
    //make sure we have at least one full scanline for a full decoded image
    if (currentGlobalTime + scanlineLen >= totalTime) break;
    
    while (currSample < frequencies.size() - 1) { //Forces getting past Horizontal Sync Freq + Sync Porch (if it's there)
      float newFreq = getAvgFreq(1, currSample, currentGlobalTime, true);
      if (newFreq >= 1500) break; // Scanlines are between 1500 and 2300 Hz
    }
    
    for (int i = 0; i < 3; i++) { //G-B-R happens three times, for same time each
      for (int j = 0; j < numScanlinePixels; j++) {
        float freq = getAvgFreq(M1ChannelLen/numScanlinePixels, currSample, currentGlobalTime, true);
        //println(freq + " " + i + " Time: " + currentGlobalTime);
        colors[j + (i * numScanlinePixels)] = (freq - 1500.0) * (256.0 / (2300.0-1500.0));
      }
      float colorSep = getAvgFreq(channelSepLen, currSample, currentGlobalTime, true); //Advances past the Color Sep Freq
    }
    
    while (true) { //Forces getting to Sync Freq (if it's there)
      float newFreq = getAvgFreq(1, currSample, currentGlobalTime, true);
      if (newFreq < 1300) break;
    }
    
    //println(colors);
    for (int i = 0; i < numScanlinePixels; i++) {
      //convert from G-B-R in array to R-G-B for the pixels
      output.pixels[currPixel] = color(colors[(numScanlinePixels * 2) + i], colors[i], colors[numScanlinePixels + i]);
      //println("Red: " + red(output.pixels[currPixel]) + " Blue: " + blue(output.pixels[currPixel]) + " Green: " + green(output.pixels[currPixel]));
      currPixel++;
    }
    float colorSep = getAvgFreq(channelSepLen, currSample, times.get(currSample), true); //Advances past the Color Sep Freq
  }
  
  for (int i = 0; i < numScanlinePixels; i++) { // safety check to see if there are any remaining pixels left
    output.pixels[currPixel] = color(colors[(numScanlinePixels * 2) + i], colors[i], colors[numScanlinePixels + i]);
    currPixel++;
  }
=======
  //Martin M2 Format:
  // Sync is 4.862 ms, G-B-R (in that order) is 73.216 ms respectively
  ArrayList<Integer> seperators = new ArrayList<>();
  for (int i = 1; i < frequencies.size(); i++) {
    if (frequencies.get(i) > 1300 && frequencies.get(i) < 1300) {
       seperators.add(i); 
    }
  }
  println(seperators);
  println(seperators.size());
  int currPixel = 0;
  int lines = 0;
  float prevCurrentGT = currentGlobalTime;
    while (currentGlobalTime < (inputFile.duration() * 1000.0)) {
      if (currentGlobalTime + 226.762 >= (inputFile.duration() * 1000.0)) break;
      float[] colors = new float[imgWidth * 3];
      float syncFreq = getAvgFreq(4.862, currSample, currentGlobalTime, true); //Advances past the Sync Freq
      for (int i = 0; i < 1000000; i++) { //Forces getting past Sync Freq (if it's there)
        float newFreq = getAvgFreq(0.001,currSample, currentGlobalTime, true); 
        if (newFreq > 1300) break;
      }
      //println("Time " + currentGlobalTime);
      for (int i = 0; i < 3; i++) { //R-G-B happens three times, for same time each
        for (int j = 0; j < imgWidth; j++) {
          float freq = getAvgFreq(73.216/imgWidth, currSample, currentGlobalTime, true);
          //println(freq + " " + i + " Time: " + currentGlobalTime);
          colors[j + (i * imgWidth)] = (freq - 1500.0) * (256.0 / (2300.0-1500.0));
        }
        float colorSep = getAvgFreq(0.572, currSample, currentGlobalTime, true); //Advances past the Color Sep Freq
        //println("After One Color " + " Time: " + (currentGlobalTime - prevCurrentGT));
        //println("After colors Time: " + (currentGlobalTime - (prevCurrentGT + (73.79 * i))));
      }
      for (int i = 0; i < 10000; i++) { //Forces getting past Sync Freq (if it's there)
        float newFreq = getAvgFreq(0.01,currSample, currentGlobalTime, true); 
        if (newFreq < 1500) break;
      }
      for (int i = 0; i < imgWidth; i++) {
        if (currPixel >= imgWidth * imgHeight) break;
        output.pixels[currPixel] = color(colors[(imgWidth * 2) + i], colors[i], colors[imgWidth + i]); 
        //println("Red: " + red(output.pixels[currPixel]) + " Blue: " + blue(output.pixels[currPixel]) + " Green: " + green(output.pixels[currPixel]));
        currPixel++;
      }
      lines++;
    }
 println(lines);
>>>>>>> 4efd37d4577be55a976d5f607c1dd091e3342ffb
}

float getHighestFreq (float[] arr) {
  float highestAmp = 0;
  float highestInd = 0;
  float secondHighest = 0;
  float secondInd = 0;
  for (int i = 0; i < numBands; i++) {
    //println(arr[i]);
<<<<<<< HEAD
    if (arr[i] > highestAmp) {
      secondHighest = highestAmp;
      secondInd = highestInd;
      highestAmp = arr[i];
      highestInd = i;
    }
  }
  
  float highestFreq = (highestInd * inputFile.sampleRate()) / numBands;
  float secondHighestFreq = (secondInd * inputFile.sampleRate()) / numBands;
  if (highestFreq < 500 || highestFreq > 2000) { // account for freqs outside of the normal range (500-2000) for SSTV
    return secondHighestFreq; 
=======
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
  //println(times.get(startSample));
  while (times.get(startSample) <= amountTime + currTime) {
    //println(" Time: " + (times.get(startSample)));
     numAdd++;
     avgFreq += frequencies.get(startSample);
     startSample++;
     if (useCurrSample) currSample++;
     //println("RAN");
>>>>>>> 4efd37d4577be55a976d5f607c1dd091e3342ffb
  }
  
  return highestFreq;
}

void removeSilentAudio(ArrayList<Float> freqArr, ArrayList<Float> timeArr) {
  //printFreqArr();
  //exit();
  for (int i = 0; i < freqArr.size(); i++) {
    if (freqArr.get(i) > 500 && freqArr.get(i) < 2000) {
      //println(getHighestFreq(frequencies.get(i)));
      break;
    } else {
      freqArr.remove(i);
      timeArr.remove(i);
      i--;
    }
  }
}

float getAvgFreq(float amountTime, int startSample, float currTime, boolean updateCurrSample) {
  //amountTime = Amount of time to average (this is in ms)
  //startSample = usually currSample
  //currTime = time to start from (usually times.get(currSample))
  //updateCurrSample = if currSample should be updated
  //Basically, is it looking forward in the timeframe and not updating, or incrementing the counter (updating)?

  float freqSum = 0;
  int totalNumFreqs = 0;

  while (startSample < times.size() && times.get(startSample) <= currTime + amountTime) {
    totalNumFreqs++;
    freqSum += frequencies.get(startSample);
    startSample++;
    if (updateCurrSample) currSample++;
  }

  currentGlobalTime += amountTime;
  if (totalNumFreqs == 0) return frequencies.get(startSample);
  return freqSum / totalNumFreqs; // returns average
}

int checkVIS() {
  int VIS = 0;
  //this was just used for looking ahead and debugging to see where the VIS was
  //float startBit = getAvgFreq(30, currSample, currentGlobalTime, false);
  //println(startBit);
  for (int i = 0; i < 8; i++) { // VIS is 8 bits/1 byte in total
    float freq = getAvgFreq(30, currSample, currentGlobalTime, true);
    //println("VIS Bit " + i  + " Freq: " + freq);
    if (freq < 1200) { // 1200 is the mid-range: if freqs < 1200, that counts as 1 in binary; otherwise it's 0
      VIS += Math.pow(2, i);
      println("Added to VIS: " + Math.pow(2, i));
    }
  }
  return VIS;
}

boolean checkHeader() {
  /**while (true) { // there's a bit of a delay for the testing audio file for the leader tones so this just skips past all the unwanted freqs
    float freq = getAvgFreq(1, currSample, currentGlobalTime, true);
    if (freq > 1400) break;
  }**/
  float avgH1 = getAvgFreq(300, currSample, currentGlobalTime, true); //First Peak, this should be around 1900 Hz
  //println("SEP");
  float avgMid = getAvgFreq(10, currSample, currentGlobalTime, true);//Middle region, this should be around 1200 Hz
  //println("SEP");
  float avgH2 = getAvgFreq(300, currSample, currentGlobalTime, true);//Third Peak, this should be around 1900 Hz
  println("Leader1: " + avgH1 + " Mid: " + avgMid + " Leader2: " + avgH2);
  println("Global time: " + currentGlobalTime);

  while (true) { //Get rid of overhang of header on VIS (if it's there)
    float newFreq = getAvgFreq(1, currSample, currentGlobalTime, true);
    //1400 is an arbitrary value, determined from looking at an actual spectrogram (its between 1200 and 1900, and 1200 is when the VIS starts)
    if (newFreq < 1400) break; 
  }

  if ((avgH1 > 1850 && avgH1 < 1950) && (avgMid > 1150 && avgMid < 1250) && (avgH2 > 1850 && avgH2 < 1950)) {
    return true; // check to see if freqs are in the ranges for a typical SSTV header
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
        println("Argument flag expected a second part, "+debug+" required mode afterwards.");
        //e.printStackTrace();//for debugging
        exit();
      }
    }
  }
  return true;
}
