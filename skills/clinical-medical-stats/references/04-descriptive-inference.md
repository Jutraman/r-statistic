# 04 · 描述统计与假设检验

## 描述统计

```r
dat |> summarise(
  n      = n(),
  mean   = mean(x, na.rm = TRUE),
  sd     = sd(x, na.rm = TRUE),
  median = median(x, na.rm = TRUE),
  q1     = quantile(x, .25, na.rm = TRUE),
  q3     = quantile(x, .75, na.rm = TRUE),
  min    = min(x, na.rm = TRUE),
  max    = max(x, na.rm = TRUE),
  miss   = sum(is.na(x))
)
```

**报告选择**：
- 正态 → `均值 ± SD`（n, mean, sd）
- 偏态 → `中位数 (IQR)`（median, Q1, Q3）
- 分类 → `n (%)`
- 率 → 分子/分母都写，别只给百分比

## 假设检验速查

### 连续变量 · 两组

```r
# 正态、方差齐
t.test(y ~ group, data = dat, var.equal = TRUE)

# 正态、方差不齐（默认 Welch，更稳健，建议默认用它）
t.test(y ~ group, data = dat)

# 偏态
wilcox.test(y ~ group, data = dat)
```

### 连续变量 · 多组

```r
fit <- aov(y ~ group, data = dat); summary(fit)
# 事后：Tukey（方差齐）/ Games-Howell（不齐）
emmeans::emmeans(fit, pairwise ~ group, adjust = "tukey")

# 偏态
kruskal.test(y ~ group, data = dat)
FSA::dunnTest(y ~ group, data = dat, method = "bh")
```

### 分类变量

```r
tab <- table(dat$group, dat$outcome)
chisq.test(tab)                       # 期望频数均 ≥5
fisher.test(tab)                      # 小样本 / 期望频数 <5
# 有序分类（趋势）
coin::lbl_test(tab)                   # 或 Cochran-Armitage 趋势检验
```

### 配对数据

```r
t.test(x1, x2, paired = TRUE)         # 治疗前后
wilcox.test(x1, x2, paired = TRUE)
mcnemar.test(table(before, after))    # 配对二分类
```

## 效应量：别只报 p 值

```r
effectsize::cohens_d(dat$y[dat$group=="A"], dat$y[dat$group=="B"])
effectsize::eta_squared(aov(y ~ group, data = dat))
effectsize::oddsratio(tab)
```

| 效应量 | 小 | 中 | 大 |
|---|---|---|---|
| Cohen's d | 0.2 | 0.5 | 0.8 |
| η² | 0.01 | 0.06 | 0.14 |
| OR（临床） | 1.5 | 2.5 | 4+ |

p 值受样本量支配：**n 很大时微小差异也显著**；n 很小时大效应也测不出。报告必须带效应量与 CI。

## 多重比较

```r
# 三组两两比较，必须校正
pairwise.t.test(dat$y, dat$group, p.adjust.method = "BH")
# 或
emmeans::emmeans(fit, pairwise ~ group, adjust = "tukey")
```

校正方法选择：探索性用 **BH（FDR）**；确证性/主终点用 **Bonferroni**（更保守）；预设对比用 `adjust = "none"` 但要声明。

## 相关分析

```r
cor.test(dat$x, dat$y, method = "pearson")     # 双正态、线性
cor.test(dat$x, dat$y, method = "spearman")    # 偏态/单调非线
```

⚠️ **相关系数 ≠ 因果 ≠ 一致性**。评价两种测量方法一致性用 **Bland-Altman**，不是 r：

```r
# Bland-Altman
d  <- dat$m1 - dat$m2
m  <- (dat$m1 + dat$m2) / 2
mean(d); sd(d)          # 偏差与一致性界限 ±1.96 SD
```

## Bootstrap 置信区间（偏态数据与复杂统计量的默认选项）

> 来源：`boot` 包官方帮助页 + 本机实测（batch11）

### 什么时候必须用

| 情形 | 原因 |
|---|---|
| 统计量**分布未知**（中位数、IQR、AUC、C-index、NRI） | 没有解析公式 |
| 数据**明显偏态**（住院费用、住院天数、检验指标） | t 检验的 CI 不可靠 |
| 样本小、正态假设不成立 | 解析法失效 |
| 想对"任意统计量"求 CI | 一套代码通吃 |

**不需要用时**：大样本、近似正态的均值，解析法（t 分布）已经很好，且更快更稳。

### 基本用法

```r
library(boot)

# 统计量函数：第一个参数是数据，第二个是索引
boot_median <- function(dat, idx) median(dat[idx])

set.seed(2026)                                  # 必须设，否则不可复现
b <- boot(x, boot_median, R = 2000)             # R = 重抽样次数
boot.ci(b, type = c("norm", "basic", "perc", "bca"))
```

