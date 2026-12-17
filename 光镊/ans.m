%% 
%  
clear all; 
close all; 
clc

%% 
R     = 1e-6;              % 微球半径 [m]
rho   = 2.6e3;             % 质量密度 [kg/m^3]
m     = 4/3*pi*R^3*rho;    % 微球质量 [kg]
T     = 293.15;            % 温度 [K]
eta   = 1e-3;              % 水粘度 [Pa.s]
kB    = 1.38e-23;          % 玻尔兹曼常数 [J/K]
kBT   = kB*T;
gamma = 6*pi*R*eta;        % Stokes 摩擦系数 [kg/s]
D     = kBT/gamma;         % 扩散系数 [m^2/s]
tau   = m/gamma;           % 弛豫时间 [s]  (= m/gamma)
fprintf('=== Parametres communs ===\n');
fprintf('m=%.4e kg | gamma=%.4e kg/s | D=%.4e m^2/s | tau=%.4e s (%.2f us)\n\n',...
        m,gamma,D,tau,tau*1e6);

%%
%Q1 (有限差分格式):
%   把时间离散为 t_i = i*dt, 用一阶向前差分近似速度:
%        x'(t)  ~ (x_{i+1} - x_i)/dt
%   对运动方程  m*x'' = -gamma*x' - k*x  (弹簧回复力 -k x) 取"弹簧力显式、阻尼隐式"的半隐式格式:
%        v_{i+1} = ( v_i - (k*dt/m) x_i ) / (1 + gamma*dt/m),   v_i = (x_i - x_{i-1})/dt
%   消去 v (x_{i+1} = x_i + v_{i+1}*dt), 整理得递推格式:
%        x_{i+1} = [ (2 + gamma*dt/m - k*dt^2/m) x_i - x_{i-1} ] / (1 + gamma*dt/m)
%   当 gamma=0 时退化为 Verlet 格式 x_{i+1} = (2 - k*dt^2/m) x_i - x_{i-1} (能量守恒)。
%   该半隐式形式对 gamma*dt/m >> 1 (过阻尼) 仍然稳定; 若改用中心差分 (2-a-b)/(1+a),
%   在 dt ~ tau 时会被人为过阻尼 (数值试验: 1 ms 内衰减到 1e-200 量级), 故不采用。

%% 
%Q2 (eta=0, 无耗散, 粒子偏离平衡后释放):
%   gamma=0 -> 无阻尼谐振子 m*x'' = -k*x, 理论解 x(t)=x1*cos(w0*t),
%   w0=sqrt(k/m), 振幅守恒(能量守恒)。数值轨线为等幅正弦振荡 -> 与理论相符。
k  = 1e-6;                 % 弹簧常数 [N/m]
dt = 1e-6; N = 10000;      % 采样共 10 ms (~15 个周期)
x1 = 1e-8; x2 = 1e-8;      % 初始位置(静止, 偏离平衡 10 nm)
x  = trap_det(k,0,m,dt,N,x1,x2);
t  = (0:N-1)*dt;
w0 = sqrt(k/m);
figure('Name','Q2: eta=0');
plot(t*1e3, x*1e9,'b'); hold on
plot(t*1e3, x1*cos(w0*t)*1e9,'r--');
grid on; xlabel('t [ms]'); ylabel('x [nm]');
title('Q2 : regime sans frottement (\eta=0)');
legend('simulation','theorie x_1 cos(\omega_0 t)','Location','best');
fprintf('Q2: w0=sqrt(k/m)=%.1f rad/s, periode=%.4e s -> oscill. entrees\n',w0,2*pi/w0);

%%
%Q3 (eta=1e-3, 有水):
%   强过阻尼 zeta = gamma/(2 sqrt(m k)) ~ 90 >> 1。
%   粒子不振荡, 而以时间常数 gamma/k 指数回到平衡:
%        x(t) ~ x1 * exp(-(k/gamma) t),  k/gamma ~ 53 s^-1 (tau_relax ~ 19 ms)。
%   -> 与"过阻尼弛豫"理论相符; 摩擦把振荡完全压掉。
dt = 1e-7; N = 500000;     % 共 50 ms
x  = trap_det(k,gamma,m,dt,N,1e-8,1e-8);
t  = (0:N-1)*dt;
zeta = gamma/(2*sqrt(m*k));
figure('Name','Q3: eta=1e-3');
semilogy(t*1e3, abs(x)*1e9,'b'); hold on
semilogy(t*1e3, 1e-8*exp(-(k/gamma)*t)*1e9,'r--');
grid on; xlabel('t [ms]'); ylabel('|x| [nm]');
title('Q3 : regime fortement amorti (\eta=10^{-3})');
legend('simulation','theorie \propto e^{-(k/\gamma)t}','Location','best');
fprintf('Q3: zeta=%.0f (>>1, sur-amorti), k/gamma=%.1f s^-1\n',zeta,k/gamma);

