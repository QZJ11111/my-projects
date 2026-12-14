# 突然发现2021年时候自己做了个金融小分析，哈哈虽然我求都不懂，但蛮有意思！

## 一些金融概念

### 基础操作（买卖与方向）

**做多**：买入，赌涨。你现在花100块买了张门票，你希望明天门票涨到200块。这就是做多。平常人炒股，默认就是做多。

**做空**：借东西卖掉，赌跌。你找朋友借了张门票，现在市价100块，你立刻卖掉拿到100块。明天门票跌到了50块，你再花50块买一张还给朋友。你净赚50块。（先卖后买，跌了才赚钱）

**多头 vs 空头**

多头：看涨的人（手里拿着票，天天盼着涨）。

空头：看跌的人（借了票卖掉，天天盼着跌）。

### 现货 vs 衍生品

**标的资产**：门票就是标的。期权、期货都是建立在这张门票上的游戏叫 $S$。

**期权**：交定金签合同的特权；你花 10 块钱（定金），签了个合同："下个月我可以按 100 块买你的门票"。那个定金 10 块钱就是期权的价格，也就是 $V$。

**看涨期权**：赌涨的合同。刚刚说的花 10 块定金，锁定 100 块买入的特权

**看跌期权**：赌跌的合同（像买保险）。你手里有张门票怕砸手里，你花 10 块钱签合同："下个月我可以用 100 块把票卖给你"。如果真跌到20块了，你强行按100块卖给他，成功避险。

**行权价**：合同里提前定好的那个价。合同里写死的那 100 块。不管市场价怎么变，你都有权按 $K$ 来交易。

**到期日**：合同的死期。过了这一天，合同就作废，没得玩了。

**期权费 / 权利金**：买合同交的定金 $V$。到底这个定金交多少才不吃亏？这就是整个 BS 公式要解决的事。

### 小故事

一开始，买期权的人（买方）手里没有股票，卖期权的人（卖方）手里通常也没有股票。 他们交易的仅仅是一张合同（期权 $V$）。

**场景：看涨期权（赌房子涨价）**

**买方（小明，散户）**：手里有 10 万块钱，没有房子。他觉得明年房价会暴涨。他把 10 万块钱（定金 $V$）给开发商，换来了一张合同。

**卖方（开发商，老李）**：手里有 100 套房子（但他想卖房变现），或者手里一套都没有（他是搞金融的，空手套白狼）。他收下小明的 10 万块钱（定金 $V$），给小明签了一张合同。

合同上写的是： "一年后，小明有权按 100 万的价格，从开发商这里买一套房。"（这就是行权价 $K$）

小明（买方）：手里有 10万块减去定金，以及一张合同。没有房子。

老李（卖方）：手里有 定金 $V$，以及交付房子的义务。房子还在他手里（或者他根本不打算现在买）。

如果房价暴涨到 150 万（ $S = 150$ 万）：

小明拿着合同来找老李："按 100 万卖给我！"老李（卖方）傻眼了。他手里如果有房，就按 100 万卖给小明，他亏了 50 万。如果他手里没房，他得去市场上花 150 万买一套，再按 100 万卖给小明，他亏得更惨！所以，老李（卖方）作为收了定金的"保险公司"，在签合同的那一刻，就欠了小明一个"低价买房的承诺"。为了不破产，老李在一年内，必须偷偷去市场上买房子（股票 $S$）囤着。这就是我们前面说的买入现货对冲。

如果房价跌到 50 万（ $S = 50$ 万）：

小明直接撕毁合同："我不按 100 万买了，我去市场上花 50 万买。"老李（卖方）笑了，白赚了小明的 10 万块定金（ $V$）。

双方就是一个看涨一个看跌~~

既然买家赌涨，卖家赌跌。那买家应该给卖家交多少定金（ $V$）才公平？如果股票像死水一样根本不波动，那买家大概率赢不了，定金 $V$ 可能只要 1块钱。如果股票天天像过山车一样暴涨暴跌，那买家赢的概率很大，定金 $V$ 可能就要 20万。

下面我们就来算这个 $V$！（相当于咱们在助纣为虐！帮助券商！）

## 计算公式

### BM公式

这就是我买了一个未来能按固定价格 $K$ 买入股票的权利。假设支付连续股息率 $q$ 的股票价格 $S$ 遵循以下过程：

$$dS_t = (r - q)S_t\,dt + \sigma S_t\,dW_t$$

这就几何布朗运动 BM公式。它描述的是股票价格 $S$ 在极其微小的一段时间 $dt$ 内，是怎么变化的（ $dS_t$）。

两坨东西组成：大趋势 + 随机波动。

**大趋势（漂移项）**： $(r - q)S_t\,dt$ 

 $r$ 是无风险利率（比如银行存款利息）。 $q$ 是股票的分红率（股息率）。股票分红后，股价会自动下跌（除息），所以要把分红从收益里扣掉。这部分的意思是在平均意义上，股票的预期收益率是跟着无风险利率 $r$ 走的，但会因为发了红利 $q$ 而被削减一点。说人话就是你买一只股票，人家公司在国家平安时期最好的方法（宣称无风险）就是把你的钱直接存银行！！然后吃利息稳不稳就问你！无风险！除非国家灭亡！ $r$ 就是这个利率；然后挣了钱得分吧，给大家分 $q$！这个存的钱就少了，所以是 $r-q$！

**随机波动（扩散项）**： $\sigma S_t\,dW_t$ 

 $\sigma$ 是波动率代表这只股票的剧烈程度。 $dW_t$ 是维纳过程，代表市场里的随机噪音和不可预测的突发事件。这部分的意思是股票价格永远在随机波动，波动幅度跟股票的当前价格成正比，并且由 $\sigma$ 决定波动有多野。因为股票价格有随机项（ $dW_t$），不能用普通微积分来算期权价格。需要用到伊藤引理引出 Black-Scholes 方程。

