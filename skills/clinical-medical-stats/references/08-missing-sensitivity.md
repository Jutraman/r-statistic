# 08 · 缺失值与敏感性分析

> 临床数据几乎必有缺失。**直接删是最常见也最危险的做法**——它引入选择偏倚，让结论可能完全反过来。

## 第一步：查明缺失机制

| 类型 | 含义 | 例子 | 处理 |
|---|---|---|---|
| **MCAR** 完全随机 | 缺失与任何变量无关 | 试管摔了 | 完整案例分析近似无偏 |
| **MAR** 随机 | 缺失可由已观测变量解释 | 轻症患者少做某项检查 | 多重插补（首选） |
| **MNAR** 非随机 | 缺失取决于未观测值本身 | 病情太重无法测某指标 | 插补 + 敏感性分析 |

**关键**：MAR 是**不可检验的假设**，只能靠专业知识论证。论文里必须写"我们假设数据为 MAR，依据是……"。

## 第二步：描述缺失

```r
library(naniar)

pct_miss(dat)                  # 全表缺失百分比（单个数字，写方法学段用）
n_miss(dat)                    # 全表缺失个数
miss_var_summary(dat)          # 每列缺失数/比例/排序
miss_case_summary(dat)         # 每例缺失数
vis_miss(dat)                  # 缺失模式热图
gg_miss_var(dat, facet = group, show_pct = TRUE)   # 按分组看各列缺失 ★
gg_miss_upset(dat)             # 共同缺失模式（哪些变量一起缺）

# 缺失是否与分组/结局相关（判断 MAR 的线索）
dat |> group_by(group) |> miss_var_summary()
```

**影子列**：把"缺失本身"当变量来分析。

```r
dat_shadow <- naniar::bind_shadow(dat)   # 每列生成 x_NA 的 TRUE/FALSE 副本
# 用来看"某变量缺失的人，其他变量有什么特征"——这是判断 MAR vs MNAR 的实证线索
dat_shadow |>
  group_by(bili_NA) |>
  summarise(mean_age = mean(age, na.rm = TRUE))
```

**散点图里的缺失**：`ggplot` 默认丢掉含 NA 的点，`geom_miss_point()` 把它们画在边缘，
避免"看起来没有缺失"的错觉。

```r
ggplot(dat, aes(x = age, y = bili)) + naniar::geom_miss_point()
```

## 第三步：选择处理方法

### 完整案例分析（CCA）——何时可以用

- 缺失比例很低（< 5%），且
- 缺失与结局无关（近似 MCAR），且
- 不会导致样本量不足以支撑模型

```r
dat_cca <- dat |> tidyr::drop_na(结局变量, 主要预测变量)
```
**注意**：只对分析用到的变量删，不要 `na.omit()` 整表。

### 单一插补（均值/中位数）——一般不推荐

```r
dat |> mutate(bili = ifelse(is.na(bili), median(bili, na.rm = TRUE), bili))
```
**问题**：低估方差、压缩方差、扭曲相关性。仅在缺失极少（<1%）且非关键变量时可接受，且须声明。

### 多重插补（MICE）——MAR 下的推荐做法

```r
library(mice)

# 1) 看插补模型建议
meth <- make.method(dat)

# 2) 插补（m = 20 通常足够；报告用 m ≥ 20）
imp <- mice(dat, m = 20, maxit = 10, method = "pmm", seed = 2026)

# 3) 诊断
plot(imp)             # 收敛性：各链应混合良好
densityplot(imp)      # 插补值与观测值分布应相近

# 4) 分析每个插补数据集 + 合并（Rubin 规则）
fit  <- with(imp, glm(event ~ age + sex + bili + albumin, family = binomial))
pool <- pool(fit)
summary(pool, exponentiate = TRUE, conf.int = TRUE)
```

**插补模型要包含**：
- 所有分析变量
- **结局变量**（即使结局无缺失，也必须放进插补模型，否则偏倚）
- 辅助变量（与缺失相关者）

**不要**：把所有变量无脑塞进去（尤其高维时会引起共线问题）；不要插补后再做变量筛选（会低估不确定性）。

### ⚠️ 预测矩阵（predictorMatrix）的隐藏陷阱

`mice()` 内部用一张"预测矩阵"决定"用哪些变量去插补哪个变量"：行 = 待插补变量，列 = 候选预测变量，`1` 表示用、`0` 表示不用。

**关键陷阱：`mice()` 不检查你设的编码是否合理。** 方法不认识的编码会被**静默忽略或误当作别的含义**，不报错。

```r
imp <- mice(dat, m = 20, print = FALSE)
imp$predictorMatrix   # 查看实际用的矩阵
imp$method            # 查看每个变量用的方法
```

多层模型另有编码（`-2` = 聚类变量，`1` = 固定效应，`2` = 固定+随机效应），且**不同包对同一个数字含义不同**（`miceadds`、`micemd`、`mitml` 各不相同）。用之前务必查 `?mice.impute.2l.lmer` 一类帮助页。

### 字符型变量不能直接插补

```r
dat$school <- as.integer(factor(dat$school))   # ✅
# dat$school <- as.integer(dat$school)          # ❌ 字符直接 as.integer 得 NA
```

### 模拟缺失做敏感性分析

```r
# ampute() 能在完整数据上人为制造不同机制的缺失，用于验证插补方案
amp <- ampute(dat, prop = 0.3, mech = "MAR")$amp
```

### 缺失比例很高时

```r
# 缺失 > 40% 的变量：考虑剔除并在局限性中说明
# 或做成"缺失"指示变量（但要当心引入偏倚）
```

## 第四步：敏感性分析（加分项，审稿人欣赏）

```r
# 1) 比较 CCA vs MICE 结果是否一致
# 2) 极端情形分析：把缺失值全设成最差值 / 最好值
# 3) 缺失指示法：把 is.na(x) 作为额外协变量
dat <- dat |> mutate(bili_missing = as.integer(is.na(bili)))
```

三种结果方向一致 → 结论稳健；不一致 → 必须在讨论中明说。

## 倾向性评分匹配的缺失

PSM 前必须先处理缺失（匹配算法不能处理 NA），且**插补要在匹配前做**，否则破坏随机性。

## 常见错误

| 错误 | 后果 |
|---|---|
| `na.omit()` 整表 | 样本骤减、选择偏倚 |
| 均值插补后照常算 SE | 标准误被低估、假阳性 |
| 插补模型不含结局 | 向零偏倚（attenuation） |
| m 太少（m=5） | 合并估计不稳定 |
| 插补后不检查收敛 | 结果不可信 |
| 只做 CCA 不讨论 | 审稿必问"缺失如何处理" |

## 报告模板

> 缺失数据处理：共 X 个变量存在缺失，缺失比例 3.2%–18.7%（中位数 6.1%）。我们假设数据为随机缺失（MAR），并采用链式方程多重插补（MICE，m = 20，迭代 10 次，预测均值匹配）。插补模型纳入所有分析变量及结局变量。以完整案例分析作为敏感性分析，两种方法结果方向一致（附表 S2）。
