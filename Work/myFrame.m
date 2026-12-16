function [y, P, times] = myFrame(x, fs, gainRule, showSpectrum)
if nargin < 4, showSpectrum = true; end
% x: Audio signal
% fs: Sampling frequency 
% H: Hop size 
% N: Frame length
% w: Sine window
% overlap = (N-H)/N x 100%

x = x(:);

N = 2*round(0.016*fs);
H = N/2;

w = sin(pi*((0:N-1)'+0.5)/N);

last = ceil(numel(x)/H)*H;
padded = [zeros(H,1);x;zeros(last-numel(x)+H,1)];
p_index = 1:H:numel(padded)-N+1;
frames = padded((0:N-1)' + p_index);

X = fft(frames.*w); % STFT X[k, m] = Frequency bin index X Time frame index

P = abs(X).^2; % Power spectrum 

x_index = p_index - H;
training = x_index >= 1 & x_index+N-1 <= 2*fs;

noisePower = mean(P(:,training),2);

if showSpectrum
    freq = (0:N/2)*fs/N;

    figure 
    plot(freq,10*log10(noisePower(1:N/2+1)+eps));

    xlabel('Frequency (Hz)');
    ylabel('Noise power (dB)');
    title('Estimated Background Noise Spectrum');

    xlim([0 1000]);
    grid on
end

G = gainRule(P, noisePower);

Y = X.*G;

blocks = real(ifft(Y));
blocks = blocks.*w;

s = zeros(size(padded));
weight = zeros(size(padded));

for k = 1:numel(p_index)
    ii = p_index(k) + (0:N-1);
    s(ii) = s(ii) + blocks(:,k);
    weight(ii) = weight(ii) + w.^2;
end

ii = H+(1:numel(x));
y = s(ii)./weight(ii);
times = (x_index-1+N/2) / fs;
end