### 期权价格

现在我们来推导一下 $V$ 期权的定价~~~

假设股票价格 $S$ 随着时间 $t$ 变化，一个是稳步上涨（有风险的期望收益 $\mu$），另一个是随机瞎跳（波动率 $\sigma$）。 写成随机微分方程（SDE）就是：

$$dS = \mu S\,dt + \sigma S\,dW$$

这里用 $\mu$ 代表真实的预期收益率，不是前面的 $r$ 哦，后面会把它干掉

期权价格 $V$ 是股票价格 $S$ 和时间 $t$ 的函数，即 $V(S, t)$。

如果 $V$ 只是普通的函数，普通的微积分（泰勒展开）告诉我们： $dV = \dfrac{\partial V}{\partial t}dt + \dfrac{\partial V}{\partial S}dS$ （一阶就够了）。

但是在金融世界里，股票是随机波动的！ 数学家伊藤发现，因为 $dW^2 = dt$（随机项的平方不能忽略），泰勒展开必须保留到二阶项。 所以，期权价格的变化量 $dV$ 变成：

$$dV = \frac{\partial V}{\partial t}dt + \frac{\partial V}{\partial S}dS + \frac{1}{2}\frac{\partial^2 V}{\partial S^2}(dS)^2$$

把第一步的 $dS$ 代进去，展开后把 $(dS)^2$ 里的高次项（ $dt^2$ 和 $dt\,dW$）全部当成 0 扔掉，

 $dt$ 是时间的微小变化，所以 $dt^2$ 是 $dt$ 的高阶无穷小，所以在积分取极限时趋于 0。

 $dW$（随机扰动）本身的量级是 $\sqrt{dt}$ 所以 $dt \cdot dW$ 的量级是 $dt^{1.5}$，也是比 $dt$ 高阶的无穷小，在极限里也是 0。

注：

在普通微积分里 $(dW)^2$ 早就小得没影了。但在随机微积分里不能扔！它等于 $dt$！布朗运动波动率的平方是不抵消的。它积累下来的方差，恰好等于流逝的时间 $dt$。

数学上严格的表达是： $dW_t \cdot dW_t \to dt$ （在均方意义下收敛）。

从数学定义上讲，维纳过程 $W_t$ 的增量 $dW = W_{t+dt} - W_t$ 服从正态分布：

$$dW \sim \mathcal{N}(0, dt)$$

它的期望（均值）是 0（说明不会一直往一个方向偏）。

它的方差是 $dt$。

在统计学里，如果一个东西的方差是 $dt$，那么它的标准差就是 $\sqrt{dt}$。 所以在微积分取极限的视角下，我们记 $dW$ 的量级为 $O(\sqrt{dt})$。

只剩下 $\sigma^2 S^2 dt$。 整理一下，我们就能得到期权价值 $dV$ 的随机微分方程：

$$dV = \left( \frac{\partial V}{\partial t} + \frac{1}{2}\sigma^2 S^2 \frac{\partial^2 V}{\partial S^2} + \mu S \frac{\partial V}{\partial S} \right)dt + \left( \sigma S \frac{\partial V}{\partial S} \right)dW$$

 $dV$ 里面有一个可怕的随机项 $dW$（代表风险）。假设你是个聪明的投资者，你想赚期权的钱，但你又极度讨厌风险（不想看到 $dW$ 那个随机项）。

你造了一个投资组合 $\Pi$：你买入 1 份期权 $V$，同时做空（卖出） $\Delta$ 份股票。 数学上表示为：

$$\Pi = V - \Delta S$$

无风险对冲就是你既买了个期权，又借了点股票卖掉，一正一负，完美抵消了股票瞎涨瞎跌的风险。

做空的意思就是假设你开了一家雨天保险公司。你买入了一份期权 $V$ 相当于你买了一把雨伞（如果下雨，伞能挡雨，对你有好处）。你卖出了 $\Delta$ 份股票 $S$ 相当于你向别人卖出了下雨理赔险（如果下雨，你要赔钱给别人，对你有坏处）。

如果突然下暴雨（股票大跌）你的雨伞（期权）变得非常值钱，你赚了但你要赔别人理赔金（股票做空亏损）。一正一负，你总的钱包几乎不变。

如果一直是大晴天（股票大涨）：你的雨伞变成了废铁（期权归零）；但别人没找你理赔，你白赚了保费（股票做空赚钱）。一正一负，你总的钱包还是几乎不变。

通过这种方式，把你总资产 $\Pi$ 的波动彻底抹平了。无论股票怎么乱跳，你的总资产就是一个稳稳当当的常数。

因为你是做空（卖出）。你手里本来没有股票，你是找券商借了股票卖掉，所以你的资产里，这部分是负的。

你的投资组合的变化量是：

$$d\Pi = dV - \Delta\,dS$$

把刚才的 $dV$ 和第一步的 $dS$ 统统代进去。为了让风险（ $dW$）彻底消失，你聪明地选择：

$$\Delta = \frac{\partial V}{\partial S}$$

（这就是大名鼎鼎的 Delta 对冲！） 当 $\Delta$ 取这个值时，方程里的 $dW$ 竟然完美抵消了！ 你的投资组合变成了一个绝对确定的、没有风险的组合：

$$d\Pi = \left( \frac{\partial V}{\partial t} + \frac{1}{2}\sigma^2 S^2 \frac{\partial^2 V}{\partial S^2} \right)dt$$

