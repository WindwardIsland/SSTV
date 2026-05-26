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
