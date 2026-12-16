%% 1. Load the practice recording
folder = fileparts(mfilename('fullpath'));
[x,fs] = audioread(fullfile(folder,'..','Resources','practice.wav'));
t = (0:numel(x)-1)/fs;
plot(t,x); xlabel('Time (s)'); ylabel('Amplitude')
%% 2. Check reconstruction with suppression disabled
[y,P,tFrame] = processFrames(x,fs,@(power,noise) ones(size(power)));
maxError = max(abs(y-x))
assert(maxError<1e-10)
%% 3. Look at the speech and noise
bins = 1:(size(P,1)/2+1);
figure
imagesc(tFrame,(bins-1)*fs/size(P,1),10*log10(P(bins,:)+eps))
axis xy; clim(max(10*log10(P(:)+eps))+[-65 0]); colorbar
xlabel('Time (s)'); ylabel('Frequency (Hz)'); title('Frame power (dB)')

