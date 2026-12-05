# 代码风格规范（CODESTYLE）

> 依据：[tidyverse style guide](https://style.tidyverse.org/) 与 R4DS 2e 第 4 章（Workflow: code style）。
> 用法：每次作业写完后，对照本文件自查一遍再收工。Day 5 起强制执行。

## 1. 文件与对象命名

- **脚本文件**：`主题_YYYYMMDD.R`（如 `r4ds-ch03-dplyr_20261208.R`）；输出同格式（`table1-pbc_20261226.docx`），存 `output/`
- **变量 / 列名**：`snake_case`，全小写，有意义的英文名——`creatinine` 或 `scr`，不写 `x1`、`a`、`数据1`
- **数据框**：描述性命名（`pbc_clean`、`pbc_subset`），不用 `df`、`df1`、`df2`
- **函数**：动词开头——`make_table1()`、`plot_bili_by_stage()`
- 布尔变量加 is/has 前缀：`is_normal`、`has_missing`

## 2. 语法

```r
# 赋值用 <-，不用 =
pbc_clean <- pbc

# 字符串一律双引号；TRUE/FALSE/NULL 全大写
sex_label <- "female"

# 运算符两侧空格，逗号后空格
mean(pbc$bili, na.rm = TRUE)

# 缩进 2 空格，不用 Tab
# 一行不超过 80 字符，超了在管道或逗号后换行
pbc_summary <- pbc_clean |>
  filter(stage %in% c(3, 4)) |>
  group_by(sex) |>
  summarise(mean_bili = mean(bili, na.rm = TRUE))
```

## 3. 脚本结构

```r
# 日期：20261208 | 教材：R4DS 第3章 | 目标：掌握 filter/arrange/select

library(tidyverse)          # ① library() 全部置顶

pbc <- survival::pbc        # ② 数据导入/准备

pbc_stage34 <- pbc |>        # ③ 分析（用分节注释 # ---- 名字 ---- 切块）
  filter(stage %in% c(3, 4))

# ④ 输出统一存 output/，命名 主题_日期
ggsave("output/bili-boxplot_20261208.png", ...)

# ==== 作业 ====
```

- 分节注释统一用 `# ---- 节名 ----`（RStudio 可折叠跳转）
- 脚本自上而下一条流：导入 → 清洗 → 分析 → 输出，**保证重启 R 后能整体重跑**
- `install.packages()` 只允许出现在 `w1d1_setup.R`，日常脚本里不装包

## 4. 工程红线（禁止事项）

- ❌ `setwd()` 和绝对路径——只用项目内相对路径，从 `.Rproj` 打开项目
- ❌ `rm(list = ls())` 当"修复手段"——出问题重启 R session（Ctrl+Shift+F10）
- ❌ 魔法数字裸奔——`filter(age > 60)` 要么起名 `age_threshold <- 60`，要么注释写清为什么是 60
- ❌ 输出散落在根目录——一切产物进 `output/`，命名带日期

## 5. ggplot 惯例

```r
ggplot(pbc_clean, aes(x = stage, y = bili, fill = sex)) +
  geom_boxplot() +
  labs(
    title    = "血清胆红素按分期分布",
    subtitle = "按性别分层，pbc 队列",
    x = "病理分期", y = "胆红素 (mg/dL)",
    caption  = "数据：survival::pbc"
  ) +
  theme_minimal()
```

- `+` 放行尾，图层换行对齐
- 映射（随数据变）写进 `aes()`，固定值写在外面：`fill = "red"` 不进 aes
- `labs()` 一次性写全 title / subtitle / x / y / caption

## 6. 每天交稿前的自查口诀

**命名规范？空格到位？管道换行？无绝对路径？能整体重跑？**
