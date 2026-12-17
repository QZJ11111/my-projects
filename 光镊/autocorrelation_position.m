% Ce programme calcule l'autocorrélation de la position d'une trajectoire x
% calculée avec le pas temporel Deltat

close all

r1 = xcorr(x,ceil(sqrt(length(x))),'unbiased'); % Calcul de l'autocorrélation de la position
r1 = r1/max(r1); % Normalisation
r2 = xcorr(xx,ceil(sqrt(length(xx))),'unbiased'); % Calcul de l'autocorrélation de la position
r2 = r2/max(r2); % Normalisation
r3 = xcorr(xxx,ceil(sqrt(length(xxx))),'unbiased'); % Calcul de l'autocorrélation de la position
r3 = r3/max(r3); % Normalisation
s = Deltat*[0:1:length(r1)-1];

figure
plot(s,r1); hold on
plot(s,r2); hold on
plot(s,r3); hold off
title('Autocorrélation de la position')
legend('1','2','3')
xlabel('Temps [s]')
ylabel('Autocorrélation normalisée')