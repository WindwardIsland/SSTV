/*
Assumptions encoder is making:
 1. Decoder uses overlapping windows to handle non-continuous signal
 2. Decoder can detect GBR sequentially
 3. Regular wav file header does not exist/does not matter
 4. Decoder can handle larger frequency windows ~40 Hz
 5. Solely for Martin M1
 
Testing procedure:
  1. Find error via code or visual 
  2. Test for online decoders
  3. Test with MMSSTV by playing audio through VB-Cable //MMSSTV not working
  
To test: 
1. 
 */


import javax.sound.sampled.*;
import java.io.*;
import java.util.Arrays;

//default argument values:
static String INPUTFILENAME = "data/rem.jpg";
static String OUTPUTFILENAME = "encoded_audio.wav";
float phase = 0; 

void setup() {
  parseArgs();
  
  //default argument values:
  PImage img = loadImage(sketchPath("data/input/") + INPUTFILENAME);
  //resize to Martin Size(320, 280)
  img.resize(320, 256);

  int size = img.width * img.height;  //~86000 for this img
  println("width: " + img.width + " | height: " + img.height + " | pixel count: " + size);

  ArrayList<short[]> master_sample_list = new ArrayList<>();
  create_master_sample_array(master_sample_list); //master sample array for header
  //print("created samples for header");
  byte[] header_bytes = get_bytes(master_sample_list); //convert header to bytes
  //println("-> converted bytes from samples");

  short[] VIS_sample_list = get_vis_samples(); //sample array for VIS
  //print("created samples for vis");
  byte[] VIS_bytes = get_bytes(VIS_sample_list); //convert VIS to bytes
  //println("-> converted bytes from samples");

  int[] green_frequency = new int[size]; int[] blue_frequency = new int[size]; int[] red_freuqnecy = new int[size];
  convert_pixel_to_frequency(img, green_frequency, blue_frequency, red_freuqnecy);
  master_sample_list.clear();
  create_master_sample_array(img, master_sample_list, green_frequency, blue_frequency, red_freuqnecy);//master sample array for syncs and scanlines
  //print("created samples for sync and scanlines");
  byte[] scanline_and_sync_bytes = get_bytes(master_sample_list); //convert sync and scanlines to bytes

  //println("-> converted bytes from scanlines"); //debug stops before this

  byte[] bytestream = append_bytes_into_array(header_bytes, VIS_bytes, scanline_and_sync_bytes);
  //println("appended array");
  write_to_wav(bytestream, OUTPUTFILENAME);
  //println("Successfully wrote bytestream");
}

short[] get_vis_samples() {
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

  //do not need to count one bits nor conver to decimal
  add_start_or_end_bits(sin_wave, 0);
  add_zero_bit(sin_wave, 1);
  add_zero_bit(sin_wave, 2);
  add_one_bit(sin_wave, 3);
  add_one_bit(sin_wave, 4);
  add_zero_bit(sin_wave, 5);
  add_one_bit(sin_wave, 6);
  add_zero_bit(sin_wave, 7);
  add_one_bit(sin_wave, 8);   //parity bit
  add_start_or_end_bits(sin_wave, 9);


  //also count the number of 1 bits
  //Martin M1 vis: 00110100, followed by parity bit of 1
  return sin_wave;
}

/*
How to acrue phase:
  Keep track of index / samples_per_second;
  Start index for next sample from there
  -> But different frequencies
  
  so do d_theta = 2pi * freq * 1/sample_rate
  phase += d_theta
  phase
*/

void add_one_bit(short[] sin_wave, int bit_index) {
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number

  double time_for_vis = 0.03; //seconds
  int samples_this_vis = (int)(time_for_vis * (double)samples_per_second);

  for (int bit_idx = 0; bit_idx < samples_this_vis; bit_idx++) {
    short sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[bit_idx + bit_index * samples_this_vis] = sample;
    
    maintain_phase(1100);
  }

  return;
}

void add_zero_bit(short[] sin_wave, int bit_index) {
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number

  double time_for_vis = 0.03; //seconds
  int samples_this_vis = (int)(time_for_vis * (double)samples_per_second);

  for (int bit_idx = 0; bit_idx < samples_this_vis; bit_idx++) {
    short sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[bit_idx + bit_index * samples_this_vis] = sample;
    
    maintain_phase(1300);
  }

  return;
}

void add_start_or_end_bits(short[] sin_wave, int bit_index) {
  int samples_per_second = 44100; //CD samples 44100 times per second
  int amplitude = 32000; //loudness, arbitrary number

  double time_for_vis = 0.03; //seconds
  int samples_this_vis = (int)(time_for_vis * (double)samples_per_second);

  for (int bit_idx = 0; bit_idx < samples_this_vis; bit_idx++) {
    short sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[bit_idx + bit_index * samples_this_vis] = sample;
    
    maintain_phase(1200);
  }

  return;
}

