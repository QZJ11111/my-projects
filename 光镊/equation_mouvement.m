clear
close all

N = 1e5; % Nombre d'itérations (1e3 est trop court : on ne verrait pas la relaxation)
Deltat = 1e-6; % Pas temporel [s]
x1 = 1e-8; % Position initiale [m]
x2 = 1e-8; % Position à t=Deltat [m]

d = 2.6e3; % Densité massique de la particule [kg.m-3]
R = 1e-6; % Rayon de la particule [m]
k = 1e-6; % Constante de rappel du piège optique [N/m]
m = 4/3*pi*R^3*d; % Masse de la particule [kg]

eta = 1e-3; % Viscosité [Pa.s]  (Q2 : 0 ; Q3 : 1e-3)
gamma = 6*pi*R*eta; % Coefficient de frottement fluide

x(1)=x1; x(2)=x2; % Conditions initiales

for i = 3:1:N

x(i)=((2+gamma*Deltat/m-k*Deltat^2/m)*x(i-1)-x(i-2))/(1+gamma*Deltat/m); % 半隐式阻尼 + 回复弹簧 -k*x

end

t = [0:Deltat:(N-1)*Deltat];

figure
plot(t,x)
title('Trajectoire de la particule')
xlabel('Temps [s]')
ylabel('x [m]')
