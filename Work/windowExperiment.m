%% 1. Generate a test signal
fs = 1000;
N = 100;
n = (0:N-1)';
t = n/fs;

f = 105;
x = sin(2*pi*f*t);

%% 2. Perform FFT
X = fft(x);
freq = (0:N/2)*fs/N;

figure 
stem(freq,abs(X(1:N/2+1)/N))
xlabel('Frequency (Hz)')
ylabel('Magnitude')
title('100 Hz Signal')
grid on

%% 3. Apply sine window 
w = sin(pi*(n+0.5)/N);

xw = x.*w;

Xw = fft(xw);

figure

subplot(2,1,1)
plot(t,x)
hold on 
plot(t,xw,'LineWidth',2)
legend('Original','Windowed')
xlabel('Time (s)')
ylabel('Amplitude')
grid on

subplot(2,1,2)
plot(freq,20*log10(abs(X(1:N/2+1))/N+eps))
hold on
plot(freq, 20*log10(abs(Xw(1:N/2+1))/sum(w)+eps))
legend('Rectangular window', 'Sine window')
xlabel('Frequency (Hz)')
ylabel('Magnitude (dB)')
grid on

%% 4. Verify weighted overlap-add 
N = 706;
H = N/2;

n = (0:N-1)';
w = sin(pi*(n+0.5)/N);

w1 = w(1:H).^2;
w2 = w(H+1:end).^2;

total = w1+w2;

figure 
plot(w1,'LineWidth',2)
hold on
plot(w2, 'LineWidth',2)
plot(total, 'r--','LineWidth',2)

legend('Window 1 squared','Window 2 squared', 'Sum')

xlabel('Sample index')
ylabel('Weight')
title('Weighted Overlap-add')
grid on