%% 
%Q4 (布朗运动, 自由扩散):
%   模型 x' = W(t) -> x_i = x_{i-1} + sqrt(2 D dt) randn, D = kBT/gamma。
%   轨迹为典型随机游走, 位移标准差随时间按 sqrt(t) 增长。
dt = 1e-5; N = 10000;
x  = diff_free(D,dt,N);
t  = (0:N-1)*dt;
figure('Name','Q4: mouvement brownien');
plot(t*1e3, x*1e9,'b'); grid on
xlabel('t [ms]'); ylabel('x [nm]');
title('Q4 : mouvement brownien (particule libre)');

%% 
%Q5 (爱因斯坦关系, MSD):
%   <(x(t)-x(0))^2> = 2 D t  (1D)。log-log 作图应为斜率=1 的直线,
%   由此可定出扩散系数 D = kBT/gamma。数值上对长时间做平均, 与理论对比。
dt = 1e-5; N = 500000;
x  = diff_free(D,dt,N);
[t,msd] = msd_curve(x,dt,floor(N/4),50);
pfit   = polyfit(log(t),log(msd),1);
Dfit   = msd(end)/(2*t(end));
figure('Name','Q5: MSD');
loglog(t,msd,'o-','MarkerSize',3); hold on
loglog(t,2*D*t,'r--'); grid on
xlabel('t [s]'); ylabel('<(x(t)-x(0))^2> [m^2]');
title('Q5 : relation d''Einstein');
legend(sprintf('simulation (pente=%.2f)',pfit(1)),'theorie 2Dt','Location','best');
fprintf('Q5: pente=%.3f (theorie 1), D_fit=%.3e m^2/s (theorie D=%.3e)\n\n',...
        pfit(1),Dfit,D);

%% 
%Q6 (tau 数值):  tau = m/gamma。
%   理论: tau = (4/3 pi R^3 rho)/(6 pi R eta) = 2 rho R^2 /(9 eta)。
fprintf('Q6: tau = m/gamma = %.4e s = %.3f us\n',tau,tau*1e6);
fprintf('    verif   2*rho*R^2/(9*eta) = %.4e s\n\n',2*rho*R^2/(9*eta));

%% 
%Q7 (惯性 vs 扩散, 定性比较):
%   自由粒子 (k=0)。判据: 当 dt < tau 时可分辨"惯性/弹道"阶段。
%   - 惯性 (Ermak 格式, 同 inertiel.m): 短时(t<~tau)两次碰撞间做确定性运动,
%     MSD ~ t^2(弹道); 长时过渡为扩散 MSD ~ t。
%   - 扩散 (同 diffusif.m): 直接过阻尼随机游走, MSD = 2 D t。
%   在 t/tau in [0,1] 两者差别最大; 在 t/tau in [0,1.1e5] 长时行为趋同。
% --- 短时 [0,1]tau ---
dt1 = 1e-4*tau; N1 = 20000;
xi1 = inert_free(dt1,N1,m,gamma,kBT);
xd1 = diff_free(D,dt1,N1);
t1  = (0:N1-1)*dt1;
figure('Name','Q7a: t/tau in [0,1]');
plot(t1/tau,xi1*1e9,'b'); hold on; plot(t1/tau,xd1*1e9,'r');
grid on; xlabel('t/\tau'); ylabel('x [nm]');
title('Q7 : inertiel / diffusif, t/\tau \in [0,1]');
legend('inertiel','diffusif','Location','best');
% --- 长时 [0,1.1e5]tau ---
dt3 = 0.05*tau; N3 = 2.2e6;
xi3 = inert_free(dt3,N3,m,gamma,kBT);
xd3 = diff_free(D,dt3,N3);
t3  = (0:N3-1)*dt3;
idx = 1:200:N3;                       % 抽稀仅用于绘图
figure('Name','Q7b: t/tau in [0,1.1e5]');
plot(t3(idx)/tau,xi3(idx)*1e9,'b'); hold on
plot(t3(idx)/tau,xd3(idx)*1e9,'r');
grid on; xlabel('t/\tau'); ylabel('x [nm]');
title('Q7 : inertiel / diffusif, t/\tau \in [0,1.1\cdot10^5]');
legend('inertiel','diffusif','Location','best');