void convert_pixel_to_frequency(PImage img, int[] green_frequency, int[] blue_frequency, int[] red_frequency) {
  for (int i = 0; i < img.width * img.height; i++) {
    color c = img.pixels[i];
    int red = (int)red(c);
    int green = (int)green(c);
    int blue = (int)blue(c);

    green_frequency[i] = green_to_frequency(green);
    blue_frequency[i] =  blue_to_frequency(blue);
    red_frequency[i] = red_to_frequency(red);
  }
}

/*
int grayscale_to_frequency(int gray) {
  int frequency = (int)(1500 + ((float)gray/255.0) * (2300-1500));
  return frequency;
}
*/

int green_to_frequency(int green) {
  //[SYNC][GGG...][BBB...][RRR...][SYNC]
  //Must change time_per_pixel to 0.457 ms
  //also change sync to 0.4862 ms
  //grayscale but 3x
  int frequency  = (int)(1500 + ((float)green/255.0) * (2300-1500));
  return frequency;   //Decoder's job to use timings (from mode) to figure out where colors start and end
}

int blue_to_frequency(int blue) {
  int frequency = (int)(1500 + ((float)blue/255.0) * (2300-1500));
  return frequency;
}

int red_to_frequency(int red) {
  int frequency = (int)(1500 + ((float)red/255.0) * (2300-1500));
  return frequency;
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
    sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[leader_idx] = sample;
    
    maintain_phase(1900);
  }
  count += samples_this_leader; //add leader part 1

  for (int break_idx = 0; break_idx < samples_this_break; break_idx++) {
    sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[break_idx + count] = sample;
    
    maintain_phase(1200);
  }
  count += samples_this_break; //add break

  for (int leader_idx = 0; leader_idx < samples_this_leader; leader_idx++) {
    sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
    sin_wave[leader_idx + count] = sample;
    
    maintain_phase(1900);
  }
  master_sample_list.add(sin_wave); //add leader part 2
} //create master array for header


void create_master_sample_array(PImage img, ArrayList<short[]> master_sample_list, int[] green_frequency, int[] blue_frequency, int[] red_frequency) {
  /*
  **Porch doesn't make a difference in audacity nor decoders
  Towards the start of each scanline, the image is reconstructed
  but gets worse as it progresses through the scanline
    
  */
  
  double time_for_pixel = 0.0004576; //seconds = 146ms/320, more samples per pixel does not help
  int samples_per_second = 44100; //CD samples 44100 times per second
  double samples_this_pixel = (time_for_pixel * (double)samples_per_second); //samples before casting: 20.180 | samples after casting: 20 | losing 57.6 samples per channel scanline

  double time_for_sync = 0.004862; //4.8 ms
  double samples_for_sync = (time_for_sync * (double)samples_per_second);
  
  double time_for_sync_porch = 0.000572; //seconds
  double samples_for_sync_porch = (time_for_sync_porch * (double)samples_per_second);


  int amplitude = 32000; //loudness, arbitrary number

  short[] sin_wave = new short[(int)(3 * samples_this_pixel * (img.height * img.width) + img.height * samples_for_sync + img.height * 4 * samples_for_sync_porch)];
  //short[] sin_wave = new short[3 * samples_this_pixel * (img.height * img.width) + img.height * samples_for_sync];
  short sample;
  int count = 0;

  //iterate by row
  for (int row = 0; row < img.height; row++) {
    for (int sample_idx = 0; sample_idx < (int)samples_for_sync; sample_idx++) { //loop for every sample in sync
      sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx + count] = sample;
    
      maintain_phase(1200);
    } //sync pulse
    count += (int)samples_for_sync;
    

    for (int sample_idx = 0; sample_idx < (int)samples_for_sync_porch; sample_idx++) { //loop for every sample in sync
      sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx + count] = sample;
    
      maintain_phase(1500);
    } //sync porch
    count += (int)samples_for_sync_porch;

    
    for (int sample_idx = 0; sample_idx < (int)(samples_this_pixel * img.width); sample_idx++) { //loop through all samples for pixels this scanline
      sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx + count] = sample;
    
      maintain_phase(green_frequency[(int)(row * img.width + sample_idx / samples_this_pixel)]);
    } //green
    count += (int)(samples_this_pixel * img.width);
    

    for (int sample_idx = 0; sample_idx < (int)samples_for_sync_porch; sample_idx++) { //loop for every sample in sync
      sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx + count] = sample;
    
      maintain_phase(1500);
    } //Separator pulse 1
    count += (int)samples_for_sync_porch;

    
    for (int sample_idx = 0; sample_idx < (int)(samples_this_pixel * img.width); sample_idx++) { //loop through all samples for pixels this scanline
      sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx + count] = sample;
    
      maintain_phase(blue_frequency[(int)(row * img.width + sample_idx / samples_this_pixel)]);
    } //blue
    count += (int)(samples_this_pixel * img.width);
    

    for (int sample_idx = 0; sample_idx < (int)samples_for_sync_porch; sample_idx++) { //loop for every sample in sync
      sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx + count] = sample;
    
      maintain_phase(1500);
    } //Separator pulse 2
    count += (int)samples_for_sync_porch;

    
    for (int sample_idx = 0; sample_idx < (int)(samples_this_pixel * img.width); sample_idx++) { //loop through all samples for pixels this scanline
      sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx + count] = sample;
    
      maintain_phase(red_frequency[(int)(row * img.width + sample_idx / samples_this_pixel)]);
    } //red
    count += (int)(samples_this_pixel * img.width);
    

    for (int sample_idx = 0; sample_idx < (int)samples_for_sync_porch; sample_idx++) { //loop for every sample in sync
      sample = (short)(amplitude * sin(phase)); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
      sin_wave[sample_idx + count] = sample;
    
      maintain_phase(1500);
    } //Separator pulse 3
    count += (int)samples_for_sync_porch;
  }
  master_sample_list.add(sin_wave); //add 1 sync + image scanline + 4 porch/separator
  
  //short[] filler = new short[44100];
  //master_sample_list.add(filler);
} //create master array for scanline

