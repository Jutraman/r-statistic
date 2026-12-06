# 07 · 临床预测模型

> 从「找关联」到「做预测」是两件事。预测模型必须回答三个问题：准不准（区分度）、准得可靠吗（校准）、有用吗（临床效用）。

## 设计阶段的三条红线

1. **预先指定结局与预测时点**（TRIPOD 要求）。不能事后挑"最好看"的时点。
2. **样本量够不够**：见下「10:1 与 20:1 两套标准」。
3. **报告完整模型**，不只是 p<0.05 的变量——预测模型不是显著性检验。

### 正式样本量计算：Riley 法（BMJ 2020 指南）★

经验规则（EPV 10/20）只是粗筛。**开发预测模型的正式样本量**应按 Riley et al. (BMJ 2020)
的四准则计算，R 包 `pmsampsize` 直接实现：

```r
library(pmsampsize)

# 二分类结局（其余：type="c" 连续, type="s" 生存）
pmsampsize(
  type        = "b",
  parameters  = 5,        # 候选预测"参数"个数（不是变量数！见下）
  prevalence  = 0.20,     # 结局发生率
  cstatistic  = 0.75      # 预期 C 统计量
)
```

**四个准则同时满足**（取最大值）：

| 准则 | 目的 |
|---|---|
| 1 | 控制过拟合：预期收缩系数 ≥ 0.9 |
| 2 | 控制过拟合：绝对收缩差 ≤ 0.05 |
| 3 | 保证表观 R² 与调整 R² 的差距可控 |
| 4 | 保证估计的 R² 足够精确 |

### ⚠️ "EPV 10" 里的 V 是错的，应该是 P

`10 EPV`（events per **variable**）这个说法**有误导性**：模型里的参数（β）数通常
**多于**变量数——

| 情况 | 变量数 | 参数数 |
|---|---|---|
| 三分类变量 | 1 | **2**（两个哑变量） |
| 连续变量 + 样条（3 节点） | 1 | **2** |
| 有交互项 | 2 | **3** |

正确说法是 **10 EPP**（events per candidate predictor **parameter**），
且"**候选**"很重要——过拟合取决于**考察过的**参数数，不是最终留下的。

### 实测：样本量随什么变（`pmsampsize` 1.1.3）

**① 候选参数数（C=0.75，患病率 20%）**

| 参数数 | 所需样本量 | 事件数 | EPP |
|---|---|---|---|
| 5 | 333 | 66.6 | 13.3 |
| 10 | 666 | 133.2 | 13.3 |
| 20 | 1332 | 266.4 | 13.3 |
| 30 | 1998 | 399.6 | 13.3 |

→ 样本量随参数数**线性增长**；EPP 恒定（13.3，略高于 10 是因为同时满足四准则）。

**② 预期性能（5 个参数，患病率 20%）**

| 预期 C | 所需样本量 |
|---|---|
| 0.65 | **982** |
| 0.75 | 333 |
| 0.85 | 246 |

→ **预期性能越差，需要越多**。C=0.65 的样本量是 C=0.75 的 **3 倍**。
这条最反直觉：不是"效果越好需要越大"，而是"越难判别需要越大"。

**③ 患病率（5 参数，C=0.75）**

| 患病率 | 所需样本量 | 事件数 |
|---|---|---|
| 5% | 1073 | 53.7 |
| 20% | 333 | 66.6 |
| 50% | 385 | 192.5 |

→ 低患病率时"总样本量"准则主导（要足够的人来估 R²）；高患病率时"事件数"准则主导。

### 开发 vs 外部验证是两套公式

`pmsampsize` 算的是**开发（训练集）**的样本量。**外部验证集**的样本量另有公式
（Riley/Collins 2021–2022 三篇，分别对应二分类、生存、连续结局），别混用。

### 10:1 与 20:1 两套经验标准（粗筛用）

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

# Bootstrap 乐观度校正（必做，B = 200~500；做过变量选择时建议 400+）
set.seed(2026)
val <- validate(fit, B = 500)          # ⚠️ 新版 rms 无 dxy 参数，加了会报 unused argument
val                                     # 输出含 Dxy / R2 / Intercept / Slope / Emax 等行

