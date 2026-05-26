# Dev Log:

This document must be updated daily every time you finish a work session.

## Clayton Zhu

### 2026-05-08 - Setup  

Planning how to get frequencies, readme

### 2026-05-10 - Research/Technical Planning  

5 min: Upadted Proposal  

45 min: Research digital audio data representation, reading wikipedia on wav and audio, planning technical details

### 2026-05-11 - Technical Planning/Coding

35 min: Considering Matthew's plan to convert freuqnecy into bytes, read through processing docu   

25 min: Used different approach to convert frequency into bytes, provided foundation in code

### 2026-05-12 - Research/Coding

30 min: Researching how amplitude and samples are related, searching whether sin wave can be cut abruptly

20 min: Finished freq-> sin function, amp and sample rate are constants, loop through all samples in all pixels

### 2026-05-13 - Research/Coding

25 min: Researching how to write into wav file, looking at documentation for `AudioFormat`, `AudioInputStream`, `AudioSystem.write`  

20 min: Converting short[]->byte[], and how to turn arraylist into 1 big array

### 2026-05-14 - Research/Coding

15 min: making compatible byte stream into `AudioInputStream`  

20 min: Researching multi-color transmission

### 2026-05-15 - Research/Teaching

15 min: Teaching groupmate how frequency-> sin works

### 2026-05-16 - Research/Coding

60 min: Researching how FFT tells samples from different sin wave samples apart, overlapping windows, and increase samples per sin wave for proper FFT

10 min: Added the horizontal sync pulse

### 2026-05-17 - Proposal/Planning

10 min: Detailed proposal for encoding with testing 

20 min: Planned for how to implement color transmission through regular, sequential color transmission

### 2026-05-18 - Coding

30 min: Looking at VIS description and researching binary representation vs byte, purpose of parity bit, and more

30 min: refactoring previous code to enable VIS insertion

### 2026-05-19 - Coding

45 min: Finishing VIS, debugging Array Out of Bounds error, and VIS helper functions

30 min: Rewrote functions to make VIS bytes and other bytes compatible


### 2026-05-20 - Coding

10 min: Test if increasing heap mem solves OOM, failed

10 min: Debug print statements, arraylist OOM

10 min: Research using different type of input streams

20 min: Tried garbage cleaning before OOM error

20 min: Testing encoded audio against several different encoders and decoders

20 min: Implementing color transmission and debugging wrong decoded image

### 2026-05-21 - Coding

20 min: Reading through code for error

10 min: Rewriting indexing  

30 min: View encoded SSTV audio files through audacity

60 min: Using MMSSTV and VB Cable to get baseline decoder, legacy software conflicts with hardware, learning MMSSTV template and stats

### 2026-05-22 - Testing

20 min: Testing decoder with cases such as less amplitude and more samples to debug only left side of decoded working

40 min: Debugging encoder by looking at porch vs porchless in audacity, and testing with decoders

### 2026-05-23 - Testing

40 min: Research how to read and manipulate sound to test encoder

### 2026-05-24 - Coding

30 min: Found encoder was writing in big-endian, supposed to be other way

60 min: Attempting to debug why decoder suddenly didn't work with encoder anymore

60 min: Researched way to do offline decoding separate from our decoder by reading documentation and forums for inputs, outputs, and streams | figuring out try throws | debugged why nothing was happening after analyzeSample()

70 min: Researched phase acumulation through forums and wikis, Tried to understand logic, implementing into encoder

20 min: Wrote wrong freq for header, fixed rounding error, encoder now works for all decoders

### 2026-05-25 - debugging, presenting

40 min: Attempting to run decoder from William's branch, nullpointerexception, and sound library issues because of OneDrive

80 min: Tried debugging older decoder, identified potential issue of 1024 bands causing 25 pixels to be processed simulatneously, researched zero-padding

40 min: Writing presentation.md, incorporating non-file teachings

120 min: Writing up presentation.md, planning for presentation, presenting
