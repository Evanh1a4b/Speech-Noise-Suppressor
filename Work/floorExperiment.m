%% 1. Load experiment result
p = readtable(fullfile(fileparts(mfilename('fullpath')),'..','docs','practice-floor-sweep.csv'));

%% 2. Plot performance
figure 
semilogx(p.PowerFloor, p.PauseDrop_dB,'-o','LineWidth',2);

hold on

semilogx(p.PowerFloor,p.NormalSDR_dB,'-s','LineWidth',2);

semilogx(p.PowerFloor,p.QuietSDR_dB,'-^','LineWidth',2);

grid on

xlabel('Spectral Power Floor');
ylabel('Performance (dB)');

title('Effect of Spectral Floor');

legend('Noise Reduction', 'Normal Speech SDR', 'Quiet Speech SDR');

% Floor can be 0.01 or 0.005
