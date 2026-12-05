# 07 · 临床预测模型

> 从「找关联」到「做预测」是两件事。预测模型必须回答三个问题：准不准（区分度）、准得可靠吗（校准）、有用吗（临床效用）。

## 设计阶段的三条红线

1. **预先指定结局与预测时点**（TRIPOD 要求）。不能事后挑"最好看"的时点。
2. **样本量够不够**：见下「10:1 与 20:1 两套标准」。
3. **报告完整模型**，不只是 p<0.05 的变量——预测模型不是显著性检验。

### 10:1 与 20:1 两套标准（别搞混）

| 标准 | 内容 | 适用 |
|---|---|---|
| **EPV ≥ 10** | 每个自变量至少 10 个**事件** | 建**解释性**模型（调整 OR/HR）的底线 |
| **20:1 规则**（Harrell） | 有效样本量 ÷ **实际考察过的预测项数** > 20 | 建**预测**模型且**不做验证**时的可靠性门槛 |

**20:1 的分子**（有效样本量）按结局类型取：

- 连续且完全观测 → 受试者数
- 生存分析 → **事件数**
- 二分类 → **事件数与未事件数中的较小者**

**20:1 的分母**是"考察过的预测项数"，**不只是最终模型里的变量**：

> 非线性项 + 交互项 + 尝试过的变换 + 尝试过的切点个数 + 被剔除的变量，**全部计入**

这一点极少有人算对：试了 5 种切点、3 种变换、最后留 4 个变量，p 不是 4，而是 12 以上。

**n/p > 20** → 模型大概率可靠，验证需求较低；
**n/p ≤ 20** → 必须验证，且 **bootstrap 要把建模全过程重跑数百次**（Harrell 建议 400 次起），不是只对最终模型重抽样。

```r
set.seed(2026)
validate(fit, B = 400)   # 若做过变量选择/切点选择，这些步骤必须在重抽样内重复
```

⚠️ 只在最终模型上 bootstrap 会**低估乐观度**，报出来的性能偏高。

## 建模流程

```
数据 → 候选变量（临床先验）→ 模型 → 表观性能 → 内部验证（Bootstrap）
     → 校准 → DCA → 列线图 → 报告
```

## 1. Logistic 预测模型（rms 体系）

```r
library(rms)
dd <- datadist(dat); options(datadist = "dd")

fit <- lrm(event ~ age + sex + bili + albumin + stage, data = dat, x = TRUE, y = TRUE)

# 表观性能
fit                       # C-index (C 统计量)

# Bootstrap 乐观度校正（必做，B = 200~500）
set.seed(2026)
val <- validate(fit, B = 500, dxy = TRUE)
# 校正后 C-index = 0.5 + (Dxy 校正值)/2
```

## 2. Cox 预测模型

```r
fit <- cph(Surv(time, event) ~ age + sex + bili + albumin,
           data = dat, x = TRUE, y = TRUE, surv = TRUE)
validate(fit, B = 500)          # 校正 C-index
```

## 3. 列线图（Nomogram）

```r
# logistic
nom <- nomogram(fit, fun = plogis, fun.at = c(.05, .1, .25, .5, .75, .9),
                funlabel = "预测概率")
plot(nom)

# Cox（指定时点）
surv_fun <- function(x) survest(fit, newdata = x, times = 365)$surv
nom <- nomogram(fit, fun = surv_fun, funlabel = "1 年生存率")
plot(nom)
```

## 4. ROC / AUC

```r
roc_obj <- pROC::roc(dat$event, predict(fit, type = "fitted"), ci = TRUE, quiet = TRUE)
pROC::auc(roc_obj)
pROC::ci.auc(roc_obj)

# 最佳截点（约登指数）
best <- pROC::coords(roc_obj, "best", ret = c("threshold", "sensitivity", "specificity"))
```

⚠️ **截点不可用于新数据验证的"再调优"**——截点需在训练集固定，验证集直接用。

