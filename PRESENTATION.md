# What is SSTV

How do you hear an image?

[Play Local SSTV Audio](sketches/decoder/data/input/encoded_audio.wav)

SSTV is a method used by radio operators to transmit images over narrow radio bandwidths. It is often used by amatuer
 radio operators and the ISS to transmit images by broadcasting radio waves in tasks such as   

emergency communications in off-grid areas.  

The core mechanism behind SSTV relies on *frequency modulation*. When the signal is received: 
1. We get the freuquency embedded in the signal
2. Map frequency to color for each pixel and color channel
3. Reconstruct the image

# SSTV structure

![SSTV Structure diagram](https://vu2nsb.com/wp-content/uploads/2020/02/Vertical-Interval-Sync.png)  

Below are the terms and their functionalities:
1. Header: The header's purpose is to enable radio receivers to recognize an incoming signal as SSTV.It is 
comprised of 2 distinct parts:
	- Leader tone (1900Hz, 300ms): Refering to both 1900Hz blocks
	- Break tone (10Hz, 10ms)
2. 

# How Did We Implement this?

## Decoder:
For decoding, our approach was based off of *real time frequency reading*. This means that instead of reading the frequency at any given time based off of a specific series of samples within the input audio file, we instead went with *playing the input audio file in real time* and reading the frequency as much as posible.

We did this for two main reasons. 
1.  **This would give better results**. The FFT implementation in Processing (which we used to get frequencies), only takes in amounts of samples in powers of two. Because in CD-quality audio, there are *44100 data samples* in a second, using 512 data samples in order to create a result (which our decoder does) only gives around **850 frequency samples per second**. In contrast, with the right framerate, real time sampling with 512 data samples can give **1000 frequency samples per second**. 
 
2. **It actually works**. For some reason, the FFT implementation in Processing which uses raw audio data *doesn't work at all*. It either outputs 0 or frequencies that are too low to be useful. We attempted to make this work for five days, however we ended up switching back to real time frequency reading.

We can split our decoding into two separate sections: Frequency Reading, and Image Decoding.

### Frequency Reading

Like said before, we read frequencies in *real time*. Around every one millisecond, we run the Processing Sound Library's FFT on the audio stream in order to find the frequency spectrum at that specific time. 

From that frequency spectrum, we run a function that finds the frequency with the highest amplitude at that specific time and saves that to an array. At the same time, we save the time associated with that frequency. 

Once we finish reading the audio file, we then transition to the next section.

### Image Decoding

Now that we have all the frequencies and the times, we can start saving stuff to an audio file.

First thing we need to do is to get *to the header*. Some audio files have a little bit of blank space beforehand, which we remove with a specific function. We then actually have to *read the header* and get past it, which is also done.

Next up comes the VIS. For this, we *average the frequency* of the next thirty milliseconds, as those should be a constant frequency. If the result is *below 1200, then the bit there is a zero*. If the frequency is *above 1200, then the bit is a one*. Those bits are used to find a value, and that value is compared to what we recognize. This decoder only supports Martin 1 and Martin 2, so anything with incorrect VIS values are rejected.
