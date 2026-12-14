%%
%input parameter
k=1000;%Strike price K
r=0.01;%risk-free interest
q=0.2;%Dividend yield Q
sigma=1;%variance
B=2393;%Obstacle level B
T=1;%time
smin=0.001;
smax=4*k;
N=200;%The number of x partitions
M=20000;%The number of t partitions
kk=0;%0=explicit (default), 1=implicit, 2=Crank-Nicolson




%%
%Solve and draw
V=answer(k,r,q,sigma,B,T,smin,smax,N,M,kk);
