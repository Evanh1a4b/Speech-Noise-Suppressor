function compareSpeech(original,cleaned,span)
% Listen through headphones. Pick the SAME speech interval in both files.
[a,fs] = audioread(original);
[b,fs2] = audioread(cleaned);
assert(fs==fs2 && size(a,1)==size(b,1),'Choose the matching file pair.');
assert(span(1)>=0 && span(2)>span(1) && span(2)<=size(a,1)/fs,'Check speech times.');
i = floor(span(1)*fs)+1:floor(span(2)*fs);
a = a(i,1); b = b(i,1);
assert(norm(a)>0 && norm(b)>0,'Select audible speech.');
b = b*norm(a)/norm(b);
pair = [a;zeros(round(fs/2),1);b];
sound(0.75*pair/max(abs(pair)),fs)
end
