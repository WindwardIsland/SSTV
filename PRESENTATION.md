This should contain all the information you would present.
Treat this like a slide-deck, with extra information.

Used for planning for now:

# Technical Details:  

## A description of your technical design. This should include:                                                                
- How you will be using the topics covered in class in the project.                                                            
- How you are breaking down the project and who is responsible for which parts.



# Intended pacing:                                                                                                                                                                                                              A timeline with expected completion dates of parts of the project. (CHANGE THIS!!!!!)                    

# War Plans:  

- Main Wikipedia page on SSTV for reference (this is *very* helpful in the planning stage): https://en.wikipedia.org/wiki/Slow-scan_television#Current_systems
## Encoding:  

- Load the image into the encoder 
- cut out first header bytes? -> Add initial leader tones -> Resize image according to encoding mode (add to bytes to audio) 
- each grayscale pixel gets mapped to an audio frequency (black ~1500 Hz, white -> ~2300 Hz, everything else lands in between proportionally) 
- calculate discrete sound units (samples) as sin wave: sample = amplitude * sin(2pi * freq * (sample_index/sample_rate))  
	- [sample (int) -> 16 bit](https://stanford.edu/class/cs101/analog-digital-2.html)
- [wav header is 44 bytes](https://en.wikipedia.org/wiki/WAV)
- [2 bytes * (frequency # per second) * seconds in clip](https://en.wikipedia.org/wiki/Digital_audio)
    -  For decoding, since Leader tone is 1900 Hz, cut out first 3800 bytes?
    -  Sample: Convert frequency and time per pixel into discrete unit
- color mapping from comprehensive SSTV guide 

## Decoding: 

#### How to separate contiguous sin waves with differing frequencies? 
	- Window overlapping
	- SFFT: short FFT, break longer signal into smaller intervals to do higher confidence FFT
- Resolution: frequency_range / # of samples = number of FFT buckets?
	- 44100 samples/second * 0.0456 seconds/pixel = ~2000 samples/pixel
	- 44100 / ~2000 = 20 Hz per bucket (FFT identifies frequencies in 20 Hz intervals)

### Steps in understanding how to do this?
1. Learn more about SSTV encoded structure: purpose of parity bit? How frequency represented in bits? Symbolic and linearly varying?
2. If cannot find info, do steps 3, 4, 5:
3. Listen to encoded audio
4. Link sound to data:
    - Identify different parts: repeated towards front is the leader tone, part after is the parity bit
    - View the data by doing `xxd -b <file>`
5. For encoding/decoding, we could use the [Processing Audio Library](https://processing.org/reference/libraries/sound/index.html) (though this might pose some issues, but preliminary looks aren't too bad)
    - Making the audio can be through the [SinOsc](https://processing.org/reference/libraries/sound/SinOsc.html) class with constantly changed frequencies (though changing the frequency continuously might be a issue). It probably can also make leader tones.
    - Finding the frequency of encoded audio should go through the [PitchDetector](https://processing.org/reference/libraries/sound/PitchDetector.html) library but this requires splitting the audio at specific intervals so this might be tricky. 

# Writing Frequency to Wav, done
Main issue is, how does one save files produced by this? Maybe through changing output devices? idk

**UPDATE**: Using the `outputDevice()` method as part of the Processing Sound library and the Java Sound API (which includes the `AudioSystem` and `TargetDataLine` classes), we can do the following:
- Use `AudioSystem.getLine()` with a `DataLine.Info` object configured for your specific sound card
- Wrap the line in an `AudioInputStream` and use `AudioSystem.write()` to save the incoming bytes into a .wav file
- Basically, we output the device to a sound card on Linux, the Processing program takes the sound card as audio input, and then that can output the audio to a .wav file

Relevant links:
- https://docs.oracle.com/javase/tutorial/sound/capturing.html
- https://docs.oracle.com/javase/tutorial/sound/accessing.html
- https://forum.processing.org/two/discussion/4339/how-to-save-a-wav-file-using-audiosystem-and-audioinputstream-of-javasound.html

We also gotta make sure the audio is being outputted to the correct sound card first, otherwise, we're not able to input the audio

This is just for writing audio to a file
