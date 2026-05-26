# What is SSTV

How do you hear an image?

[Play Local SSTV Audio](sketches/decoder/data/input/encoded_audio.wav)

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

