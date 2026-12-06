# 17 · R 工程能力

> 来源：Advanced R、R Packages(2e)、testthat/profvis/future 官方文档 + 本机实测（batch14）
> 定位：把"能跑一次的脚本"变成"别人能维护、能信任、能交付的项目"。

## 1. 四个层次

```
L1 能跑        —— 脚本运行出结果
L2 可复现      —— 换机器、换时间，结果一致（renv + 相对路径 + 种子）
L3 可验证      —— 有测试证明"它确实按预期工作"（testthat）
L4 可交付      —— 能打包、能部署、能被别人用（包/Shiny/API + CI）
```

**多数临床分析停在 L1–L2。**本 skill 之前的工程部分也只到 L2；本篇补 L3–L4。

## 2. 测试（testthat）—— L3 的核心

### 2.1 为什么统计代码更需要测试

统计脚本的 bug 往往**不报错，只是结果错了**：
- 把 2×2 矩阵方向写反 → 灵敏度算成 47%（见 ref 14）
- `boot.ci` 取错索引 → CI 写成 [1950, 50]（见 ref 04）
- 合并表时 NA 被静默丢弃 → 样本量少了一半

这些**单元测试能抓住**，肉眼复核抓不住。

### 2.2 最小可用模式

```r
library(testthat)

# 被测函数
fmt_p <- function(p, digits = 3) {
  ifelse(is.na(p), NA_character_,
         ifelse(p < 0.001, "<0.001", formatC(p, digits = digits, format = "f")))
}

test_that("fmt_p 格式化正确", {
  expect_equal(fmt_p(0.05), "0.050")
  expect_equal(fmt_p(0.0001), "<0.001")   # 边界：<0.001 不写 0.000
  expect_true(is.na(fmt_p(NA)))
})
```

运行：`test_that(...)` 直接跑，或 `test_file("tests/testthat/test-fmt.R")`。

### 2.3 统计代码该测什么（按性价比排序）

| 优先级 | 测什么 | 例子 |
|---|---|---|
| **1** | **边界与 NA** | `fmt_p(NA)`、空表、单例分组 |
| **2** | **方向性断言** | 2×2 表中 TP/FP 换位置后灵敏度应变化 |
| **3** | **与已知结果对照** | 用文献/手算的数值验证 AUC、OR |
| **4** | **维度与类型** | 合并后行数、列类型、因子水平 |
| **5** | **不变性** | 打乱行序后结果不变 |

```r
# 方向性断言：最有用的一类
test_that("增加真阳性会提高灵敏度", {
  se1 <- sens_of(matrix(c(80, 20, 20, 880), 2, byrow = TRUE))
  se2 <- sens_of(matrix(c(90, 10, 10, 890), 2, byrow = TRUE))
  expect_gt(se2, se1)
})

# 不变性：行序无关
test_that("行序不影响 OR", {
  d2 <- dat[sample(nrow(dat)), ]
  expect_equal(odds_ratio(dat), odds_ratio(d2), tolerance = 1e-8)
})
```

### 2.4 数据校验：`stopifnot` 是最廉价的测试

```r
stopifnot(
  nrow(dat) > 0,
  !any(duplicated(dat$id)),
  all(dat$age > 0 & dat$age < 120),
  all(dat$event %in% c(0, 1))
)
```

写在清洗脚本里，数据换版本时立刻炸出来，而不是让错误静默传播到结果。

## 3. 调试 —— 比 `print` 更快的路径

### 3.1 三步法

```r
# ① 看调用栈（最有信息量）
rlang::last_trace()      # 完整的错误链，含每一层的参数
traceback()              # base 版

# ② 出错时进入浏览器
options(error = recover)   # 出错后可以选择进入某一帧的环境
# 恢复：options(error = NULL)

# ③ 在函数内断点
browser()                  # 执行到这里暂停；Q 退出，n 下一行，c 继续
```

### 3.2 定位"结果错但不报错"

这是统计代码最难查的一类。系统方法：