%% 
%Q8 (MSD 比较, t/tau in [0,1.1e5]):
%   短时: 惯性 MSD ~ t^2(弹道), 扩散 MSD ~ t(线性);
%   长时(t >> tau): 惯性 MSD -> 2 D t, 两条曲线斜率都趋于 1 并重合。
%   理论: <dx^2>_inertiel = 2 D [ t - tau (1 - e^{-t/tau}) ]。
[ti,msd_i] = msd_curve(xi3,dt3,floor(N3/4),60);
[td,msd_d] = msd_curve(xd3,dt3,floor(N3/4),60);
figure('Name','Q8: MSD inertiel vs diffusif');
loglog(ti/tau,msd_i,'o-','MarkerSize',3); hold on
loglog(td/tau,msd_d,'s-','MarkerSize',3);
tt = ti; loglog(tt/tau,2*D*(tt-tau*(1-exp(-tt/tau))),'k--');
grid on; xlabel('t/\tau'); ylabel('<(\Deltax)^2> [m^2]');
title('Q8 : deplacement quadratique moyen');
legend('inertiel (sim)','diffusif (sim)','theorie 2D[t-\tau(1-e^{-t/\tau})]',...
       'Location','best');

%%
%Q9 (速度自相关, t/tau in [0,1.1e4]):
%   惯性: <v(t) v(0)> = (kBT/m) e^{-t/tau} -> 在 ~tau 内衰减(相关时间有限);
%   扩散: v 近似白噪声 -> 自相关只在 lag=0 非零。
%   解释: 弹道区速度在 tau 内仍有"记忆"; 过阻尼扩散区速度立即失记忆。
dt2 = 1e-2*tau; N2 = 1100000;
xi2 = inert_free(dt2,N2,m,gamma,kBT);
xd2 = diff_free(D,dt2,N2);
L   = 4000;                                   % 最大 lag (~40 tau)
vi  = diff(xi2)/dt2;  vd = diff(xd2)/dt2;
ri  = xcorr(vi,L,'unbiased'); ri = ri/max(ri);
rd  = xcorr(vd,L,'unbiased'); if max(rd)>0, rd = rd/max(rd); end
s   = (-L:L)*dt2;
figure('Name','Q9: autocorrelation de vitesse');
plot(s/tau,ri,'b'); hold on; plot(s/tau,rd,'r');
grid on; xlabel('t/\tau'); ylabel('autocorrelation normalisee');
title('Q9 : autocorrelation de la vitesse (k=0)');
legend('inertiel','diffusif','Location','best');

%% 
%Q10 (光镊三维轨迹, 三种刚度): kz=0.2 fN/nm 固定, kx=ky in {0.2, 1, 5} fN/nm。
%   过阻尼三维格式: x_i = (1 - kx*dt/gamma) x_{i-1} + sqrt(2 D dt) randn (y,z 同理)。
%   刚度越大 -> 约束越紧; 平衡 rms = sqrt(kBT/kx):
%     0.2 fN/nm -> 142 nm , 1 fN/nm -> 64 nm , 5 fN/nm -> 28 nm。
dt = 1e-3; N = 10000;                     % 共 10 s
kx_list = [0.2 1 5]*1e-6;                 % [N/m]
kz = 0.2e-6;                              % 0.2 fN/nm
cols = [0 0 1; 1 0 0; 0 0.6 0];
figure('Name','Q10: trajectoires 3D'); hold on; grid on
for j = 1:3
    kx = kx_list(j);
    X  = trap_ovd(kx,gamma,D,dt,N);
    Y  = trap_ovd(kx,gamma,D,dt,N);
    Z  = trap_ovd(kz,gamma,D,dt,N);
    plot3(X*1e9,Y*1e9,Z*1e9,'Color',cols(j,:));
    fprintf('Q10: kx=%.1f fN/nm, rms(theorie)=%.1f nm\n',kx/1e-6,sqrt(kBT/kx)*1e9);
