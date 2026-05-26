# What is SSTV

How do you hear an image?

[Play Local SSTV Audio](../sketches/decoder/data/input/encoded_audio.wav)

SSTV is a method used by radio operators to transmit images over narrow radio bandwidths. It is often used by amatuer
radio operators and the ISS to transmit images by broadcasting radio waves in tasks such as emergency communications in off-grid areas.  

The core mechanism behind SSTV relies on *frequency modulation*. When the signal is received: 
1. We get the freuquency embedded in the signal
2. Map frequency to color for each pixel and color channel
3. Reconstruct the image

# SSTV structure

![SSTV Structure diagram](https://vu2nsb.com/wp-content/uploads/2020/02/Vertical-Interval-Sync.png)  

Terms and functionalities:
1. Header: The header's purpose is to enable radio receivers to recognize an incoming signal as SSTV.It is 
comprised of 2 distinct parts:
	- Leader tone (1900Hz, 300ms): Refering to both 1900Hz blocks
	- Break tone (10Hz, 10ms)

2. VIS: The Vis informs the decoder which mode the image was encoded. It is made up of 10 frequencies.
7 of those frequencies represents the mode through either 1100Hz(1) or 1300Hz(0) in their decimal 
conversion.  
 
Listed below are some different modes, each with their own times and codes:
	- Martin M1 (our case; code=44; 300ms total)
	- Martin M2 
	- Scottie M1
	- P120

3. Sync: The sync is played before every image scanline depending on the mode at 1200Hz. Its purpose is to 
properly align each image scanline.

4. Porch: The porch allows the reciever to adjust to the increase in frequency from the Sync to the channel 
scanlines by playing a shorter 1500Hz signal

![SSTV image scanlines](https://101-things.readthedocs.io/en/latest/_images/martin.png)

5. Channel Scanlines: The scan line takes a frequency and converts it to a color for all pixels in the 
image row over [1500, 2300] Hz.
	- The frequency varies on the pixel's color and how long each color channel is scanned depends
on the mode
	- For color transmission, it is convention to sequentially list the frequencies sequentially 
with Martin M1 following GBR

## Encoder tie-in

To write frequency to file:
1. Get `num_samples = samples_per_second * time_played`
2. Simplified conversion frequency to samples: `sample = amplitude * sin(2 * PI * <freq> * (bit_idx / sampling_rate))`
3. Actual conversion: 
	- `sample = amplitude * sin(phase)`
	- `delta_phase = 2 * PI * freq / sampling_rate` 
	- `phase += delta_phase`

=======
# SSTV scanlines

The scanline scan

# How Did We Implement this?

## Decoder:
For decoding, our approach was based off of *real time frequency reading*. This means that instead of reading the frequency at any given time based off of a specific series of samples within the input audio file, we instead went with *playing the input audio file in real time* and reading the frequency as much as posible.

We did this for two main reasons.
1.  **This would give better results**. The FFT implementation in Processing (which we used to get frequencies), only takes in amounts of samples in powers of two. Because in CD-quality audio, there are *44100 data samples* in a second, using 512 data samples in order to create a result (which our decoder does) only gives around **850 frequency samples per second**. In contrast, with the right framerate, real time sampling with 512 data samples can give **1000 frequency samples per second**.

2. **It actually works**. For some reason, the FFT implementation in Processing which uses raw audio data *doesn't work at all*. It either outputs 0 or frequencies that are too low to be useful. We attempted to make this work for five days, however we ended up switching back to real time frequency reading.

We can split our decoding into two separate sections: *Frequency Reading*, and *Image Decoding*.

### Frequency Reading

Like said before, we read frequencies in *real time*. Around every one millisecond, we run the Processing Sound Library's FFT on the audio stream in order to find the frequency spectrum at that specific time.

From that frequency spectrum, we run a function that finds the frequency with the *highest amplitude* at that specific time and saves that to an array. At the same time, we *save the time* associated with that frequency.

Once we finish reading the audio file, we then transition to the next section.

### Image Decoding

Now that we have all the frequencies and the times, we can start saving stuff to an audio file.

First thing we need to do is to get *to the header*. Some audio files have a little bit of blank space beforehand, which we remove with a specific function. We then actually have to *read the header* and get past it, which is also done.

Next up comes the VIS. For this, we *average the frequency* of the next thirty milliseconds, as those should be a constant frequency. If the result is *below 1200, then the bit there is a zero*. If the frequency is *above 1200, then the bit is a one*. Those bits are used to find a value, and that value is compared to what we recognize. This decoder only supports Martin 1 and Martin 2, so anything with incorrect VIS values are rejected.

After that comes the actual scanlines. For each one, the decoder does the following:

1. It first skips past the first *4.862 ms* (or more) of the audio, as that portion is taken up by the syncronization header. Because the frequency of it *(1200 Hz)* is so much lower than actual data, we can use a loop to get to the end of it.
2. We process the Sync Porch by skipping *0.572 ms*. It just acts like an extra portion of the syncronization header, which we also must skip.
3 For each of the three colors *(G-B-R)*, we read the frequencies up until the color seperation frequency *(1500 Hz)*. That segment is subdivided into having one piece for every pixel in the image width. The frequencies are converted to pixels with the formula of **(freq - 1500.0) * (256.0 / (2300.0-1500.0)** . We then skip *0.572 ms* to go past color separation.
4.*(If Necessary)* Skip to the start of the next syncronization frequency. Mostly not needed, but helps sometimes with syncing.
5. Repeat for 256 scalines in total.

### Limitations

Our decoder only supports Martin 1 and Martin 2. Any attempts to decode other specification will likely fail. Additionally, some encoders can be strange in that they don't encode headers or VIS properly, so they may not decode. 

Also, because of technical limitations and slowness of the Processing FFT, image decoding times are *double* the length of input audio files.


