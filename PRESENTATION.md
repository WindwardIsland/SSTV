This should contain all the information you would present.
Treat this like a slide-deck, with extra information.

Used for planning for now:   

# Technical Details:  

## A description of your technical design. This should include:                                                                
- How you will be using the topics covered in class in the project.                                                            - How you are breaking down the project and who is responsible for which parts.          



# Intended pacing:                                                                                                                                                                                                              A timeline with expected completion dates of parts of the project. (CHANGE THIS!!!!!)                    

# War Plans:  
Audio -> Encoder -> cut out first 44 bytes -> Add initial leader tones(necessary for digital?) -> Resize image according to encoding mode (add to bytes to audio) ->  each grayscale pixel gets mapped to an audio frequency (black -> ~1500 Hz, white -> ~2300 Hz, everything else lands in between proportionally) -> Combine(?) audio freuqency and pixel frequency at that point

- [wav header is 44 bytes](https://en.wikipedia.org/wiki/WAV)
- [2 bytes * (frequency # per second) * seconds in clip](https://en.wikipedia.org/wiki/Digital_audio)
  -  --> For decoding, since Leader tone is 1900 Hz, cut out first 3800 bytes?
- color mapping from comprehensive SSTV guide 

1. Learn more about SSTV encoded structure: purpose of parity bit? How frequency represented in bits? Symbolic and linearly varying?
2. If cannot find info, do {3, 4, 5}:  
3. Listen to encoded audio
4. Link sound to data:
  - Identify different parts: repeated towards front is the leader tone, part after is the parity bit
  - View the data by doing `xxd -b <file>`
5. 
