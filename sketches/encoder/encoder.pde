import javax.sound.sampled.*;
import java.io.*;
import java.util.Arrays;

void setup() {
  PImage img = loadImage("data/Rem_Wallpaper.jpg");
  int size = img.width * img.height;  //1866240 for this img

  ArrayList<short[]> all_pixel_sin = new ArrayList<>();
  add_header_frequency(all_pixel_sin);

  int[] pixel_frequency = new int[size];
  convert_pixel_to_frequency(img, pixel_frequency);
  convert_frequency_to_sin(all_pixel_sin, pixel_frequency);
  byte[] bytes = get_bytes(all_pixel_sin);
  write_to_wav(bytes);
}

void add_header_frequency(ArrayList<short[]> all_pixel_sin) {
  //purpose? necessary for non-analog?
  double time_for_pixel = 0.001; //seconds
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);

  int amplitude = 32000; //loudness, arbitrary number
}


int[] convert_pixel_to_frequency(PImage img, int[]pixel_to_frequency) {
  for (int i = 0; i < img.width * img.height; i++) {
    color c = img.pixels[i];
    int red = (int)red(c);
    int green = (int)green(c);
    int blue = (int)blue(c);
    int gray = (int)(0.3 * (float)red + 0.59 * (float)green + 0.11 * (float)blue);


    pixel_to_frequency[i] = grayscale_to_frequency(gray);
  }

  return pixel_to_frequency;
}

/* Color encoding
 -sequential GBR
 -loop through scanline thrice
 -uses YCbCr, where:
 -Y is brightness ie grayscale, Y = 0.3R + 0.59G + 0.1B
 -Cb, difference between blue and brightness, B = B - Y
 -Cr, difference between red and brightness, R = R - Y
 -G can be derived G = Y - 0.51(R-Y) - 0.19(B-Y)
 -recieved with B = (B - Y) + Y, R = ...?
 -How to send sequentially?
 
 */


int grayscale_to_frequency(int gray) {
  int frequency = (int)(1500 + ((float)gray/255.0) * (2300-1500));
  return frequency;
}

void convert_frequency_to_sin(ArrayList<short[]> all_pixel_sin, int[] pixel_frequency) {
  double time_for_pixel = 0.0001; //seconds
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);

  int amplitude = 32000; //loudness, arbitrary number

  for (int pixel_idx = 0; pixel_idx < pixel_frequency.length; pixel_idx++) { //loop for every pixel
    short[] sin_wave = new short[samples_this_pixel];
    short sample;
    for (int sample_idx = 0; sample_idx < samples_this_pixel; sample_idx++) { //loop for every sample in pixel
      sample = (short)(amplitude * sin(2 * PI * pixel_frequency[pixel_idx] * ((float)sample_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx] = sample;
    }
    all_pixel_sin.add(sin_wave);
  }
}

void convert_frequency_to_sin(ArrayList<short[]> sinWave) {
  float time = 0.3; //seconds
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples = (int)(time * (double)samples_per_second);
  
  int amplitude = 32000; //loudness, arbitrary number
  
  
}

byte[] get_bytes(ArrayList<short[]> all_pixel_sin) {
  ArrayList<Byte> bytes_list = new ArrayList<Byte>();
  for (int i = 0; i < all_pixel_sin.size(); i++) {
    for (int j = 0; j < all_pixel_sin.get(i).length; j++) {
      bytes_list.add((byte)(all_pixel_sin.get(i)[j] >> 8));
      bytes_list.add((byte)(all_pixel_sin.get(i)[j] & 0b11111111));
    }
  }

  byte[] bytes = new byte[bytes_list.size()];
  for (int i = 0; i < bytes_list.size(); i++) {
    bytes[i] = bytes_list.get(i);
  }

  return bytes;
}

void write_to_wav(byte[] pcm_data) {
  String filename = "test.wav";
  File sketchpath = new File(dataPath("") + "/" + filename);

  AudioFormat frmt = new AudioFormat(44100, 16, 1, true, true); //16 is the sample bit depth
  AudioInputStream ais = new AudioInputStream(new ByteArrayInputStream(pcm_data), frmt, pcm_data.length / frmt.getFrameSize());
  try {
    AudioSystem.write(ais, AudioFileFormat.Type.WAVE, sketchpath);
    println("Wav file saved to " + sketchpath + ".");
  }
  catch(Exception e) {
    e.printStackTrace();
  }
}
