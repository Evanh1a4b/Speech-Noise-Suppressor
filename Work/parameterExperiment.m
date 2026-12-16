%% 1. Calculate performance matrices
p = scoreSpeech('practice');

%% 2. Plot the relationship
figure 

scatter(p.PauseDrop_dB, p.QuietSDR_dB,80,'filled');
xlabel("Noise Reduction (dB)");
ylabel("Quiet Speech SDR (dB)");
title("Noise Reduction vs Speech fidelity");
grid on

labels = compose('  a=%.1f, m=%.1f', p.Strength,p.Memory);
text(p.PauseDrop_dB,p.QuietSDR_dB, labels, 'VerticalAlignment','bottom');