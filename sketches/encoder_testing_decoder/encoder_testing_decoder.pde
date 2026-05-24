import processing.sound.*;
import javax.sound.sampled.*;
import java.io.*;
import java.util.Arrays;
import java.util.Scanner;

SoundFile inputFile;
FFT fft;
int numBands = 512;

//default argument values:
String INPUTFILENAME = "input.wav";
String OUTPUTFILENAME = "decoded.png";

void setup() {
}

void setupAudio() throws UnsupportedAudioFileException, IOException {
  frameRate(2000);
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

  //inputFile = new SoundFile(this, INPUTFILENAME);
  //fft.input(inputFile);  //stream of audio, doesn't work for analyzeSample
  //spec = new float[numBands];

  fft = new FFT(this, numBands); // 44100/2000 bands = 20 Hz

  File filePath = new File(dataPath("") + "/encoded_audios" + "/" + INPUTFILENAME);
  AudioInputStream ais = AudioSystem.getAudioInputStream(filePath); //returns an audio input stream of the indicated encoding

  byte[] bytebuffer = new byte[4]; //stream so does not have to fit all
  float[] floatSamples = new float[2];

  int bytes_read;

  try {
    while ((bytes_read = ais.read(bytebuffer))  != -1) {
      //turn 8 bits into 16 bits
      for (int i = 0; i < bytes_read; i += 2) {
        int low = bytebuffer[i] & 0xFF;
        int high = bytebuffer[i+1];

        short sample16bit = (short) ((high << 8) | low);
        floatSamples[i/2] = (float)sample16bit; //what FFT is supposed to see
      }

      float[] spectrum = FFT.analyzeSample(floatSamples, numBands);
      println("anything");
    }
  }
  catch (Exception e){
    println("crashed");
    e.printStackTrace();
  }

  ais.close();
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
