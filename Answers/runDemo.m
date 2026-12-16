function outputFolder = runDemo()
% Run with Answers as the current folder. Each run saves new files.
here = fileparts(mfilename('fullpath'));
assert(strcmp(which('noiseGain'),fullfile(here,'noiseGain.m')), ...
    'Set Current Folder to Answers before running runDemo.');
inputFile = fullfile(here,'..','Resources','evaluation.wav');
outputRoot = fullfile(here,'Results');
if ~isfolder(outputRoot), mkdir(outputRoot); end
outputFolder = tempname(outputRoot);
mkdir(outputFolder)
outputFile = fullfile(outputFolder,'evaluation-clean.wav');
stats = suppressNoise(inputFile,outputFile,[2.1 2.8],1.5,0.4);
[x,fs] = audioread(inputFile);
[y,rate] = audioread(outputFile);
assert(rate==fs)
[pairCheck,P,t] = processFrames(x,fs,@(p,n) ones(size(p)));
assert(max(abs(pairCheck-x))<1e-10 && length(y)==length(x))
[~,Q] = processFrames(y,fs,@(p,n) ones(size(p)));
bins = 1:(size(P,1)/2+1);
frequency = (bins-1)*fs/size(P,1);
peak = max(10*log10(P(:)+eps));
fig = figure('Name','Original and cleaned speech');
panels = {P,Q};
labels = {'Original','Cleaned'};
for k = 1:2
    subplot(2,1,k)
    imagesc(t,frequency,10*log10(panels{k}(bins,:)+eps))
    axis xy; clim(peak+[-65 0]); colorbar
    title(labels{k}); xlabel('Time (s)'); ylabel('Frequency (Hz)')
end
exportgraphics(fig,fullfile(outputFolder,'spectrograms.png'));
stats.strength = 1.5; stats.memory = 0.4;
writetable(struct2table(stats),fullfile(outputFolder,'measurements.csv'))
fprintf('Saved audio, measurements and figure to %s\n',outputFolder)
end
