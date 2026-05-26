[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/B2vtqcJe)
# SSTV encoder and decoder
 
### CZWCMGSSTV

Clayton Zhu, William Chen, Matthew Gultom
       
### Project Description:

Implementing working Slow Scan Television (SSTV) encoders and decoders. 
  
### Instructions:

#### Installation:  

Requires the processing `Sound` library

#### To Run:  

1. Upload image/audio to Encoder/Decoder `data/input` or `data/output`
2. In the sketches folder, run `make encode ARGS="--input <image in data/input> --output <audio in data/output>"`:
3. In the sketches folder, run `make decode ARGS="--input <audio in data/input> --output <image to data/output>"`:


### Resources/ References:

1. List of online decoders and encoders:

- [Online Decoder](https://sstv-decoder.mathieurenaud.fr/): Decoder only, tends to only make outlines of image no matter color encoding
- [Online Decoder and Encoder](https://sstv.bashige.com/): Deocder and Encoder, encoded audio only really works with self, decodes works great for self
- [Online Decoder](https://decipher.wiki/sstv): Decoder only, encodes ok if audio is encoded using above but works fantastically with [this encoder](https://ckegel.github.io/Web-SSTV/encode.html)
- [Online Decoder](https://mrtesssyes.github.io/): Decoder and Encoder, encodes and decodes not very well but widely accepted

2. [SSTV comprehensive guide](https://www.scribd.com/document/517522536/Sstv-Handbook )  

3. [How to Write to a WAV file](https://forum.processing.org/two/discussion/4339/how-to-save-a-wav-file-using-audiosystem-and-audioinputstream-of-javasound.html)  

4. [Sampling and freuqnecy visualized](https://stanford.edu/class/cs101/analog-digital-2.html)

5. [SSTV structure and timings](https://en.wikipedia.org/wiki/Digital_audio), [additional SSTV resources](https://en.wikipedia.org/wiki/WAV)  

6. [Java Documentation for writing to WAV File](https://docs.oracle.com/javase/8/docs/api/javax/sound/sampled/AudioSystem.html)  

7. [Forum for why chunking bytes array doesn't work](https://forums.oracle.com/ords/apexds/post/sanity-check-converting-bytearrayinputstream-to-an-audioinp-1199)

8. [Sync Porch component](https://bruxy.regnet.cz/web/hamradio/EN/a-look-into-sstv-mode)  

9. [Alternate way to read from file](https://www.geeksforgeeks.org/java/play-audio-file-using-java/)

10. [How to deal with phase incontinuity](https://dsp.stackexchange.com/questions/83009/when-concatenating-sine-waves-how-do-i-phase-shift-in-order-to-prevent-pops-c)

### [Link to presentation.md files](PRESENTATION.md)

### [Link to Presentation video](https://drive.google.com/file/d/1ChD8P0TsOaX3MIw-lnrWfi1_jG6_0EaE/view?usp=drive_link)
