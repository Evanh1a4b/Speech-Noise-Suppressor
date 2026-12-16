function x = iefft(X)
N = numel(X);

if N <= 1
    x = X;
    return
end

originalSize = size(X);
X = X(:);

if mod(N,2) == 0
    x_even = iefft(X(1:2:end));
    x_odd = iefft(X(2:2:end));

    n = (0:N/2-1).';
    W = exp(1i*pi*2*n/N);

    t = W.*x_odd;

    x = [x_even + t; x_even - t] / 2;
else
    k = 0:N-1;
    n = k.';
    WN = exp(1i*2*pi/N);
    W = WN.^(n*k);
    x = (W*X) / N;
end

x = reshape(x, originalSize);

end