function G = referenceGain(P,noisePower,strength,memory)
powerFraction = 1-strength*noisePower./max(P,eps);
G = sqrt(max(0.01,powerFraction));
for k = 2:size(G,2)
    G(:,k) = memory*G(:,k-1)+(1-memory)*G(:,k);
end
end
