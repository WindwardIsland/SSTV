/*
import processing.sound.*;

void setup() {
  Sound.list();
}
*/
import java.util.Arrays;

void setup() {
  PImage img = loadImage("data/Rem_Wallpaper");
  println(img.height * img.width);
  
  int size = img.width * img.height; 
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
  int frequency = 1500 + (gray/255) * (2300-1500);
  return frequency;
}

int convert_frequency_to_sin(int frequency){
  double time_for_pixel = 0.1; //
  int samples_per_second = 44100; //CD samples 44100 times per second
  int samples_this_pixel = (int)(time_for_pixel * (double)samples_per_second);
  
  int[] sin_wave = new int[samples_this_pixel]; 
  short sample;
  for (int i = 0; i < sin_wave.length; i++){
     sample = (short)sin_wave[i];
  }
  
  return point;
}
