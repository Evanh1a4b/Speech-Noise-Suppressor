# Speech noise suppressor

Build a MATLAB program that reduces steady background noise while keeping quiet words understandable. Use this folder for all new code. The only existing files you need are the recordings in the neighboring Resources folder.

## Experiment 1 · Measure the background

Open `inspectRecording.m` in the MATLAB Editor. Run sections 1 and 2 individually with **Run Section**. Look at the waveform before you play the clip. Where does the voice begin? Where does it repeat more quietly?

The sample rate tells you how many measurements represent one second. Sample 1 occurs at time zero. At 22,050 samples per second, the first two seconds contain 44,100 samples. Sample 44,101 belongs to the next interval.

In section 3, fill in the two empty expressions. First extract the opening two seconds. Then compute the mean of the squared amplitudes. Try the idea on the pair `[-1 1]` first. The mean is zero, but both samples carry energy. What should their mean square be?

Run sections 3 and 4 together. The last section compares the opening with a separate pause. A result near 0 dB means the two intervals have similar power. No filtering has happened yet.

Record your observations here.

| Observation | Your result |
| --- | --- |
| First audible speech (s) | |
| Quieter repeat (s) | |
| Opening mean square | |
| Pause relative to opening (dB) | |
| Why might the two values differ? | |

