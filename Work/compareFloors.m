function folder = compareFloors()
% Blind comparison on the bundled practice passage. Keep the key closed.
here = fileparts(mfilename('fullpath'));
[x,fs] = audioread(fullfile(here,'..','Resources','practice.wav'));
quietStart = 4*fs+(numel(x)-4*fs)/2+1;
span = quietStart-round(0.5*fs):numel(x);
levels = [0.001 0.005 0.01];
stream = RandStream('mt19937ar','Seed','shuffle');
levels = levels(randperm(stream,3));
clips = zeros(numel(span),3);
for k = 1:3
    y = myFrame(x,fs,@(P,b) noiseGain(P,b,1.5,0.4,levels(k)));
    clips(:,k) = y(span)/norm(y(quietStart:end));
end
clips = 0.8*clips/max(abs(clips(:)));
folder = fullfile(here,'Results','floor-listening');
if isfolder(folder), folder = tempname(folder); end
mkdir(folder)
labels = ["A";"B";"C"];
for k = 1:3
    file = fullfile(folder,labels(k)+".wav");
    audiowrite(file,clips(:,k),fs,'BitsPerSample',24)
    assert(max(abs(audioread(file)-clips(:,k)))<2e-7)
end
sequence = [clips;zeros(round(0.5*fs),3)];
audiowrite(fullfile(folder,'ABC.wav'),sequence(:),fs,'BitsPerSample',24)
writetable(table(labels,levels(:),'VariableNames',{'Clip','PowerFloor'}), ...
    fullfile(folder,'Reveal.csv'))
end
