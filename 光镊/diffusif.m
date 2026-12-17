clear all
close all

x1 = 0; % Position initiale [m]
kB = 1.38e-23; % Constante de Boltzmann [J/K]
T = 293.15; % Température [K]
eta = 1e-3; % Viscosité [Ns.m-2] 
R = 1e-6; % Rayon de la particule [m]
gamma = 6*pi*R*eta; % Coefficient de frottement fluide
D = kB*T/gamma; % Coefficient de diffusion
d = 2.6e3; % Densité massique de la particule [kg.m-3]
m = 4/3*pi*R^3*d; % Masse de la particule [kg]
N = 1e6; % Nombre d'itérations
tau = m/gamma; % Temps de relaxation [s]
Deltat = 1e4*tau/N; % Pas temporel [s]

x(1)=x1; % Condition initiale

for i = 2:1:N
x(i) = x(i-1) + sqrt(2*D*Deltat)*randn();
end
t_norm = [0:Deltat/tau:(N-1)*Deltat/tau];

figure
plot(t_norm,x)
title('Trajectoire de la particule')
xlabel('t/\tau')
ylabel('x [m]')
