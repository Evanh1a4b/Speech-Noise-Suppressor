function makeSamples
% Run from Work with addpath('samples'); makeSamples
dest = fileparts(mfilename('fullpath'));
fs = 22050;
rng(12,'twister')
t = (0:8*fs-1)'/fs;
s = zeros(size(t));
formants = [730 1090 2440;270 2290 3010;300 870 2240];
for k = 1:6
    start = 3+(k-1)*0.8;
    idx = find(t>=start & t<start+0.64);
    u = t(idx)-start;
    phase = cumsum(2*pi*(125+10*sin(2*pi*1.3*u)+4*mod(k-1,3))/fs);
    f = formants(mod(k-1,3)+1,:);
    v = zeros(size(u));
    for h = 1:32
        weight = sum([1 .6 .28].*exp(-0.5*((130*h-f)./[95 120 170]).^2));
        v = v + weight*sin(h*phase)/sqrt(h);
    end
    envelope = sin(pi*u/0.64).^0.65;
    s(idx) = 0.48*0.5^(k>3)*envelope.*v/max(abs(v));
end
n = filter(1,[1 -0.94],randn(size(t)));
x = s+0.03*n/std(n)+0.055*sin(2*pi*110*t);
src = fullfile(dest,'noisy.wav');
audiowrite(src,x,fs,'BitsPerSample',16)
x = audioread(src);
[y,P,ts] = myFrame(x,fs,@(p,b) noiseGain(p,b,1.5,0.4,0.005),false);
assert(max(abs(y))<0.999)
out = fullfile(dest,'processed.wav');
audiowrite(out,y,fs,'BitsPerSample',24)
[z,rate] = audioread(out);
assert(rate==fs && max(abs(z-y))<2e-7)
i = round(2.1*fs)+1:round(2.8*fs);
fprintf('Reduction %.2f dB\n',20*log10(norm(x(i))/norm(z(i))))
[~,Q] = myFrame(z,fs,@(p,b) ones(size(p)),false);
fig = figure('Visible','off','Color','w','Position',[10 10 940 490]);
layout = tiledlayout(fig,2,1,'TileSpacing','compact','Padding','compact');
plots = {P,Q};
labels = {'Input   /   Synthetic vowels with steady noise','Output   /   Spectral subtraction'};
bins = 1:floor(4000*size(P,1)/fs)+1;
for k = 1:2
    ax = nexttile(layout);
    imagesc(ax,ts,(bins-1)*fs/size(P,1),10*log10(max(plots{k}(bins,:)/max(P(:)),eps)))
    axis(ax,'xy')
    clim(ax,[-65 0])
    xline(ax,[2.1 2.8],'w--')
    ylabel(ax,'Frequency (Hz)')
    title(ax,labels{k})
end
xlabel(ax,'Time (s)')
cb = colorbar(ax);
cb.Layout.Tile = 'east';
cb.Label.String = 'Power relative to input peak (dB)';
exportgraphics(fig,fullfile(dest,'comparison.png'),'Resolution',120)
close(fig)
end