既然这个组合 $\Pi$ 现在毫无风险，那在完美的市场里，它的收益率必须等于银行的存款利息 $r$。（如果不相等，大家就会疯狂套利，市场就乱了）。 根据"把钱存银行"的原理：

$$d\Pi = r \Pi\,dt$$

现在：

$$\left( \frac{\partial V}{\partial t} + \frac{1}{2}\sigma^2 S^2 \frac{\partial^2 V}{\partial S^2} \right)dt = r \left( V - \frac{\partial V}{\partial S} S \right)dt$$

（注：右边的 $\Pi$ 被替换成了 $V - \Delta S$，即 $V - \dfrac{\partial V}{\partial S} S$。）

两边同时除以 $dt$，把等号右边的项全部移到左边：

$$\frac{\partial V}{\partial t} + \frac{1}{2}\sigma^2 S^2 \frac{\partial^2 V}{\partial S^2} - rV + rS \frac{\partial V}{\partial S} = 0$$

合并一下同类项，把 $S\dfrac{\partial V}{\partial S}$ 的系数合并为 $(r - q)$ （如果有分红 $q$ 的话）：

则有 Black-Scholes 偏微分方程：

$$\frac{\partial V}{\partial t} + \frac{1}{2}\frac{\partial^2 V}{\partial S^2}\sigma^2 S^2 + (r - q)S\frac{\partial V}{\partial S} - rV = 0$$

真实收益率 $\mu$ 竟然消失了！ 这意味着：期权到底值多少钱，跟这只股票未来是涨是跌（人们的预期）毫无关系！（这就是风险中性的由来）。

期权和股票是寄生关系：只要你按照 $\dfrac{\partial V}{\partial S}$ 的比例去对冲，你就能消灭风险

好了，有了这个公式就可以计算了！

障碍期权（也称为敲入或敲出期权）就是标准的看涨或看跌期权，只不过如果标的资产价格在期权到期前的任何时间穿过了预设的（障碍）水平 $B$，它们就会消失（敲出）或开始存在（敲入）。它们有一套相当标准的命名惯例，用来描述障碍水平是低于还是高于当前资产价格（向下或向上）、期权在穿过障碍时是消失还是出现（敲出或敲入），以及它们是否具有标准的看涨或看跌收益。例如，零补偿的向上敲出看涨期权的收益为：

$$h_{\text{up-and-out call}}(S_T) = \begin{cases} \max(S_T - K, 0), & \text{如果 } \max\limits_{0 \le t \le T} S_t < B \\ 0, & \text{其他情况} \end{cases}$$

在看跌就是赌股票跌。它的赚钱逻辑跟看涨刚好反过来。看涨期权是股票涨过约定的 $K$ 你赚钱，看跌期权是股票跌穿约定的 $K$ 你赚钱。比如约定 $K$ 是100，跌到了50，你就能用50在市场上买，然后按100卖给别人，赚差价。在这个障碍期权的场景里，看跌期权是啥意思呢也就是向上敲出看跌期权

这时候你买的是一张赌跌的彩票。你希望股票一直跌，跌得越多你赚得越多。但是，这张彩票有一个天花板 $B$（比如150）。只要股票中途反弹，往上摸到了150，你的彩票立刻爆掉作废。

为什么会有这种奇葩的设定？因为这种期权通常卖得很便宜，属于打折买的。如果股票老老实实往下跌，没碰过天花板，你到期就能拿到 $\max(K - S_T, 0)$ 的收益。但如果股票暴涨，冲过了天花板，那你本来赌跌就赌错了，期权瞬间归零你也不心疼，因为你当初买它的成本极低。

如果障碍线在下面，那就是向下敲出看跌期权。意思是股票跌破了线 $B$，期权就作废，因为你跌得太狠，庄家赔不起了。

通过时间变量代换 $\tau = T - t$，期权满足的方程变为：

$$\frac{\partial V}{\partial \tau} = \frac{1}{2}\frac{\partial^2 V}{\partial S^2}\sigma^2 S^2 + (r - q)S\frac{\partial V}{\partial S} - rV$$

并且看涨期权的收益变成了初始条件：

$$V(S, 0) = \max\{S - K, 0\}$$

设最低股票价格为 $S = 0$。向上敲出看涨期权的边界条件为：

$$V(S = 0, \tau) = 0 \,; \qquad V(S = B, \tau) = 0$$

### 数值计算

本项目旨在研究 BS 方程数值解的性质，具体如下：

将 BS 方程化简为热传导方程，使用选择的有限差分法（FDM）格式求解热传导方程；即显式、隐式或 Crank-Nicolson 格式。

我们先得建模，首先得画网格！

先将无穷的连续空间（资产价格）与时间域，切割为有限个等距的二维网格矩阵（ $N \times M$）。这是所有数值计算的数据底座，将微积分问题降维成代数运算问题。

考虑以下定义域： $x$ 区间为 $[a,b]$， $t$ 区间为 $[0,T]$。按照以下方式生成 $x, t$ 坐标下的网格：

- 空间（ $x$）区间等分为 $N$ 份（即包含 $N+1$ 个边界点）。索引值必须符合 MATLAB 数组的索引习惯，即从 1 到 $N+1$。
- 时间（ $t$）区间等分为 $M$ 份（即包含 $M+1$ 个边界点）。索引值必须符合 MATLAB 数组的索引习惯，即从 1 到 $M+1$。

 $N+1$ 个点就是 $N$ 段~

### 热力学等效

将未知函数 $V(S,t)$ 变为未知函数 $v(x, \tau)$，然后再变为未知函数 $u(x, \tau)$ 计算对应于将 BS 方程转换为热传导方程的有限差分法（FDM）网格：

$$\frac{\partial u}{\partial \tau} = \frac{\partial^2 u}{\partial x^2}$$

注意变量代换为：