end
axis equal; xlabel('x [nm]'); ylabel('y [nm]'); zlabel('z [nm]');
title('Q10 : trajectoires dans le piege (kz=0.2 fN/nm)');
legend('0.2 fN/nm','1 fN/nm','5 fN/nm','Location','best');

%% 
%Q11 (MSD 与位置自相关, 三种刚度):
%   光镊中 MSD 会饱和: <(x(t)-x(0))^2> = 2 (kBT/kx)(1 - e^{-t/(gamma/kx)});
%   位置自相关       <x(t)x(0)> = (kBT/kx) e^{-t/(gamma/kx)}, 相关时间 = gamma/kx。
%   结论: kx 越大 -> 振幅越小(∝ sqrt(kBT/kx))、相关时间越短(∝ 1/kx)、
%         MSD 越早饱和、自相关衰减越快。
figure('Name','Q11: MSD et autocorrelation de position');
for j = 1:3
    kx = kx_list(j);
    X  = trap_ovd(kx,gamma,D,dt,N);
    [tl,msd] = msd_curve(X,dt,floor(N/4),40);
    subplot(1,2,1); loglog(tl,msd,'o-','MarkerSize',3); hold on
    r = xcorr(X,2000,'unbiased'); r = r/max(r);
    subplot(1,2,2); plot((-2000:2000)*dt,r); hold on
end
subplot(1,2,1); grid on; xlabel('t [s]'); ylabel('MSD [m^2]');
title('Q11 : MSD dans le piege'); legend('0.2','1','5 fN/nm','Location','best');
subplot(1,2,2); grid on; xlabel('t [s]'); ylabel('autocorr. position');
title('Q11 : autocorrelation de position');
legend('0.2','1','5 fN/nm','Location','best');

%%
%Q12 (实验测定 kx, ky 的方法):
%   方法一 (均分定理, 最常用): 固定陷阱记录位置直方图, 由方差得
%        kx = kBT / <x^2> ,  ky = kBT / <y^2> 。
%   方法二 (功率谱 PSD): 位置谱为洛伦兹型, 拟合拐角频率 fc = kx/(2 pi gamma)
%        -> kx = 2 pi gamma fc ; 对 x, y 分别拟合并可处理各向异性陷阱。
%   方法三 (已知力标定): 施加已知力(如 Stokes 拖曳 F = 6 pi eta R v),
%        测平衡位移 <x>, 得 kx = F/<x>。
%   三法可互相校验; ky 用相同流程(交换坐标即可)。
fprintf('\nQ12: 见注释(均分法 / PSD 拟合 / 已知力标定三种方案)。\n');

%% 
%Q13 (与 Huang et al. 实验对比, 凸显弹道区):
%   Huang 等测得 MSD 短时 ∝ t^2(弹道)、长时 ∝ t(扩散)。
%   取 dt = 1e-2 tau 以分辨弹道阶段, 在同一 log-log 图给出数值 MSD,
%   叠加理论 2D[t - tau(1-e^{-t/tau})] 与斜率 2、1 的参考线进行对比。
[tl,msd] = msd_curve(xi2,dt2,floor(N2/4),80);
tt = tl;  th = 2*D*(tt-tau*(1-exp(-tt/tau)));
figure('Name','Q13: transition balistique -> diffusif'); 
loglog(tt/tau,msd,'o-','MarkerSize',3); hold on
loglog(tt/tau,th,'k-','LineWidth',1.2); grid on
i2 = find(tt/tau>=0.2 ,1);                % 弹道区锚点
i1 = find(tt/tau>=1e3 ,1);                % 扩散区锚点
loglog(tt/tau, msd(i2)*(tt/tt(i2)).^2,'r:');
loglog(tt/tau, msd(i1)*(tt/tt(i1)).^1,'m:');
xlabel('t/\tau'); ylabel('<(\Deltax)^2> [m^2]');
title('Q13 : transition balistique -> diffusif');
legend('simulation inertielle','theorie','pente 2 (balistique)',...
       'pente 1 (diffusif)','Location','best');

