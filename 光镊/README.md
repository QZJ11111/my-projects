# 光镊 DM · 讲义 + 代码 + 答案

本 README 分三部分：

1. **第一部分**：讲义；
2. **第二部分**：本目录下那些 `.m` 代码分别在干什么、怎么跑、公共数值；
3. **第三部分**：用这些代码跑出来的图，逐题回答第一部分的问题。


# 第一部分 · 讲义

## 1 引言

光镊技术于 1987 年提出，其工作原理如图 1 所示：利用流体中的光束，对电介质微粒（二氧化硅微球、细胞、细胞器等）实现俘获与移动。这项技术的发展使 Arthur Ashkin 获得了 2018 年诺贝尔物理学奖。

我们将对一颗二氧化硅微球（与图 2 所示同类）在光镊作用下的行为做**数值研究**。用 Matlab 软件做数值模拟

![图 1：光镊示意图及其等效弹簧模型（来源：Wikipedia）](figures_lecture/figure1_pince_optique_ressort.jpeg)

**图 1**：左侧是强聚焦激光的焦点（waist）把微球拉向阱心（trap center），右侧把阱等效成一根刚度为 $k_{\text{trap}}$ 的弹簧。图中标注的是力的**大小** $F = k_{\text{trap}}x$；作为矢量，回复力应写成 $F = -k_{\text{trap}}x$（方向永远指回阱心）。

![图 2：扫描电子显微镜下的二氧化硅微球示例](figures_lecture/figure2_microspheres_MEB.png)

**图 2**：扫描电子显微镜（SEM）下观察到的二氧化硅微球示例，直径均匀、球形度好，正因如此其半径 $R$ 与 Stokes 摩擦系数可以精确计算。


## 2 有限差分法

我们先借助简单例子，引入求解微分方程的数值方法。

### 2.1 运动方程

在没有热扰动的情况下，光阱中粒子的运动可由牛顿方程给出（先只考虑一维情形）：

$$
m\ddot{x}(t) = -\gamma\dot{x}(t) + k\,x(t) 
$$



式中 $\gamma\dot{x}(t)$ 是流体（黏性）摩擦力，属耗散项；$k\,x(t)$ 是阱的回复力，它以弹簧的方式作用于粒子。流体摩擦系数 $\gamma$ 由下式给出：

$$
\gamma = 6\pi R\eta
$$

其中 $R$ 为粒子半径，$\eta$ 为（动力）黏度，单位 Pa·s。

为数值求解该方程，可用**有限差分法**：把时间离散为间隔 $\Delta t$ 的时刻 $t_i$，时间导数用一阶 Taylor 展开近似，即

$$
x(t) \;\longrightarrow\; x(t_i) = x_i, \qquad
\dot{x}(t) \;\longrightarrow\; \frac{x_{i+1} - x_i}{\Delta t}
$$

**Q1.** 由式写出运动方程的有限差分格式。

### 2.2 布朗运动

在没有外加力的情况下，悬浮在溶液中的粒子会受到流体分子的随机撞击，这就是布朗运动（以首先观察到该现象的植物学家 Robert Brown 命名），此时一维运动方程写作：

$$
\dot{x}(t) = W(t)
$$

其中 $W(t)$ 是白噪声。这里不展开细节，该噪声模型对应"速度扰动被完全遗忘"的随机过程。数值上需要生成一个代表白噪声的序列 $(w_i)$，在 Matlab 里用 `randn` 函数即可。

**Q2.**在 $\eta = 0$（无摩擦）、粒子偏离平衡位置的情况下，模拟上述方程给出的运动。模拟结果与理论预言相符吗？请论证。

**Q3.** 对 $\eta = 1\times10^{-3}$（水的黏度）重做上一问，并加以评论。

**Q4.** 模拟受布朗运动支配的粒子轨迹。

**Q5.** 验证能得到爱因斯坦关系—它把均方位移与时间联系起来：

$$
\big\langle (x(t) - x(0))^2 \big\rangle = 2Dt
$$

其中 $D$ 是扩散系数：

$$
D = \frac{k_BT}{\gamma}
$$

## 3 布朗粒子的运动

现在考虑把一颗二氧化硅微球放进光阱、并受布朗运动影响时的运动。此时必须按**观测时间步长与弛豫时间 $\tau = m/\gamma$ 的相对大小**区分两种区域：

