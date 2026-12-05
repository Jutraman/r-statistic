# 日期：____ | 主题：Bootstrap 置信区间 | 目标：偏态数据与复杂统计量的 CI
# 依赖：boot, pROC

library(boot)
library(pROC)

set.seed(2026)   # 必须设，否则不可复现

# ---- 1. 偏态数据：中位数的 CI --------------------------------------
d <- survival::pbc |> subset(select = c(bili, albumin, status)) |> na.omit()
x <- d$bili     # 明显右偏

b_med <- boot(x, function(dd, i) median(dd[i]), R = 2000)
cat("中位数点估计:", median(x), "\n")
print(boot.ci(b_med, type = c("norm", "perc", "bca")))

# ⚠️ 各 type 的返回布局不同：normal 在 2:3；basic/perc/bca 在 4:5
cat("\n=== 四种区间对照 ===\n")
ci <- boot.ci(b_med, type = c("norm", "basic", "perc", "bca"))
get_ci <- function(obj, key) {
  v <- as.numeric(obj[[key]])
  if (key == "normal") v[2:3] else v[4:5]     # 布局不同，必须区分
}
for (k in c("normal", "basic", "perc", "bca")) {
  v <- get_ci(ci, k)
  cat(sprintf("%-8s [%7.3f, %7.3f]  宽度 %.3f\n", k, v[1], v[2], diff(v)))
}

# ---- 2. 差异的 CI（两组中位数差）-----------------------------------
grp <- ifelse(d$status == 2, "死亡", "存活")
b_diff <- boot(data.frame(x = x, g = grp),
               function(dd, i) {
                 s <- dd[i, ]
                 diff(tapply(s$x, s$g, median))   # 死亡组 - 存活组
               }, R = 2000)
cat("\n中位数差 (死亡-存活):", round(b_diff$t0, 3), "\n")
print(boot.ci(b_diff, type = "bca"))

# ---- 3. AUC 的 Bootstrap CI（DeLong 不可用时的替代）---------------
d$event <- as.integer(d$status == 2)
d$p <- plogis(-3 + 0.3 * d$bili - 0.9 * d$albumin)

b_auc <- boot(d, function(dd, i) {
  as.numeric(auc(roc(dd$event[i], dd$p[i], quiet = TRUE)))
}, R = 1000)

cat("\nAUC 点估计:", round(b_auc$t0, 4), "\n")
# DeLong 解析 CI（首选）
rt <- roc(d$event, d$p, quiet = TRUE)
cat("DeLong  95% CI:", paste(round(ci.auc(rt)[c(1, 3)], 4), collapse = ", "), "\n")
# Bootstrap（用于 DeLong 覆盖不了的统计量）
ci_auc <- boot.ci(b_auc, type = c("perc", "bca"))
cat("Boot perc CI  :", paste(round(as.numeric(ci_auc$percent[4:5]), 4), collapse = ", "), "\n")
cat("Boot BCa  CI  :", paste(round(as.numeric(ci_auc$bca[4:5]), 4), collapse = ", "), "\n")

# ---- 4. 校准斜率（解析法给不出的统计量）---------------------------
b_cal <- boot(d, function(dd, i) {
  s <- dd[i, ]
  fitted_lm <- lm(event ~ p, data = s)
  coef(fitted_lm)[2]        # 斜率，理想值 = 1
}, R = 1000)
cat("\n校准斜率:", round(b_cal$t0, 3),
    " BCa 95%CI:", paste(round(as.numeric(boot.ci(b_cal, type="bca")$bca[4:5]), 3), collapse=", "), "\n")
cat("（若 CI 覆盖 1，提示校准无明显偏离）\n")

# ---- 5. R 取多少：稳定性检查 --------------------------------------
cat("\n=== R 的影响（同一统计量，不同 R）===\n")
for (R in c(200, 500, 1000, 2000)) {
  set.seed(2026)
  bb <- boot(x, function(dd, i) median(dd[i]), R = R)
  # ⚠️ R 太小时 BCa 的加速常数 a 估不出来，会报 "estimated adjustment 'a' is NA"
  ci_r <- tryCatch(suppressWarnings(boot.ci(bb, type = "bca")), error = function(e) NULL)
  if (is.null(ci_r) || anyNA(ci_r$bca)) {
    v2 <- as.numeric(boot.ci(bb, type = "perc")$percent[4:5])
    cat(sprintf("R=%-5d BCa 失败(a 无法估计) → 退回 perc [%6.3f, %6.3f]\n", R, v2[1], v2[2]))
  } else {
    v <- as.numeric(ci_r$bca[4:5])
    cat(sprintf("R=%-5d [%6.3f, %6.3f]\n", R, v[1], v[2]))
  }
}
cat("→ R 太小：BCa 可能直接失败（加速常数估不出），或区间抖动。发表级建议 R >= 2000。\n")

message("Bootstrap 分析完成")
