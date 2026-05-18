import javax.sound.sampled.*;
import java.io.*;
import java.util.Arrays;

void setup() {
  PImage img = loadImage("data/Rem_Wallpaper.jpg");
  int size = img.width * img.height;  //1866240 for this img
  
  ArrayList<short[]> master_sample_list = new ArrayList<>(); //previously app_pixel_sin
  add_header_frequency(master_sample_list);
  
  int[] pixel_frequency = new int[size];
  convert_pixel_to_frequency(img, pixel_frequency);
  create_master_sample_array(img, master_sample_list, pixel_frequency); //previously convert_frequency_tosin
  byte[] bytes = get_bytes(master_sample_list);
  write_to_wav(bytes);
}

void add_header_frequency(ArrayList<short[]> master_sample_list){
  //purpose? necessary for non-analog?
  double time_for_pixel = 0.001; //seconds
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);
  
  int amplitude = 32000; //loudness, arbitrary number
  
  
  
  }

int[] convert_pixel_to_frequency(PImage img, int[]pixel_to_frequency){
  for (int i = 0; i < img.width * img.height; i++){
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

"    
After synchronization, the brightness levels for each color component are transmitted in sequence. This typically includes:
    Green level
    Blue level
    Red level
"
Maybe send three different sin waves?

*/


int grayscale_to_frequency(int gray){
  int frequency = (int)(1500 + ((float)gray/255.0) * (2300-1500));
  return frequency;
}

void GBR_to_frequency(color c){
  //[SYNC][GGG...][BBB...][RRR...][SYNC]
  //Must change time_per_pixel to 0.457 ms
  //also change sync to 0.4862 ms
  
  //Decoder's job to use timings (from mode) to figure out where colors start and end
  return;
}

void create_master_sample_array(PImage img, ArrayList<short[]> master_sample_list, int[] pixel_frequency){
  double time_for_pixel = 0.0001; //seconds
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);
  
  int amplitude = 32000; //loudness, arbitrary number
    
  for (int pixel_idx = 0; pixel_idx < pixel_frequency.length; pixel_idx++){ //loop for every pixel
    short[] sin_wave = new short[samples_this_pixel]; 
    short sample;
    for (int sample_idx = 0; sample_idx < samples_this_pixel; sample_idx++){ //loop for every sample in pixel
       sample = (short)(amplitude * sin(2 * PI * pixel_frequency[pixel_idx] * ((float)sample_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
       sin_wave[sample_idx] = sample;
    }
    master_sample_list.add(sin_wave); //add 1 image scanline
    
    if (pixel_idx % img.width == 0){
      double time_for_sync = 0.005; //5 ms
      int samples_for_sync = (int)(time_for_sync * (double)samples_per_second);
      for (int sample_idx = 0; sample_idx < samples_for_sync; sample_idx++){ //loop for every sample in sync
       sample = (short)(amplitude * sin(2 * PI * 1200 * ((float)sample_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
       sin_wave[sample_idx] = sample;
      }
    }
    master_sample_list.add(sin_wave); //add horizontal sync
  }
}

byte[] get_bytes(ArrayList<short[]> master_sample_list){
  ArrayList<Byte> bytes_list = new ArrayList<Byte>(); 
  for (int i = 0; i < master_sample_list.size(); i++){
    for (int j = 0; j < master_sample_list.get(i).length; j++){
      bytes_list.add((byte)(master_sample_list.get(i)[j] >> 8));
      bytes_list.add((byte)(master_sample_list.get(i)[j] & 0b11111111));
    }
  }
  
  byte[] bytes = new byte[bytes_list.size()];
  for (int i = 0; i < bytes_list.size(); i++){
    bytes[i] = bytes_list.get(i);
  }
  
  return bytes; 
}

void write_to_wav(byte[] pcm_data){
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
//
