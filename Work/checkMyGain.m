function checkMyGain(stage)
% In Work, call checkMyGain(3) after the gain rule or (4) after smoothing.
assert(ismember(stage,[3 4]),'Use stage 3 or 4.');
P = [0 1 4; 1 1 1];
n = [1;0];
g = sqrt(0.005);
expected = [g g sqrt(0.75);1 1 1];
actual = noiseGain(P,n,1,0);
assert(isequal(size(actual),size(P)),'Return one gain per bin and frame.');
assert(max(abs(actual(:)-expected(:))) < 1e-10, ...
    'Check the default 0.005 power floor, square root and power division.');
assert(abs(noiseGain(0,1,1,0,0.01)-0.1)<1e-10,'Check the optional floor.')
if stage == 4
    expected(1,3) = 0.5*g + 0.5*sqrt(0.75);
    actual = noiseGain(P,n,1,0.5);
    assert(max(abs(actual(:)-expected(:))) < 1e-10,'Check the update from the previous smoothed column.');
    longer = noiseGain([P P(:,1)],n,1,0.5);
    assert(abs(longer(1,4)-(expected(1,3)+g)/2)<1e-10,'Use the previously smoothed gain.');
end
fprintf('Stage %d gain check passed. Now try the WAV.\n',stage)
end
