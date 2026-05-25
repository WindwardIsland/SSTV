# What is SSTV

How do you hear an image?

[Play Local SSTV Audio](sketches/decoder/data/input/encoded_audio.wav)

SSTV is a method used by radio operators to transmit images over narrow radio bandwidths. It is often used by amatuer radio operators and the ISS to transmit images by broadcasting radio waves in tasks such as   

emergency communications in off-grid areas.  

The core mechanism behind SSTV relies on *frequency modulation*. When the signal is received: 
1. We get the freuquency embedded in the signal
2. Map frequency to color for each pixel and color channel
3. Reconstruct the image