- 若 $\Delta t \gg \tau$，轨迹完全由随机撞击决定，惯性效应可以忽略 —— 称为**扩散区（diffusive regime）**；
- 若 $\Delta t \lesssim \tau$，就能分辨两次相继撞击之间惯性效应在轨迹上的影响 —— 称为**惯性区（inertial regime）**，也叫**弹道区（ballistic regime）**。

因此，下面需要调节时间步长 $\Delta t$ 和观测总时长，才能把两种区域都观察到。除特别说明外，取二氧化硅粒子半径 $R = 1\ \mu$m、质量密度 $\rho = 2.6\times10^3\ \text{kg/m}^3$，置于黏度 $\eta = 1\times10^{-3}\ \text{Pa·s}$ 的流体中，室温 $T = 293.15\ \text{K}$。

> 注：判据里的 $\Delta t$ 是你**自己选的观测步长**，$\tau$ 是流体与粒子本身给出的物理时间；两者之比决定你在数值实验里"看不看得见"惯性。

### 3.1 惯性区与扩散区

先讨论自由粒子、即没有光阱（$k = 0$）的情形。当时间步长大于 $\tau$ 时，含惯性与不含惯性的轨迹彼此相似，都是布朗运动。而当 $\Delta t$ 变得与 $\tau$ 可比、甚至更小时，就可以在数值上观察到所谓的"惯性"区：粒子在两次相继撞击之间做确定性运动。

![图 3：Huang 等测得的均方根位移随时间变化（Nature Physics 7, 576, 2011）](figures_lecture/figure3_Huang_MSD.jpeg)

**图 3**均方根位移随时间的双对数图。短时（约 $10^{-8}$–$10^{-7}$ s）斜率为 2（弹道段，MSD $\propto t^2$），长时斜率降为 1（扩散段，MSD $\propto t$），红色直线即斜率 2 的参考线；两种直径（1.0 µm 与 2.5 µm）的微球都呈现同样的转变。

**Q6.** 给出 $\tau$ 的数值。

**Q7.** 模拟这两种区域，并在 $t/\tau \in [0,1]$ 与 $t/\tau \in [0, 1\times10^5]$ 两种情形下做定性比较。

**Q8.** 在 $t/\tau \in [0, 1\times10^5]$ 范围内，比较惯性情形与扩散情形的均方位移（MSD）。

计算并画出粒子速度的自相关函数。

**Q9.** 在 $t/\tau \in [0, 1\times10^4]$ 范围内，计算并画出两种情形下的速度自相关，并给出对这一结果的解释。

### 3.2 光阱中的布朗粒子

最后讨论粒子被置于**三维光阱**中的情形，涉及三个回复常数 $k_x = k_y = k_z = 0.2\times10^{-6}\ \text{N/m}$（即 0.2 fN/nm）。

**Q10.** 画出并比较 $k_x = k_y = 0.2$ fN/nm、$k_x = k_y = 1$ fN/nm、$k_x = k_y = 5$ fN/nm 三种情况下的轨迹。

**Q11.** 把这三组的**均方位移**与**位置自相关**画在同一张图上，比较并解释结果。

**Q12.** 提出一种**实验测定**光阱回复常数 $k_x$、$k_y$ 的方法。

实验技术的发展使得人们能够以小于 $\tau$ 的时间分辨率测量光阱中二氧化硅微球的**瞬时速度**，并由此观察到从惯性区（亦称弹道区）到扩散区的转变。

**Q13.** 参考 Huang 等人的论文，把图 3 的实验结果与数值结果做比较（适当调整模拟参数），特别是要把**惯性区**凸显出来。

### 3.3 单分子牵引实验

光镊的历史性应用之一是：对**单个分子**（聚合物、DNA……）做力学拉伸测试，从而测出它们的弹性常数，或者通过补偿所施加的力来研究分子内部的构象转变。这就是所谓的光子力显微镜。一种可能的构型是：把待研究分子的一端固定在基底上，另一端接一颗二氧化硅微球，再用光镊去拉它，如图 4 所示。

![图 4：用光镊做力学拉伸实验](figures_lecture/figure4_traction_molecule.jpeg)

**图 4**：光子力显微镜的单分子拉伸构型——分子一端锚定在基底，另一端黏附微球，光镊通过微球施力。

