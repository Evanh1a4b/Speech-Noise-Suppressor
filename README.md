# Speech Noise Suppressor

A MATLAB project for reducing steady background noise in single-microphone speech recordings. The central question is how much fan noise can be removed before quiet words become harder to understand.

**Status** · Project planning and initial experiments. This repository currently contains the [project plan](PROJECT_PLAN.md). The implementation and recordings are being developed locally.

## How it works

1. Learn the background power spectrum from two seconds of room noise at the beginning of a WAV file.
2. Analyze overlapping 32 ms frames with the FFT. Estimate how much of each frequency bin belongs to speech.
3. Reduce the amplitude of noise-dominated bins, smooth the gain over time, and retain the original phase.
4. Reconstruct the waveform with an inverse FFT and weighted overlap-add.

## How success will be measured

The target is at least **6 dB of noise-power reduction** in a separate pause while keeping a quietly spoken sentence understandable. A comparison at matched speech levels will help identify lost consonants and metallic artifacts.

The planned demonstration includes a cleaned WAV, before-and-after spectrograms on the same color scale, and a table of measurements. The first version assumes a steady background and a speech-free opening.

[Read the 24-hour build plan and evaluation procedure](PROJECT_PLAN.md)
