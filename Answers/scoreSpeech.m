function scores = scoreSpeech(clip)
% Run in Work after Stage 4. Compare the same samples at their original level.
assert(ismember(string(clip),["practice","evaluation"]))
folder = fullfile(fileparts(mfilename('fullpath')),'..','Resources');
[x,fs] = audioread(fullfile(folder,[char(clip) '.wav']));
[target,rate] = audioread(fullfile(folder,[char(clip) 'Clean.wav']));
assert(rate==fs && isequal(size(x),size(target)))
n = (length(x)-4*fs)/2;
normal = 3*fs+(1:n);
quiet = 4*fs+n+(1:n);
pauseSamples = round(2.1*fs)+1:round(2.8*fs);
settings = [0 0;0.6 0.4;1.5 0.4;2.5 0.4;1.5 0;1.5 0.8];
values = zeros(size(settings,1),3);
for k = 1:size(settings,1)
    y = processFrames(x,fs,@(P,b) noiseGain(P,b,settings(k,1),settings(k,2)));
    residual = y-target;
    values(k,1) = 20*log10(norm(x(pauseSamples))/max(eps,norm(y(pauseSamples))));
    values(k,2) = 20*log10(norm(target(normal))/max(eps,norm(residual(normal))));
    values(k,3) = 20*log10(norm(target(quiet))/max(eps,norm(residual(quiet))));
end
scores = array2table([settings values],'VariableNames', ...
    {'Strength','Memory','PauseDrop_dB','NormalSDR_dB','QuietSDR_dB'});
disp(scores)
end