```r
# 逐层验证中间结果
dat_raw |> count()                    # 原始行数
dat_clean <- clean(dat_raw)
dat_clean |> count()                  # 清洗后行数（应能解释差异）
dat_analytic <- filter(dat_clean, ...)
dat_analytic |> count()               # 分析集行数

# 任何一步"莫名少了很多行"，就是 bug 位置
```

**建议**：在每个关键步骤后打印 `nrow()` 与关键变量的 `sum(is.na())`。
这是最朴素也最有效的方法。

### 3.3 常见静默错误清单

| 静默错误 | 检测方法 |
|---|---|
| 矩阵方向写反 | 用已知答案的 2×2 表测试 |
| `boot.ci` 索引错 | 检查 CI 是否包含点估计 |
| 因子变字符导致排序错 | `class()` / `levels()` 断言 |
| 合并导致行数变化 | `nrow()` 前后对比 |
| `na.omit()` 删掉太多 | `nrow()` + 缺失统计 |
| 分组后每组只剩 1 例 | `count()` 检查最小分组 |

## 4. 性能 —— 先测量，再优化

### 4.1 优化前必做：profiling

```r
library(profvis)
profvis({
  # 你的代码
  dat |> heavy_analysis()
})
```

**不做 profiling 的优化是猜测。** 常见真相：90% 时间花在你没注意的那一行。

### 4.2 瓶颈通常在哪

| 瓶颈 | 优化手段 |
|---|---|
| 循环 + 逐行 `rbind` | 改成先收集再 `bind_rows` |
| 大数据的 `dplyr` 分组 | `data.table` |
| 反复读文件 | 读一次，缓存为 `.rds` |
| 重复拟合相同模型 | 结果存入 list |
| 字符串拼接 | `paste0` → `stringi` |

```r
# 反模式
out <- data.frame()
for (i in 1:n) out <- rbind(out, compute(i))   # O(n²)

# 正确
out <- lapply(1:n, compute) |> dplyr::bind_rows()
```

### 4.3 不要过早优化

临床数据通常 10³–10⁵ 行，`dplyr` 完全够用。
**只有当 profiling 明确指出来时才优化**，否则会牺牲可读性换微量收益。

## 5. 并行 —— 只在真需要时

```r
library(future); library(furrr)

plan(multisession, workers = 4)      # Windows/macOS 通用
res <- future_map(1:100, ~ fit_model(.x), .options = furrr_options(seed = 2026))
plan(sequential)                     # 用完恢复，避免影响后续
```

**适合并行**：独立的 bootstrap、独立的多次插补、多组独立建模。

**不适合**：数据量小的任务（启动开销 > 收益）、有共享状态的代码。

⚠️ **必须设种子**，否则结果不可复现（`furrr_options(seed = )`）。

## 6. 包开发 —— 什么时候值得

**值得打包**：同一套函数被 ≥2 个项目复用 / 要给别人用 / 要写文档。

**不值得**：单个课题的一次性分析（用 `R/` 目录 + `source()` 即可，见 ref 01）。

### 6.1 最小流程

```r
usethis::create_package("mypkg")     # 建骨架
usethis::use_r("fmt_p")              # 建 R/fmt_p.R，写函数
usethis::use_test("fmt_p")           # 建 tests/testthat/test-fmt_p.R
devtools::test()                     # 跑测试
devtools::check()                    # 完整检查（等同 R CMD check）
devtools::document()                 # 生成 .Rd 文档
```

### 6.2 什么时候该拆成包

```
你有 ≥5 个函数反复在多个项目里出现
  → 建内部包（不需要 CRAN）
你希望别人 install_github() 就能用
  → 建公开包
```

### 6.3 包开发的三个必知规则

| 规则 | 原因 |
|---|---|
| 函数里**不能有** `library()` | 应写 `pkg::fun()` |
| 所有依赖写进 `DESCRIPTION` | 否则别人装不上 |
| 导出函数要有 `@export` 与示例 | 否则文档不完整 |

## 7. CI：自动化检查

GitHub Actions 里跑 R 检查（**注意：这与本仓库的 Pages 部署工作流是两回事**）：

```yaml
# .github/workflows/R-CMD-check.yaml
name: R-CMD-check
on: [push, pull_request]
jobs:
  R-CMD-check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: r-lib/actions/setup-r@v2
      - uses: r-lib/actions/setup-r-dependencies@v2
      - uses: r-lib/actions/check-r-package@v2
```

