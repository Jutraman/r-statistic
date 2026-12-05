# 11 · 分类变量的对比编码（Contrast Coding）

> 来源：阿越《R语言实战医学统计》第 13 章 + UCLA IDRE 对比编码体系
> 为什么重要：**同一个因子，换一种编码，系数的含义完全不同**。论文里报的 OR 是"相对谁"，取决于编码方式。选错了，结果无法解释。

## 基本事实

一个 K 个类别的因子进入回归，R 会自动生成 **K−1** 个对比变量，产生 K−1 个系数。

**默认编码**：
- 无序因子 → 哑变量编码（`contr.treatment`），参考组 = 第一个水平
- **有序因子 → 正交多项式编码（`contr.poly`）** ← 这是最常见的"看不懂输出"的根源

```r
# 查看/修改当前编码
contrasts(dat$stage)
contrasts(dat$stage) <- contr.treatment(4, base = 1)   # 显式设参考组
```

## 7 种编码对照

| 编码 | 函数 | 截距含义 | 系数含义 | 临床场景 |
|---|---|---|---|---|
| **Dummy / Treatment** | `contr.treatment(k, base)` | 参考组均值 | 各水平 **vs 参考组** | 默认；"新药 vs 标准治疗" |
| **Simple** | = 哑变量但截距改为总均值 | **总均值** | 各水平 vs 参考组 | 想以"整体平均"为基准读截距 |
| **Deviation / Sum** | `contr.sum(k)` | **总均值** | 各水平 **vs 总均值** | "某分期 vs 全体平均" |
| **Orthogonal Polynomial** | `contr.poly(k)` | — | 线性(.L)/二次(.Q)/三次(.C) **趋势** | **有序变量的趋势检验** |
| **Helmert** | `contr.helmert(k)`（实为**反** Helmert） | — | 当前水平 vs **之后**所有水平 | 累积递进比较 |
| **Reverse Helmert** | 手写矩阵 | — | 当前水平 vs **之前**所有水平 | "每新增一组的增量效应" |
| **Forward Difference** | 手写矩阵 | — | 当前 vs **相邻下一**水平 | 相邻等级比较 |
| **Backward Difference** | 手写矩阵 | — | 当前 vs **相邻上一**水平 | 同上反向 |

## 手写编码矩阵（R 未内置的两种）

```r
# Forward difference（K=4）：
# 第1组比较类别1 vs 2；第2组比较2 vs 3；第3组比较3 vs 4
my.forward.diff <- matrix(c(
  3/4, -1/4, -1/4, -1/4,
  1/2,  1/2, -1/2, -1/2,
  1/4,  1/4,  1/4, -3/4
), nrow = 4, ncol = 3)

# Backward difference：与 forward 镜像
my.backward.diff <- matrix(c(
  -3/4,  1/4,  1/4,  1/4,
  -1/2, -1/2,  1/2,  1/2,
  -1/4, -1/4, -1/4,  3/4
), nrow = 4, ncol = 3)

contrasts(dat$race) <- my.forward.diff
```

## 有序变量：先想清楚要"趋势"还是"分组比较"

这是最容易出错的地方。

### 场景 A：只想检验有无趋势（剂量-反应）

```r
# 保持 ordered factor，默认正交多项式
dat$stage <- factor(dat$stage, levels = 1:4, ordered = TRUE)
summary(lm(y ~ stage, data = dat))
# 输出 stage.L / stage.Q / stage.C
#   stage.L 的 p 值 = 线性趋势检验
```

或者更直观的线性趋势检验：

```r
dat$stage_num <- as.numeric(dat$stage)
summary(lm(y ~ stage_num, data = dat))   # 单个趋势系数
```

### 场景 B：要各分期相对基线的 OR（写论文常用）

```r
# 必须降为无序因子，否则得到的是趋势分量不是 OR
dat$stage <- factor(dat$stage, levels = 1:4, ordered = FALSE)
dat$stage <- relevel(dat$stage, ref = "1")
fit <- glm(event ~ stage, data = dat, family = binomial)
exp(coef(fit))   # 各期 vs I 期的 OR
```

⚠️ **判断口诀**：
- 想要"某一期比另一期风险高多少" → 无序因子
- 想要"随分期升高风险是否线性上升" → 有序因子（或把等级当连续变量）

## rms 的限制

`rms::lrm` / `cph` **不接受"有序因子 + 文本水平"**（报 `ordered factor with non-numeric levels`）。

```r
# 进 rms 前处理
dat$stage <- factor(dat$stage, ordered = FALSE)   # 转无序
# 或
dat$stage_num <- as.integer(dat$stage)            # 当连续变量做趋势
```

## 什么时候该用哪种

```
你的问题是什么？
├── 某个水平 vs 对照 ────────────→ Dummy（默认）
├── 某水平 vs 总体平均 ──────────→ Deviation（contr.sum）
├── 随等级升高有无趋势 ──────────→ 有序因子 或 等级当连续变量
├── 相邻等级之间有无差异 ────────→ Forward / Backward difference
├── 累积递进（前 vs 后）─────────→ Helmert / Reverse Helmert
└── 不确定 ───────────────────────→ 用 Dummy，并在方法里写明参照组
```

## 论文里必须写清

1. 分类变量是**因子**还是**连续**处理
2. **参照组**是哪一个
3. 有序变量用的是**趋势检验**还是**分组比较**
4. 若用了非默认编码（deviation/polynomial 等），说明理由

## 常见错误

| 错误 | 后果 |
|---|---|
| 有序因子直接建模后按"各水平 OR"解读 | 实际是趋势分量，解读全错 |
| 不写参照组 | 读者无法理解 OR 是相对谁 |
| 参照组选样本量最小的 | 估计不稳定、CI 宽 |
| 把有序等级当无序，再用两两比较 | 丢失趋势信息、多重比较膨胀 |
| 用 deviation 编码却按 dummy 解读 | 截距与系数含义都变 |
