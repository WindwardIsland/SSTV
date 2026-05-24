import processing.sound.*;
import javax.sound.sampled.*;
import java.io.*;
import java.util.Arrays;
import java.util.Scanner;

SoundFile inputFile;
FFT fft;
int numBands = 2048;

//default argument values:
String INPUTFILENAME = "input.wav";
String OUTPUTFILENAME = "decoded.png";

void setup() {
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

  //throws UnsupportedAudioFileException, IOException, LineUnavailableException {
  File filePath = new File(dataPath("") + "/encoded_audios" + "/" + INPUTFILENAME);
  AudioFormat frmt = new AudioFormat(44100, 16, 1, true, true); //16 is the sample bit depth
  AudioInputStream ais = AudioSystem.getAudioInputStream(filePath); //returns an audio input stream of the indicated encoding
  //}

  byte[] bytebuffer = new byte[2048]; //stream so does not have to fit all
  float[] floatSamples = new float[1024];

  int bytes_read = ais.read(bytebuffer);

  while (bytes_read != -1) {
  }

  /*
  try {
   AudioSystem.write(ais, AudioFileFormat.Type.WAVE, filePath);
   println("Wav file saved to " + filePath + ".");
   }
   catch(Exception e) {
   e.printStackTrace();
   }
   */

  FFT.analyzeSample(floatSamples, numBands);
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
