function listenFidelity
% Run from Work. Use the bundled reference only for diagnostics.
evaluateAlgorithm
N = size(P,1);
starts = (0:size(P,2)-1)*(N/2)-N/2+1;
training = starts>=1 & starts+N-1<=2*fs;
G = gainRule(P,mean(P(:,training),2));
% Freeze the noisy recording's gains so the remaining operation is linear.
fixed = @(~,~) G;
voice = myFrame(s,fs,fixed);
noise = myFrame(x-s,fs,fixed);
assert(max(abs(y-voice-noise))<1e-10)
folder = fullfile('Results','fidelity');
if ~isfolder(folder), mkdir(folder); end
n = (length(s)-4*fs)/2;
names = ["normal","quiet"];
for k = 1:2
    i = 3*fs+(k-1)*(n+fs)+(1:n);
    fprintf('%s: voice level change %+.2f dB, noise reduction %.2f dB\n', ...
        names(k),20*log10(norm(voice(i))/norm(s(i))), ...
        20*log10(norm(x(i)-s(i))/norm(noise(i))))
    % Match RMS only for playback. Original levels were used above.
    clips = [s(i),voice(i),y(i)];
    clips = clips./vecnorm(clips);
    clips = [clips; zeros(round(fs/2),3)];
    audiowrite(fullfile(folder,names(k)+".wav"),0.75*clips(:)/max(abs(clips(:))),fs);
end
end
