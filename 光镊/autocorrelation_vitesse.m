% Ce programme calcule l'autocorrélation de la vitesse d'une trajectoire x
% calculée avec le pas temporel Deltat

close all

v = (x(2:end)-x(1:end-1))/Deltat; % vitesse moyenne
v2 = (xx(2:end)-xx(1:end-1))/Deltat; % vitesse moyenne
% v3 = (xxx(2:end)-xxx(1:end-1))/Deltat; % vitesse moyenne
r1 = xcorr(v,ceil(sqrt(length(x))),'unbiased'); % Calcul de l'autocorrélation de la vitesse
r1 = r1/max(r1);
r2 = xcorr(v2,ceil(sqrt(length(x))),'unbiased'); % Calcul de l'autocorrélation de la vitesse
r2 = r2/max(r2);
% r3 = xcorr(v3,ceil(sqrt(length(x))),'unbiased'); % Calcul de l'autocorrélation de la vitesse
% r3 = r3/max(r3);
s = Deltat*[0:1:length(r1)-1];

figure
plot(s,r1);hold on
plot(s,r2);hold on
% plot(s,r3);hold off
title('Autocorrélation de la vitesse')
% legend('1','2','3')
legend('Inertiel','Diffusif')
xlabel('Temps [s]')
ylabel('Autocorrélation normalisée')