### 五种区间，选哪个

| 类型 | 原理 | 适用 |
|---|---|---|
| `norm` | 正态近似：估计 ± 1.96×SE | 近似对称时 |
| `basic` | 反射基本区间 | 一般 |
| `perc` | 百分位法 | 简单直观，但有偏 |
| **`bca`** | **偏差校正 + 加速** | **首选**，对偏态/有偏统计量最稳 |
| `stud` | 学生化 | 需提供方差估计，最精确但最麻烦 |

**默认建议 `bca`**，同时报 `perc` 作为对照。

### 实测：偏态数据下四种方法差多少

数据：`survival::pbc` 的 `bili`（明显右偏），统计量 = 中位数，R = 2000。

| 类型 | 95% CI | 宽度 |
|---|---|---|
| normal | [1.22, 1.63] | 0.41 |
| basic | [1.20, 1.60] | 0.40 |
| perc | [1.20, 1.60] | 0.40 |
| **bca** | **[1.24, 1.60]** | **0.36** |

**对照：对称正态数据（均值，n=300）**

| 类型 | 95% CI | 宽度 |
|---|---|---|
| normal | [49.26, 51.42] | 2.162 |
| basic | [49.22, 51.45] | 2.227 |
| perc | [49.22, 51.45] | 2.227 |
| bca | [49.23, 51.46] | 2.237 |

**结论**：数据对称时四种方法几乎一致（差 <4%）；
**偏态时 BCa 会明显收窄并移动区间**——因为百分位法在偏态下本身就偏，BCa 对偏差做了校正。

### 实测：AUC 的 Bootstrap vs DeLong

同一份数据（n ≈ 400），比较两种算法：

| 方法 | AUC 95% CI |
|---|---|
| **DeLong（解析）** | [0.7177, 0.8146] |
| Bootstrap normal | [0.7159, 0.8156] |
| Bootstrap perc | [0.7155, 0.8148] |
| Bootstrap BCa | [0.7104, 0.8131] |

**结论**：样本量够时两者高度一致。**DeLong 更快，优先用它**；
但遇到 DeLong 覆盖不了的统计量（C-index、NRI、校准斜率、净获益），Bootstrap 是唯一选择。

### ⚠️ `boot.ci()` 的返回布局不一致（实测踩到的坑）

不同 `type` 的返回向量**结构不同**：

| type | 向量内容 | 区间位置 |
|---|---|---|
| `normal` | `conf, lower, upper` | **2:3** |
| `basic` | `conf, b1, b2, lower, upper` | **4:5** |
| `percent` | `conf, b1, b2, lower, upper` | **4:5** |
| `bca` | `conf, b1, b2, lower, upper` | **4:5** |

**我第一版统一用 `2:3` 取 basic 区间，取到的是偏差值（1950.97, 50.03），
离点估计 1.4 差了几个数量级——但因为不报错，很容易直接写进论文。**

安全写法：

```r
ci <- boot.ci(b, type = "bca")
as.numeric(ci$bca[4:5])          # 显式取 4:5，不要用变量索引
```

或直接用 `broom::tidy(b)` 看整体结构后再取。

### R 取多少（实测：R 的影响比想象中大）

同一统计量（pbc 的 bili 中位数），只改 R：

| R | BCa 95% CI | 备注 |
|---|---|---|
| 200 | — | **BCa 直接失败**（`estimated adjustment 'a' is NA`），只能退回 perc [1.200, 1.649] |
| 500 | [1.200, 1.600] | |
| 1000 | [1.201, 1.600] | |
| 2000 | **[1.242, 1.600]** | 下界比 R=500 时上移 0.04 |

**两个真实风险**：

1. **R 太小，BCa 会直接报错**：加速常数 `a` 估不出来（`estimated adjustment 'a' is NA`）。
   这不是警告而是错误，但很多人用 `tryCatch` 吞掉了，结果退化成 perc 却不自知。
2. **BCa 收敛慢**：R 从 500 加到 2000，下界从 1.200 移到 1.242——**差别足以影响结论**。

| 用途 | 建议 R |
|---|---|
| 一般 CI | 1000–2000 |
| **发表级、BCa** | **2000 起** |
| 预测模型乐观度校正 | 200–500（`rms::validate` 惯例，此处估的是乐观度而非尾部百分位） |

**这两个 R 的推荐值不矛盾**：乐观度校正对每份重抽样只取一个差值，收敛快；
BCa 要估 2.5% 和 97.5% 分位，尾部样本少，需要大得多的 R。

### 与"重抽样可达性"的区别