# 校正后 C-index = 0.5 + (Dxy 的 index.corrected) / 2
idx_corrected <- val["Dxy", "index.corrected"]
c_corrected   <- 0.5 + idx_corrected / 2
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

### 5.1 先理解本质

**校准曲线 = 把预测概率分箱，画"每箱的平均预测概率"对"该箱的实际事件率"的散点图。**

想通这一点就明白：**校准曲线不限于 logistic/Cox**——随机森林、Lasso、SVM、任何能输出概率/风险的模型都能画，自己手工分箱也能画。

判读：
- 贴近 45° 对角线 → 校准良好
- 呈 S 形 → 预测过于极端（高估高、低估低）
- 整体偏离对角线 → 系统性高/低估

### 5.2 四种实现（按需选）

**方法 A：rms（内部 bootstrap 验证，最经典）**

```r
library(rms)
dd <- datadist(train)
# ⚠️ 怪癖：datadist 必须能在 globalenv 找到，否则报
#    "dataset dd not found for options(datadist=)"
assign("dd", dd, envir = globalenv())
options(datadist = "dd")
fit <- lrm(event ~ age + bili + albumin + stage, data = train, x = TRUE, y = TRUE)

cal <- calibrate(fit, method = "boot", B = 500)   # 或 method="crossvalidation"
plot(cal, xlim = c(0, 1), ylim = c(0, 1),
     xlab = "预测概率", ylab = "实际概率")

# 外部验证集：用 val.prob()
phat_test <- predict(fit, test, type = "fitted")
val.prob(phat_test, test$event, cex = 1)          # 同时给出各类校准指标
```

**方法 B：riskRegression（训练/测试集都能出，带 CI）**

```r
library(riskRegression)
fit_glm <- glm(event ~ age + bili + albumin, data = train, family = binomial)

Score(list("模型" = fit_glm), formula = event ~ 1,
      data = test,                     # 换 test 即外部验证
      metrics = c("auc", "brier"),
      plots = "calibration",
      null.model = TRUE, conf.int = TRUE, B = 500) |> plotCalibration()
```

**方法 C：tidymodels + probably（作者当前推荐，ggplot2 风格、任意模型）★**

```r
library(probably); library(ggplot2)

cal_plot_breaks(res, num_breaks = 9)   # 分箱平均（最经典）
cal_plot_logistic(res)                 # 平滑 logistic 校准曲线
cal_plot_windowed(res)                 # 滑动窗口（避免箱边界人为效应）
```

三种曲线各有用途：**breaks** 对应传统论文图；**windowed** 受分箱数影响小；
**logistic** 给出平滑趋势但假设 logit 线性。报告时图注写清用的是哪种。

**方法 D：手写（任何模型、任何分组）**

```r
dat$p_hat  <- predict(model, type = "response")
dat$p_bin  <- cut(dat$p_hat, breaks = seq(0, 1, by = 0.1), include.lowest = TRUE)

dat |> group_by(p_bin) |>
  summarise(n = n(), pred = mean(p_hat), obs = mean(event), .groups = "drop") |>
  ggplot(aes(pred, obs, size = n)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey50") +
  geom_point() + coord_equal(xlim = c(0, 1), ylim = c(0, 1)) + theme_bw()
```

### 5.3 量化指标

```r
# Hosmer-Lemeshow：p > 0.05 表示无显著失拟（对分组数 g 敏感，仅作辅助）
ResourceSelection::hoslem.test(test$event, phat_test, g = 10)
```

理想校准：**截距 ≈ 0，斜率 ≈ 1**（`rms::val.prob` 与 `riskRegression` 都会给出）。

⚠️ **H-L 检验不应作为唯一校准证据**：它对 g 很敏感，且低检验力时"p>0.05"不等于校准好。**图 + 斜率/截距**才是主证据。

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

## 6.5 C-index 的算法与陷阱

**核心事实：logistic 模型的 C-statistic 就是 AUC，数值完全相同**；生存资料的 C-index 是
Harrell's C，与时间依赖 AUC 不同（后者随 t 变化）。

### 二分类：四种算法，结果应一致

