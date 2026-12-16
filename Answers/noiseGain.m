function G = noiseGain(P,noisePower,strength,memory,powerFloor)
if nargin < 5
    powerFloor = 0.01;
end
validateattributes(powerFloor,{'numeric'},{'scalar','real','>=',0,'<=',1})
powerFraction = 1-strength*noisePower./max(P,eps);
G = sqrt(max(powerFloor,powerFraction));
for k = 2:size(G,2)
    G(:,k) = memory*G(:,k-1)+(1-memory)*G(:,k);
end
end