void maintain_phase(int target_freq){
  double delta_phase = 2.0 * PI * (double)target_freq / 44100.0; //44.1 KHz is samples per second
  phase += delta_phase;
  
  if (phase >= 2 * PI){
    phase =- 2 * PI;
  }
}

byte[] get_bytes(ArrayList<short[]> master_sample_list) {
  //println("Passed call ckpt"); //passed

  ArrayList<Byte> bytes_list = new ArrayList<Byte>();
  for (int i = 0; i < master_sample_list.size(); i++) {
    for (int j = 0; j < master_sample_list.get(i).length; j++) {
      bytes_list.add((byte)(master_sample_list.get(i)[j] & 0b11111111));
      bytes_list.add((byte)(master_sample_list.get(i)[j] >> 8));
    }
  } //more than 512 Mb?
  //println("Passed ArrayList ckpt"); //failed

  byte[] bytes = new byte[bytes_list.size()];
  for (int i = 0; i < bytes_list.size(); i++) {
    bytes[i] = bytes_list.get(i);
  }

  //println("Passed byte ckpt"); //failed

  return bytes;
}

byte[] get_bytes(short[] master_sample_list) {
  ArrayList<Byte> bytes_list = new ArrayList<Byte>();
  for (int i = 0; i < master_sample_list.length; i++) {
    bytes_list.add((byte)(master_sample_list[i] & 0b11111111));
    bytes_list.add((byte)(master_sample_list[i] >> 8));
  }

  byte[] bytes = new byte[bytes_list.size()];
  for (int i = 0; i < bytes_list.size(); i++) {
    bytes[i] = bytes_list.get(i);
  }

  return bytes;
}

byte[] append_bytes_into_array(byte[] header_bytes, byte[] VIS_bytes, byte[] scanline_and_sync_bytes) {
  byte[] master_byte_stream = new byte[header_bytes.length + VIS_bytes.length + scanline_and_sync_bytes.length];
  //println("master byte leng: " + master_byte_stream.length);

  System.arraycopy(header_bytes, 0, master_byte_stream, 0, header_bytes.length);
  System.arraycopy(VIS_bytes, 0, master_byte_stream, header_bytes.length, VIS_bytes.length);
  System.arraycopy(scanline_and_sync_bytes, 0, master_byte_stream, header_bytes.length + VIS_bytes.length, scanline_and_sync_bytes.length);

  return master_byte_stream;
}


void write_to_wav(byte[] pcm_data, String OUTPUTFILENAME) {
  //must rewrite to not have OOM err but
  //cannot chunk because AudioInputStream expects the length; once it writes it also closes the file for further writing

  File sketchpath = new File(sketchPath("data/output/") + OUTPUTFILENAME);

  AudioFormat frmt = new AudioFormat(44100, 16, 1, true, false); //16 is the sample bit depth, last-true is big endian should be false
  AudioInputStream ais = new AudioInputStream(new ByteArrayInputStream(pcm_data), frmt, pcm_data.length / frmt.getFrameSize());
  try {
    AudioSystem.write(ais, AudioFileFormat.Type.WAVE, sketchpath);
    println("Wav file saved to " + sketchpath + ".");
  }
  catch(Exception e) {
    e.printStackTrace();
  }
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
