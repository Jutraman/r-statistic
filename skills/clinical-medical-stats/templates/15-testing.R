# 日期：____ | 主题：测试与工程化 | 目标：给统计函数写测试、断言、调试范式
# 依赖：testthat

library(testthat)

# ============================================================
# 一、被测的统计函数（真实会用在分析里的）
# ============================================================

fmt_p <- function(p, digits = 3) {
  ifelse(is.na(p), NA_character_,
         ifelse(p < 0.001, "<0.001", formatC(p, digits = digits, format = "f")))
}

# 2×2 诊断指标（方向极易写反，最需要测试）
diag_stats <- function(tp, fp, fn, tn) {
  stopifnot(all(c(tp, fp, fn, tn) >= 0))
  se <- tp / (tp + fn)
  sp <- tn / (tn + fp)
  ppv <- tp / (tp + fp)
  npv <- tn / (tn + fn)
  lr_pos <- se / (1 - sp)
  data.frame(se = se, sp = sp, ppv = ppv, npv = npv, lr_pos = lr_pos)
}

# ============================================================
# 二、测试（按性价比排序：边界 → 方向性 → 已知答案 → 不变性）
# ============================================================

cat("=== 运行测试 ===\n")

test_that("fmt_p 边界与 NA 处理正确", {
  expect_equal(fmt_p(0.05), "0.050")
  expect_equal(fmt_p(0.0001), "<0.001")     # 边界：不能写成 0.000
  expect_equal(fmt_p(0.001), "0.001")       # 恰好 0.001
  expect_true(is.na(fmt_p(NA)))
})

test_that("diag_stats 方向正确（灵敏度随真阳性增加而升高）", {
  s1 <- diag_stats(tp = 80, fp = 20, fn = 20, tn = 880)
  s2 <- diag_stats(tp = 90, fp = 20, fn = 10, tn = 880)
  expect_gt(s2$se, s1$se)                   # 方向性断言
  expect_gt(s1$sp, 0.9)                     # 特异度应高于 0.9
})

test_that("diag_stats 与手算一致", {
  s <- diag_stats(tp = 80, fp = 20, fn = 20, tn = 880)
  expect_equal(s$se, 80 / 100)
  expect_equal(s$sp, 880 / 900)
  expect_equal(s$ppv, 80 / 100)
  expect_equal(s$lr_pos, (80/100) / (1 - 880/900))
})

test_that("diag_stats 拒绝非法输入", {
  expect_error(diag_stats(tp = -1, fp = 10, fn = 10, tn = 100))
})

test_that("极端情形：0/0 产生 NaN 而非 0（真实边界）", {
  # 没有任何病例（tp+fn=0）时，灵敏度是 0/0 = NaN，不是 0
  # 这是真实的分析边界：无病例就无法估计灵敏度
  s <- diag_stats(tp = 0, fp = 10, fn = 0, tn = 90)
  expect_true(is.nan(s$se))            # 期望 NaN，若写成 expect_equal(se, 0) 就会失败
  expect_equal(s$sp, 0.9)              # 特异度仍可估
  expect_true(is.nan(s$lr_pos))        # LR+ 依赖 se，同样无法估
  cat("      ↑ 这条测试的价值：把『无病例时指标不可估』这个边界固定下来\n")
})

# ============================================================
# 三、数据校验：stopifnot（最廉价的测试）
# ============================================================

cat("\n=== 数据校验 ===\n")
dat <- survival::pbc |> subset(select = c(id, time, status, age, bili)) |> na.omit()

check_data <- function(d) {
  stopifnot(
    nrow(d) > 0,
    !any(duplicated(d$id)),
    all(d$age > 0 & d$age < 120),
    all(d$bili > 0),
    all(d$status %in% 0:2),
    all(d$time > 0)
  )
  invisible(TRUE)
}
check_data(dat)
cat("✅ 数据校验通过：", nrow(dat), "行\n")

# 故意破坏，验证断言确实会触发
bad <- dat; bad$age[1] <- -5
r <- tryCatch({ check_data(bad); "未触发（有问题！）" },
              error = function(e) "断言正确触发")
cat("破坏数据后的结果:", r, "\n")

# ============================================================
# 四、可追溯性：每步 nrow 检查（抓静默丢数据）
# ============================================================

cat("\n=== 分析流程的可追溯性 ===\n")
trace_steps <- function(d, ...) {
  steps <- list(...)
  out <- d
  cat(sprintf("  起始: %d 行\n", nrow(out)))
  for (nm in names(steps)) {
    before <- nrow(out)
    out <- steps[[nm]](out)
    after <- nrow(out)
    cat(sprintf("  %-12s %5d → %5d  (差 %+d)\n", nm, before, after, after - before))
  }
  out
}

dat2 <- trace_steps(dat,
  `仅死亡` = function(d) d[d$status == 2, ],
  `年龄>50` = function(d) d[d$age > 50, ],
  `胆红素>2` = function(d) d[d$bili > 2, ]
)
cat("  最终分析集:", nrow(dat2), "行\n")
cat("  → 任何一步 '差' 得莫名，就是 bug 位置\n")

# ============================================================
# 五、调试范式（不执行，仅示范）
# ============================================================
cat("\n=== 调试三件套 ===\n")
cat("  ① rlang::last_trace()     看完整调用栈\n")
cat("  ② options(error = recover) 出错时进入某一帧\n")
cat("  ③ browser()                在函数内断点\n")
cat("  统计代码特有：结果错但不报错 → 逐层打印 nrow() 与 sum(is.na())\n")

message("测试与工程化示例完成")
