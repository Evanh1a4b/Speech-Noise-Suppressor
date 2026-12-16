function X = efft(x)
N = length(x);
if N==1
    X = x;

elseif mod(N,2) == 0
    x_even = x(1:2:end);
    x_odd = x(2:2:end);

    X_even = efft(x_even);
    X_odd = efft(x_odd);

    k = 0:N/2-1;

    W = exp(-1j*2*pi*k/N);

    W = reshape(W,size(X_odd));

    X = zeros(size(x));

    X(1:N/2) = X_even + W.*X_odd;
    X(N/2+1:N) = X_even - W.*X_odd;

elseif N>1
    n = 0:N-1;
    k = 0:N-1;

    WN = exp(-1j*2*pi/N);

    W = WN.^(k.'*n);

    X = W*x(:);
    X = reshape(X, size(x));

else 
    X = x;

end

end