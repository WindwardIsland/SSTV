# Dev Log:

This document must be updated daily every time you finish a work session.

## Matthew Gultom

### 2026-05-11 - Processing/Java Audio
- ~30 min: Did research through Wikipedia about SSTV
- ~30 min: Did research about outputting audio to a file (.wav) using Processing/Java audio libraries

### 2026-05-12 - More reading up on SSTV encoding
- ~15 min: Decided on incorporating Martin M1 encoding mode for SSTV for simplicity (will do Scottie S1 later)
- ~25 min: Looked into how headers and scanlines are incorporated in SSTV

### 2026-05-13 - Updated proposal file
- ~10 min: Updated proposal markdown file with more clarification on encoding (specifically outputting audio to a file)
- ~15 min: Added more clarification to other things in proposal markdown file
- ~15 min: Cleaned up formatting of presentation file (currently for planning) for readability purposes
- ~20 min: Researched audio sampling and how to accomplish it in Java/Processing using Java Sound API
- ~10 min: Updated proposal markdown file with updated members' tasks
- ~10 min: Updated proposal with clarification on sync pulses in SSTV
- ~10 min: Updated presentation file with link to SSTV Wikipedia page for reference

### 2026-05-14 - More updates to proposal file
- ~10 min: Updated members' tasks in proposal

### 2026-05-15 - Encoding + proposal
- ~25 min: Worked on header function for encoding and overloaded `convert_frequency_to_sin` function (although still not understanding what the individual variables mean)
- ~10 min: Included more tasks for each member (regarding encoding) in `PROPOSAL.md` file
- ~25 min: Researched and tried to understand how to specifically convert frequencies to sine waves (to be outputted to a .wav file), which is needed for the header/leader tones

### 2026-05-18 - Research + spectrogram
- ~15 min: Concluded research on how to convert frequencies to sine waves
- ~25 min: Research on FFT and spectrograms

### 2026-05-19 - More FFT + spectrogram research + initial setup
- ~25 min: More research on FFT and spectrograms + copied over decoder setup to spectrogram since similar

### 2026-05-21 - Update proposal, progress on spectrogram + decoder
- ~15 min: Negotiate planning with other team members and decided that spectrogram is an added bonus if time permits; updated proposal to reflect new tasks for members
- ~25 min: Updated decoder code with modified `parseArgs` fxn (as well as args-related code) taken from `image_processing` CW to handle arguments (`--input` for input .wav file and `--output` for specified file name for decoded image)

### 2026-05-22 - Code update + debugging
- ~20 min: Tried different version of code to see if frequencies would show up differently and correctly, no luck though so far

### 2026-05-24 - Cleaning up code + more debugging
- ~4 hrs: After spending time trying to understand more of William's decoder code, cleaning up everything, and adding comments, decoder still doesn't work. Trying with a 1:55 Martin M1 audio file results in the header not being found apparently...
- ~20 min: Ran into a couple of pipewire (Linux audio driver) issues when running, refactored most of the while loops so that it wouldn't crash all the time, freqs are a bit higher (~200 Hz) higher than before but still low

### 2026-05-25 - Using William's decoder code + more debugging
- ~30 min: Scrapped old code and used William's decoder code instead; decoder slightly works but image is very washed out and wonky, will try interpolating loud frequencies + reading from audio file directly instead of real-time decoding
- ~30 min: Interpolated highest freq and tested, didn't yield that much better results, although leader tone freqs are a bit more accurate
- ~1 hr 15 min: Interpolated second highest freq is tested, leader tone freqs ended up being MUCH more accurate (they were four times in a row while testing!), also tried changing freq limits and # of bands, but little to no improvements in quality
- ~2 hr 30 min: Tried interpolated average freq (both with and without amplitude of freq considered in mind) and modified processScanlines() fxn, but either ran into array index out of bounds errors or just little to no improvement at all; eventually adjusted limits of interpolating highest frequency and image appears to be a bit more detailed now, but still washed out
- ~3 hrs: Tried implementing zero-padding for better frequency analysis, realized that analyzeSample() had to be used which Clayton tested out and proves that nothing gets outputted. This required refactoring our entire code to be offline and not real-time decode, which was too much work for us to do, so we decided to finalize the decoder and move on.
- ~35 min: Added disclaimer in decoder that it is mostly compatible with only our encoder, cleaned up code + removed unused variables, and commented out print statements
- ~30 min: Updated PRESENTATION.md to fix typos, adding other information about SSTV such as different operating modes, image resolution, interpolation in the decoder, etc.