## 5. 校准（最容易漏、审稿必问）

```r
# 校准曲线
cal <- calibrate(fit, method = "boot", B = 500)
plot(cal)
```

判读：
- 曲线贴近 45° 对角线 → 校准良好
- 呈 S 形 → 预测过于极端（高估高、低估低）
- 整体偏离 → 系统性高/低估

理想值：

```r
# 校准斜率（intercept ≈ 0, slope ≈ 1）
# Hosmer-Lemeshow：p > 0.05 表示无显著失拟
ResourceSelection::hoslem.test(dat$event, fitted(fit), g = 10)
```

## 6. DCA 决策曲线（dcurves 全套能力）

> 来源：dcurves 官方 vignette 精读（batch01）

### 6.1 基本用法

```r
library(dcurves)

# 单模型
dca(event ~ p_hat, data = dat, thresholds = seq(0, 0.35, by = 0.01)) |>
  plot(smooth = TRUE)

# 多模型对比（同一张图上）
dca(event ~ modelA + modelB, data = dat, thresholds = seq(0, 0.5, by = 0.01)) |>
  plot(smooth = TRUE)
```

⚠️ **公式右侧必须是预测概率（0–1）**。填原始协变量会报
`All covariates/risks must be between 0 and 1`——这是最高频的 DCA 报错。

```r
dat$p_hat <- predict(fit, type = "response")   # 先算概率再进 dca
```

### 6.2 评价「已发表的模型」（外部模型复现）★

不用重新拟合，直接用文献报告的系数算出概率——这是外部验证的实用姿势：

```r
dat <- dat |> mutate(
  logodds_pub = 0.75 * famhistory + 0.26 * age - 17.5,   # 文献给的系数
  phat_pub    = exp(logodds_pub) / (1 + exp(logodds_pub))
)

dca(event ~ phat_pub, data = dat,
    label = list(phat_pub = "Brown 模型（已发表）")) |>
  plot(smooth = TRUE)
```

### 6.3 纳入「检测危害」

当新标志物本身有成本/风险时，净收益要扣掉危害：

```r
harm_marker <- 0.0333          # 单次检测的危害（可由临床医生给出阈值反推）

# 条件策略：只有中危人群才检测 → 危害按比例折算
intermediate <- dat$risk_group == "intermediate"
harm_conditional <- mean(intermediate) * harm_marker

dca(event ~ strategy_high_risk + strategy_joint + strategy_conditional,
    data = dat,
    harm = list(strategy_joint = harm_marker,
                strategy_conditional = harm_conditional)) |>
  plot(smooth = TRUE)
```

**危害阈值的来源**：问临床医生"即使检测 100% 准确，多少人里你才愿意做 1 次检测"——其倒数即危害。

### 6.4 联合 / 条件检验策略

```r
dat <- dat |> mutate(
  s_high_risk   = as.integer(risk_group == "high"),
  s_joint       = as.integer(risk_group == "high" | p_hat > 0.15),
  s_conditional = as.integer(risk_group == "high" |
                             (risk_group == "intermediate" & p_hat > 0.15))
)
dca(event ~ s_high_risk + s_joint + s_conditional, data = dat, ...)
```

### 6.5 生存与竞争风险

```r
# 生存：需要指定时间点
fit_cox <- coxph(Surv(time, event) ~ age + marker, data = dat)
dat2 <- broom::augment(fit_cox,
                       newdata = dat |> mutate(time = 12),
                       type.predict = "expected") |>
  mutate(p_fail_12m = 1 - exp(-.fitted))

dca(Surv(time, event) ~ p_fail_12m, data = dat2, time = 12) |>
  plot(smooth = TRUE)

# 竞争风险：结局必须是因子，最低水平必须叫 "censor"
dat$event_cr <- factor(dat$status,
                       levels = c("censor", "进展", "死亡"))
dca(Surv(time, event_cr) ~ p_fail_12m, data = dat, time = 12)
```

