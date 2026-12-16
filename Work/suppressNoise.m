function stats = suppressNoise(inputFile,outputFile,pauseSec,strength,memory)
% Process mono or first channel of a recording. Times are seconds from start.
arguments
    inputFile
    outputFile
    pauseSec (1,2) double
    strength (1,1) double {mustBeNonnegative} = 1.5
    memory (1,1) double {mustBeInRange(memory,0,0.99)} = 0.4
end
assert(~isfile(outputFile),'Choose a new output filename to preserve the previous audio.');
[x,fs] = audioread(inputFile);
x = x(:,1);
assert(pauseSec(1)>=2 && pauseSec(2)>pauseSec(1) && pauseSec(2)<=numel(x)/fs,'Check the held-out pause times.');
y = processFrames(x,fs,@(P,n) noiseGain(P,n,strength,memory));
idx = (floor(fs*pauseSec(1))+1):floor(fs*pauseSec(2));
assert(any(x(idx)~=0),'The input pause is digitally silent; choose a pause with audible background.');
stats.pauseReductionDb = 10*log10(mean(x(idx).^2)/max(mean(y(idx).^2),eps));
scale = max(1,max(abs(y))/0.999);
audiowrite(outputFile,y/scale,fs,'BitsPerSample',24);
stats.exportScale = scale;
disp(stats)
end