```r
# A. rms：模型输出的 Rank Discrim. 下的 C
fit_lrm <- lrm(event ~ ., data = dat)
fit_lrm$stats["C"]

# B. Hmisc
Hmisc::somers2(predict(fit_lrm), dat$event)     # 返回 C 与 Dxy
Hmisc::rcorr.cens(predict(fit_lrm), dat$event)  # 返回 C Index

# C. ROCR
ROCR::prediction(predict(fit_lrm), dat$event) |>
  ROCR::performance("auc") |> (\(x) x@y.values[[1]])()

# D. pROC
pROC::roc(dat$event, predict(fit_lrm), quiet = TRUE)$auc
```

⚠️ **pROC 画图的坐标轴与 SPSS/教科书方向不同**——要得到传统 ROC 图，必须加
`legacy.axes = TRUE`：

```r
plot(pROC::roc(dat$event, phat, legacy.axes = TRUE, print.auc = TRUE))
```

不加以会得到"横轴特异性、纵轴敏感度"的镜像图，审稿人一眼能看出。

### 生存资料：Harrell's C

```r
cox <- coxph(Surv(time, event) ~ ., data = dat)
summary(cox)$concordance      # 直接给 C 与 se(C)
#    C      se(C)
# 0.584   0.042
```

生存数据的 C 与 AUC **不等价**：C 用全随访期的风险排序，AUC 是特定时点的。

### Dxy 与 C 的换算

`C = 0.5 + Dxy/2`。`rms::validate()` 输出的是 Dxy，换算后才能与文献报告的 C 比较。

## 7. NRI / IDI

### 7.1 先明确它们回答什么

- **NRI（净重分类改善）**：加上新标志物后，有多少人"正确地"被分到了更高/更低的风险层
- **IDI（综合判别改善）**：预测概率在事件组与非事件组之间的分离度改善

### 7.2 包的选择（关键差异）

| 包 | NRI | IDI | 二分类 | 生存 | 机器学习 |
|---|---|---|---|---|---|
| **nricens** | ✅ | ❌ | ✅ | ✅ | ✅ |
| PredictABEL | ✅ | ✅ | ✅ | ❌ | — |
| survNRI | ✅ | — | ❌ | ✅ | — |
| survIDINRI | ❌ | ✅ | ❌ | ✅ | — |

**实用结论**：
- 需要**同时算二分类和生存的 NRI** → `nricens` 是唯一选择
- 要 IDI 且是 logistic → `PredictABEL` 一次给 NRI+IDI
- `survNRI` 不在 CRAN，需 `devtools::install_github("mdbrown/survNRI")`

### 7.3 代码

```r
# 二分类 NRI（nricens）
nricens::nribin(
  event = dat$event,
  p.std = p_old,
  p.new = p_new,
  cut   = c(0.2, 0.5),      # 风险分层切点，需事先设定并说明
  niter = 1000              # bootstrap
)

# 生存 NRI（nricens）
nricens::nricens(
  time = dat$time, event = dat$event,
  mdl.std = cox_old, mdl.new = cox_new,
  t0 = 2000,                # 评估时点
  cut = c(0.2, 0.5), niter = 1000
)
```

⚠️ **NRI/IDI 争议较大**：对切点敏感、容易夸大改善、缺少与临床决策的关联。
报告 NRI 时应**同时给 DCA**，否则说服力有限。

### 7.4 把生存数据转成"固定时点二分类"（做 NRI/ROC 常用）

这是个高频需求：只想看 2000 天时的结局，但有删失。

```r
# 保留：随访超过 t0 的（无论结局）+ t0 前发生事件的
# 排除：t0 前删失的（结局未知！）
dat_bin <- dat |> filter(time > t0 | (time < t0 & event == 1)) |>
  mutate(event_t0 = as.integer(time < t0 & event == 1))
```

**关键**：t0 前删失的人**必须排除**——你不知道他们到 t0 时是否发生了事件，
留着会严重低估事件率。这一步做错，后面所有 ROC/NRI 都不可信。

### 7.5 ROC 曲线的统计比较

```r
# 二分类：DeLong 检验
pROC::roc.test(roc1, roc2, method = "delong")

# 生存：timeROC 的曲线比较
timeROC::compare(ROC1, ROC2)
```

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
