# 07 · 临床预测模型

> 从「找关联」到「做预测」是两件事。预测模型必须回答三个问题：准不准（区分度）、准得可靠吗（校准）、有用吗（临床效用）。

## 设计阶段的三条红线

1. **预先指定结局与预测时点**（TRIPOD 要求）。不能事后挑"最好看"的时点。
2. **EPV ≥ 10**：事件数至少 10 倍于候选变量数。否则必须减变量或用惩罚回归。
3. **报告完整模型**，不只是 p<0.05 的变量——预测模型不是显著性检验。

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

## 6. DCA 决策曲线

```r
library(dcurves)

dca(event ~ model1 + model2,
    data = dat, thresholds = seq(0, .5, by = .01)) |>
  plot(smooth = TRUE)
```

判读：在某阈值范围内，曲线高于"全治"和"全不治"两条参考线 → 有临床净收益。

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