$$S = \exp(x), \quad t = T - \frac{2\tau}{\sigma^2}$$

带有连续分红 $q$ 的 Black-Scholes 方程长这样：

$$\frac{\partial V}{\partial t} + \frac{1}{2}\sigma^2 S^2 \frac{\partial^2 V}{\partial S^2} + (r - q)S \frac{\partial V}{\partial S} - rV = 0$$

（令 $S = \exp(x)$，即 $x = \ln S$）现在，把 $V(S, t)$ 变成 $v(x, t)$。 根据微积分的链式法则，求偏导：

$$\frac{\partial V}{\partial S} = \frac{\partial v}{\partial x} \frac{dx}{dS} = \mathbf{\frac{1}{S} \frac{\partial v}{\partial x}}$$

$$\frac{\partial^2 V}{\partial S^2} = \frac{\partial}{\partial S} \left( \frac{1}{S} \frac{\partial v}{\partial x} \right) = \mathbf{\frac{1}{S^2} \left( \frac{\partial^2 v}{\partial x^2} - \frac{\partial v}{\partial x} \right)}$$

把这两个结果代回初始方程：

$$\frac{\partial v}{\partial t} + \frac{1}{2}\sigma^2 S^2 \left[ \frac{1}{S^2} \left( \frac{\partial^2 v}{\partial x^2} - \frac{\partial v}{\partial x} \right) \right] + (r - q)S \left[ \frac{1}{S} \frac{\partial v}{\partial x} \right] - rv = 0$$

外面的 $S^2$ 和里面的 $\dfrac{1}{S^2}$ 抵消，外面的 $S$ 和里面的 $\dfrac{1}{S}$ 抵消。 化简后，方程变成了：

$$\frac{\partial v}{\partial t} + \frac{1}{2}\sigma^2 \frac{\partial^2 v}{\partial x^2} - \frac{1}{2}\sigma^2 \frac{\partial v}{\partial x} + (r - q) \frac{\partial v}{\partial x} - rv = 0$$

合并一下一阶导数的项：

$$\frac{\partial v}{\partial t} + \frac{1}{2}\sigma^2 \frac{\partial^2 v}{\partial x^2} + \left( r - q - \frac{1}{2}\sigma^2 \right) \frac{\partial v}{\partial x} - rv = 0$$

（ $S$ 全被消灭了，变成了常系数但还有一阶导数项 $\dfrac{\partial v}{\partial x}$，它像一阵风，干扰热传导。）

（令 $v(x, t) = e^{\alpha x + \beta t} u(x, t)$）为了把那阵（一阶导数）干掉，数学家引入指数项代换。

这里设：

$$v = e^{\alpha x + \beta t} u$$

求导代进去（过程极其繁琐，这里直接给结果）：

$$\frac{\partial v}{\partial t} = e^{\alpha x + \beta t} \left( \beta u + \frac{\partial u}{\partial t} \right)$$

$$\frac{\partial v}{\partial x} = e^{\alpha x + \beta t} \left( \alpha u + \frac{\partial u}{\partial x} \right)$$

$$\frac{\partial^2 v}{\partial x^2} = e^{\alpha x + \beta t} \left( \alpha^2 u + 2\alpha \frac{\partial u}{\partial x} + \frac{\partial^2 u}{\partial x^2} \right)$$

把这三坨塞进第一步的方程里，并把两边的 $e^{\alpha x + \beta t}$ 全部约掉。 为了让 $\dfrac{\partial u}{\partial x}$ 的系数变成 0（消灭那阵风），强行规定：

$$\alpha = -\frac{1}{2}\left( \frac{2(r-q)}{\sigma^2} - 1 \right)$$

同理，为了让 $u$ 的常数项也抵消，强行规定：

$$\beta = - \left( \frac{\sigma^2}{8} \left( \frac{2(r-q)}{\sigma^2} - 1 \right)^2 + r \right)$$

一阶导数和常数项无了，方程变成了：

$$\frac{\partial u}{\partial t} + \frac{1}{2}\sigma^2 \frac{\partial^2 u}{\partial x^2} = 0$$

（令 $t = T - \dfrac{2\tau}{\sigma^2}$）现在方程里还多个 $\dfrac{1}{2}\sigma^2$ 的系数，太丑。我们引入时间倒转。 根据链式法则：

$$\frac{\partial u}{\partial t} = \frac{\partial u}{\partial \tau} \frac{\partial \tau}{\partial t} = -\frac{\sigma^2}{2} \frac{\partial u}{\partial \tau}$$

带入：

$$-\frac{\sigma^2}{2} \frac{\partial u}{\partial \tau} + \frac{1}{2}\sigma^2 \frac{\partial^2 u}{\partial x^2} = 0$$

两边同时除以 $-\dfrac{\sigma^2}{2}$，把负号移到右边：

$$\frac{\partial u}{\partial \tau} = \frac{\partial^2 u}{\partial x^2}$$

直接变成热传导！

我们要把原坐标系 $(S, t)$ 下的条件，映射到新坐标系 $(x, \tau)$ 下的未知函数 $u(x, \tau)$ 上。已知变量代换：

$$S = e^x$$

$$\tau = \frac{\sigma^2}{2}(T - t)$$

$$V(S, t) = e^{\alpha x + \beta \tau} u(x, \tau)$$

（其中 $\alpha$ 和 $\beta$ 是化简方程用的常数）

到期日 $t = T$ 时， $V(S, T) = \max(S - K, 0)$。当 $t = T$ 时，代入时间代换公式得 $\tau = 0$。将 $S = e^x$ 和 $V = e^{\alpha x + \beta \tau} u$ 代入原条件： $e^{\alpha x + \beta \cdot 0} u(x, 0) = \max(e^x - K, 0)$ 得到新初始条件：

