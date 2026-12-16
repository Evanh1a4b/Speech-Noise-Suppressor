function out = testRoom()
% Stage 6.2. These times are specific to the original room1 recording.
here = fileparts(mfilename('fullpath'));
[x,fs] = audioread(fullfile(here,'..','Resources','room1.wav'));
assert(iscolumn(x) && numel(x)>=16*fs)
strength = 1.5;
memory = 0.4;
powerFloor = 0.005;
[y,P,t] = myFrame(x,fs,@(p,b) noiseGain(p,b,strength,memory,powerFloor));
assert(isequal(size(x),size(y)) && all(isfinite(y)))
out = fullfile(here,'Results','room1');
if isfolder(out), out = tempname(out); end
mkdir(out)
file = fullfile(out,'processed.wav');
scale = max(1,max(abs(y))/0.999);
audiowrite(file,y/scale,fs,'BitsPerSample',24)
[saved,rate] = audioread(file);
assert(rate==fs && max(abs(saved*scale-y))<2e-7*scale)

% Measure the same samples before export scaling. Only the pause estimates noise.
span = [9 11;3.75 7.5;11.25 16];
region = ["Pause";"Speech 1";"Speech 2"];
levels = zeros(3,2);
for k = 1:3
    i = round(span(k,1)*fs)+1:round(span(k,2)*fs);
    levels(k,:) = 10*log10(mean([x(i) y(i)].^2));
end
stats = table(region,span(:,1),span(:,2),levels(:,1),levels(:,2),levels(:,1)-levels(:,2), ...
    'VariableNames',{'Region','Start_s','End_s','Input_dBFS','Output_dBFS','Drop_dB'});
disp(stats)
writetable(stats,fullfile(out,'measurements.csv'))
fprintf('Input peak %.4f, export scale %.4f, rate %d Hz\n',max(abs(x)),scale,fs)

% Compare the actual reconstructed waveform against the input.
[~,Q,ty] = processFrames(y,fs,@(p,b) ones(size(p)));
assert(isequal(t,ty))
bins = 1:(size(P,1)/2+1);
f = (bins-1)*fs/size(P,1);
ref = max(P(:));
panels = {P,Q};
labels = {'Microphone input','Processed output'};
fig = figure('Color','w','Position',[40 40 950 560]);
layout = tiledlayout(fig,2,1,'TileSpacing','compact');
for k = 1:2
    ax = nexttile(layout);
    imagesc(ax,t,f,10*log10(max(panels{k}(bins,:)/ref,eps)))
    axis(ax,'xy')
    ylim(ax,[0 5000])
    clim(ax,[-80 0])
    xline(ax,span(1,:),'w--')
    title(ax,labels{k})
    ylabel(ax,'Frequency (Hz)')
end
xlabel(ax,'Time (s)')
cb = colorbar(ax);
cb.Layout.Tile = 'east';
cb.Label.String = 'dB relative to input peak bin';
exportgraphics(fig,fullfile(out,'spectrograms.png'),'Resolution',120)
disp(out)
end
