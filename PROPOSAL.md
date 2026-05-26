# Final Project Proposal

## Group Members:

Clayton Zhu, William Chen, Matthew Gultom

# Intentions:

- Encode an image into an audio file
- Decode from an audio file into an image

# Intended usage:

Run a processing sketch (using a makefile with `encode` and `decode` targets) from the command line specifiying inputs and outputs with flags. Use `--input` to specify the file for the inputted audio/image and use `--output` to specify the file for the outputted audio/image.
 
# Technical Details:

We intend to encode and decode an image file from/to an audio file/image by using changes in frequency. As specified by the SSTV format for encoding/decoding, image data is taken and processed, color values are extracted into frequencies, and those frequencies are saved in a file. More specifically:

### SSTV's Parts:

A SSTV transmission is composed of four things, a **header, VIS, scanlines, and sync pulses**.

The *header* is simply two tones before the start of a message, composed of two 300 ms 1900 Hz tones separated by one 1200 Hz tone for 10 ms. 

What follows is the *VIS*, which is composed of one 30 ms start bit at 1200 Hz, then continues with a binary representation of a number that corresponds to a specific operating mode\*\*. This binary is little-endian (first bit = least significant), and has a parity bit.

\*\*There are many operating modes for SSTV, but the two most frequently used and common ones are *Martin M1* (primarily used in Europe) and *Scottie S1* (primarily used in the US). Although they share many similarities in encoding an image, Martin M1 is more suited for higher-quality images, while Scottie S1 is more suited for transmitting radio audio over long distances. Martin M1 also takes a bit longer to encode (a few seconds) than Scottie S1. Martin M1 uses the G-B-R pixel method of encoding, while Scottie S1 uses the R-B-G pixel method. Since we are not intending on sending audio between radio stations (obviously), we are going to incorporate the **Martin M1 operating mode**.

Additionally, operating modes such as Martin M1 and Scottie S1 encode using RGB, meaning frequency (as determined by pixel brightness) is derived from each of the pixel channels' properties. Some modes encode using grayscale instead. Our prototype will encode using grayscale for simplicity, however, our final product will encode using RGB.

*Sync pulses* are specific audio tones (1200 Hz) that either act as markers for when to start a new line of pixels, or contain the VIS. *Horizontal* sync lines are the former, while the *vertical* sync line at the beginning of the audio is the latter.

What's more important is the data, which is represented in...

### The Scanlines

