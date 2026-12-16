# Speech Noise Suppressor project plan

## Goal and setup

Build a one-command MATLAB demo that lowers pause power by at least 6 dB while preserving quiet speech. Budget 24 hours for the six stages and another 3–5 hours for the optional lab. Follow [Start Here](Start%20Here.html) for commands and hints.

Set MATLAB Current Folder to Setup and run `prepareProject`. Work in Work and log observations in Notes.txt. Use Answers for comparisons. The supplied recordings need no regeneration.

## Files by stage

| Stage | Tasks in Work | Evidence |
| --- | --- | --- |
| 1 | Complete inspectRecording.m, then run firstLook.m. | Opening power, pause comparison, waveform and spectrogram |
| 2 | Rebuild the overlap-add loop in a copy of processFrames.m named myFrames.m. Rename its function too. | Reconstruction error and explanation of squared weights |
| 3 | Implement the power subtraction and amplitude floor in noiseGain.m. Run checkMyGain(3). | Baseline and processed practice WAVs from suppressNoise |
| 4 | Add smoothing, run checkMyGain(4) and compare five exports with compareSpeech. | Completed log and frozen parameter pair |
| 5 | Process evaluation.wav once with the selected pair. Repeat on room2.wav when available. | Pause reduction and listening notes for each recording |
| 6 | Complete runDemo.m. | Reproducible WAV, PNG and CSV with settings |
| Optional | Complete myScore.m and compare against scoreSpeech.m. | Plot quiet SDR against pause reduction and report the change from baseline |

## Bundled experiment

Each noisy recording starts with three seconds of background. Estimate the noise spectrum from the first two seconds. Measure a separate pause at 2.1–2.8 seconds. Listen at 3.1–5.0 seconds and 6.8–8.7 seconds. Use practice.wav for tuning and evaluation.wav for the final test. Keep the clean references out of the suppression algorithm. If using the optional lab for selection, score practice before stage 5 and evaluate only after saving your choice.

## Recording protocol

Record two 20–30 second WAV clips with a fan running. Begin with three seconds of room noise, speak normally, pause again, then repeat a sentence quietly. Keep the microphone position fixed within each recording. Record the timestamps of the second pause and quiet sentence. Tune on the first clip and reserve the second for evaluation.

## Build schedule

| Hours | Work | Completion check |
| --- | --- | --- |
| 3 | Plot the waveform and spectrogram. Identify persistent noise bands and mark speech intervals. | Save an annotated figure and the pause times. |
| 4 | Split the waveform into 32 ms frames with 50% overlap. Apply a sine window, FFT, inverse FFT and weighted overlap-add. | With unity gain, maximum absolute reconstruction error is below 1e-10. |
| 5 | Estimate noise power from frames entirely inside the first two seconds. Implement spectral subtraction. | Export a cleaned file with the original sample rate and length. |
| 5 | Tune subtraction strength and temporal smoothing. Listen at matched speech levels. | Record five comparisons and select settings before opening the evaluation file. |
| 4 | Apply the chosen settings to the reserved recording. | Report pause reduction and which quiet words or consonants changed. |
| 3 | Package a one-command MATLAB demo. | Reproduce the WAV, paired spectrograms and measurement table in a fresh session. |

## Gain rule

For measured bin power P, estimated noise power B and strength a, compute the amplitude gain as sqrt(max(0.01, 1 - a B / max(P, eps))). The floor limits attenuation to 20 dB per bin. Blend each gain with the previous smoothed gain using memory m as the previous frame's weight. Multiply the original complex spectrum by this gain to preserve phase.

## Listening and measurement log

Use the same passage for every comparison. Match playback levels on speech and measure the pause on the original processing scale.

| Strength | Memory | Pause reduction (dB) | Quiet words and artifacts |
| --- | --- | --- | --- |
| 0.6 | 0.4 | | |
| 1.5 | 0.4 | | |
| 2.5 | 0.4 | | |
| 1.5 | 0 | | |
| 1.5 | 0.8 | | |

Calculate pause reduction as 10 log10(input pause power / output pause power), using mean squared samples over identical time intervals. Target 6 dB or more and record whether the quiet phrase remains understandable. Document any tradeoff even if the numerical target is met.

## Optional extension · 3–5 hours

On paired clean and noisy practice recordings, compute signal-to-distortion ratio for normal and quiet speech separately. Compare the ranking by quiet-speech fidelity with the ranking by pause reduction. Use the clean reference only for scoring.
