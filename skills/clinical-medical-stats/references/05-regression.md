# 05 · 回归建模

## 线性回归

```r
fit <- lm(bili ~ age + sex + albumin, data = dat)
summary(fit)
confint(fit)
```

诊断（缺一不可）：

```r
par(mfrow = c(2, 2)); plot(fit); par(mfrow = c(1, 1))
# 1 残差 vs 拟合：应无模式
# 2 QQ：应近似直线（正态）
# 3 Scale-Location：方差齐性
# 4 残差 vs 杠杆：找强影响点
car::vif(fit)          # 共线性，> 5 关注，> 10 处理
```

共线性处理：合并高度相关变量、去掉冗余项、或改用正则化。**不要**因为 VIF 高就删掉临床关键混杂因素。

## Logistic 回归

```r
fit <- glm(event ~ age + sex + bili + albumin, data = dat, family = binomial)
summary(fit)

# OR 与 95% CI
exp(cbind(OR = coef(fit), confint(fit)))
```

**OR 解释**：`bili` 的 OR = 1.8 表示 bili 每增加 1 单位，事件**比值**变为 1.8 倍。
- 连续变量量纲影响可读性：若 bili 单位是 μmol/L，改为「每增加 10 单位」：`I(bili/10)`
- OR 不是 RR：结局常见（>10%）时 OR 明显高估，需说明或改算 RR/风险差

### 模型拟合与校准

```r
# 区分度
pROC::roc(dat$event, fitted(fit), ci = TRUE)

# 校准（粗）
rms::val.prob(fitted(fit), dat$event)

# Hosmer-Lemeshow
ResourceSelection::hoslem.test(dat$event, fitted(fit), g = 10)
```

### 完全分离问题

小样本 + 强预测因子会导致系数爆炸（OR 极大、SE 极大）：

```r
# 诊断：OR 异常大、SE 异常大
# 解法
logistf::logistf(event ~ ., data = dat)   # Firth 惩罚
rms::lrm(event ~ ., data = dat, penalty = 1)  # 或 lrm + 惩罚
```

## 有序 logistic（比例优势模型）

```r
dat$grade <- factor(dat$grade, levels = c("低","中","高"), ordered = TRUE)
fit <- MASS::polr(grade ~ age + sex, data = dat, Hess = TRUE)
summary(fit)

# 比例优势假设检验（关键！不成立则不能用）
# 用 nominal_test（ordinal 包）或平行线检验
ordinal::clm(grade ~ age + sex, data = dat) |> ordinal::nominal_test()
```

**解释**：OR > 1 表示该变量升高使结局更倾向**高等级**。

## 多项 logistic（无序多分类）

```r
fit <- nnet::multinom(outcome ~ age + sex, data = dat)
exp(coef(fit))          # 相对参照类别的 OR
```

## Poisson / 负二项（计数与率）

```r
fit <- glm(events ~ age + sex + offset(log(person_years)),
           data = dat, family = poisson)
# 过离散检验（残差偏差/自由度 > 1.5 提示过离散）
fit_nb <- MASS::glm.nb(events ~ age + sex + offset(log(person_years)), data = dat)
```

## 交互作用

```r
fit <- lm(y ~ age * sex, data = dat)      # 等价于 age + sex + age:sex
car::Anova(fit, type = 3)                 # 交互项 p 值
```

**报交互必须给分层效应**，否则读者无法理解：

```r
emmeans::emmeans(fit, ~ age | sex, at = list(age = c(40, 60, 80)))
```

## 结果表（gtsummary 全家桶）

```r
tbl_regression(fit, exponentiate = TRUE,
               label = list(age ~ "年龄", sex ~ "性别", bili ~ "胆红素")) |>
  add_global_p() |>              # 分类变量整体 p
  add_vif() |>                   # 直接加 VIF 列，省去手查共线性
  add_q() |>                     # 多重比较校正后的 q 值
  add_glance_source_note() |>    # 把 R²/AIC 写进表注
  add_n() |>                     # 各水平样本量
  bold_p(t = 0.05) |>
  bold_labels() |>
  as_flex_table() |>
  flextable::save_as_docx(path = "output/tables/regression.docx")
```

可用修饰：`modify_header()` / `modify_footnote_*()` / `modify_spanning_header()` /
`modify_caption()` / `bold_levels()` / `add_significance_stars()`。

或 `modelsummary::modelsummary(list(m1, m2), stars = TRUE, output = "table.docx")`。

## 单因素全表（筛选用）

```r
dat |>
  select(outcome, age, sex, bili, albumin, stage) |>
  tbl_uvregression(
    method    = glm,
    y         = outcome,
    method.args = list(family = binomial),
    exponentiate = TRUE
  )
```
一次出全部单因素 OR——比手写循环干净。（变量筛选仍要注意：单因素 p<0.1 只能当**初筛**，不能当入选依据。）

## 嵌套模型比较

```r
lmtest::lrtest(model_small, model_big)   # 似然比检验，比看 AIC 更正式
```

## 森林图两法

```r
# A. ggplot2 手搓（控制力最强）
broom::tidy(fit, exponentiate = TRUE, conf.int = TRUE) |>
  filter(term != "(Intercept)") |>
  ggplot(aes(x = estimate, y = fct_reorder(term, estimate))) +
  geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50") +
  geom_pointrange(aes(xmin = conf.low, xmax = conf.high)) +
  scale_x_log10() + theme_bw() +
  labs(x = "OR (95% CI)", y = NULL)

# B. easystats 体系（省事）
parameters::model_parameters(fit, exponentiate = TRUE) |>
  see::plot()          # 或 bayestestR/effectsize 配套
```

## 分类变量的编码方式

系数含义取决于编码。**有序因子默认用正交多项式编码，输出的是趋势分量（.L/.Q/.C）而非各水平 OR**——
这是"看不懂模型输出"最常见的原因。详见 `11-encoding-contrasts.md`。

## 变量筛选的克制

| 做法 | 评价 |
|---|---|
| 全模型（预先指定混杂） | ✅ 首选，符合因果推断逻辑 |
| 单因素 p<0.1 初筛 + 多因素 | ⚠️ 可接受，需说明 |
| 逐步回归（stepwise） | ❌ 偏倚、CI 过窄、p 值失真 |
| Lasso | ✅ 高维时，但需内部验证 |

```r
# 若用 Lasso（高维）
set.seed(2026)
cv <- glmnet::cv.glmnet(x = as.matrix(dat[, preds]), y = dat$event, family = "binomial")
coef(cv, s = "lambda.min")
```

## 过拟合自查

- **EPV（每变量事件数）** = 事件数 / 自变量数，**≥ 10 才安全**
- 事件 50 例 → 最多 5 个自变量
- 超了就必须：减变量 / 用惩罚回归 / 做内部验证并报告乐观度

## 常见错误

| 错误 | 后果 |
|---|---|
| 连续变量随意二分 | 信息损失 + 虚假显著性 |
| 未检验 logistic 线性假设 | 系数偏倚（用 `rms::lrm` + `datadist` 检查） |
| 只报 p 不报 OR/CI | 无法判断效应大小 |
| 忽略 EPV | 过拟合，外部不可重复 |
| 有序结局用无序方法 | 丢失等级信息 |
| 交互显著却不做分层 | 结果无法解读 |