%% 
%Q14 (牵引: 沿 x 施加恒定力 F):
%   过阻尼下 gamma x' = -kx x + F + bruit -> 平衡位置 <x> = F/kx (线性 Hooke 关系),
%   涨落方差 var(x) = kBT/kx (均分定理)。
%   故 F 与相对平衡位置的位移成线性: <x> = F/kx, 斜率给出 1/kx。
kx = 5e-6; ky = 5e-6; kz = 0.2e-6;        % 5, 5, 0.2 fN/nm
F  = 1e-12;                               % 1 pN
dt = 1e-3; N = 200000;
X  = trap_ovd_force(kx,gamma,D,dt,N,F);
figure('Name','Q14: traction');
subplot(1,2,1); plot((0:N-1)*dt,X*1e9,'b'); grid on
xlabel('t [s]'); ylabel('x [nm]'); title('Q14 : deplacement sous F=1 pN');
subplot(1,2,2); histogram(X*1e9,40); grid on
xlabel('x [nm]'); ylabel('frequences'); title('Q14 : histogramme de x');
fprintf('Q14: <x>=F/kx=%.1f nm (sim=%.1f nm), sigma=sqrt(kBT/kx)=%.1f nm\n\n',...
        F/kx*1e9, mean(X)*1e9, sqrt(kBT/kx)*1e9);

%% 
%Q15 (实验方案):
% A. 光镊刚度 k 的测定:
%    (1) 均分法: k = kBT / <x^2> (最直接, 记录位置直方图);
%    (2) PSD/洛伦兹拟合: k = 2 pi gamma fc;
%    (3) 拖曳标定: 已知流速 v 产生 Stokes 力 F = 6 pi eta R v, k = F/<x>。
% B. 分子杨氏模量 Y(单分子拉伸):
%    分子一端固定于基底, 另一端连于光镊中的微球。
%    1) 移动光镊/样品台拉伸分子, 记录力 F 与伸长 ΔL;
%    2) 线性段斜率给出分子有效刚度 k_mol = F/ΔL;
%    3) 若截面积 A、原长 L0 已知, 则
%           Y = (F/A) / (ΔL/L0) = k_mol * L0 / A 。
%    (光镊力标定采用 A 中任一方法; 逐级增大 F 可测 F-ΔL 曲线及构象转变。)
fprintf('Q15: 见注释(刚度标定三法 + 单分子拉伸测杨氏模量方案)。\n');
fprintf('\n=== ans.m termine : Q1-Q15 全部作答完毕 ===\n');

%% ---------------------- 局部函数 ----------------------
function x = trap_det(k,gam,m,dt,N,x1,x2)
% 确定性光镊(回复力 -k x)的有限差分:
%   x_{i+1} = [(2+a-b) x_i - x_{i-1}]/(1+a),  a=gamma*dt/m, b=k*dt^2/m
    a = gam*dt/m;  b = k*dt^2/m;
    A = (2+a-b)/(1+a);  C = 1/(1+a);
    x = zeros(1,N); x(1) = x1; x(2) = x2;
    for i = 2:N-1
        x(i+1) = A*x(i) - C*x(i-1);
    end
end

function x = inert_free(dt,N,m,gam,kBT)
% 含惯性的自由粒子 (Ermak 格式, 同 inertiel.m)
    A = (2+dt*gam/m)/(1+dt*gam/m);  C = 1/(1+dt*gam/m);
    e = sqrt(2*kBT*gam)/(m+dt*gam)*dt^1.5*randn(1,N);
    x = filter(1,[1,-A,C],e);
end

function x = diff_free(D,dt,N)
% 过阻尼自由扩散随机游走
    x = [0, cumsum(sqrt(2*D*dt)*randn(1,N-1))];
end

function x = trap_ovd(k,gam,D,dt,N)
% 过阻尼光镊(回复力 -k x), 无外力
    alpha = k*dt/gam;
    x = filter(1,[1,-(1-alpha)], sqrt(2*D*dt)*randn(1,N));
end

function x = trap_ovd_force(k,gam,D,dt,N,F)
% 过阻尼光镊 + 恒定外力 F
    alpha = k*dt/gam;
    u = F*dt/gam + sqrt(2*D*dt)*randn(1,N);
    x = filter(1,[1,-(1-alpha)], u);
end

function [t,msd] = msd_curve(x,dt,maxlag,npts)
% 时间平均 MSD, 在 log 间隔的滞后上取值
    maxlag = min(maxlag,numel(x)-1);
    L = unique(round(logspace(0,log10(maxlag),npts)));
    L = L(L>=1);
    msd = zeros(size(L));
    for j = 1:numel(L)
        Lg = L(j);
        msd(j) = mean((x(Lg+1:end)-x(1:end-Lg)).^2);
    end
    t = L*dt;
end
