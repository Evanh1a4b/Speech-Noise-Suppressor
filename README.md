# Speech noise suppression in MATLAB

How much background noise can a single microphone suppress before quiet speech suffers? This project uses spectral subtraction to reduce steady noise, then measures both pause power and fidelity to clean speech.

| Recording | Sampling rate | Pause reduction | Whole-clip SDR improvement |
| --- | ---: | ---: | ---: |
| Speech with simulated noise | 22,050 Hz | 12.50 dB | +7.56 dB |
| Room microphone | 44,100 Hz | 3.92 dB | No clean reference |

Only the simulated recording met the 6 dB pause target. The room test began with a low background level of about −60.3 dBFS in the measured pause. A fixed noise estimate can become inaccurate when the background changes. These two examples cannot establish performance in other rooms.

![Input and processed evaluation spectrograms with a shared power scale](docs/spectrograms.png)

White dashed lines mark the 2.1–2.8 s measurement interval. Both panels use the input peak as 0 dB. The display covers the first 5 kHz and the algorithm processes the full bandwidth.

## Desktop app

From the repository root in MATLAB, launch the [App Designer application](Work/SpeechNoiseSuppressor.mlapp) with

```matlab
cd Work
SpeechNoiseSuppressor
```

Choose **Load Audio**, select a WAV with two seconds of background at the beginning and enter the start and end of a later noise-only pause. For the generated evaluation recording, use 2.1–2.8 seconds. Click **Process Audio** to compare waveforms and spectrograms. Use the playback controls to listen, then **Export WAV** to save the processed audio. Changing settings clears the previous result. To generate the example recordings first, follow the setup instructions below.

## Alternative programmatic GUI

In MATLAB, set Current Folder to Work and enter `speechLab`. The app opens the generated evaluation recording if available. Otherwise choose **Open WAV**. The first two seconds should contain background noise alone. Use short recordings because the app processes the entire first channel in memory.

Adjust strength, memory and power floor. Check that the pause times cover a later noise-only interval, then click **Process audio**. The pause sets the measurement interval only. Compare both plots and use the playback buttons to check speech clarity. **Save cleaned WAV** exports a new 24-bit file. Choose an unused filename.

The [app source](Work/speechLab.m) uses MATLAB UI components and the same processing functions as the command-line demo.

## Reproduce the demo

Tested on MATLAB R2026b. Start in the project root. Git excludes WAVs and generated run folders. Generating the example pairs requires the DSP System Toolbox sample file `speech_dft.wav`. The custom recording path below skips this dependency.

```matlab
cd Setup
makePractice
prepareProject
% prepareProject switches to Work
checkMyGain(3)
checkMyGain(4)
out = runDemo();
disp(readtable(fullfile(out,'measurements.csv')))
compareSpeech('../Resources/evaluation.wav',fullfile(out,'processed.wav'),[6.8 8.7])
```

The generator skips existing complete pairs. It stops on an incomplete pair to protect your files. Use Work as the current folder and avoid adding Answers to the path because it contains an earlier demo with the same name.

### Use your own recording

From Work, supply a WAV path and a speech-free pause in seconds. The first two seconds must contain only background. The example interval below applies to the original local room recording. Choose times that match your own audio.

```matlab
out = runDemo('../Resources/room1.wav',[9 11]);
```

The demo processes channel one. Each run creates a new folder under Work/Results containing a 24-bit processed.wav, measurements.csv and spectrograms.png. The output keeps the input sample rate and sample count. The CSV records the source path and settings. Measurements use the waveform before any peak scaling for export. Only the default run loads a clean reference for scoring.

## How the suppressor works

1. [myFrame.m](Work/myFrame.m) pads the waveform and divides it into approximately 32 ms frames with a 50% hop. A sine window tapers each frame before the FFT.
2. Average squared FFT magnitudes over frames wholly inside the first two seconds to estimate background power $B_k$ in each frequency bin.
3. [noiseGain.m](Work/noiseGain.m) computes an amplitude gain from measured power $P_{k,m}$. The square root converts a power fraction to an amplitude ratio.

$$
G_{k,m} = \sqrt{\max\left(\lambda, 1-\frac{\alpha B_k}{\max(P_{k,m},\epsilon)}\right)}
$$

4. Smooth the gain across frames, starting with the first measured gain.

$$
\widetilde G_{k,m} = \beta\widetilde G_{k,m-1}+(1-\beta)G_{k,m}
$$

5. Multiply the complex FFT by the smoothed gain to preserve phase. Apply the inverse FFT and sine window, add overlapping frames, divide by accumulated squared window weights and remove padding.

## Parameter choice and limitations

The [practice sweep](docs/practice-floor-sweep.csv) held strength at 1.5 and memory at 0.4. A floor of 0.001 gave the highest quiet SDR (7.31 dB). The selected floor of 0.005 gave 7.21 dB and limited per-bin attenuation to about 23 dB instead of 30 dB. One listener reported similar sound across 0.001, 0.005 and 0.01. Run `floorExperiment` from Work to plot the saved sweep.

[runDemo.m](Work/runDemo.m) measures pause reduction as the input-to-output mean-square ratio in dB. Whole-clip SDR compares clean signal energy with squared reconstruction error, including pauses. Evaluation SDR rose from −2.28 to 5.29 dB. Improved SDR alone cannot establish intelligibility. Evaluation scores were inspected during development, so these results are descriptive. A fresh recording would provide a stronger independent test.

The system processes entire files in memory. It assumes steady noise and can attenuate weak consonants that share frequency bins with interference. A useful follow-up would compare the fixed noise estimate with one updated only during detected pauses.

## Learning materials

See the [initial parameter sweep at a 0.01 floor](docs/practice-settings.csv), [evaluation measurements](docs/evaluation.csv), [room measurements](docs/room.csv) and [three-way spectrogram comparison](docs/spectrogram-comparison.png).

The [project plan](PROJECT_PLAN.md) and [step-by-step workbook](Start%20Here.html) describe the original exercises. Open the HTML locally. Work now contains the implemented demo alongside experiments. Answers preserves earlier reference solutions using a 0.01 default floor. The local room recording and personal notes are excluded from Git.
