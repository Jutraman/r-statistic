# 01 · 工作流与工程化

> 目标：让分析**可重跑、可审计、可交接**。临床研究的数据往往要反复返修，代码能否一键重跑决定你返修时的痛苦程度。

## 项目骨架

```
project/
├── project.Rproj        # 永远从这里打开，不要 setwd()
├── R/                   # 自定义函数
├── scripts/             # 按序号命名：00-setup.R, 01-clean.R, ...
├── data/
│   ├── raw/             # 原始数据，只读，永不修改
│   └── derived/         # 清洗后产物（可由代码再生）
├── output/
│   ├── tables/
│   ├── figures/
│   └── reports/
└── docs/                # 方案、CRF、伦理批件
```

**铁律**：`data/raw/` 只读。任何时候不要覆盖原始数据——一旦洗错无法回滚。

## 依赖管理

```r
# 方案 A：renv（推荐，锁版本，换电脑/两年后仍可复现）
renv::init()
renv::snapshot()      # 记录当前包版本到 renv.lock
renv::restore()       # 在新环境还原

# 方案 B：轻量，脚本顶部写死
pkgs <- c("tidyverse", "gtsummary", "survival", "rms", "pROC", "mice")
new  <- setdiff(pkgs, rownames(installed.packages()))
if (length(new)) install.packages(new, repos = "https://mirrors.tuna.tsinghua.edu.cn/CRAN/")
```

## 路径

```r
# ✅ 相对项目根目录
pbc <- readr::read_csv("data/raw/pbc.csv")

# ✅ 或 here 包，跨系统安全
pbc <- readr::read_csv(here::here("data", "raw", "pbc.csv"))

# ❌ 绝对路径 —— 换电脑即崩
# pbc <- read.csv("C:/Users/me/Desktop/pbc.csv")
```

## 脚本结构模板

```r
# 日期：20261206 | 主题：数据清洗 | 数据：pbc
# 目标：产出 data/derived/pbc_clean.rds

library(tidyverse)

# ---- 1. 导入 ----
pbc_raw <- readr::read_csv("data/raw/pbc.csv")

# ---- 2. 清洗 ----
pbc_clean <- pbc_raw |> ...

# ---- 3. 校验（断言）----
stopifnot(
  nrow(pbc_clean) > 0,
  !any(duplicated(pbc_clean$id)),
  all(pbc_clean$age > 0 & pbc_clean$age < 120)
)

# ---- 4. 输出 ----
saveRDS(pbc_clean, "data/derived/pbc_clean.rds")
```

`stopifnot()` 是廉价而高效的护栏：数据源换版本、字段变空时立刻炸出来，而不是让错误静默传播到结果。

## 从零重跑

```r
# 一条命令验证全流程
source("scripts/00-setup.R")
source("scripts/01-clean.R")
source("scripts/02-table1.R")
source("scripts/03-regression.R")
```

验收标准：**重启 R session（Ctrl/Cmd+Shift+F10）后从上到下跑完不报错，产物与上次一致。**

## 版本控制

```bash
git add scripts/ output/
git commit -m "feat: 加入竞争风险分析"
```

- `.gitignore` 必须排除：`data/`（患者隐私）、`*.RData`、`.Rhistory`、`output/`（可再生产物）
- 提交信息写**做了什么**，不写"update"
- 大改之前打 tag：`git tag v1-before-revision`

## 患者数据安全底线

| 红线 | 说明 |
|---|---|
| 不上传原始数据到公共仓库 | GitHub 一旦公开，删除也留痕（fork/缓存） |
| 去标识化 | 姓名、住院号、身份证、精确日期（可只留年月） |
| 检查隐藏列 | Excel 常带批注、隐藏 sheet、作者信息 |
| 导出前脱敏 | `dplyr::select(-name, -mrn)` 显式剔除 |

## 常见坑

| 现象 | 原因 | 解法 |
|---|---|---|
| 换电脑跑不通 | 绝对路径 / 未锁版本 | `here` + `renv` |
| 结果每次略有不同 | 未设随机种子 | `set.seed(2026)`（bootstrap、插补、交叉验证前必设） |
| 中文乱码 | 编码非 UTF-8 | `readr::read_csv(..., locale = locale(encoding = "GBK"))`，或 RStudio 设 UTF-8 |
| 因子被当字符排序错 | 未设 levels | `factor(x, levels = c("轻","中","重"))` |
