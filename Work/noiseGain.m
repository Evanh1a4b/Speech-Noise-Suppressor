function G = noiseGain(P,noisePower,strength,memory,powerFloor)
% P: Frequency bins by time frames. 
% noisePower: One value per bin.

if nargin < 5
    powerFloor = 0.005;
end

G = sqrt(max(powerFloor, 1-strength*(noisePower./max(P,eps))));

for k = 2:size(G,2)
    G(:,k) = memory*G(:,k-1) + (1-memory)*G(:,k);
end

end
