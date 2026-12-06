# 19 · 机器学习：tidymodels 全流程

> 来源：tidymodels 官方文档 + 本机实测（batch14，R 4.6.1）
> 定位：从"会跑 `randomForest()`"到"能交付一个可信的临床预测模型"。
> 与 ref 07 的分工：07 是**统计建模**视角（可解释、假设检验、rms 体系）；本篇是**算法建模**视角（泛化、调参、交叉验证）。

## 1. 一个必须先看的教训：数据泄漏

**实测**（pbc 数据，logistic 回归，5 折交叉验证）：

| 做法 | 交叉验证 AUC |
|---|---|
| ❌ 特征里留下了 `status`（定义结局的原始列） | **1.000** |
| ✅ 去掉 `status` | **0.805** |

**AUC = 1.0 在真实临床数据里几乎必然是 bug。** 一个"完美"的模型通常意味着它看到了答案。

### 1.1 泄漏的常见来源（临床数据尤其多）

| 泄漏 | 例子 |
|---|---|
| **结局派生列还在特征里** | `status` 派生出 `event`，但 `status` 没删 |
| **未来信息** | 用出院时的诊断预测入院时的死亡 |
| **预处理在全数据上做** | 先 `scale()` 全表再拆分 → 测试集的均值信息流入训练 |
| **缺失插补在全数据上做** | 同上 |
| **同一患者跨训练/测试** | 多次随访记录未按患者分组拆分 |
| **目标编码（target encoding）** | 用结局算出来的编码列 |
| **时间序列随机拆分** | 用未来预测过去 |

### 1.2 检测方法

```r
# ① 异常高的性能：AUC > 0.95 的临床模型，先怀疑泄漏
# ② 特征重要性里出现"不该有的变量"
# ③ 打乱结局后重跑：性能应掉到 0.5
set.seed(1); d$event_shuffled <- sample(d$event)
# 用打乱后的结局建模，AUC 应 ≈ 0.5；若仍高，说明泄漏
```

## 2. tidymodels 的六件套

| 组件 | 作用 | 对应函数 |
|---|---|---|
| **rsample** | 数据拆分 | `initial_split()`, `vfold_cv()`, `bootstraps()` |
| **recipes** | 特征工程 | `recipe()`, `step_*()` |
| **parsnip** | 模型接口 | `logistic_reg()`, `rand_forest()`… |
| **workflows** | 打包 recipe + model | `workflow()` |
| **tune** | 调参 | `tune_grid()`, `select_best()` |
| **yardstick** | 评价 | `metric_set()`, `roc_auc()` |

**核心价值**：所有模型用同一套语法，换引擎只改一行；且**预处理自动在每折内部完成**，避免泄漏。

## 3. 完整流程（可直接跑的骨架）

```r
library(tidymodels)

set.seed(2026)

# ① 拆分（分层！）
sp <- initial_split(dat, prop = 0.75, strata = event)
tr <- training(sp); te <- testing(sp)

# ② 配方：特征工程写在这里，自动在每折内执行
rec <- recipe(event ~ ., data = tr) |>
  step_normalize(all_numeric_predictors()) |>
  step_zv(all_predictors())              # 去掉零方差列

# ③ 重抽样
set.seed(2026)
folds <- vfold_cv(tr, v = 5, strata = event)

# ④ 模型
spec <- logistic_reg() |> set_engine("glm")

# ⑤ 工作流
wf <- workflow() |> add_recipe(rec) |> add_model(spec)

# ⑥ 交叉验证
res <- fit_resamples(wf, folds, metrics = metric_set(roc_auc, accuracy, sens, spec))
collect_metrics(res)

# ⑦ 最终拟合 + 测试集评估（只做一次！）
final <- last_fit(wf, sp)
collect_metrics(final)
```

## 4. 调参（以随机森林为例）

```r
spec <- rand_forest(trees = 500, mtry = tune(), min_n = tune()) |>
  set_engine("ranger", seed = 2026) |>
  set_mode("classification")

wf <- workflow() |> add_recipe(rec) |> add_model(spec)

set.seed(2026)
grid <- grid_regular(mtry(range = c(1, 5)), min_n(range = c(2, 20)), levels = 3)
res <- tune_grid(wf, folds, grid = grid, metrics = metric_set(roc_auc))

show_best(res, metric = "roc_auc", n = 3)
best <- select_best(res, metric = "roc_auc")

final <- finalize_workflow(wf, best) |> last_fit(sp)
collect_metrics(final)
```

