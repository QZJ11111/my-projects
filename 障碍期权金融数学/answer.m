function V = answer(k, r, q, sigma, B, T, smin, smax, N, M, kk)
    if nargin < 11
        kk = 0;   % 默认用显式格式
    end
    a = smin;
    b = smax;

    %% Task 1: 生成 S, t 网格
    x = linspace(a, b, N+1); 
    t = linspace(0, T, M+1); 
    [xc, tc] = meshgrid(x, t); 

    %% Task 2: 生成 x, tao 网格 (修正了时间方向)
    xx = linspace(log(a), log(b), N+1);
    tau_max = (sigma^2 / 2) * T;
    tao = linspace(0, tau_max, M+1); % 从 0 递增到最大值
    xxc = repmat(xx, M+1, 1);
    ttc = (T - tc) * (sigma^2/2);    % 反变换用的 tau 必须与 tc 同向：第 1 行对应 t=0

    dtao = tao(2) - tao(1); % 正步长
    dxx = xx(2) - xx(1);
    lam = dtao / dxx^2;     % 热方程 u_tau = u_xx 的网格比

    %% Task 4: 稳定性判断（只有显式格式受条件稳定限制）
    if kk == 0
        if 1 - 2*lam > 0
            disp('>>> Satisfy the convergence condition (显式格式满足稳定性条件)');
        else
            error('!!! 显式格式不满足稳定性条件：请增大 M 或减小 N，或改用 kk=1/2 !!!');
        end
    end

    %% Task 3: 边界与初始条件
    u = zeros(N+1, M+1);
    [~, Bi] = min(abs(xx - log(B)));

    aa = -0.5 * (2*(r-q)/sigma^2 - 1);
    bb = -(sigma^2/8) * (2*(r-q)/sigma^2 - 1)^2 - r;

    % 初始条件 (tau = 0)
    for i = 1:N+1
        u(i, 1) = max([exp(xx(i)) - k, 0]) * exp(-aa * xx(i));
    end
    
    % Up-and-out 敲出条件
    u(Bi:N+1, 1) = 0;

    %% Task 5: 差分核心循环
    % 障碍位以下的内点；i=1 (S=0) 与 i=Bi (障碍位) 都取 V=0，作为 Dirichlet 边界
    idx = (2:Bi-1)';
    nit = numel(idx);
    if nit < 1
        error('障碍位离 Smin 太近，网格内没有可用内点，请增大 N 或调整 B');
    end

    switch kk
        case 0
            method = 'Explicit FTCS';
        case 1
            % 隐式 (Backward Euler): -lam*u_{i-1} + (1+2*lam)*u_i - lam*u_{i+1} = u_i^n
            method = 'Implicit (Backward Euler)';
            lo = -lam * ones(nit,1);
            di = (1 + 2*lam) * ones(nit,1);
            up = -lam * ones(nit,1);
        case 2
            % Crank-Nicolson: 左右两侧都取半步
            method = 'Crank-Nicolson';
            lo = -lam/2 * ones(nit,1);
            di = (1 + lam) * ones(nit,1);
            up = -lam/2 * ones(nit,1);
        otherwise
            error('kk 只能取 0（显式）、1（隐式）、2（Crank-Nicolson）');
    end
    fprintf('>>> 使用 %s 格式, lam = dtao/dxx^2 = %.4g\n', method, lam);

    for j = 1:M
        if kk == 0
            % 显式: u_i^{n+1} = lam*(u_{i+1}^n + u_{i-1}^n) + (1-2*lam)*u_i^n
            u(idx, j+1) = lam * (u(idx+1, j) + u(idx-1, j)) + (1 - 2*lam) * u(idx, j);
        else
            % 隐式 / Crank-Nicolson: 每一步解一个三对角方程组
            if kk == 1
                rhs = u(idx, j);
            else
                rhs = (lam/2) * u(idx-1, j) + (1 - lam) * u(idx, j) + (lam/2) * u(idx+1, j);
            end
            u(idx, j+1) = solve_tridiag(lo, di, up, rhs);
        end

        % 边界条件与敲出条件
        u(1, j+1) = 0;
        u(Bi:N+1, j+1) = 0;
    end

    %% 逆变换与画图
    % fliplr 翻转列 (因为 tau 是 0 -> max，对应 t 是 T -> 0)，再转置
    U = (fliplr(u))'; 
    
    % 还原 V
    V = exp(aa * xxc + bb * ttc * 2 / sigma^2) .* U;
    Sx = exp(xx);

    % 5.a 2D 图
    figure(1)
    plot(Sx, V(1, :), 'LineWidth', 2);
    xlabel('S (Stock Price)');
    ylabel('V (Option Price)');
    title(['Option Price at Time 0 vs Stock Spot Price (' method ')']);
    grid on;
    xlim([smin, B]); % 限制 X 轴范围，让图好看

    % 5.b 3D 图
    figure(2)
    mesh(exp(xxc), tc, V);
    title(['Option Prices V(S,t) over the FDM Grid (' method ')']);
    xlabel('S (Stock Price)');
    ylabel('t (Time)');
    zlabel('V (Option Price)');
    xlim([smin, B]);
end

%% 局部函数：追赶法（Thomas 算法）解三对角方程组
function y = solve_tridiag(lo, di, up, d)
%   lo(i)*y(i-1) + di(i)*y(i) + up(i)*y(i+1) = d(i),  i = 1..n
%   lo(1) 与 up(n) 不参与运算
    n = numel(d);
    cp = zeros(n,1);
    dp = zeros(n,1);
    cp(1) = up(1) / di(1);
    dp(1) = d(1) / di(1);
    for i = 2:n
        w = di(i) - lo(i) * cp(i-1);
        cp(i) = up(i) / w;
        dp(i) = (d(i) - lo(i) * dp(i-1)) / w;
    end
    y = zeros(n,1);
    y(n) = dp(n);
    for i = n-1:-1:1
        y(i) = dp(i) - cp(i) * y(i+1);
    end
end