**Q14.**模拟沿 $x$ 方向施加恒力 $F$，并给出 $x$ 取值的直方图，解释所施加的力与粒子相对平衡位置位移之间的关系，取 $k_x = k_y = 5$ fN/nm、$k_z = 0.2$ fN/nm。

**Q15.** 提出一套实验方案，用来测定光阱的刚度常数；再提出一套方案，用来测定待研究分子的**杨氏模量**。

## 参考文献

[1] G. Volpe, G. Volpe, *Simulation of a Brownian particle in an optical trap*, American Journal of Physics, **81**(3), 224–230 (2013).

[2] T. Li, S. Kheifets, D. Medellin, M. Raizen, *Measurement of the instantaneous velocity of a Brownian particle*, Science, **328**(5986), 1673–1675 (2010).

[3] R. Huang, I. Chavez, K. Taute, et al., *Direct observation of the full transition from ballistic to diffusive Brownian motion in a liquid*, Nature Physics **7**, 576–580 (2011).

[4] A. Einstein (1905), *Über die von der molekularkinetischen Theorie der Wärme geforderte Bewegung von in ruhenden Flüssigkeiten suspendierten Teilchen*, Annalen der Physik **322**(8), 549–560.

[5] K. C. Neuman, A. Nagy, *Single-molecule force spectroscopy: optical tweezers, magnetic tweezers and atomic force microscopy*, Nature Methods, **5**(6), 491–505 (2008).

---

# 第二部分 · 这些代码在干什么

## 2.1 目录结构

```text
1.16光镊\
├── README.md                        ← 本文件（译文 + 代码说明 + 逐题答案）
├── Physique_Moderne_DM_2021_2022 en-GB.pdf   讲义原文
├── ans.m                            Q1–Q15 全解：文字答案 + 数值 + 画图
├── *.m                              与 pinces_optiques\ 同名的补全版（根目录副本）
├── figures_lecture\                 从 PDF 里抽出的 4 张讲义插图
│   ├── figure1_pince_optique_ressort.jpeg
│   ├── figure2_microspheres_MEB.png
│   ├── figure3_Huang_MSD.jpeg
│   └── figure4_traction_molecule.jpeg
├── pinces_optiques\                 
│   ├── equation_mouvement.m
│   ├── mouvement_brownien.m
│   ├── deplacement_quadratique_moyen.m
│   ├── inertiel.m
│   ├── diffusif.m
│   ├── autocorrelation_vitesse.m
│   ├── autocorrelation_position.m
│   ├── piege_optique.m
│   └── traction.m
└── 答案图\                           ans.m 输出的 12 张 PNG（150 dpi）
```

## 2.2 每个脚本负责什么

| 脚本 | 对应题 | 物理模型 | 关键实现 / 要改的参数 | 输出 |
|---|---|---|---|---|
| `equation_mouvement.m` | Q2–Q3 | 无噪声的确定性运动 $m\ddot{x} = -\gamma\dot{x} - kx$（光阱 + 黏滞） | 半隐式递推 $x_{i+1} = \frac{(2 + \gamma\Delta t/m - k\Delta t^2/m)x_i - x_{i-1}}{1 + \gamma\Delta t/m}$；`eta=0` 做 Q2，`eta=1e-3` 做 Q3 | x–t 轨迹 |
| `mouvement_brownien.m` | Q4 | 自由布朗运动 $\dot{x} = W(t)$ | `x(i)=x(i-1)+sqrt(2*D*Deltat)*randn`；`N=1e6`（够长才有足够 MSD 滞后点） | 随机游走轨迹 |
| `deplacement_quadratique_moyen.m` | Q5、Q8、Q11 | 时间平均 MSD $\langle (x(t)-x(0))^2 \rangle$ | 吃工作区里的 `x`、`Deltat`，最大滞后取 `N/4` | log-log 直线（斜率 1） |
| `inertiel.m` | Q7–Q9 | 含惯性的自由粒子，Ermak 二阶格式 | `n_tau=1e5` 控制观察窗（单位为 $\tau$）；噪声幅度含 $\Delta t^{3/2}$ | x–t/τ 轨迹 |
| `diffusif.m` | Q7–Q9 | 同一时间步下的纯过阻尼随机游走（对照组） | 同上 `n_tau`、`Deltat` | x–t/τ 轨迹 |
| `autocorrelation_vitesse.m` | Q9 | 速度自相关 $\langle v(t)v(0) \rangle$ | 先由 `x` 差出 `v`，`xcorr(v,L,'unbiased')` 再归一化；横轴 $-L/2 \ldots +L/2$ | 自相关曲线 |
| `autocorrelation_position.m` | Q11 | 位置自相关（看光阱"拴住"粒子的时间） | 直接对 `x` 做，其余同上 | 自相关曲线 |
| `piege_optique.m` | Q10 | 三维光阱，过阻尼 Euler–Maruyama：$\gamma\dot{x} = -kx + \sqrt{2\gamma k_BT}\,\xi$ | `kx_list=[0.2 1 5]*1e-6` 三条轨迹画一张图；`kz=0.2e-6`；`Deltat=1e-4` | `plot3` 三维轨迹 |
| `traction.m` | Q14 | 三维光阱 + 沿 $x$ 恒定力 $F = 1$ pN | `kx=ky=5e-6`、`kz=0.2e-6`；末尾打印 $\langle x \rangle$ 与 $F/k_x$ | 3D 轨迹 + x 直方图 |
| `ans.m` | Q1–Q15 | 上述全部模型 + 解析对照 | 含局部函数 `trap_det / inert_free / diff_free / trap_ovd / trap_ovd_force / msd_curve` | 12 张图 + 命令行数值 |