$$u(x, 0) = e^{-\alpha x} \max(e^x - K, 0)$$

左边界： $S \to 0$ 时， $V(0, t) = 0$。

右边界（障碍线）： $S = B$ 时， $V(B, t) = 0$。

当 $S \to 0$ 时， $x \to -\infty$。假设计算域下限为 $x_{min}$。当 $S = B$ 时， $x_{barrier} = \ln(B)$。

因为原 $V=0$，且指数项 $e^{\alpha x + \beta \tau}$ 恒大于0，所以新函数 $u$ 在此处必然也为0。

得到新边界条件（第一类边界条件 / Dirichlet 边界条件）：

$$u(x_{min}, \tau) = 0$$

$$u(\ln(B), \tau) = 0$$

所以在求解方程 $\dfrac{\partial u}{\partial \tau} = \dfrac{\partial^2 u}{\partial x^2}$ 时，必须使用的网格边界值，即第一行（ $\tau=0$）的值是 $e^{-\alpha x} \max(e^x - K, 0)$，第一列和障碍列（ $\tau > 0$）的值恒为 0。

在矩阵里第 1 列（ $j=1$） 对应的数学意义是 $\tau = 0$（也就是期权到期的那一天）。 $u(x, 0) = e^{-\alpha x} \max(e^x - K, 0)$ 

需要用 for 循环，把 $i=1$ 到 $N+1$ 的每一行，都按照这个公式算出一个数，填进 $u(i, 1)$ 里。

左边界（股票跌到 0）： 数学意义 $x \to -\infty$（实际取 $x_{min}$）时， $u = 0$。第 1 行（ $i=1$）。也就是 $u(1, j) = 0$。

右边界（碰到障碍线 $B$）： 数学意义 $x \ge \ln(B)$ 时（期权敲出）， $u = 0$。假设 $\ln(B)$ 对应网格上的第 $Bi$ 行。那么从第 $Bi$ 行到最后一行（ $N+1$），都必须是 0。也就是 $u(Bi:N+1, j) = 0$。

### 显示求解

时间导数（前向差分）：假设时间步长为 $\Delta \tau$，在 $x_i, \tau_j$ 处近似为：

$$\frac{\partial u}{\partial \tau} \approx \frac{u(x_i, \tau_{j+1}) - u(x_i, \tau_j)}{\Delta \tau}$$

空间二阶导数（中心差分）：假设空间步长为 $\Delta x$，在 $x_i, \tau_j$ 处近似为：

$$\frac{\partial^2 u}{\partial x^2} \approx \frac{u(x_{i+1}, \tau_j) - 2u(x_i, \tau_j) + u(x_{i-1}, \tau_j)}{(\Delta x)^2}$$

将上述两个近似式代入原方程，令其相等：

$$\frac{u(x_i, \tau_{j+1}) - u(x_i, \tau_j)}{\Delta \tau} = \frac{u(x_{i+1}, \tau_j) - 2u(x_i, \tau_j) + u(x_{i-1}, \tau_j)}{(\Delta x)^2}$$

我们令 $\lambda = \dfrac{\Delta \tau}{(\Delta x)^2}$。经过简单的代数移项，解出未来时刻 $\tau_{j+1}$ 的值：

$$u(x_i, \tau_{j+1}) = \lambda u(x_{i+1}, \tau_j) + (1 - 2\lambda)u(x_i, \tau_j) + \lambda u(x_{i-1}, \tau_j)$$

在这个公式中，等号左边（未来时刻的值）完全由等号右边（当前时刻相邻的三个已知值）线性组合而成。这就是显式有限差分格式的核心。它不需要解联立方程组，可以直接通过代数运算步步递推。迭代就完事了！！

#### 稳定性分析（CFL 条件）

离散化后，近似解会产生截断误差。随着递推步数增加，这个误差不会无限放大（导致数值发散）。假设误差项为 $e^{ikx}$ 形式的傅里叶模态，代入上述递推公式。为了保证误差放大因子 $G$ 的绝对值小于等于 1（ $|G| \le 1$），经过纯数学推导，必然会得出一个对 $\lambda$ 的严格限制条件：

$$\lambda = \frac{\Delta \tau}{(\Delta x)^2} \le \frac{1}{2}$$

计算机算小数会有截断误差。假设真实精确解是 $U_i^j$，计算机算出来的近似解是 $u_i^j$。 那么误差就是： $\epsilon_i^j = U_i^j - u_i^j$。

因为我们的方程是线性的，所以这个误差 $\epsilon$ 也必定满足上面那个递推公式：

$$\epsilon_i^{j+1} = \lambda \epsilon_{i+1}^j + (1 - 2\lambda)\epsilon_i^j + \lambda \epsilon_{i-1}^j$$

假设误差是一个波（傅里叶变换思想）所以我们假设某一个特定频率的误差波长这样：

$$\epsilon_i^j = G^j e^{ikx_i}$$

 $k$ 是波数（控制波有多颠簸）。

 $x_i = i \Delta x$（空间位置）。

 $G$ 叫做放大因子（这是最关键的！）

如果 $G > 1$，说明这个波每算一步就放大一次，最后爆炸；

如果 $|G| \le 1$，说明误差被控制住了。我们要求的就是让 $|G| \le 1$ 的条件。

把波代入递推公式（纯代数计算），把 $\epsilon_i^j = G^j e^{ikx_i}$ 代入第二步的公式中：

$$G^{j+1} e^{ikx_i} = \lambda G^j e^{ikx_{i+1}} + (1 - 2\lambda)G^j e^{ikx_i} + \lambda G^j e^{ikx_{i-1}}$$

