function prepareProject
% Check the four recordings and select the learner's functions.
root = fileparts(fileparts(mfilename('fullpath')));
for clip = ["practice","evaluation"]
    base = fullfile(root,"Resources",clip);
    a = audioinfo(base+".wav");
    b = audioinfo(base+"Clean.wav");
    assert(a.NumChannels==1 && b.NumChannels==1 && a.SampleRate==b.SampleRate ...
        && a.TotalSamples==b.TotalSamples && a.Duration>=8.7, ...
        'Expected matching mono WAV files for %s.',clip)
    fprintf('%s: %.2f seconds at %d Hz\n',clip,a.Duration,a.SampleRate)
end
cd(fullfile(root,'Work'))
assert(strcmpi(which('noiseGain'),fullfile(pwd,'noiseGain.m')),'Check MATLAB path.')
disp('Ready. Run inspectRecording in Work.')
end
