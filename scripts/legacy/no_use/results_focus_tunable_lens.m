% 2024-05-19
% based on current script, reconstructed wf tested by focus-tunable lens.
% plot the diagram of the focal distance.
% changed the order of the folders so the focal dist. of the ft lens is in
% an ascending order

ftlens_dpt = [
6
6.2
6.5
7
7.5
8
8.3];

rms_defocus_dpt = [
-0.4
-0.065
0.08
0.7
1.18
1.73
2.05];

figure;
plot(ftlens_dpt,rms_defocus_dpt,'o-'); grid on;
xlabel('dpt of focus tunable lens');
ylabel('dpt of Zernike defocus');
title('Focal Depths(dpt) of focus tunable lens');