两边同时除以 $G^j e^{ikx_i}$（因为 $x_{i+1} = x_i + \Delta x$， $x_{i-1} = x_i - \Delta x$）：

$$G = \lambda e^{ik\Delta x} + (1 - 2\lambda) + \lambda e^{-ik\Delta x}$$

通过约分，把复杂的网格点去掉了，提取出了 $G$。

根据欧拉公式： $e^{ik\Delta x} + e^{-ik\Delta x} = 2\cos(k\Delta x)$。 所以上面的式子变成了：

$$G = 1 - 2\lambda + 2\lambda\cos(k\Delta x)$$

提取公因式 $2\lambda$：

$$G = 1 - 2\lambda(1 - \cos(k\Delta x))$$

 $1 - \cos(\theta) = 2\sin^2(\theta/2)$。 代入得：

$$G = 1 - 4\lambda \sin^2\left(\frac{k\Delta x}{2}\right)$$

为了保证算法稳定（不爆炸），必须满足：

$$-1 \le G \le 1$$

看右边（ $G \le 1$）：

$$1 - 4\lambda \sin^2(\dots) \le 1$$

因为 $\lambda > 0$， $\sin^2 \ge 0$，所以这一半永远成立。

看左边（ $-1 \le G$）：

$$-1 \le 1 - 4\lambda \sin^2\left(\frac{k\Delta x}{2}\right)$$

移项：

$$4\lambda \sin^2\left(\frac{k\Delta x}{2}\right) \le 2$$

两边除以 2：

$$2\lambda \sin^2\left(\frac{k\Delta x}{2}\right) \le 1$$

因为 $\sin^2$ 的最大值是 1 如果连这个最大值都能满足条件，那其他波就更没问题了。 所以我们把 $\sin^2$ 直接替换成 1：

$$2\lambda \times 1 \le 1$$

$$\lambda \le \frac{1}{2}$$

### 隐式求解

在显式格式里，我们是站在今天（时间 $j$）看问题，直接用今天的已知邻居，算出明天的自己。而在隐式格式里，我们是站在明天（时间 $j+1$）看问题：

$$\frac{u_i^{j+1} - u_i^j}{\Delta \tau} = \frac{u_{i+1}^{j+1} - 2u_i^{j+1} + u_{i-1}^{j+1}}{(\Delta x)^2}$$

等号右边，空间上的二阶导数全部放在了未来的时刻 $j+1$。整理一下（设 $\lambda = \dfrac{\Delta \tau}{(\Delta x)^2}$）：

$$-\lambda u_{i-1}^{j+1} + (1 + 2\lambda)u_i^{j+1} - \lambda u_{i+1}^{j+1} = u_i^j$$

这就意味着想算未来某一时刻的值，不仅要用到左右邻居，左右邻居也是未知的它们互相纠缠在一起。

因为未知数 $u^{j+1}$ 隐含在一个方程组里。你没法像显式那样直接套公式出结果。

假设你有 100 个内部网格点，那么在每一个时间步都需要解一个 100 元一次方程组：

$$A\,U_{new} = U_{old}$$

 $A$ 是一个巨大无比、由 $\lambda$ 组成的三对角矩阵。 $U_{new}$ 是明天（第 $j+1$ 列）待求的未知列向量。 $U_{old}$ 是今天（第 $j$ 列）已知的列向量。

边界点写进方程假设网格点从左到右是：边界0，点1，点2，点3，边界B。点 1 的方程是： $(1+2\lambda)u_1 - \lambda u_2 = u_1^{old} + \mathbf{\lambda u_0^{new}}$ 因为左边边界强制为 0（ $u_0^{new} = 0$），所以这一项直接消失了。

在代码里会构建这样一个矩阵 $A$：

$$\begin{pmatrix} 1+2\lambda & -\lambda & 0 \\ -\lambda & 1+2\lambda & -\lambda \\ 0 & -\lambda & 1+2\lambda \end{pmatrix} \begin{pmatrix} u_1^{j+1} \\ u_2^{j+1} \\ u_3^{j+1} \end{pmatrix} = \begin{pmatrix} u_1^j \\ u_2^j \\ u_3^j \end{pmatrix}$$

如果遇到的是障碍线（敲出条件，比如从第 50 个点开始全部归零）只需要在矩阵 $A$ 的第 50 行把它强制改成 $[0, 0, \dots, 1, \dots, 0]$，对应右边的值设为 0。这就完美把边界卡死了。

隐式最大的好处无惧爆炸（无条件稳定）

隐式格式的放大因子 $G = \dfrac{1}{1 + 2\lambda(1 - \cos(k\Delta x))}$。分母永远大于等于 1，所以无论 $\lambda$ 有多大， $G$ 永远小于等于 1。计算速度比显式快几十倍。

### Crank-Nicholson

三种格式其实只是同一个公式取不同的 $\theta$，即 $\theta$ 格式：

$$\frac{u_i^{n+1}-u_i^n}{\Delta\tau}=\theta\,\frac{\delta^2u_i^{n+1}}{\Delta x^2}+(1-\theta)\,\frac{\delta^2u_i^n}{\Delta x^2},\qquad \delta^2u_i=u_{i+1}-2u_i+u_{i-1}$$

 $\theta=0$ 推出显式格式（右侧全用旧值）； $\theta=1$ 推出全隐式； $\theta=\tfrac12$ 就是 Crank–Nicolson。它等于在空间上取新旧两个时刻的二阶导的平均，因此对时间而言，这一步相当于做了一次梯形积分。

对 $u_\tau=u_{xx}$ 在 $[\tau^n,\tau^{n+1}]$ 上积分：

$$u_i^{n+1}-u_i^n=\int_{\tau^n}^{\tau^{n+1}}u_{xx}(x_i,\tau)\,d\tau$$

