
close all


x1 = 0; % Position initiale [m]
x2 = 0; % Position à t=Deltat [m]
d = 2.6e3; % Densité massique de la particule [kg.m-3]
R = 1e-6; % Rayon de la particule [m]
m = 4/3*pi*R^3*d; % Masse de la particule [kg]
kB = 1.38e-23; % Constante de Boltzmann [J/K]
T = 293.15; % Température [K]
eta = 1e-3; % Viscosité [Pa.s] 
gamma = 6*pi*R*eta; % Coefficient de frottement fluide
D = kB*T/gamma; % Coefficient de diffusion
N = 1e6; % Nombre d'itérations
tau = m/gamma; % Temps de relaxation [s]
Deltat = 1e3*tau/N; % Pas temporel [s]


x(1)=x1; x(2)=x2; % Conditions initiales

for i = 3:1:N
x(i) = (2+Deltat*gamma/m)/(1+Deltat*gamma/m)*x(i-1) - 1/(1+Deltat*gamma/m)*x(i-2) + sqrt(2*kB*T*gamma)/(m+Deltat*gamma)*Deltat^(3/2)*randn();
end

t_norm = [0:Deltat/tau:(N-1)*Deltat/tau];
xx(1)=x1; % Condition initial
for i = 2:1:N
xx(i) = xx(i-1) + sqrt(2*D*Deltat)*randn();
end

figure
plot(t_norm,x,'r')
hold on
plot(t_norm,xx,'b')
hold off
legend('inertiel','diffusif')
title('Trajectoire de la particule')
xlabel('t/\tau')
ylabel('x [m]')
