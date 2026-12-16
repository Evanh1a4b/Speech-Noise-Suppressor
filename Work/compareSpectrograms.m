%% Stage 6. Run from Work. Keep the clean reference out of the gain rule.
[x,fs] = audioread('../Resources/evaluation.wav');
[s,rate] = audioread('../Resources/evaluationClean.wav');
assert(fs==rate && isequal(size(x),size(s)))
powerFloor = 0.005;
[y,P,t] = myFrame(x,fs,@(p,b) noiseGain(p,b,1.5,0.4,powerFloor));

%% P describes the input. Analyze the reconstructed waveform separately.
unity = @(p,b) ones(size(p));
[~,S,ts] = processFrames(s,fs,unity);
[~,Q,ty] = processFrames(y,fs,unity);
assert(isequal(t,ts,ty) && isequal(size(P),size(S),size(Q)))
bins = 1:size(P,1)/2+1;
f = (bins-1)*fs/size(P,1);
ref = max(P(:));
panels = {S,P,Q};
names = {'Clean reference','Noisy input','Processed output  |  floor 0.005'};

%% A single reference makes 0 dB the noisy recording's peak bin power.
fig = figure('Color','w','Position',[60 60 940 760]);
layout = tiledlayout(fig,3,1,'TileSpacing','compact','Padding','compact');
for k = 1:3
    ax = nexttile(layout);
    dB = 10*log10(max(panels{k}(bins,:)/ref,eps));
    imagesc(ax,t,f,dB)
    axis(ax,'xy')
    clim(ax,[-65 0])
    ylim(ax,[0 5000])
    xlim(ax,[0 numel(x)/fs])
    ylabel(ax,'Frequency (Hz)')
    title(ax,names{k})
end
xlabel(ax,'Time (s)')
cb = colorbar(ax);
cb.Layout.Tile = 'east';
cb.Label.String = 'Power relative to noisy peak (dB)';
if ~isfolder('Results'), mkdir('Results'); end
exportgraphics(fig,'Results/spectrogram-comparison.png','Resolution',135)

%% Check the pause and whole-recording error on the original sample scale.
i = round(2.1*fs)+1:round(2.8*fs);
fprintf('Pause reduction %.2f dB, SDR improvement %.2f dB\n', ...
    20*log10(norm(x(i))/norm(y(i))),20*log10(norm(x-s)/norm(y-s)))