被积函数只给了两端值，用梯形法则近似这个积分（就是这一步产生了 $1/2$）：

$$\int_{\tau^n}^{\tau^{n+1}}u_{xx}\,d\tau\approx\frac{\Delta\tau}{2}\left[u_{xx}\big|^{n+1}+u_{xx}\big|^{n}\right]$$

再把 $u_{xx}$ 换成中心差分，两边同乘 $\Delta\tau$，令 $\lambda=\Delta\tau/\Delta x^2$，得到落在格点上的方程：

$$-\frac{\lambda}{2}u_{i-1}^{n+1}+(1+\lambda)u_i^{n+1}-\frac{\lambda}{2}u_{i+1}^{n+1}=\frac{\lambda}{2}u_{i-1}^{n}+(1-\lambda)u_i^{n}+\frac{\lambda}{2}u_{i+1}^{n}$$

右端全部已知，左端是三个相邻格点相互耦合的未知量。写成矩阵形式：

$$\left(I-\frac{\Delta\tau}{2}L\right)u^{n+1}=\left(I+\frac{\Delta\tau}{2}L\right)u^{n}$$

其中 $L$ 是离散拉普拉斯（主对角 $-2/\Delta x^2$，次对角 $1/\Delta x^2$）。

 $L$ 内部节点就是

$$L=\frac{1}{\Delta x^2}\begin{pmatrix} -2 & 1 & & & \\ 1 & -2 & 1 & & \\ & 1 & \ddots & \ddots & \\ & & \ddots & -2 & 1\\ & & & 1 & -2 \end{pmatrix}_{m\times m}$$

令

$$A=I-\frac{\Delta\tau}{2}L=\begin{pmatrix} 1+\lambda & -\tfrac{\lambda}{2} & & \\ -\tfrac{\lambda}{2} & 1+\lambda & -\tfrac{\lambda}{2} & \\ & \ddots & \ddots & \ddots\\ & & -\tfrac{\lambda}{2} & 1+\lambda \end{pmatrix},\qquad B=I+\frac{\Delta\tau}{2}L=\begin{pmatrix} 1-\lambda & \tfrac{\lambda}{2} & & \\ \tfrac{\lambda}{2} & 1-\lambda & \tfrac{\lambda}{2} & \\ & \ddots & \ddots & \ddots\\ & & \tfrac{\lambda}{2} & 1-\lambda \end{pmatrix}$$

$$A\,u^{n+1}=B\,u^{n}$$

左边和右边的系数正好差一个符号、中心值也不一样（ $1+\lambda$ 对 $1-\lambda$）。这就是 CN 的全部内容：旧值用 $B$ 加权、新值用 $A$ 加权，两边的权重各一半，所以加起来才是原来的差分算子。

整个时间循环里 $A$ 是不变的常数矩阵，所以效率的关键在只做一次 LU 分解、之后每步只回代。

整个 CN 一步要做的是两件事：

$$u^{n+1}=\underbrace{A^{-1}}_{\text{解方程}}\underbrace{\big(Bu^n\big)}_{\text{矩阵乘向量}}$$

 $B u^n$ 只需要把三个数加权相加。

 $B$ 是你从 $B$ 的第 $i$ 行读出来的系数（ $\lambda/2$、 $1-\lambda$、 $\lambda/2$），不需要真的造出这个矩阵。

 $A^{-1}$ 那一步才是真正花力气的要解一个 $m$ 元三对角方程组。

所谓只分解一次指的是对 $A$ 做 LU 这件事。

 $B$ 既没有分解、也没有求逆、也没有占用存储，所以它变不变根本不影响性能账。

 $A$ 是三对角的，看起来稀疏，但三对角矩阵的逆是满的。

左侧是一个三对角、严格对角占优的常数矩阵，LU 分解只在循环外做一次即可。

#### 稳定性分析

设 $u_i^n=G^n e^{\mathrm{i}\varphi i}$，代入 $\theta$ 格式，用 $e^{\mathrm{i}\varphi}-2+e^{-\mathrm{i}\varphi}=-4\sin^2(\varphi/2)$，令 $s=\sin^2(\varphi/2)\in[0,1]$：

$$G=\frac{1-4\lambda(1-\theta)s}{1+4\lambda\theta s}\;\xrightarrow{\ \theta=1/2\ }\;\frac{1-2\lambda s}{1+2\lambda s}$$

因为 $2\lambda s\ge0$，分子绝对值永远不超过分母，所以

$$\text{对任意 }\lambda>0\text{ 与任意 }s\in[0,1],\qquad |G|\le1$$

这就是无条件稳定。

CN 用于障碍期权时最容易出问题的地方。是它的收益函数在 $S=B$ 处是一个真跳变（不是折角，是断开）。跳变意味着初值里含有大量高频分量，CN 对高频（ $s\to1$）的放大因子是

$$G\to\frac{1-2\lambda}{1+2\lambda}<0,\qquad |G|\to1$$

既接近 $-1$（意味着每步翻转符号、几乎不衰减）又不耗散。于是障碍位附近会留下一条长期不消失的振铃，价格可能被算成小幅负值，这在期权定价里是显然不合理的。

标准补救是起步不要直接用全步长 CN，而是先把第一个全步长拆成两个半步、用全隐式（ $\theta=1$，它的 $G=1/(1+2\lambda s)$ 对高频衰减极强）走一遍，通常做一到两轮，把跳变抹平，再切回完整 CN。代价可以忽略。

---

## 文件夹里都有什么