- **Bootstrap**：有放回抽样，估**抽样分布** → 用于 CI、SE
- **置换检验**：打乱标签，估**零分布** → 用于 p 值
- **交叉验证**：切分数据 → 估**预测误差**

三者目的不同，别混用。

## 标准化率（比较不同人群结构时的必做调整）

> 来源：Epi R Handbook ch21（batch07）

**问题**：A 市死亡率 8‰，B 市 12‰，能说 B 市更糟吗？**不能**——如果 B 市老龄化严重，
粗率差异可能完全由年龄结构造成。**率必须标准化后才能比较。**

### 两种标准化

| 方法 | 需要什么数据 | 适用 |
|---|---|---|
| **直接标准化（DSR）** | 每层的**人口数 + 事件数**（两地区都要有） | 分层数据齐全、各层事件数足够 |
| **间接标准化（SMR）** | 只需**总事件数** + 各层人口结构 | 分层事件数太少（<20/层）、或缺少分层率 |

**判据**：各层事件数太少时直接标准化不稳定，应改用间接标准化（SMR）。

### 直接标准化（dsr 包）

```r
library(dsr)

# country_data：每行一个"国家 × 年龄组 × 性别"层，含 Population 与 Deaths
# standard_pop：参考人口（如世界标准人口），单位数列必须叫 "pop"

rate <- dsr::dsr(
  data      = country_data,
  event     = Deaths,        # 各层事件数
  fu        = Population,    # 各层人年/人口数
  subgroup  = Country,       # 要比较的组
  age_cat5, Sex              # 分层的变量（放位置参数）
)

# 标准化率比（直接比较两组）
rr <- dsr::dsrr(
  data = country_data, event = Deaths, fu = Population,
  subgroup = Country, age_cat5, Sex
)
```

⚠️ **`dsr` 只做直接标准化**，不支持间接标准化。需要 SMR 时用 `PHEindicatormethods` 或手算。

### 间接标准化（SMR）手算逻辑

```
SMR = 实际观察事件数 / 期望事件数
期望事件数 = Σ(各层人口数 × 参考人群该层率)
```

- SMR > 1 → 实际高于按参考率预期的水平
- SMR < 1 → 低于预期
- 95% CI 通常用 Poisson 精确法

### 报告要点

必须写清：
1. 用的是**直接**还是**间接**标准化
2. 参考人群是什么（世界标准人口 / 全国人口 / 本省人口）
3. 分层的变量（年龄组、性别，年龄分组通常 5 岁一组）
4. 标准化率与粗率**同时报告**——读者需要知道调整改变了多少

### 常见错误

| 错误 | 后果 |
|---|---|
| 直接比较粗率 | 结论可能完全被人口结构颠倒 |
| 参考人群没写清 | 结果无法与其他研究比较 |
| 分层事件数太少还用直接标准化 | 率极不稳定、CI 巨大 |
| 只报标准化率不报粗率 | 看不出调整的影响 |
| 用不同参考人群的两个研究直接比 | 无可比性 |

## 样本量（研究设计阶段）

```r
# 两组均数
power.t.test(delta = 5, sd = 10, sig.level = .05, power = .8)
# 两组率
power.prop.test(p1 = .30, p2 = .50, sig.level = .05, power = .8)
# 相关
pwr::pwr.r.test(r = .3, sig.level = .05, power = .8)
```

## ⚠️ 三条被广泛误传的规则（Harrell 清单纠正）

> 来源：Frank Harrell《Statistical Problems to Document and to Avoid》作者自查清单（batch02）

### 纠正 1：不要"先做正态性检验再决定用 t 还是秩和"

国内教材的标准流程是"Shapiro 检验 p>0.05 用 t，否则用秩和"。这在统计上站不住：

- **秩检验在平均意义上比参数检验更有力**——正态性完全成立时，t 相对 Wilcoxon 的效率也只有 0.96
- 正态性检验**本身有不确定性**；把这份不确定性算进去，"先检验带来的检验力提升"就消失了
- 正态性检验的检验力随样本量剧变：小样本查不出偏离，大样本对无关紧要的偏离过度敏感

**实践建议**：预先指定分析方案。分布明显接近正态且样本量充足 → t 检验；否则默认秩方法。关键是**不要用检验结果来回挑选**——那是数据驱动选择，会破坏 p 值的含义。

### 纠正 2：卡方 vs 精确检验——两位权威的**真实分歧**

这里要如实呈现分歧，因为**两种错误方向都存在，取决于你在看哪种误差**。

**Harrell 的立场**（见其作者自查清单）：Fisher 的 p 值**系统性偏大**（过于保守），
卡方在期望频数 > 1.0 时已足够准确，因此"期望频数 <5 就用 Fisher"过度保守、浪费检验力。

