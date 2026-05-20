/*
Assumptions encoder is making:
 1. Decoder uses overlapping windows to handle non-continuous signal
 2. Decoder can detect GBR sequentially
 3. Regular wav file header does not exist/does not matter
 4. Decoder can handle larger frequency windows ~40 Hz
 5. Solely for Martin M1
 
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
  //resize to Martin Size(320, 280)
  img.resize(320, 256);
  int size = img.width * img.height;  //1866240 for this img

  ArrayList<short[]> master_sample_list = new ArrayList<>(); //previously app_pixel_sin
  create_master_sample_array(master_sample_list); //master sample array for header
  print("created samples for header");
  byte[] header_bytes = get_bytes(master_sample_list); //convert header to bytes
  println("-> converted bytes from samples");
  
  short[] VIS_sample_list = get_vis_bytes();//write in VIS
  print("created samples for vis");
  byte[] VIS_bytes = get_bytes(VIS_sample_list);
  println("-> converted bytes from samples");  

  int[] pixel_frequency = new int[size];
  convert_pixel_to_frequency(img, pixel_frequency);
  master_sample_list.clear();
  create_master_sample_array(img, master_sample_list, pixel_frequency);//master sample array for syncs and scanlines
  print("created samples for sync and scanlines");
  byte[] scanline_and_sync_bytes = get_bytes(master_sample_list); //convert rest to bytes
  println("-> converted bytes from scanlines");

  byte[] bytestream = append_bytes_into_array(header_bytes, VIS_bytes, scanline_and_sync_bytes);
  println("appended array");
  write_to_wav(bytestream);
  println("Successfully wrote bytestream");
}

short[] get_vis_bytes() {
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

  double time_for_vis = 0.03; //seconds
  int samples_this_vis = (int)(time_for_vis * (double)samples_per_second);

  short[] sin_wave = new short[samples_this_vis * 10];
  int one_bit_count = 0;

  //do not need to count one bits nor conver to decimal
  add_start_or_end_bits(sin_wave, 0);
  add_zero_bit(sin_wave, 1);
  add_zero_bit(sin_wave, 2);
  add_one_bit(sin_wave, 3);
  one_bit_count += 1;
  add_one_bit(sin_wave, 4);
  one_bit_count += 1;
  add_zero_bit(sin_wave, 5);
  add_one_bit(sin_wave, 6);
  one_bit_count += 1;
  add_zero_bit(sin_wave, 7);

  //parity bit
  if (one_bit_count % 2 == 0) {
    add_zero_bit(sin_wave, 8);
  } else {
    add_one_bit(sin_wave, 8);
  }

  add_start_or_end_bits(sin_wave, 9);


  //also count the number of 1 bits
  //Martin M1 vis: 00110100, followed by parity bit of 1
  return sin_wave;
}

void add_one_bit(short[] sin_wave, int bit_index) {
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number

  double time_for_vis = 0.03; //seconds
  int samples_this_vis = (int)(time_for_vis * (double)samples_per_second);

  for (int bit_idx = bit_index * samples_this_vis; bit_idx < (bit_index+1) * samples_this_vis; bit_idx++) {
    short sample = (short)(amplitude * sin(2 * PI * 1100 * ((float)bit_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[bit_idx] = sample;
  }

  return;
}

void add_zero_bit(short[] sin_wave, int bit_index) {
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number

  double time_for_vis = 0.03; //seconds
  int samples_this_vis = (int)(time_for_vis * (double)samples_per_second);

  for (int bit_idx = bit_index * samples_this_vis; bit_idx < (bit_index+1) * samples_this_vis; bit_idx++) {
    short sample = (short)(amplitude * sin(2 * PI * 1300 * ((float)bit_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[bit_idx] = sample;
  }

  return;
}

void add_start_or_end_bits(short[] sin_wave, int bit_index) {
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number

  double time_for_vis = 0.03; //seconds
  int samples_this_vis = (int)(time_for_vis * (double)samples_per_second);

  for (int bit_idx = bit_index * samples_this_vis; bit_idx < (bit_index+1) * samples_this_vis; bit_idx++) {
    short sample = (short)(amplitude * sin(2 * PI * 1200 * ((float)bit_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[bit_idx] = sample;
  }

  return;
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

int grayscale_to_frequency(int gray) {
  int frequency = (int)(1500 + ((float)gray/255.0) * (2300-1500));
  return frequency;
}

void GBR_to_frequency(color c) {
  //[SYNC][GGG...][BBB...][RRR...][SYNC]
  //Must change time_per_pixel to 0.457 ms
  //also change sync to 0.4862 ms
  //grayscale but 3x

  //Decoder's job to use timings (from mode) to figure out where colors start and end
  return;
}

void create_master_sample_array(ArrayList<short[]> master_sample_list) {
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number

  double time_for_leader = 0.3; //seconds
  int samples_this_leader = (int)(time_for_leader * (double)samples_per_second);
  double time_for_break = 0.01; //seconds
  int samples_this_break = (int)(time_for_break * (double)samples_per_second);

  short[] sin_wave = new short[samples_this_leader * 2 + samples_this_break]; //writing whole array even though not full
  short sample;
  int count = 0;

  for (int leader_idx = 0; leader_idx < samples_this_leader; leader_idx++) {
    sample = (short)(amplitude * sin(2 * PI * 1900 * ((float)leader_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[leader_idx] = sample;
  }
  count += samples_this_leader; //add leader part 1

  for (int break_idx = count; break_idx < count + samples_this_break; break_idx++) {
    sample = (short)(amplitude * sin(2 * PI * 1200 * ((float)break_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[break_idx] = sample;
  }
  count += samples_this_break; //add break

  for (int leader_idx = count; leader_idx < count + samples_this_break; leader_idx++) {
    sample = (short)(amplitude * sin(2 * PI * 1900 * ((float)leader_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[leader_idx] = sample;
  }
  master_sample_list.add(sin_wave); //add leader part 2
} //create master array for header


void create_master_sample_array(PImage img, ArrayList<short[]> master_sample_list, int[] pixel_frequency) {
  double time_for_pixel = 0.4576; //seconds = 146/320
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);

  double time_for_sync = 0.146; //146 ms
  int samples_for_sync = (int)(time_for_sync * (double)samples_per_second);

  int amplitude = 32000; //loudness, arbitrary number

  short[] sin_wave = new short[samples_this_pixel * (img.height * img.width) + img.height * samples_for_sync];
  short sample;
  int count = 0;

  for (int pixel_idx = 0; pixel_idx < pixel_frequency.length; pixel_idx++) { //loop for every pixel
    if (pixel_idx % img.width == 0) {
      for (int sample_idx = count; sample_idx < count + samples_for_sync; sample_idx++) { //loop for every sample in sync
        sample = (short)(amplitude * sin(2 * PI * 1200 * ((float)sample_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
        sin_wave[sample_idx] = sample;
      }
      count += samples_for_sync;
    }


    for (int sample_idx = count; sample_idx < count + samples_this_pixel; sample_idx++) { //loop for every sample in pixel
      sample = (short)(amplitude * sin(2 * PI * pixel_frequency[pixel_idx] * ((float)sample_idx / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx] = sample;
    }
    count += samples_this_pixel;
  }
  master_sample_list.add(sin_wave); //add 1 sync + image scanline
} //create master array for scanline



byte[] get_bytes(ArrayList<short[]> master_sample_list) {
  ArrayList<Byte> bytes_list = new ArrayList<Byte>();
  for (int i = 0; i < master_sample_list.size(); i++) {
    for (int j = 0; j < master_sample_list.get(i).length; j++) {
      bytes_list.add((byte)(master_sample_list.get(i)[j] >> 8));
      bytes_list.add((byte)(master_sample_list.get(i)[j] & 0b11111111));
    }
  }

  byte[] bytes = new byte[bytes_list.size()];
  for (int i = 0; i < bytes_list.size(); i++) {
    bytes[i] = bytes_list.get(i);
  }

  return bytes;
}

byte[] get_bytes(short[] master_sample_list) {
  ArrayList<Byte> bytes_list = new ArrayList<Byte>();
  for (int i = 0; i < master_sample_list.length; i++) {
    bytes_list.add((byte)(master_sample_list[i] >> 8));
    bytes_list.add((byte)(master_sample_list[i] & 0b11111111));
  }

  byte[] bytes = new byte[bytes_list.size()];
  for (int i = 0; i < bytes_list.size(); i++) {
    bytes[i] = bytes_list.get(i);
  }

  return bytes;
}

byte[] append_bytes_into_array(byte[] header_bytes, byte[] VIS_bytes, byte[] scanline_and_sync_bytes){
  byte[] master_byte_stream = new byte[header_bytes.length + VIS_bytes.length + scanline_and_sync_bytes.length];
  //println("master byte leng: " + master_byte_stream.length);
  
  for (int i = 0; i < master_byte_stream.length; i++){
    int count = 0;
    
    for (int header_idx = 0; header_idx <  header_bytes.length; header_idx++){
      master_byte_stream[header_idx] = header_bytes[header_idx];
    }
    count += header_bytes.length;
    
    for (int VIS_idx = 0; VIS_idx < VIS_bytes.length; VIS_idx++){
      //println("master_byte_stream.length: " + master_byte_stream.length);
      //println("VIS_bytes.length: " + VIS_bytes.length);
      master_byte_stream[count + VIS_idx] = VIS_bytes[VIS_idx];
    }
    count += VIS_bytes.length;
    
    for (int scanline_and_sync_idx = 0; scanline_and_sync_idx < scanline_and_sync_bytes.length; scanline_and_sync_idx++){
      master_byte_stream[count + scanline_and_sync_idx] = scanline_and_sync_bytes[scanline_and_sync_idx];
    }
    count += scanline_and_sync_bytes.length;
  }
  
  return master_byte_stream;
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
