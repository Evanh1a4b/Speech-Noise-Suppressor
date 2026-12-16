%% 1. Read one recording and inspect its dimensions
here = fileparts(mfilename('fullpath'));
% Run Section can evaluate code without a script filename.
if isempty(here)
    here = pwd;
end
file = fullfile(here,'..','Resources','practice.wav');
if ~isfile(file)
    file = fullfile(pwd,'Resources','practice.wav');
end
if ~isfile(file)
    file = fullfile(pwd,'..','Resources','practice.wav');
end
if ~isfile(file)
    disp('Open inspectRecording.m and click Run, or set Current Folder to Work.')
    return
end
[x,fs] = audioread(file);
assert(iscolumn(x),'For this experiment use the mono practice recording.')
fprintf('%d samples at %d samples per second\n',numel(x),fs)

%% 2. Locate the speech and the pauses
if ~exist('x','var') || ~exist('fs','var')
    disp('Run section 1 first to load the recording.')
    return
end
t = (0:numel(x)-1)'/fs;
figure('Name','Experiment 1')
plot(t,x,'Color',[0.06 0.35 0.45])
xlabel('Time (s)')
ylabel('Amplitude')
title('Practice recording')
grid on
% Uncomment the next line to listen.
% sound(x,fs)

%% 3. Your first measurement
if ~exist('x','var') || ~exist('fs','var')
    disp('Run section 1 first to load the recording.')
    return
end
% Use the first two seconds to estimate background power.
% Replace [] with an expression on each of the next two lines.
% Hint: x(1:k) selects k samples. Use .^2 to square each sample.
background = x(1:2*fs);
powerEstimate = mean(background.^2);
if isempty(background) || isempty(powerEstimate)
    disp('Complete the two expressions in section 3, then rerun this section.')
    return
end
assert(isequal(background,x(1:2*fs)),'Select exactly the first two seconds.')
assert(isscalar(powerEstimate) && abs(powerEstimate-norm(background)^2/numel(background))<1e-12, ...
    'Average the squared samples. Squaring the average gives a different result.')
fprintf('Background power = %.7f (%.2f dB relative to unit power)\n', ...
    powerEstimate,10*log10(powerEstimate))

%% 4. Test your estimate on a different pause
if ~exist('powerEstimate','var') || isempty(powerEstimate) || ...
        ~exist('x','var') || ~exist('fs','var')
    disp('Complete section 3 and run the script before comparing pauses.')
    return
end
pauseSamples = x(round(2.1*fs)+1:round(2.8*fs));
pausePower = mean(pauseSamples.^2);
fprintf('Pause relative to opening = %+.2f dB\n',10*log10(pausePower/powerEstimate))
% Explain why a steady fan can give slightly different values in two pauses.

%% 5. Frequency analysis of background noise 

N= length(background);

X = fft(background);

magnitude = abs(X) / N;

f = (0:N/2) * fs/N;

figure;
plot(f, magnitude(1:N/2+1));
xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Background Noise Spectrum');
xlim([0 1000]);
grid on;