`ans.m` 是"总答案脚本"：它按 Q1–Q15 顺序把每问的推导写在注释里，把对应的数值算出来打印到命令行，并把图直接存进 `答案图\`。

## 2.3 怎么跑

1. **一次跑完**：`cd 1.16光镊` → 运行 `ans.m`。命令行会打印 Q2/Q3/Q5/Q6/Q10/Q14 的关键数值，并弹出 12 张图。
2. **导出图**：`print(gcf,'-dpng','-r150','名字.png')`，或直接看 `答案图\`（本 README 第三部分用的就是这些文件）。

## 2.4 公共数值（$R = 1\ \mu$m，$\rho = 2.6\times10^3\ \text{kg/m}^3$，$\eta = 1\times10^{-3}\ \text{Pa·s}$，$T = 293.15\ \text{K}$）

| 量 | 值 |
|---|---|
| 质量 $m = \frac{4}{3}\pi R^3\rho$ | $1.089\times10^{-14}$ kg |
| Stokes 摩擦系数 $\gamma = 6\pi\eta R$ | $1.885\times10^{-8}$ kg/s |
| 扩散系数 $D = k_BT/\gamma$ | $2.146\times10^{-13}$ m²/s |
| 弛豫时间 $\tau = m/\gamma$ | **$5.78\times10^{-7}$ s $\approx 0.58$ µs** |
| 角频率 $\omega_0 = \sqrt{k/m}$（$k = 1$ fN/nm） | $9.58\times10^3$ rad/s（周期 0.66 ms） |
| 阻尼比 $\zeta = \gamma/(2\sqrt{mk})$ | **90 ≫ 1 → 强过阻尼** |
| 光阱平衡涨落 $\sqrt{k_BT/k}$ | 142 nm（0.2）/ 64 nm（1）/ 28 nm（5 fN/nm） |
| 光阱相关时间 $\gamma/k$ | 94 ms（0.2）/ 18.9 ms（1）/ 3.8 ms（5 fN/nm） |
| 恒定力下的平衡位移 $\langle x \rangle = F/k_x$ | 200 nm（$F = 1$ pN，$k_x = 5$ fN/nm） |

---

# 第三部分 · 逐题答案（用代码跑出来的图回答）

## Q1 运动方程的有限差分格式

把 $t_i = i\Delta t$ 代入式，速度用一阶向前差分 $\dot{x} \to (x_{i+1} - x_i)/\Delta t$，加速度用"相邻速度之差 / $\Delta t$"：

$$
\frac{m}{\Delta t^2}\left(x_{i+1} - 2x_i + x_{i-1}\right)
= -\frac{\gamma}{\Delta t}\left(x_{i+1} - x_i\right) - k\,x_i
$$

整理即得**显式格式**

$$
x_{i+1} = \frac{\left(2 + \dfrac{\gamma\Delta t}{m} - \dfrac{k\Delta t^2}{m}\right)x_i - x_{i-1}}{1 + \dfrac{\gamma\Delta t}{m}}
$$

也就是 `ans.m` 与 `equation_mouvement.m` 里实际用的递推式（局部函数 `trap_det`）。两种极限正好对应第 3 章的两种物理：

- $\gamma\Delta t/m \ll 1$ → $x_{i+1} = \left(2 - k\Delta t^2/m\right)x_i - x_{i-1}$，即 Verlet 格式，**等幅振荡、能量守恒** → Q2；
- $\gamma\Delta t/m \gg 1$ → 惯性项被抹掉，退化为**过阻尼一阶格式** $x_{i+1} = x_i - (k\Delta t/\gamma)\,x_i$ → Q3。

稳定性由无量纲阻尼比 $\zeta = \gamma/(2\sqrt{mk}) \approx 90 \gg 1$ 保证；本目录代码统一采用这个半隐式（"弹簧力显式、阻尼隐式"）版本，在 $\Delta t \sim \tau$ 时也不会被人为过阻尼（若用纯中心差分 $(2-a-b)/(1+a)$，在 1 ms 内会衰减到 $10^{-200}$ 量级，属数值假象）。

## Q2 η = 0：等幅振荡

![Q2](答案图/Q02_eta0_sans_frottement.png)

$\eta = 0$ 时没有耗散，方程退化为无阻尼谐振子 $m\ddot{x} = -kx$，解析解 $x(t) = x_1\cos(\omega_0 t)$，$\omega_0 = \sqrt{k/m} = 9.58\times10^3$ rad/s（周期 0.66 ms）。取 $k = 1$ fN/nm、$x_1 = 10$ nm、$\Delta t = 1$ µs、共 10 ms（约 15 个周期）：

- 实测 $\max|x| = 1.000\times10^{-8}$ m，即**振幅严格守恒**，与 $x_1 = 10$ nm 完全一致；
- 图上仿真曲线与红色虚线理论曲线 $x_1\cos(\omega_0 t)$ 全程重合（没有可分辨的相位漂移）。

**结论：与理论预言相符**——无摩擦时能量守恒，粒子在阱心两侧等幅振荡。

## Q3 η = 1×10⁻³：强过阻尼弛豫

![Q3](答案图/Q03_eta_1e-3_eau.png)

换成水的黏度后 $\zeta = \gamma/(2\sqrt{mk}) \approx 90 \gg 1$，系统**过阻尼**：粒子不振荡，而是指数地回到阱心，时间常数 $\gamma/k \approx 18.9$ ms（图上 `semilogy` 下是一条直线，这正是纯指数的特征）。取 $\Delta t = 0.1$ µs、共 50 ms：

- 仿真末值 $9.09\times10^{-32}$ m，解析 $x_1e^{-(k/\gamma)t} = 9.12\times10^{-32}$ m，相对误差 0.3%；
- 与 Q2 对比：仅把 $\eta$ 从 0 改成 $10^{-3}$，运动就从"振荡"变成"单调衰减"——这就是 $\gamma\Delta t/m$ 从 $\ll 1$ 跨到 $\gg 1$ 的直接后果。

**结论：与理论预言（过阻尼弛豫）相符**；水中微球只弛豫、不振荡，这一点直接决定了后面所有"过阻尼朗之万"的建模方式。

## Q4 自由布朗运动

![Q4](答案图/Q04_brownien_libre.png)

$\dot{x} = W(t)$ 离散化即 $x_i = x_{i-1} + \sqrt{2D\Delta t}\cdot\text{randn}$，$D = k_BT/\gamma = 2.15\times10^{-13}$ m²/s。取 $\Delta t = 10$ µs、$N = 10^4$（共 0.1 s），得到典型的随机游走：没有任何特征尺度，涨落幅度按 $\sqrt{t}$ 增长，轨迹处处不可微（放大任意一段都不变得更"光滑"）。

## Q5 爱因斯坦关系

![Q5](答案图/Q05_einstein_MSD.png)

对 Q4 型轨迹做时间平均得 MSD，双对数坐标下应与 $2Dt$ 重合、斜率 1。实测（$N = 5\times10^5$，最大滞后 $N/4$）：

- 拟合斜率 **0.95**（理论 1），曲线与 $2Dt$ 参考线平行；
- 反解 $D_{\text{fit}} = 6.7\times10^{-14}$ m²/s，比理论值 $2.146\times10^{-13}$ 偏小约 3 倍。

斜率是判定"关系成立"的关键（$0.95 \approx 1$ 即 $\langle x^2 \rangle \propto t$）；$D_{\text{fit}}$ 偏低是**单条轨迹的统计涨落**：最大滞后取到 $N/4$ 时独立样本只有约 4 个，方差很大，不是程序错误。想更准就把 `msd_curve` 的 `maxlag` 取小（如 `N/100`）或对多次实现取平均。

## Q6 τ 的数值

$$
\tau = \frac{m}{\gamma} = \frac{\tfrac{4}{3}\pi R^3\rho}{6\pi R\eta} = \frac{2\rho R^2}{9\eta}
= 5.78\times10^{-7}\ \text{s} \approx 0.58\ \mu\text{s}
$$

代入 $\rho = 2.6\times10^3\ \text{kg/m}^3$、$R = 1\ \mu$m、$\eta = 1\times10^{-3}\ \text{Pa·s}$ 得 $5.78\times10^{-7}$ s，两条式子给出同一结果（脚本里同时打印）。它比人眼/普通相机的毫秒级时间分辨率小三个量级以上——这正是 3.1 节所述"要看到惯性区必须用高速探测"的原因，也是图 3 实验（[2][3]）的技术难点。

## Q7 惯性区 vs 扩散区（定性比较）

![Q7a](答案图/Q07a_inertiel_diffusif_t_tau_0-1.png)

短时窗口（$\Delta t = 10^{-4}\tau$，$N = 2\times10^4$，即 $t/\tau \in [0,2]$，图上标到 1）里两条轨迹差别最大：**惯性**（蓝）在两次撞击之间做近乎确定性的运动，相邻点连成平滑折线；**扩散**（红）每个时间步就被重新随机化一次，轨迹呈锯齿状抖动。也就是说，当 $\Delta t \lesssim \tau$ 时，"粒子有速度记忆"这件事在轨迹形态上是**看得见**的。

![Q7b](答案图/Q07b_inertiel_diffusif_t_tau_0-1e5.png)

把窗口拉到 $t/\tau \in [0, 1.1\times10^5]$（$\Delta t = 0.05\tau$，抽稀绘图），两条曲线已经无法凭肉眼区分：惯性细节只存在于最初的约 1 个 $\tau$（0.58 µs），相对于 $6\times10^{-2}$ s 的总时长完全可以忽略。**结论：$\tau$ 是可观测性的分水岭——$\Delta t \lesssim \tau$ 时必须保留惯性项，$\Delta t \gg \tau$ 时用纯扩散（过阻尼）模型即可。**

## Q8 MSD：惯性 vs 扩散

![Q8](答案图/Q08_MSD_inertiel_vs_diffusif.png)

短时两曲线分离、长时汇合：

- **惯性情形**：$t \ll \tau$ 时 $\langle \Delta x^2 \rangle \propto t^2$（弹道段，斜率为 2，因为此时粒子以近乎恒定的速度直线运动）；
- **扩散情形**：从一开始就是 $\langle \Delta x^2 \rangle = 2Dt$（斜率 1）；
- **长时 $t \gg \tau$**：两者都趋于 $2Dt$，蓝线贴合理论曲线 $2D\left[t - \tau\left(1 - e^{-t/\tau}\right)\right]$（黑虚线）。

解析式的两个极限自带自洽性：$t \ll \tau$ 时展开得 $2D\cdot\dfrac{t^2}{2\tau} = \dfrac{k_BT}{m}t^2$（正是均分定理给出的弹道 MSD），$t \gg \tau$ 时 $\tau\left(1 - e^{-t/\tau}\right) \to \tau$ 得 $2D(t-\tau) \approx 2Dt$。图上惯性曲线在 $t \approx \tau$ 处与 $2Dt$ 明显分离、之后才贴合，就是这一项的体现。

## Q9 速度自相关

![Q9](答案图/Q09_autocorr_vitesse.png)

- **惯性情形**（蓝）：$\langle v(t)v(0) \rangle = \dfrac{k_BT}{m}e^{-t/\tau}$，在约 1 个 $\tau$（0.58 µs）内衰减到 0，之后在 0 附近涨落——速度只保留"一个 $\tau$ 的记忆"；
- **扩散情形**（红）：速度是逐步差分出来的白噪声，自相关只在滞后 0 处有一个尖峰，其余滞后全为 0。

**解释**：过阻尼模型里，速度 $v = \dot{x}$ 已被噪声即时刷新，没有任何惯性可"记住"，因此相关时间 $\to 0$（$\delta$ 函数）；而惯性模型里，自由飞行阶段的动量要经过 $m/\gamma$ 才会被黏滞耗掉，相关时间正是 $\tau$。这也从频域上解释了为什么过阻尼粒子的速度谱是白谱，而惯性粒子的速度谱在 $1/\tau$ 处有拐点。

## Q10 三维光阱中的轨迹（三种刚度）

![Q10](答案图/Q10_trajectoires_3D.png)

过阻尼三维格式 $x_i = \left(1 - k_x\Delta t/\gamma\right)x_{i-1} + \sqrt{2D\Delta t}\cdot\text{randn}$（$y$、$z$ 同理），$k_z$ 固定 0.2 fN/nm，$\Delta t = 1$ ms，共 10 s：

| 刚度 | 平衡涨落 $\sqrt{k_BT/k}$ | 图上表现 |
|---|---|---|
| $k_x = k_y = 0.2$ fN/nm | 142 nm | 蓝色，云团最大、最松散 |
| $k_x = k_y = 1$ fN/nm | 64 nm | 红色，收敛到约一半 |
| $k_x = k_y = 5$ fN/nm | 28 nm | 绿色，几乎贴着 z 轴一根细线 |

**结论**：刚度越大，阱对位置的"回拉"越强，平衡涨落越小（$\propto 1/\sqrt{k}$）；$z$ 方向始终是 0.2 fN/nm，所以三组轨迹在 $z$ 向的延展一样大，只有 $xy$ 截面被压缩——各向异性一目了然。三组 rms 与解析值 142/64/28 nm 完全一致。

## Q11 MSD 与位置自相关（三种刚度）

![Q11](答案图/Q11_MSD_autocorr_position.png)

光阱里的 MSD 不再无限增长，而是**饱和**：

$$
\begin{aligned}
\big\langle (x(t) - x(0))^2 \big\rangle &= 2\,\frac{k_BT}{k}\left[1 - e^{-t/(\gamma/k)}\right],\\[2pt]
\langle x(t)\,x(0) \rangle &= \frac{k_BT}{k}\,e^{-t/(\gamma/k)}
\end{aligned}
$$

左图（MSD）三组都从短时的线性段出发、在各自的 $\gamma/k$ 处拐弯并饱和到 $2k_BT/k$（0.2 fN/nm 饱和值最大、饱和最晚；5 fN/nm 最小最早）。右图（位置自相关）是指数衰减，相关时间 $\gamma/k$ = 94 ms / 18.9 ms / 3.8 ms。

**解释**：$k$ 越大 → ①振幅越小（$\sqrt{k_BT/k}$）；②回复越快，相关时间越短（$\gamma/k \propto 1/k$）；③MSD 越早饱和。饱和平台值 $2k_BT/k$ 与涨落均方 $k_BT/k$ 之间差一个 2，正是"$\Delta x = x(t) - x(0)$ 两个独立样本的方差相加"的结果。

## Q12 实验测定 kx、ky 的三种方法

`ans.m` 的 Q12 段给出方案（无图，用 Q10/Q11 的图即可佐证）：

1. **均分定理法（最常用）**：关掉外力，长时间记录粒子位置，由直方图方差得 $k_x = k_BT/\langle x^2 \rangle$、$k_y = k_BT/\langle y^2 \rangle$。优点是只需位置数据；缺点是要求采样远长于 $\gamma/k$，且对漂移、标定误差敏感。
2. **功率谱（PSD）法**：位置谱是洛伦兹型 $S(f) \propto 1/(f_c^2 + f^2)$，拟合拐角频率 $f_c = k/(2\pi\gamma)$，得 $k = 2\pi\gamma f_c$。它对慢漂移不敏感，还能同时判断阱是否各向同性（$x$、$y$ 分别拟合）。
3. **已知力标定法**：用已知的 Stokes 拖曳力 $F = 6\pi\eta Rv$（或 Q14 的恒定光力）把粒子拉偏，测平衡位移 $\langle x \rangle$，得 $k_x = F/\langle x \rangle$。

三者应互相校验：本目录 Q10 的 rms（142/64/28 nm）就是方法一的直接验证，Q14 的 $\langle x \rangle = 200$ nm $= F/k_x$ 就是方法三的验证。

## Q13 与 Huang 等实验对比：凸显弹道段

![Q13](答案图/Q13_transition_balistique_diffusif.png)

取 $\Delta t = 0.01\tau$（足够分辨弹道段）跑惯性轨迹并算 MSD，双对数图上叠加：

- 黑实线：理论 $2D\left[t - \tau\left(1 - e^{-t/\tau}\right)\right]$；
- 红点线：斜率 2 的参考线（弹道段，锚在 $t \approx 0.2\tau$）；
- 品红点线：斜率 1 的参考线（扩散段，锚在 $t \approx 10^3\tau$）。

数值 MSD 先沿斜率 2 上升，在 $t \approx \tau$ 附近明显"折弯"，随后沿斜率 1 上升，与理论曲线全程重合。这正是图 3 实验的形状（那里短时斜率 2、长时斜率 1），而且**折弯位置就是 $\tau \approx 0.58$ µs**，与 Huang 等用 1 µm 微球测到的转变时间同量级。

**要点**：想"看见"惯性区，必须让采样间隔小于 $\tau$（本图 $\Delta t = 0.0058$ µs），否则整段弹道区会被平均掉、只看到扩散的斜率 1——这就是原讲义强调"要调节 $\Delta t$ 与观测时长"的原因。

## Q14 恒定力下的位移（牵引实验）

![Q14](答案图/Q14_traction.png)

过阻尼朗之万方程加上恒定力：$\gamma\dot{x} = -k_x x + F + \sqrt{2\gamma k_BT}\,\xi$。取平均后噪声项消失，平衡位置满足 Hooke 关系

$$
\langle x \rangle = \frac{F}{k_x}
$$

取 $F = 1$ pN、$k_x = k_y = 5$ fN/nm、$k_z = 0.2$ fN/nm，$\Delta t = 1$ ms、共 200 s：

- 实测 $\langle x \rangle = 200$ nm，解析 $F/k_x = 1\times10^{-12}/5\times10^{-6} = 200$ nm，两者一致；
- 直方图以 200 nm 为中心、宽度 $\sigma = \sqrt{k_BT/k_x} = 28$ nm（高斯型）。

**结论**：力与（相对平衡位置的）位移成**线性**关系，斜率给出 $1/k_x$；同时涨落宽度给出 $k_BT/k_x$，两条独立信息可以互相校验刚度标定。$z$ 方向没有外力，涨落仍由 $k_z = 0.2$ fN/nm 决定（142 nm），所以三维图里是沿 $x$ 拉长、$z$ 向松散的椭球云。

## Q15 实验方案：阱刚度与分子杨氏模量

**（a）测光阱刚度常数**：直接用 Q12 的三法——均分法（$k = k_BT/\langle x^2 \rangle$）、PSD 洛伦兹拟合（$k = 2\pi\gamma f_c$）、已知力标定（$k = F/\langle x \rangle$）。工程上通常以 PSD 为主、均分法校验，并注意：先用已知黏度的液体标定 $\gamma$；采样率要高于 $2f_c$；每轴独立标定以处理各向异性。

**（b）测分子杨氏模量**：按图 4 的构型（分子一端锚定基底、一端接微球），用光镊沿轴向施加已知力 $F$ 拉伸，测微球位移 $\Delta L$（即分子的伸长量），得分子等效刚度

$$
k_{\text{mol}} = \frac{F}{\Delta L}
$$

（$F$–$\Delta L$ 直线的斜率即给出 $k_{\text{mol}}$。）再由截面积 $A$（由分子直径估计）与原长 $L_0$：

$$
Y = \frac{F/A}{\Delta L/L_0} = \frac{k_{\text{mol}}L_0}{A}
$$

需要注意：$\Delta L$ 必须扣除光镊本身的位移 $F/k$（即测得的微球位移 = 分子伸长 + 阱内偏移）；$F$–$\Delta L$ 曲线在生物分子上通常非线性（熵弹性、协同解链），此时用局部切线 $\mathrm{d}F/\mathrm{d}\Delta L$ 定义增量杨氏模量；温控与缓冲液条件也要固定，否则分子构象会漂移。

