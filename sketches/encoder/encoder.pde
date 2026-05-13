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
  int[] frequency_pixel_list = new int[size];
  convert_pixel_to_frequency(img, frequency_pixel_list);
}

int[] convert_pixel_to_frequency(PImage img, int[]frequency_pixel_list){
  for (int i = 0; i < img.width * img.height; i++){
    color c = img.pixels[i];
    int red = (int)red(c);
    int green = (int)green(c);
    int blue = (int)blue(c);
    int gray = (red + green + blue)/3;
    
    
    frequency_pixel_list[i] = grayscale_to_frequency(gray); 
  }
  
  return frequency_pixel_list;
}

int grayscale_to_frequency(int gray){
  int frequency = (int)(1500 + ((float)gray/255.0) * (2300-1500));
  return frequency;
}

int[] convert_frequency_to_sin(int frequency){
  double time_for_pixel = 0.0001; //
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);
  
  int amplitude = 32000; //loudness, arbitrary
  
  int[] sin_wave = new int[samples_this_pixel]; 
  short sample;
  for (int i = 0; i < samples_this_pixel; i++){
     sample = (short)(amplitude * sin(2 * PI * frequency * ((float)i / (float)samples_per_second))); //standard sin formula, 
     sin_wave[i] = sample;
  }
  
  return sin_wave;
}
