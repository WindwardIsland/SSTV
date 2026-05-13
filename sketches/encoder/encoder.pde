/*
import processing.sound.*;

void setup() {
  Sound.list();
}
*/
import java.util.Arrays;

void setup() {
  PImage img = loadImage("data/Rem_Wallpaper.jpg");
  int size = img.width * img.height;  //1866240 for this img
  
  ArrayList<short[]> all_pixel_sin = new ArrayList<>();
  add_header_frequency(all_pixel_sin);
  
  int[] pixel_frequency = new int[size];
  convert_pixel_to_frequency(img, pixel_frequency);
  convert_frequency_to_sin(all_pixel_sin, pixel_frequency);
}

void add_header_frequency(ArrayList<short[]> all_pixel_sin){
  //purpose? necessary for non-analog?
  double time_for_pixel = 0.0001; //seconds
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
    int gray = (red + green + blue)/3;
    
    
    pixel_to_frequency[i] = grayscale_to_frequency(gray); 
  }
  
  return pixel_to_frequency;
}

int grayscale_to_frequency(int gray){
  int frequency = (int)(1500 + ((float)gray/255.0) * (2300-1500));
  return frequency;
}

/*
int[] convert_frequency_to_sin(int frequency){
  double time_for_pixel = 0.0001; //
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);
  
  int amplitude = 32000; //loudness, arbitrary number
  
  int[] sin_wave = new int[samples_this_pixel]; 
  short sample;
  for (int i = 0; i < samples_this_pixel; i++){
     sample = (short)(amplitude * sin(2 * PI * frequency * ((float)i / (float)samples_per_second))); //standard sin formula, (float)i / (float)samples_per_second) to progress through sin
     sin_wave[i] = sample;
  }
  
  return sin_wave;
}
*/

void convert_frequency_to_sin(ArrayList<short[]> all_pixel_sin, int[] pixel_frequency){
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
    all_pixel_sin.add(sin_wave);
  }
}

/*
  AudioFormat frmt = new AudioFormat(44100, 16, 1, true, true); //16 is the 
  AudioInputStream ais = new AudioInputStream(
    new ByteArrayInputStream(pcm_data), frmt, 
    pcm_data.length / frmt.getFrameSize()
  );

  try {
    AudioSystem.write(ais, AudioFileFormat.Type.WAVE, new 
      File(sketchPath + "/test.wav")
    );
  } 
  catch(Exception e) {
    e.printStackTrace();
  }
}
*/
