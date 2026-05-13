# Final Project Proposal

## Group Members:

Clayton Zhu, William Chen, Matthew Gultom
       
# Intentions:

Encode an image into an audio file, decoding from an audio file into an image
    
# Intended usage:

Run a processing sketch from the command line specifiying inputs and outputs with flags. When decoding, use `--output=` to display image
  
# Technical Details:

We intend to encode and decode an image file from an audio file by using changes in frequency. As specified by the SSTV format for encoding, image data is taken and processed, color values are extracted into frequencies, and those frequencies are saved in a file. More specifically:

### SSTV's Parts:

A SSTV transmission is composed of three things, a **header, VIS, and scanlines**.

The *header* is simply two tones before the start of a message, composed of two 300 ms 1900 Hz tones separated by one 1200 Hz tone for 10 ms. 

What follows is the *VIS*, which is composed of one 30 ms start bit at 1200 Hz, then continues with a binary representation of a number that corrisponds to a specific operating mode. This binary is little-endian (first bit = least signifgant), and has a parity bit.

What's more important is the data, which is represented in...

### The Scanlines

This is where the actual data of the image is stored. Every scanline starts with the *sync*, a 1200 Hz tone of 5 ms that establishes that a single row of pixels are being sent. 
   
# Intended pacing:

A timeline with expected completion dates of parts of the project. (CHANGE THIS!!!!!)
