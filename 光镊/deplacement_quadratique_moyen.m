% Ce programme calcule le déplacement quadratique moyen d'une trajectoire x
% calculée avec le pas temporel Deltat

close all

for n = 0:1:sqrt(length(x))
msd(n+1) = mean((x(n+1:end)-x(1:end-n)).^2);
end
for n = 0:1:sqrt(length(xx))
msdd(n+1) = mean((xx(n+1:end)-xx(1:end-n)).^2);
end
% for n = 0:1:sqrt(length(xxx))
% msddd(n+1) = mean((xxx(n+1:end)-xxx(1:end-n)).^2);
% end
s = Deltat*[0:1:length(msd)-1];
figure
loglog(s,msd); hold on
loglog(s,msdd); hold on
% plot(s,msddd); hold on

% title('placement quadratique moyen en fonction du temps')
% legend('2.5 ?m silica sphere','1.0 ?m silica sphere')
% legend('1','2','3')
legend('Inertiel','Diffusif')
xlabel('Temps [s]')
ylabel('placement quadratique moyen [nm^2]')