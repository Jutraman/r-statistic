# 10 · 代码风格与质量

> 依据 tidyverse style guide + R4DS 第 4 章 + 临床数据工程实践。

## 命名

```r
# 变量与列名：snake_case，有意义的英文
creatinine        # ✅
scr               # ✅（缩写若全领域通用）
x1, a, data1      # ❌

# 数据框：描述性
pbc_clean         # ✅
df, df2, tmp      # ❌

# 函数：动词开头
make_table1()     # ✅
plot_bili_by_stage()  # ✅

# 布尔：is_ / has_ 前缀
is_normal, has_missing
```

## 语法

```r
# 赋值用 <-，不用 =
x <- 5

# 字符串双引号
label <- "female"

# TRUE/FALSE/NULL 全大写

# 运算符两侧空格，逗号后空格
mean(dat$bili, na.rm = TRUE)

# 缩进 2 空格；行宽 ≤ 80 字符
```

## 管道与换行

```r
dat_summary <- dat |>
  filter(stage %in% c(3, 4)) |>
  group_by(sex) |>
  summarise(
    n        = n(),
    mean_age = mean(age, na.rm = TRUE),
    .groups  = "drop"
  )
```

- 用原生 `|>`（R ≥ 4.1），兼容性更好；需要 `.` 占位时用 magrittr `%>%`
- `+` 和 `|>` 放**行尾**，不要行首

## 脚本结构

```r
# 日期：20261206 | 主题：表1 | 数据：pbc_clean
# 目标：产出 output/tables/table1_20261206.docx

library(tidyverse)          # ① 依赖置顶
library(gtsummary)

dat <- readRDS("data/derived/pbc_clean.rds")   # ② 数据

# ---- 表1 ----             # ③ 用 # ---- 名字 ---- 分节（RStudio 可折叠）
tbl <- dat |> ...

# ---- 输出 ----
tbl |> as_flex_table() |> save_as_docx(path = "output/tables/table1_20261206.docx")
```

## 工程红线

| 禁止 | 原因 | 替代 |
|---|---|---|
| `setwd()` | 破坏可移植性 | 从 `.Rproj` 打开 |
| 绝对路径 | 换机即崩 | `here::here()` |
| `rm(list = ls())` 当修复 | 掩盖真问题 | 重启 session |
| 魔法数字裸奔 | 无法追溯 | 命名常量或注释理由 |
| 输出散在根目录 | 混乱 | 统一 `output/` |
| 患者数据进 git | 隐私事故 | `.gitignore` + 脱敏 |

## 随机种子

```r
set.seed(2026)   # bootstrap、插补、交叉验证、随机抽样前必须设
```
不设种子的结果无法复现，审稿要求重复分析时你会答不上来。

## 断言校验

```r
stopifnot(
  nrow(dat) > 0,
  !any(duplicated(dat$id)),
  all(dat$age > 0 & dat$age < 120),
  all(dat$event %in% c(0, 1))
)
```
数据换版本时立即暴露问题，而不是让错误静默传播。

## 注释

```r
# 注释写"为什么"，不写"是什么"
dat <- dat |> filter(age >= 18)    # ✅ 排除未成年人：入组标准第 2 条
dat <- dat |> filter(age >= 18)    # ❌ 筛选年龄大于等于18
```

## 函数化（重复三次就抽函数）

```r
# 重复的格式化逻辑
fmt_p <- function(p, digits = 3) {
  ifelse(p < 0.001, "<0.001", formatC(p, digits = digits, format = "f"))
}

fmt_or <- function(est, lo, hi) {
  sprintf("%.2f (%.2f–%.2f)", exp(est), exp(lo), exp(hi))
}
```

## 性能（数据量大时才需要）

```r
# 百万行以上考虑 data.table
library(data.table)
dt <- as.data.table(dat)
dt[, .(n = .N, mean_age = mean(age, na.rm = TRUE)), by = .(group, stage)]
```

## 自查清单（每次交稿前）

- [ ] 命名 snake_case，无 `df1`/`x1`
- [ ] 运算符、逗号后空格规范
- [ ] 无绝对路径、无 `setwd()`
- [ ] `set.seed()` 已设（涉及随机过程时）
- [ ] 有 `stopifnot()` 校验
- [ ] 重启 R 后能整体重跑
- [ ] 依赖 `library()` 全在顶部
- [ ] 输出统一进 `output/` 带日期

## 报错急救表（临床数据高频）

> 来源：Epi R Handbook 第 47 章 + 实测

| 报错信息 | 真实原因 | 解法 |
|---|---|---|
| `unexpected symbol in: ...` | 缺逗号 / 括号不配对 | 看报错中指出的位置前一个字符 |
| `could not find function "x"` | 函数名拼错，或包没 `library()` | `??x` 查是哪个包；确认已加载 |
| `Error in select(data, var) : unused argument (var)` | **`MASS::select` 掩盖了 `dplyr::select`**（加载 MASS 后必现） | 写 `dplyr::select()`；或用 `conflicted` 包 |
| `invalid factor level, NA generated` | 对因子 `replace_na()` 加了新值 | 先 `forcats::fct_expand()` 或转字符再加 |
| `Insufficient values in manual scale` | `scale_fill_manual()` 色数 < 因子水平数 | 补色，或改用 `scale_fill_brewer()` |
| `All covariates/risks must be between 0 and 1` | `dcurves::dca()` 公式右侧填了原始变量 | 先算预测概率再传入 |
| `Response and predictor must be vectors of the same length` | `glm` 删了含 NA 的行，`fitted()` 变短 | 显式 `drop_na()` 后建模 |
| `ordered factor with non-numeric levels` | `rms::lrm/cph` 不接受有序因子 + 文本水平 | 转无序因子或数值 |
| `unused argument (dxy = TRUE)` | 新版 `rms::validate()` 已移除该参数 | 直接 `validate(fit, B = 200)` |
| R Markdown `options[[sprintf("fig.%s", i)]]` | chunk 选项把 `out.width` 与 `fig.width` 搞混 | 尺寸用 `fig.width`，显示用 `out.width` |
| 管道后莫名报错 | 重排动词时漏删或多留一个 `|>` | 逐行注释排查 |

**通用排查顺序**：读报错原文 → `?函数名` 看参数 → 搜报错（加 "R"）→ 最小可复现例 → 再求助。

## 代码审查的四个问题

写完一段代码，问自己：
1. **换一份数据还跑得通吗？**（可移植性）
2. **三个月后我还看得懂吗？**（可读性）
3. **别人能复现这个数字吗？**（可重复性）
4. **哪一行最可能悄悄出错？**（健壮性）