| 文件 | 在干嘛 |
|---|---|
| `README.md` | 本文件。上面是从零讲一遍笔记，下面这段说明文件与代码 |
| `answer.m` | 唯一的求解函数，真正干活的地方：建网格 → 化成热传导 → 选格式推进 → 反变换 → 画两张图 |
| `Untitled.m` | 主脚本，只负责填参数、调 `answer`，要跑就跑这个 |
| `MATLAB.pdf` | 当年的作业题目书：7 个任务共 30 分，要求交代码 + 两份 PDF 文档，匿名提交 |
| `developer documentation.docx` | 当年交的开发者文档（代码结构 + 变量替换推导 + 与在线计算器对值）。内容停在修复前，里面的数已经对不上了 |
| `end-user’s instructions.docx` | 当年交的用户手册（怎么改参数、怎么看输出）。同样停在修复前 |
| `微信图片_20220411010516.png` | 跟这个作业无关，是另一门课「情景—收益率—概率」的表格截图，误放进来的 |

## 代码到底做了什么

### 参数（`Untitled.m`）

| 参数 | 值 | 含义 |
|---|---|---|
| `k` | 1000 | 行权价 $K$ |
| `r` | 0.01 | 无风险利率 |
| `q` | 0.2 | 连续股息率 |
| `sigma` | 1 | 波动率 $\sigma$ |
| `B` | 2393 | 障碍位（看涨、向上敲出，所以 $B>K$） |
| `T` | 1 | 到期时间 |
| `smin`、`smax` | 0.001、 $4K$ | 价格计算域的下界与上界 |
| `N` | 200 | 空间分段数（ $N+1$ 个点） |
| `M` | 20000 | 时间分段数（ $M+1$ 个点） |
| `kk` | 0 | 0 = 显式，1 = 隐式，2 = Crank–Nicolson（可省略，默认 0） |

### `answer.m` 的七步

注释里的 `Task 1`～`Task 5` 就对应 `MATLAB.pdf` 里的第 1～5 题。

1. **建原始网格（Task 1）**：`x=linspace(smin,smax,N+1)`、`t=linspace(0,T,M+1)`，得到 $S$ 和 $t$ 的均匀网格，再 `meshgrid` 成二维，这是题目要求的" $N$ 段、 $N+1$ 个点"。
2. **换成对数网格与 $\tau$（Task 2）**：`xx=linspace(log(smin),log(smax),N+1)` 是 $x=\ln S$ 的均匀网格（注意它和上面的 `x` 不是同一组点）；`tao` 从 0 走到 $\sigma^2T/2$，`dtao` 是正步长；`lam=dtao/dxx^2` 就是前面那个 $\lambda$。
3. **稳定性判据（Task 4）**：只有 `kk=0` 才检查，`1-2*lam>0` 不满足就直接 `error` 提示增大 $M$、减小 $N$ 或改用 `kk=1/2`；隐式和 CN 无条件稳定，跳过。
4. **初值与边界（Task 3）**：`aa`、`bb` 就是推导出来的 $\alpha$、 $\beta$；到期收益先乘 $e^{-\alpha x_i}$ 填进第 1 列（ $\tau=0$）；`Bi` 用 `min(abs(xx-log(B)))` 找到离 $\ln B$ 最近的节点，把第 `Bi` 行到最后一行全部置 0——这就是敲出条件。
5. **时间推进（Task 5）**：`idx=2:Bi-1` 只解障碍位以下的内点， $i=1$（ $S=0$）和 $i=B_i$（障碍位）当成取值为 0 的 Dirichlet 边界。
   - `kk=0`：一行向量化赋值，直接套 $u_i^{n+1}=\lambda(u_{i+1}^n+u_{i-1}^n)+(1-2\lambda)u_i^n$；
   - `kk=1/2`：先把三对角系数 `lo/di/up` 按格式算好，每一步解一次方程组；
   - 每步结束都把 `u(1,:)`、`u(Bi:N+1,:)` 重新钉成 0。
6. **反变换**：`fliplr` 再转置，把" $\tau$ 从小到大"的顺序翻回" $t$ 从 0 到 $T$"；然后 `V=exp(aa*x+bb*ttc*2/sigma^2).*U` 把 $u$ 还原成期权价 $V$（`ttc` 是随 $t$ 变化的 $\tau$，那个乘 $2/\sigma^2$ 就是把 $\beta$ 从"对真实时间"换算到"对 $\tau$"）。
7. **画图**：`figure(1)` 是 $t=0$ 时 $V$ 随 $S$ 的曲线，`figure(2)` 是整张网格上的 $V(S,t)$ 曲面，标题里带上所用格式名，横轴都截到障碍位为止。

文件末尾的局部函数 `solve_tridiag` 是追赶法（Thomas 算法）：先消元得到一串系数，再回代，一次扫描 $O(m)$ 就能解出三对角方程组，`kk=1/2` 每一步都调它。

### 跑出来是什么

- 工作区里得到 `V`，尺寸 $(M+1)\times(N+1)$。**第 1 维是时间、第 2 维是价格**，但价格那一维对应的是对数网格 $\exp(xx)$，不是线性等距的 $S$；代码里用 `Sx=exp(xx)` 专门存了这一列。
- 到期那一行严格等于收益 $\max(S-K,0)$，障碍位及以上的价格严格为 0。
- 默认参数下 $t=0$ 的价格曲线是个单峰：从 0 抬起来，在 $S\approx1100$ 附近到顶（约 33.44），然后一路降到 $B=2393$ 处归零。
- 三种格式都推进到收敛时峰值分别是 33.4392 / 33.4427 / 33.4410，彼此只差 0.01——说明差别不在时间格式；与 $N=4000$ 的精细解（35.97）差的约 7%，来自 $N=200$ 时离 $B$ 最近的节点实际落在 $S\approx2349.6$，等于把障碍位往左挪了 1.8%。加密 $N$ 就能消除。
