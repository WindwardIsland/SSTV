/*
Assumptions encoder is making:
1. Decoder uses overlapping windows to handle non-continuous signal
2. Decoder can detect GBR sequentially
3. Regular wav file header does not exist
4. Decoder can handle larger frequency windows

To do:
1. Change timings to match with actual
2. Resize image to Martin M1 
3. Change array size to account for all bytes
*/


import javax.sound.sampled.*;
import java.io.*;
import java.util.Arrays;

void setup() {
  PImage img = loadImage("data/Rem_Wallpaper.jpg");
  int size = img.width * img.height;  //1866240 for this img
  
  ArrayList<short[]> master_sample_list = new ArrayList<>(); //previously app_pixel_sin
  create_master_sample_array(master_sample_list); //master sample array for header
  
  byte[] header_bytes = get_bytes(master_sample_list); //convert header to bytes
  //write in VIS
  
  int[] pixel_frequency = new int[size];
  convert_pixel_to_frequency(img, pixel_frequency);
  master_sample_list.clear(); 
  create_master_sample_array(img, master_sample_list, pixel_frequency);//master sample array for syncs and scanlines
  
  byte[] scanline_and_sync_bytes = get_bytes(master_sample_list); //convert rest to bytes
  
  //then append header_bytes, VIS bytes, and scanline_bytes to one bytestream and write it
  write_to_wav(bytes);
}

void add_vis_bytes(){
  /*
    Add bytes of vis
    The VIS consists of bits of 30 milliseconds in length. The code starts with a start bit at 1,200 Hz, followed by 7 data bits (LSB first; 1,100 Hz for 1, 1,300 Hz for 0). 
    An even parity bit follows, then a stop bit at 1,200 Hz. For example, the bits corresponding the decimal numbers 44 or 32 imply that the mode is Martin M1, whereas the 
    number 60 represents Scottie S1.   

    -bit is not refering to byte, more like a bit of information
    -freqencies -> binary representation (not literally bytes in wav file)
    -binary representation -> decimal (7 bits so max is 127), parity bit is not included
    -the parity bit has to make the number of 1 bits even
  */
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number
  
  double time_for_vis = 0.03; //seconds
  int samples_this_vis = (int)(time_for_vis * (double)samples_per_second); 
  
  short[] sin_wave = new short[samples_this_vis * 10]; 
  short sample;
 
  for (int bit_idx = 0; bit_idx < samples_this_vis; bit_idx++){
      sample = (short)(amplitude * sin(2 * PI * 1900 * ((float)leader_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[leader_idx] = sample;
    }
  
  //also count the number of 1 bits
  //Martin M1 vis: 00110100, followed by parity bit of 1
  return ;
}

void add_one_bit(int samples_this_vis, ){
  return;
}

void add_zero_bit(int samples_this_vis, ){
  return;
}

void add_start_bit(int samples_this_vis, ){
  return;
}

void add_end_bit(int samples_this_vis, ){
  return;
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

int grayscale_to_frequency(int gray){
  int frequency = (int)(1500 + ((float)gray/255.0) * (2300-1500));
  return frequency;
}

void GBR_to_frequency(color c){
  //[SYNC][GGG...][BBB...][RRR...][SYNC]
  //Must change time_per_pixel to 0.457 ms
  //also change sync to 0.4862 ms
  //grayscale but 3x
  
  //Decoder's job to use timings (from mode) to figure out where colors start and end
  return;
}

void create_master_sample_array(ArrayList<short[]> master_sample_list){
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number
  
  double time_for_leader = 0.3; //seconds
  int samples_this_leader = (int)(time_for_leader * (double)samples_per_second);  
  double time_for_break = 0.01; //seconds
  int samples_this_break = (int)(time_for_break * (double)samples_per_second);
  
  short[] sin_wave = new short[samples_this_leader * 2 + samples_this_break]; //writing whole array even though not full
  short sample;
  
  for (int leader_idx = 0; leader_idx < samples_this_leader; leader_idx++){
    sample = (short)(amplitude * sin(2 * PI * 1900 * ((float)leader_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[leader_idx] = sample;
  }
  master_sample_list.add(sin_wave); //add leader part 1
  
  for (int break_idx = 0; break_idx < samples_this_break; break_idx++){
    sample = (short)(amplitude * sin(2 * PI * 1200 * ((float)break_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[break_idx] = sample;
  }
  master_sample_list.add(sin_wave); //add break
  
  for (int leader_idx = 0; leader_idx < samples_this_break; leader_idx++){
    sample = (short)(amplitude * sin(2 * PI * 1900 * ((float)leader_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[leader_idx] = sample;
  }
  master_sample_list.add(sin_wave); //add leader part 2 
} //create master array for header
  

void create_master_sample_array(PImage img, ArrayList<short[]> master_sample_list, int[] pixel_frequency){
  double time_for_pixel = 0.0001; //seconds
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);
  
  int amplitude = 32000; //loudness, arbitrary number
  
  short[] sin_wave = new short[samples_this_pixel]; 
  short sample;
  
  for (int pixel_idx = 0; pixel_idx < pixel_frequency.length; pixel_idx++){ //loop for every pixel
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
} //create master array for scanline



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
