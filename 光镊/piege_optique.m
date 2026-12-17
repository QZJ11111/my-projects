
close all

N = 1e6; % Nombre d'itérations
Deltat = 1e-3; % Pas temporel [s]
x1 = 0; % Position initiale en x [m]
y1 = 0; % Position initiale en y [m]
z1 = 0; % Position initiale en z [m]
d = 2.6e3; % Densité massique de la particule [kg.m-3]
R = 1e-6; % Rayon de la particule [m]
m = 4/3*pi*R^3*d; % Masse de la particule [kg]
T = 293.15; % Température [K]
eta = 1e-3; % Viscosité [Pa.s]
kB = 1.38e-23; % Boltzmann constant [J/K]
gamma = 6*pi*R*eta; % friction coefficient
D = kB*T/gamma; % diffusion coefficient 
tau = m/gamma; % Temps de relaxation [s]
xxx(1)=x1;yyy(1)=y1;zzz(1)=z1; % initial condition

kx = 5e-6; % Constante de rappel du piège optique suivant x [N/m]
ky = 5e-6; % Constante de rappel du piège optique suivant y [N/m]
kz = 0.2e-6; % Constante de rappel du piège optique suivant z [N/m]

for i = 2:1:N 

% Étape déterministe
xxx(i) = xxx(i-1) - kx*Deltat/gamma*xxx(i-1);
yyy(i) = yyy(i-1) - ky*Deltat/gamma*yyy(i-1);
zzz(i) = zzz(i-1) - kz*Deltat/gamma*zzz(i-1);

% Étape diffusive
xxx(i) = xxx(i) + sqrt(2*D*Deltat)*randn();
yyy(i) = yyy(i) + sqrt(2*D*Deltat)*randn();
zzz(i) = zzz(i) + sqrt(2*D*Deltat)*randn();

end

t = [0:Deltat:(N-1)*Deltat];

figure
plot3(xxx,yyy,zzz)
title('Trajctoire de la particule')
xlabel('x [m]')
ylabel('y [m]')
zlabel('z [m]')
axis equal
