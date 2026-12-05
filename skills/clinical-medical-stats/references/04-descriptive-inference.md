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

### 纠正 2：Fisher 精确检验的 p 值偏大，不是"更保险"

- Fisher 叫 "exact" 只是因为它**保证 I 类错误不超过 α**；代价是 p 值系统性偏大、检验力损失
- **卡方检验在期望频数 > 1.0 时已相当准确**（不是教科书的 5）
- 所以"期望频数 <5 就换 Fisher"过于保守

```r
chisq.test(tab)$expected      # 期望频数全 ≥1 → 用卡方即可
```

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
