# 日期：____ | 主题：样本量计算 | 目标：开发预测模型 / 两组比较 / 诊断准确性
# 依赖：pmsampsize, pwr

library(pmsampsize)

# ============================================================
# 一、开发预测模型的样本量（Riley 法，BMJ 2020）
# ============================================================
cat("=== 1. 预测模型开发样本量 ===\n\n")

# 关键：parameters 是"候选预测参数"个数，不是变量数
#  三分类变量 → 2 个参数；样条/多项式 → 多个；交互项 → 额外参数
calc_pm <- function(type = "b", params, prev = NA, cstat = NA,
                    rate = NA, timepoint = NA, meanfup = NA, r2 = NA) {
  if (type == "b") {
    pmsampsize(type = "b", parameters = params, prevalence = prev, cstatistic = cstat)
  } else if (type == "s") {
    # ⚠️ 生存型要 csrsquared / nagrsquared，不能传 cstatistic
    pmsampsize(type = "s", parameters = params, rate = rate,
               timepoint = timepoint, meanfup = meanfup, csrsquared = r2)
  } else {
    pmsampsize(type = "c", parameters = params, rsquared = r2)
  }
}

r <- calc_pm("b", params = 5, prev = 0.20, cstat = 0.75)
cat(sprintf("5 个候选参数, 患病率 20%%, 预期 C=0.75\n"))
cat(sprintf("  → 所需样本量 %d，事件数 %.1f，EPP %.1f\n", r$sample_size, r$events, r$EPP))
cat(sprintf("  → 最终收缩系数 %.3f（目标 ≥ 0.9）\n\n", r$final_shrinkage))

# ---- 敏感性：候选参数个数 -----------------------------------------
cat("候选参数数的影响（C=0.75, 患病率 20%）:\n")
cat(sprintf("  %-8s %10s %10s\n", "参数数", "样本量", "事件数"))
for (p in c(5, 10, 20, 30)) {
  rr <- calc_pm("b", params = p, prev = 0.20, cstat = 0.75)
  cat(sprintf("  %-8d %10d %10.1f\n", p, rr$sample_size, rr$events))
}

# ---- 敏感性：预期性能 ---------------------------------------------
cat("\n预期 C 的影响（5 参数, 患病率 20%）:\n")
for (c in c(0.65, 0.75, 0.85)) {
  rr <- calc_pm("b", params = 5, prev = 0.20, cstat = c)
  cat(sprintf("  C=%.2f → 样本量 %-6d 事件 %.1f\n", c, rr$sample_size, rr$events))
}
cat("  ← 反直觉但重要：预期性能越差，需要样本量越大\n")

# ---- 敏感性：患病率 -----------------------------------------------
cat("\n患病率的影响（5 参数, C=0.75）:\n")
for (pv in c(0.05, 0.20, 0.50)) {
  rr <- calc_pm("b", params = 5, prev = pv, cstat = 0.75)
  cat(sprintf("  患病率 %-4.0f%% → 样本量 %-6d 事件 %.1f\n", pv * 100, rr$sample_size, rr$events))
}

# ---- 生存结局示例 -------------------------------------------------
# rate = 单位时间事件率（这里按月），timepoint = 关键时点，meanfup = 平均随访
cat("\n=== 生存结局（Cox 模型）===\n")
for (rt in c(0.01, 0.02)) {
  rs <- calc_pm("s", params = 5, rate = rt, timepoint = 24, meanfup = 36, r2 = 0.2)
  cat(sprintf("  月事件率 %.2f（24 月累计 %.0f%%）→ 样本量 %d，累计事件 %.0f\n",
              rt, 100 * (1 - exp(-rt * 24)), rs$sample_size, rs$events))
}
cat("  注：样本量由 R² 准则主导，与事件率关系不大；事件率影响的是累计事件数\n")

# ============================================================
# 二、两组比较（经典功效计算）
# ============================================================
cat("\n=== 2. 两组比较（pwr）===\n")
if (requireNamespace("pwr", quietly = TRUE)) {
  library(pwr)
  # 均数差：预期差 5，SD 10，双侧 α=.05，power=.8
  a <- pwr.t.test(d = 5 / 10, sig.level = .05, power = .8, type = "two.sample")
  cat(sprintf("  均数差: 每组 n = %.0f\n", ceiling(a$n)))

  # 率差：30% vs 50%
  b <- pwr.2p.test(h = ES.h(.50, .30), sig.level = .05, power = .8)
  cat(sprintf("  率差 30%% vs 50%%: 每组 n = %.0f\n", ceiling(b$n)))
} else {
  cat("  （未安装 pwr，跳过）\n")
}

# ============================================================
# 三、诊断准确性研究（估计 Se/Sp 的精度）
# ============================================================
cat("\n=== 3. 诊断准确性样本量 ===\n")
# 目标：Se 的 95%CI 宽度可控
# 期望 Se=0.90，希望 CI 半宽 ≤ 0.05 → 需要约 139 个"有病"者
# 若患病率 20%，则总样本 ≈ 139 / 0.20
for (se in c(0.85, 0.90, 0.95)) {
  n_dis <- ceiling((1.96^2 * se * (1 - se)) / 0.05^2)
  cat(sprintf("  期望 Se=%.2f, CI 半宽 5%%: 需 %d 例有病者 (患病率20%% → 总样本约 %d)\n",
              se, n_dis, ceiling(n_dis / 0.20)))
}
cat("  注：需同时检查 Sp 的精度的要求，取两者较大值\n")

message("样本量计算完成")