### 6.6 其他实用 API

```r
# 连续标志物当概率处理
dca(event ~ marker, data = dat, as_probability = "marker")

# 直接算"避免多少次干预"
dca(event ~ marker, data = dat, as_probability = "marker") |>
  net_intervention_avoided() |>
  plot(smooth = TRUE)

# 取净收益明细表（自己画图/做表）
dca(...) |> as_tibble() |>
  filter(threshold %in% seq(0.05, 0.35, by = 0.05)) |>
  select(variable, threshold, net_benefit) |>
  pivot_wider(id_cols = threshold, names_from = variable, values_from = net_benefit)

# 病例对照数据（需校正患病率）
dca(event ~ p_hat, data = dat, prevalence = 0.15)
```

### 6.7 判读

- 曲线高于**全治（all）**和**全不治（none）**两条参考线 → 该阈值下有净收益
- 两条模型曲线比较：谁在上方谁更优，**只在临床合理阈值区间内比较**
- 阈值区间要**事先说清**（如 10%–40%），不能事后选"我模型赢的那段"

## 7. C-index / NRI / IDI

```r
# C-index 比较两个模型
compareC::compareC(dat$time, dat$event, p1, p2)

# NRI（净重新分类改善）
nricens::nribin(event = dat$event, p.std = p_old, p.new = p_new, cut = 0.2)

# IDI
survIDINRI::IDI.INF(...)
```

⚠️ NRI/IDI **争议大**（对分类阈值敏感、易夸大改善），报告时应同时给 DCA。很多方法学家建议不单用 NRI 论证"新标志物有价值"。

## 8. 内部验证的四种方式

| 方法 | 适用 | 代码 |
|---|---|---|
| Bootstrap 乐观度校正 | 样本量有限（首选） | `rms::validate(B=500)` |
| k 折交叉验证 | 中等样本 | `caret`/`rsample` |
| 留一法 | 极小样本 | `caret` |
| 时间/中心分割 | 有外部数据 | 手动切分 |

**外部验证**（不同医院/不同年代）才是金标准。没有外部数据时，至少做 Bootstrap 并如实说明"仅内部验证"。

## 9. 报告清单（TRIPOD 精简版）

- [ ] 研究设计与数据来源、纳入排除
- [ ] 结局定义、预测时点
- [ ] 候选变量及其选择依据（临床先验 or 数据驱动）
- [ ] 样本量与事件数、EPV
- [ ] 缺失值处理方式
- [ ] 完整模型（所有系数/OR/HR，不只显著的）
- [ ] 模型性能：AUC/C-index + 95% CI
- [ ] 校准：曲线图 + 斜率/截距或 H-L 检验
- [ ] 临床效用：DCA
- [ ] 验证方式与乐观度校正
- [ ] 局限性（尤其无外部验证）

## 常见致命问题

| 问题 | 为何致命 |
|---|---|
| 只报 AUC | 校准差的高 AUC 模型临床不可用 |
| 无内部验证 | 表观性能系统性高估 |
| 变量数 > 事件数/10 | 过拟合，外部不可重复 |
| 用 stepwise 选变量后再报性能 | 性能被高估且无法复现 |
| 缺失值完整案例分析 | 选择偏倚 |
| 把连续变量按"最优切点"分组 | p 值操纵，审稿常见拒因 |
| 训练集调阈值再在同一集报性能 | 循环论证 |

## 进阶：RCS 处理非线性

```r
fit <- lrm(event ~ rcs(age, 4) + bili + sex, data = dat, x = TRUE, y = TRUE)
anova(fit)                       # 非线性项 p 值
plot(Predict(fit, age, fun = plogis))   # 剂量-反应曲线
```

RCS 比"切分箱"更符合统计原理，是连续暴露变量建模的首选。节点数 3–5（常用 4），按 Harrell 推荐位置放置。