**McDonald 的立场**（Handbook of Biological Statistics）：完全相反的方向——
卡方的 p 值在**小样本时偏小**（反保守），会导致假阳性。

他的实测反例（n = 11，观察到 9 : 2）：

| 方法 | p 值 | 结论 |
|---|---|---|
| 精确二项检验 | **0.065** | 不显著 |
| 卡方 | **0.035** | 显著 |
| G 检验 | 0.028 | 显著 |

> 卡方的 p 值只有精确检验的 **54%**。用卡方会得出"显著"，用精确检验则不够显著。

他的建议很激进：**总样本量 < 1000 时一律用精确检验**。理由是"期望频数 ≥5"这条规则
是计算机不发达时代的产物，如今精确检验的计算成本已不是问题。

### 怎么调和

两人说的不是同一件事：

| | 关注 | 结论 |
|---|---|---|
| Harrell | 精确检验的**检验力损失**（p 偏大） | 别过度依赖 Fisher |
| McDonald | 卡方的 **I 类错误膨胀**（p 偏小） | 小样本用精确检验 |

**两个效应都真实存在**，而且都在 **p 接近 0.05** 时最要命——此时换方法可能翻转结论。

**实用建议**：

1. **总样本量小（<1000）且存在稀疏格** → 用精确检验，但在方法里说明它偏保守
2. **样本量大** → 卡方足够，两者几乎无差别
3. **p 落在 0.03–0.07 区间且数据稀疏** → **两种方法都报**，让读者自己判断
4. 报告时说明是否用了 **Yates 连续性校正**（R 的 `chisq.test` 在 2×2 时**默认开启**）

```r
chisq.test(tab)                    # 2×2 时默认 correct = TRUE（Yates）
chisq.test(tab, correct = FALSE)   # 关掉校正
chisq.test(tab)$expected           # 先看期望频数
fisher.test(tab)                   # 精确检验
```

⚠️ **Yates 校正的两面性**：对拟合优度检验效果好；但对 2×2 **独立性检验**会让 p **偏大**，
反而过度保守。McDonald 明确指出了这一点。

**实测对照**（2×2 表：8/2 vs 2/8）：

| 方法 | p 值 |
|---|---|
| 卡方（**R 默认 Yates 校正**） | 0.0253 |
| 卡方（无校正） | **0.0073** ← 反保守，低估 3.5 倍 |
| Fisher 精确 | 0.0230 |

这个例子里 Yates 校正后的卡方（0.0253）与 Fisher（0.0230）很接近，而未校正的卡方严重偏小。
**结论**：2×2 表不要随手 `correct = FALSE`；R 的默认行为是对的。

### 稀疏分类的处理：合并类别（少见的实用技巧）

当分类变量有多个水平且某些水平样本极少时，**合并稀有类别**比换检验方法更能提升检验力：

```r
# 原始：篮球 vs 排球，伤情有 6 类，其中 3 类个位数
# 合并前：df 大、检验力被稀释
# 合并后：其他损伤合并为一类，df 减少、检验力提升
dat$injury2 <- fct_other(dat$injury,
                         keep = c("sprains", "breaks", "torn ligaments"),
                         other_level = "other injuries")
```

**关键**：合并规则必须**在分析前依据领域知识确定**（如"已知罕见的几类合并"），
不能在看到 p 值之后才合并——那是事后操纵。

### 纠正 3：Wilcoxon 检验不比较"中位数"

临床论文最常见的表述错误：「两组中位数差异有统计学意义（秩和检验）」——**错的**。

- Wilcoxon-Mann-Whitney 检验的是**随机序**：P(X > Y) 是否等于 0.5
- 它**不检验中位数差，也不检验均值差**
- 正确表述：「使用 Wilcoxon 秩和检验，两组分布位置差异有统计学意义」，并给出**位置差的 Hodges-Lehmann 估计**：

```r
wilcox.test(y ~ group, data = dat, conf.int = TRUE)   # HL 估计 + CI
```

⚠️ 若数据有大量**结（ties）**或零点堆积，中位数本身也不是好的描述统计量——此时改报均值 + bootstrap 置信区间。

## 常见误用

| 误用 | 问题 | 正确 |
|---|---|---|
| 用 t 检验比较三组 | 累积 I 类错误 | ANOVA |
| p 值代替效应量 | 无法判断临床意义 | 报 d / OR / HR + CI |
| 相关当一致 | r 高但系统偏差大 | Bland-Altman |
| 正态性检验 p>0.05 就当正态 | 样本小检验力不足 | 结合图形 |
| 多组均与对照组比而不校正 | 假阳性 | Dunnett 校正 |
