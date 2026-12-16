function [y, P, times] = processFrames(x,fs,gainRule)
% Analyze one mono column, apply a supplied gain rule, and overlap-add.
x = x(:);
assert(numel(x)>=2*fs,'Need at least two seconds of audio.');

% N: Frame length
% H: Hop size = N(1-overlap ratio) 
% w: Sine window w[n] = sin(pi(n+0.5)/N)
% Frame duration = 32ms

N = 2*round(0.016*fs); % About 32 ms, always even.
H = N/2;
w = sin(pi*((0:N-1)'+0.5)/N);
last = ceil(numel(x)/H)*H;
padded = [zeros(H,1); x; zeros(last-numel(x)+H,1)];
starts = 1:H:numel(padded)-N+1;
frames = padded((0:N-1)' + starts);
X = fft(frames.*w);
P = abs(X).^2;
firstSample = starts-H;
training = firstSample>=1 & firstSample+N-1<=2*fs;
noisePower = mean(P(:,training),2);
G = gainRule(P,noisePower);
assert(isreal(G) && all(isfinite(G(:))),'Check your gain for NaNs or complex values.');
blocks = real(ifft(X.*G)).*w;
s = zeros(size(padded));
weight = s;
for k = 1:numel(starts)
    ii = starts(k)+(0:N-1);
    s(ii) = s(ii)+blocks(:,k);
    weight(ii) = weight(ii)+w.^2;
end
ii = H+(1:numel(x));
y = s(ii)./weight(ii);
times = (firstSample-1+N/2)/fs;
end