This is where the actual data of the image is stored. Every scanline starts with the *sync*, a 1200 Hz tone of 5 ms that establishes that a single row of pixels are being sent. Then, from left to right (conviently like Processing's image array), each pixel's color information (in our case, the grayscale color) is turned into a frequency between 1500 Hz and 2300 Hz. 

More specifically, the frequency of the encoded pixel should be equal to 1500 + (color/max) * (2300-1500).

These frequencies are put together back-to-back in series, with a *sync* afterwards to signal the new scanline.

## How do we intend on implementing this?

We intend on using the Processing Sound Library and the Java Sound API, which appear to have enough tools to make encoding/decoding possible.

### Encoding

For encoding, we will split the process into three steps. The first will be to take the individual color values of each of the pixels, the second will be to turn each of those color values into the correct frequency, and the third will be to save the combined frequencies into an audio file.

The first step should not be that difficult, as we have done similar things in class with color values. In fact, the pixels[] array of the image only is required to turn grayscale, and then it can be iterated over.

The second and third steps is where it may get challenging. Using the Sin Oscillator, we can change the frequency with the freq() command, play(), time the stop() command with mills(). We then have to save the frequencies, which will be difficult.  

**UPDATE**: The sine waves to later be outputted to the audio file were done manually instead of using the Sin Oscillator class from the Processing Sound Library.

Regarding saving the frequencies:

Using the Java Sound API, we can do the following:
- Use the `AudioFormat` class to define the settings for the audio (sample rate, bits, channels, etc.) that we want to save to a file
- Wrap a raw byte array (which consists of the raw audio data) into an `AudioInputStream`
- We then use the `write()` function of `AudioSystem` to save that audio input stream to a .wav file

### Decoding

For decoding, we will have to do three things: *take frequencies*, *identify scanlines*, and *turn frequencies into image data*. For each of these steps, we will do something distinctly different.

For the first step, we intend to sample the audio file through using the Processing PitchDetector. This will be done through running the PitchDetector at a constant 1000 sample/second rate through the draw() function and frameRate(). At the end, there should be an array of frequencies, which can be used for the next step.

**UPDATE**: The `PitchDetector` class doesn't seem to work very well when there's more than one frequency at a given sample. We instead used the `FFT` class (FFT, Fast Fourier Transform, is an algorithm that converts a signal from the time domain into the frequency domain. This is best exemplified through spectrograms, where you can view waveforms over time based on frequency, with varying colors and their brightness representing amplitude/volume of those frequencies) as it's more accurate in retrieving these frequencies.

For identifying scanlines, one can just loop through the frequency array, looking for scanlines which appear as a 1200 Hz signal flanked by other signals. These should be relatively easy to find, as one can just loop through the frequency array to find it.

From there, the third step, turning frequencies into data, should not relatively be too difficult, as each scanline can be broken up into a series of frequencies one after another, which are themselves the values of the colors for each pixel of the image. If those are extracted, then combining them should re-create the image. 

# Intended pacing:

## Timeline:
- **2026-05-24 (Sunday)**: *At the very least*, we plan to have **all** our code completed - this includes the **SSTV encoder and decoder** (+ spectrogram if time to spare) (not guaranteed to be debugged though)
- **2026-05-25 (Monday)**: We plan to have our video presentation recorded and edited
- **2026-05-26 (Tuesday)**: Video presentation uploaded and final versions of code (debugged) committed by deadline
These can be subject to change, depending on how we're doing with progress.

- Encoding: Clayton
    - Header/VIS
    - WAV header + resizing image to meet SSTV guidelines
    - Converting from grayscale to color
    - Sync pulses (horizontal/vertical)
- Decoding: William/Matthew
- Spectrogram (this is *only* if we have time to spare)

### Encoding Timeline:
1. 5/08 - 5/12: Research SSTV, familiarizing ourselves with different components, and how to work with those component (ie. purpose of header and whether its useful in non-radio, how to denote the mode, what libraries allows us to interact with audio)
2. 5/13 - 5/15: Grayscale prototype, convert pixels into frequencies into samples and written into a WAV file, research how to do color transmission, and appending header to file 
3. 5/16 - 5/18: Add horizontal sync pulses and add other components in the header
4. 5/19: Testing Encoded audio using online decoder
5. 5/20 - 5/23: Patch any bugs found in decoder
6. 5/24 - 5/26: Organize information to present 

### Decoding Timeline:
1. 5/08 - 5/11: Initial research of SSTV and decoding techniques, researched Processing Sound library and tested its functions (as well as helping with resolving questions), additionally set up preliminary Processing sketches and a test function in each to prove that the sound library is installed.
2. 5/12 - 5/15: Started work on decoder, looked at documentation for `PitchDetector` class and found it only works in the `draw()` function, tested code out with audio snippets, added decoding features such as reading the header, retrieving the frequency over a period of time, retrieving the VIS bits of the file, and improving synchronization with respect to current time
3. 5/18 - 5/20: Switched out `PitchDetector` for `FFT` as the former didn't work very well for retrieving more than one frequency in a given sample, implemented sampling directly from audio file, didn't work so tried sampling directly in real-time by playing the audio and having FFT analyze it, and then decoding after
4. 5/20 - 5/26: Finished up most decoder code and debugged, switched between old and new method of sampling/frequency analysis, real-time seems to be working most of the time, however decoded image looked very washed out and smeared. Implemented interpolation (barycentric algorithm) when retrieving frequencies with high amplitudes, frequency results were much better, but image looked smeared. Tried implementing zero-padding, but realized that code would have to be refactored to analyze not in real-time. Cleaned up code and prepped for presentation.
