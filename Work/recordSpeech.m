fs = 44100;
bits = 16;
channels = 1;
duration = 20;

record = audiorecorder(fs,bits,channels);
disp('Recording started');

recordblocking(record,duration);

disp('Recording finished')

x = getaudiodata(record);

filename = '../Resources/room1.wav';

assert(~isfile(filename), 'File already exist');
audiowrite(filename,x,fs);

%% 
t = (0:length(x)-1)/fs;

figure 

plot(t,x);
xlabel('Time (s)');
ylabel('Amplitude');
title('Real-world microphone recording');
grid on;

%% 
peak = max(abs(x));
noisePower = mean(x(1:2*fs).^2);
noiseDb = 10*log10(noisePower);