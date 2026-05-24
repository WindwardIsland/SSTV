import processing.sound.*;
import java.io.*;
import java.util.Arrays;

SoundFile inputFile;
FFT fft;
int numBands = 2048;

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

  //inputFile = new SoundFile(this, INPUTFILENAME); //Change test later to actually use names.
  fft = new FFT(this, numBands); // 44100/2000 bands = 20 Hz
  //fft.input(inputFile);  //stream of audio, doesn't work for analyzeSample
  frameRate(2000);
  //spec = new float[numBands];

  AudioFormat frmt = new AudioFormat(44100, 16, 1, true, true); //16 is the sample bit depth
  AudioInputStream ais = new AudioInputStream(new ByteArrayInputStream(pcm_data), frmt, pcm_data.length / frmt.getFrameSize());
  try {
    AudioSystem.write(ais, AudioFileFormat.Type.WAVE, sketchpath);
    println("Wav file saved to " + sketchpath + ".");
  }
  catch(Exception e) {
    e.printStackTrace();
  }

  FFT.analyzeSample(fft, numBands);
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