对**非包项目**（如本 skill 的分析脚本），CI 可以简化为"跑一遍脚本 + 测试"：

```yaml
      - name: Run tests
        run: Rscript -e 'testthat::test_dir("tests")'
```

## 8. 工程能力自查表

| 层次 | 检查项 |
|---|---|
| L2 可复现 | 从 `.Rproj` 打开、无绝对路径、`renv.lock` 已提交、随机种子已设 |
| L2 可复现 | 重启 R 后能整体重跑 |
| L3 可验证 | 关键函数有 `test_that`；数据有 `stopifnot` 校验 |
| L3 可验证 | 有"方向性断言"（改变输入，输出按预期方向变） |
| L4 可交付 | 重复使用的函数已抽成函数/包；有 `README` 说明怎么跑 |
| 通用 | 没有静默丢数据的步骤（每步 `nrow()` 可追溯） |

## 8.5 包冲突自查（静默错误的常见来源）★

**这是最危险的一类 bug**：函数被同名函数掩盖，代码照跑，结果错，**不报错**。

### 8.5.1 临床分析里真实存在的冲突（实测）

加载 `rms` + `Hmisc` + `survey` 时：

```
rms    掩盖 survey::calibrate
Hmisc  掩盖 survey::deff
```

后果：
- 想用 `survey::calibrate`（复杂设计的校准）→ 实际调到 `rms::calibrate`（模型校准）
- 想用 `survey::deff`（设计效应）→ 实际调到 `Hmisc::deff`（分布函数）

**两者都不报错，只是结果不对。**

其他常见冲突：

| 函数 | 冲突方 |
|---|---|
| `select` | `dplyr` vs `MASS` vs `Hmisc` |
| `filter` | `dplyr` vs `stats` |
| `lag` | `dplyr` vs `stats` |
| `recode` | `dplyr` vs `car` |
| `count` | `dplyr` vs `plyr` |
| `cluster` | `rms` vs `survival` |
| `summarize` | `dplyr` vs `Hmisc` |

### 8.5.2 三种自查方法

```r
# ① 加载后立即看提示（被掩盖的函数会打印在 Conflicts 段）
library(rms)
#> The following objects are masked from 'package:survey':
#>     calibrate

# ② 程序化列出当前所有冲突
conflicted::conflict_scout()          # 最清楚

# ③ 查某个函数到底来自哪个包
find("calibrate")                      # 在 search() 里的位置
getAnywhere("calibrate")               # 所有同名定义
environmentName(environment(calibrate))# 实际生效的那个来自哪
```

### 8.5.3 三种解法

| 方法 | 适用 |
|---|---|
| **显式命名空间** `survey::deff(x)` | 最直接，推荐 |
| 调整加载顺序（后加载的赢） | 脆弱，不推荐 |
| 用 `conflicted` 包强制报错 | 项目级最稳 |

```r
# 项目级：让冲突直接报错，而不是静默选一个
library(conflicted)
conflict_prefer("calibrate", "rms")
conflict_prefer("deff", "survey")
```

### 8.5.4 纪律

> **凡是同时加载 ≥2 个统计包，第一次用到某个函数时，先确认它来自哪个包。**

可以用一行检查：

```r
stopifnot(identical(environmentName(environment(deff)), "survey"))
```

或在脚本开头统一声明偏好（`conflicted`），比事后排查省事得多。

## 9. 常见错误

| 错误 | 后果 |
|---|---|
| 只靠肉眼复核统计结果 | 静默错误全部漏掉 |
| 测试只测"能跑通" | 抓不住结果错误 |
| 有 bug 就加 `print()` 然后忘记删 | 输出污染 |
| 不 profiling 就优化 | 优化错地方 |
| 到处并行 | 启动开销 > 收益，且丢可复现性 |
| 一次分析也建包 | 过度工程 |
| **同时加载多个统计包但不查冲突** | 静默调到错误的函数，结果错但不报错 |
| 依赖写死在脚本里的 `install.packages` | 换环境失败 |
