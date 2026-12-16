%% 1. Load evalutation data
[x, fs] = audioread('../Resources/evaluation.wav');
[s, fs2] = audioread('../Resources/evaluationClean.wav');

assert(fs == fs2);
assert(isequal(size(x),size(s)));

%% 2. Noise suppression
strength = 1.5;
memory = 0.4;

gainRule = @(P,n) noiseGain(P,n,strength,memory);

[y, P, times] = myFrame(x, fs, gainRule);

%% 3. Noise reduction
idx = round(2.1*fs)+1:round(2.8*fs);

Pin = mean(x(idx).^2);
Pout = mean(y(idx).^2);

NR = 10*log10(Pin/Pout);

%% 4. Input SDR output SDR and SDR improvement 
SDRin = 10*log10(sum(s.^2)/sum((x-s).^2));
SDRout = 10*log10(sum(s.^2)/sum((y-s).^2));
improvement = SDRout-SDRin;

% Alternative method
% SDRin = 20*log10(norm(s)/norm(x-s));
% SDRout = 20*log10(norm(s)/norm(y-s));

fprintf("Noise reduction: %.2f dB\n", NR);
fprintf("Input SDR: %.2f dB\n", SDRin);
fprintf("Output SDR: %.2f dB\n", SDRout);
fprintf("SDR improvement: %.2f dB\n", improvement);
