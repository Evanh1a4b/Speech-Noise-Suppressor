function out = runDemo(inputFile,pauseSec)
% From Work: out = runDemo() or out = runDemo('../Resources/room1.wav',[9 11])
% Custom WAVs need two opening seconds of noise and a verified later pause.
here = fileparts(mfilename('fullpath'));
assert(strcmpi(which('noiseGain'),fullfile(here,'noiseGain.m')),'Select Work as Current Folder.')
bundled = nargin==0;
if bundled
    inputFile = fullfile(here,'..','Resources','evaluation.wav');
    pauseSec = [2.1 2.8];
elseif nargin~=2
    error('Supply both a WAV path and [start end] pause times in seconds.')
end
[x,fs] = audioread(inputFile);
x = x(:,1);
validateattributes(pauseSec,{'numeric'},{'real','finite','vector','numel',2})
assert(pauseSec(1)>=2 && pauseSec(2)<=length(x)/fs && pauseSec(2)>pauseSec(1),'Invalid pause interval.')
i = round(fs*pauseSec(1))+1:round(fs*pauseSec(2));
assert(norm(x(i))>0,'Choose a pause with measurable background noise.')

%% Process the first channel with the selected parameters.
strength = 1.5;
memory = 0.4;
powerFloor = 0.005;
[y,P,t] = myFrame(x,fs,@(p,b) noiseGain(p,b,strength,memory,powerFloor));
assert(isequal(size(x),size(y)) && all(isfinite(y)))
stats = struct('source',string(inputFile),'sampleRate',fs,'samples',numel(x), ...
    'strength',strength,'memory',memory,'powerFloor',powerFloor, ...
    'pauseStart',pauseSec(1),'pauseEnd',pauseSec(2), ...
    'pauseReductionDb',20*log10(norm(x(i))/max(eps,norm(y(i)))));
if bundled
    [s,rate] = audioread(fullfile(here,'..','Resources','evaluationClean.wav'));
    assert(rate==fs && isequal(size(s),size(x)))
    stats.inputSDR = 20*log10(norm(s)/max(eps,norm(x-s)));
    stats.outputSDR = 20*log10(norm(s)/max(eps,norm(y-s)));
    stats.improvementDb = stats.outputSDR-stats.inputSDR;
end

%% Save separately on every run. Measurements use pre-export levels.
root = fullfile(here,'Results');
if ~isfolder(root), mkdir(root); end
out = tempname(root);
mkdir(out)
file = fullfile(out,'processed.wav');
stats.exportScale = max(1,max(abs(y))/0.999);
audiowrite(file,y/stats.exportScale,fs,'BitsPerSample',24)
[z,rate] = audioread(file);
assert(rate==fs && isequal(size(z),size(x)) && max(abs(z-y/stats.exportScale))<2e-7)
writetable(struct2table(stats),fullfile(out,'measurements.csv'))

%% Analyze the exported waveform at its original processing level.
[~,Q,ty] = processFrames(z*stats.exportScale,fs,@(p,b) ones(size(p)));
assert(isequal(t,ty))
bins = 1:(size(P,1)/2+1);
f = (bins-1)*fs/size(P,1);
ref = max(P(:));
panels = {P,Q};
labels = {'Noisy input','Processed output'};
fig = figure('Color','w','Position',[40 40 950 560]);
layout = tiledlayout(fig,2,1,'TileSpacing','compact');
for k = 1:2
    ax = nexttile(layout);
    imagesc(ax,t,f,10*log10(max(panels{k}(bins,:)/ref,eps)))
    axis(ax,'xy')
    clim(ax,[-80 0])
    ylim(ax,[0 min(5000,fs/2)])
    xline(ax,pauseSec,'w--')
    ylabel(ax,'Frequency (Hz)')
    title(ax,labels{k})
end
xlabel(ax,'Time (s)')
cb = colorbar(ax);
cb.Layout.Tile = 'east';
cb.Label.String = 'Power relative to input peak bin (dB)';
exportgraphics(fig,fullfile(out,'spectrograms.png'),'Resolution',135)
disp(stats)
disp(out)
end
