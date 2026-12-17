# Speech Noise Suppressor

A MATLAB App Designer project for reducing steady background noise in single-microphone recordings. Adjust the suppression strength, compare waveforms and spectrograms, and listen to what happens to quieter sounds.

## Listen to the difference

[Before · Noisy WAV](Work/samples/noisy.wav) · [After · Processed WAV](Work/samples/processed.wav) · [Sample generator](Work/samples/makeSamples.m)

The eight-second example starts with three seconds of background noise. A sequence of three synthesized vowel sounds plays twice, with the second pass at half amplitude. Listen for the steady 110 Hz hum between vowels and compare how clearly the quieter sounds come through.

![Input and output spectrograms showing the steady background and two vowel sequences on a shared color scale](Work/samples/comparison.png)

The dashed lines mark the 2.1–2.8 second pause. With the default settings, the processed sample has **13.22 dB less noise power** during that interval. Both panels use the same color scale. This example illustrates attenuation using synthetic sounds. It cannot establish speech intelligibility.

## Run the app

Tested with MATLAB R2026b. Download or clone the repository and set MATLAB's Current Folder to the repository root.

```matlab
cd Work
SpeechNoiseSuppressor
```

1. Click **Load Audio** and open `samples/noisy.wav`.
2. Keep strength at **1.5**, memory at **0.4** and power floor at **0.005**. Set the pause to **2.1–2.8 s**.
3. Click **Process Audio**. Compare the plots and alternate between **Play Original** and **Play Processed**.
4. Try a different strength and process again. Use **Export WAV** to save a 24-bit file under a new name.

For your own WAV, record at least two seconds of background alone at the beginning. Select a separate speech-free pause for the measurement. The app reads the first channel and preserves the sample rate. It processes the recording in memory.

## How it works

[myFrame.m](Work/myFrame.m) splits the recording into approximately 32 ms frames with 50% overlap. A sine window tapers each frame before the FFT. Frames entirely within the first two seconds supply the average noise power $B_k$ for each frequency bin.

[noiseGain.m](Work/noiseGain.m) converts measured bin power $P_{k,m}$ into an amplitude gain.

$$
G_{k,m}=\sqrt{\max\left(\lambda,1-\alpha\frac{B_k}{\max(P_{k,m},\epsilon)}\right)}
$$

Strength $\alpha$ controls subtraction. The power floor $\lambda$ limits attenuation. Memory weights the previous smoothed gain to reduce abrupt changes between frames. Multiplying the complex spectrum by this gain preserves phase. An inverse FFT, a second sine window and weighted overlap-add reconstruct the audio.

## Project results

| Recording | Pause noise reduction | Whole-recording SDR improvement |
| --- | ---: | ---: |
| Included synthetic vowels | 13.22 dB | — |
| Speech mixed with simulated noise | 12.50 dB | 7.56 dB |
| Room microphone | 3.92 dB | No clean reference |

The room recording fell short of the 6 dB goal. A fixed noise estimate can become inaccurate when the background changes. Suppression can also attenuate quiet consonants that share frequencies with noise. Pause reduction measures background power alone. Signal-to-distortion ratio (SDR) compares the waveform against a clean reference.

## Reproduce the included example

Run these commands from Work to regenerate the two sample WAVs and the figure. This replaces the example files.

```matlab
addpath('samples')
makeSamples
```

The [project plan](PROJECT_PLAN.md) describes the original learning exercises. Some standalone experiments use local practice and evaluation recordings, clean references or a parameter-sweep CSV that are outside this repository. The app and included example run independently of those files.
