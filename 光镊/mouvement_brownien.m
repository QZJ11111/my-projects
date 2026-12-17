clear all
close all

N = 1e3; % Nombre d'itérations
Deltat = 1e-5; % Pas temporel [s]
x1 = 0; % Position initiale [m]
kB = 1.38e-23; % Constante de Boltzmann [J/K]
T = 293.15; % Température [K]
eta = 1e-3; % Viscosité [Pa.s] 
R = 1e-6; % Rayon de la particule [m]
gamma = 6*pi*R*eta; % Coefficient de frottement fluide
D = kB*T/gamma; % Coefficient de diffusion

x(1)=x1; % Condition initiale

for i = 2:1:N
x(i) = x(i-1) + sqrt(2*D*Deltat)*randn();
end

t = [0:Deltat:(N-1)*Deltat];

figure
plot(t,x)
title('Trajectoire de la particule')
xlabel('Temps [s]')
ylabel('x [m]')
% 

