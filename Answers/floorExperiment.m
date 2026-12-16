function results = floorExperiment()
% Practice only. Use the clean signal for scoring after processing.
folder = fullfile(fileparts(mfilename('fullpath')),'..','Resources');
[x,fs] = audioread(fullfile(folder,'practice.wav'));
[s,rate] = audioread(fullfile(folder,'practiceClean.wav'));
assert(rate==fs && isequal(size(x),size(s)))
n = (numel(x)-4*fs)/2;
quiet = 4*fs+n+(1:n);
normal = 3*fs+(1:n);
pauseIdx = round(2.1*fs)+1:round(2.8*fs);
floors = [0.001;0.005;0.01;0.02;0.05;0.1;0.25];
scores = zeros(numel(floors),3);
db = @(a,b) 20*log10(norm(a)/max(eps,norm(b)));
for k = 1:numel(floors)
    rule = @(P,b) noiseGain(P,b,1.5,0.4,floors(k));
    y = processFrames(x,fs,rule);
    residual = y-s;
    scores(k,:) = [db(x(pauseIdx),y(pauseIdx)), ...
        db(s(normal),residual(normal)),db(s(quiet),residual(quiet))];
end
results = array2table([floors scores],'VariableNames', ...
    {'PowerFloor','PauseDrop_dB','NormalSDR_dB','QuietSDR_dB'});
disp(results)
end
