# Dev Log:

This document must be updated daily every time you finish a work session.

## William Chen

### 2026-05-08
Started work, added devlogs, and explored the processing documentation.

### 2026-05-10
Read the processing documentation a little bit more, and added to the planning document.

### 2026-05-11
Did more research about Processing sound library and tested its functions (as well as helping with resolving questions) Additionally set up preliminary Processing sketches and a test function in each to prove that the sound library is installed.

### 2026-05-12
Did some code organization (caused some issues) and wrote half of the technical details for the proposal (will write the other half tomorrow). Additionally did more investigation on how things can be saved

### 2026-05-13
Started work on decode. Looked at a lot of documentation on the pitchAnalyzer and figured out it only works in the draw() file. Makes decoding more difficult, though it can still be done.

### 2026-05-14
Kept working on decode. Tried for about ~2 hours both in class and ath ome to get it to work with audio snippets, but those don't work for some reason. I then turned most of my code into a strategey that uses the  draw() function at 1000 refreshes/sec. Also added functions that read the header, and a shorter audio file. Took about ~4 hours in total.

### 2026-05-15
More work on decode. Added two new functions, one to get the frequency over a period of time and another to get the VIS bytes of the file. Also improved syncronization by changing how I use the startTime variable. Took around 1 hour.

### 2026-05-18
Switched in function for getting frequency with a fft, and figured out how to get frequencies from there. Doesn't seem like an easy "get highest amplitude" solution would work here though, because audio is layered in complex ways here. Will need to do more research on that.

### 2026-05-20
Tried to implement a different method of sampling, but determined it wasn't worth the sacrifice of precision (because that method had a tradeoff of precision for time interval), which I wanted to avoid. I then did some more testing and changed the removeLeadingZeros function a little, though why the output is 1900 for a lot is still a mystery.

### 2026-05-21
Again tried the direct file method of sampling, but interpolated values to get arbitrary precision out of a limited amount of values. Doesn't work correctly though. May just reduce the number of bands in exchange for number of samples if I can't get anything working.

### 2026-05-22
Worked on a data to frequency converter function. It doesn't work so far, but that is mostly because the amount of saomples isn't large enough, so it forces samples to be used too fast. Took about two hours, though the sampling remains the main issue.

### 2026-05-25
Finished the project. Did some additional testing of things to do to increase the accuracy of the decoder, however those didn't seem to have that much of an effect. Namely, attempting to run back the currentGlobalTime in order to try to look for the sync lines doesn't really work if the program hadn't detected the syncLine in the first place. Additionally, worked on the decoder portion of the presentation and recorded it with the rest of the group. 