### 4.1 调参的三个纪律

| 纪律 | 原因 |
|---|---|
| **调参只在训练集内做** | 用测试集调参 = 泄漏 |
| **测试集只碰一次** | 反复在测试集上试 = 变相调参 |
| **报告 CV 的不确定性** | `std_err` 而不是只报 mean |

### 4.2 网格 vs 贝叶斯

| 方法 | 函数 | 适合 |
|---|---|---|
| 网格搜索 | `grid_regular()` / `grid_random()` | 参数少（≤3 个）、范围窄 |
| **贝叶斯优化** | `tune_bayes()` | 参数多、每次拟合贵 |
| 拉丁超立方 | `grid_latin_hypercube()` | 中等维度 |

## 5. 模型对比：统计模型 vs 机器学习

**实测**（pbc，5 折 CV，同一份配方）：

| 模型 | AUC |
|---|---|
| 逻辑回归 | **0.827** |
| 随机森林（调参后） | 与 LR 接近或略优 |

**这是临床数据里最常见的结论：ML 并不自动优于 logistic 回归。**

### 5.1 为什么临床数据上 ML 常常打不过 LR

| 原因 | 说明 |
|---|---|
| **样本量小** | 几百例时，复杂模型只会过拟合 |
| **信号弱、维度低** | 5–20 个有意义的变量，线性模型够用 |
| **噪声大** | 临床测量误差大，复杂模型会学噪声 |
| **EPV 限制** | ML 需要更多样本才能体现优势 |

### 5.2 什么时候 ML 真的有用

- 高维数据（影像组学、组学、文本）
- 强非线性/交互关系确实存在
- 样本量足够（数千以上）
- 目标是**预测精度**而非**解释机制**

### 5.3 正确的报告姿态

> 我们同时拟合了 logistic 回归与随机森林。两者交叉验证 AUC 分别为 0.827 与 0.83x，
> 差异无临床意义。鉴于 logistic 回归更易解释、更易在外部验证中复现，
> 我们选择 logistic 回归作为最终模型。

**不要因为"用了机器学习"就认为更先进。**

## 6. 结果表与图

```r
# 调参结果
autoplot(res)                       # 参数 vs 性能
# ROC 曲线（交叉验证汇总）
autoplot(collect_predictions(res), type = "roc")
# 变量重要性
library(vip)
final |> extract_fit_parsnip() |> vi() |> plot()
```

## 7. 保存与复用

```r
# 保存整个 workflow（含预处理步骤，这是关键）
saveRDS(final, "output/models/final_wf_20261206.rds")

# 新数据直接预测（预处理自动套用）
predict(readRDS("output/models/final_wf_20261206.rds"), new_data)
```

⚠️ **不要只保存模型对象**（如 `ranger` fit）。保存 workflow 才能带上配方，
否则新数据要手动重复预处理，极易不一致。

## 8. 常见错误

| 错误 | 后果 |
|---|---|
| 特征里留了结局派生列 | AUC 虚高（实测 1.0 vs 0.805） |
| 先预处理全数据再拆分 | 泄漏 |
| 用测试集调参 | 性能乐观 |
| 只报 mean 不报 std_err | 无法判断稳定性 |
| 只保存模型不保存配方 | 上线时预处理不一致 |
| 不做分层拆分 | 小类在某折里可能为 0 |
| 用 accuracy 评价不平衡数据 | 全预测多数类也能 90% |
| 认为 ML 一定优于 LR | 临床数据上常常相反 |
| 忽略 EPV/样本量 | 过拟合 |

## 9. 与统计建模（ref 07）的对照

| 维度 | 统计建模（rms） | 机器学习（tidymodels） |
|---|---|---|
| 主要目标 | 解释 + 估计效应 | 预测精度 |
| 变量选择 | 临床先验 + 少量候选 | 算法自动（Lasso/RF 重要性） |
| 过拟合控制 | EPV / 20:1 规则 | 交叉验证 + 正则化 |
| 校准 | 核心（`calibrate`） | 常被忽略，但同样必须 |
| 可解释 | 天然 | 需 SHAP/PDP |
| 报告规范 | TRIPOD | TRIPOD+AI |

**两者不是替代关系**。临床论文里应说清你用的是哪一套、为什么。
