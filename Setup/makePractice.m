function dest = makePractice()
% Generate local inputs without replacing existing recordings.
dest = fullfile(fileparts(mfilename('fullpath')),'..','Resources');
if ~isfolder(dest), mkdir(dest); end
source = fullfile(matlabroot,'toolbox','dsp','dsp','samples','speech_dft.wav');
assert(isfile(source),'Missing DSP sample speech_dft.wav. See README for the custom WAV demo.')
[s,fs] = audioread(source);
state = rng;
restore = onCleanup(@() rng(state));
s = s(:,1);
s = s/max(abs(s));
m = floor(numel(s)/2);
for k = 1:2
    rng(k,'twister')
    halves = {s(1:m),s(m+1:end)};
    a = halves{k}; 
    speech = [zeros(3*fs,1); a; zeros(fs,1); 0.5*a];
    t = (0:numel(speech)-1)'/fs;
    n = filter(1,[1 -0.94],randn(size(t)));
    n = 0.03*n/std(n)+0.055*sin(2*pi*(90+10*k)*t);
    names = {'practice','evaluation'};
    clean = fullfile(dest,[names{k} 'Clean.wav']);
    noisy = fullfile(dest,[names{k} '.wav']);
    assert(isfile(clean)==isfile(noisy),'Incomplete pair for %s. Back up the remaining file before regenerating.',names{k})
    if isfile(clean), continue; end
    audiowrite(clean,0.6*speech,fs,'BitsPerSample',24);
    audiowrite(noisy,0.6*speech+n,fs,'BitsPerSample',24);
end
end

