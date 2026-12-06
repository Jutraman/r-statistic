# 日期：____ | 主题：临床试验与非劣效 + 亚组分析 | 目标：界值、样本量、交互检验、森林图
# 依赖：TrialSize, survival, broom, ggplot2

library(survival); library(broom); library(ggplot2)

# ============================================================
# 一、非劣效试验的样本量
# ============================================================
cat("=== 1. 非劣效样本量 ===\n")

if (requireNamespace("TrialSize", quietly = TRUE)) {
  library(TrialSize)
  # 对照有效率 85%，试验药预期 85%（真等效），界值 -10%，单侧 α=0.025，power=0.8
  n_nis <- TwoSampleProportion.NIS(alpha = 0.025, beta = 0.20,
                                   p1 = 0.85, p2 = 0.85, k = 1,
                                   delta = 0, margin = -0.10)
  cat(sprintf("  每组 n = %.0f（TrialSize）\n", n_nis))

  # 手算校验
  za <- qnorm(1 - 0.025); zb <- qnorm(1 - 0.20)
  n_manual <- (za + zb)^2 * (0.85 * 0.15 * 2) / (0.10)^2
  cat(sprintf("  每组 n = %.0f（手算校验）\n", n_manual))

  cat("\n  界值越严格，样本量越大（δ 减半 → n 约翻 4 倍）:\n")
  for (d in c(0.15, 0.10, 0.075, 0.05)) {
    nn <- TwoSampleProportion.NIS(alpha = 0.025, beta = 0.20,
                                  p1 = 0.85, p2 = 0.85, k = 1,
                                  delta = 0, margin = -d)
    cat(sprintf("    δ=%.3f → 每组 n = %.0f\n", d, nn))
  }
} else cat("  （未安装 TrialSize，跳过）\n")

cat("\n  ⚠️ 非劣效的 H0 是『有劣效』(差值 <= -δ)，与优效试验相反\n")
cat("  ⚠️ 优效试验 p>0.05 不能推出非劣效\n\n")

# ============================================================
# 二、亚组分析：交互检验才是正解
# ============================================================
cat("=== 2. 亚组分析 ===\n")

d <- survival::pbc |> subset(select = c(status, time, age, sex, trt)) |> na.omit()
d$event  <- as.integer(d$status == 2)
d$male   <- as.integer(d$sex == "m")
d$agegrp <- cut(d$age, c(-Inf, 50, Inf), labels = c("<50", "≥50"))

# ---- 错误做法：分别检验再比较 p 值 ----
cat("\n【错误做法】分别检验各亚组，比较 p 值:\n")
for (g in levels(d$agegrp)) {
  s <- subset(d, agegrp == g)
  f <- coxph(Surv(time, event) ~ trt, data = s)
  cat(sprintf("  年龄%-4s: p = %.3f\n", g, summary(f)$coefficients[1, 5]))
}
cat("  → 一个显著一个不显著，但这不构成『效应不同』的证据\n")

# ---- 正确做法：交互项 ----
cat("\n【正确做法】交互项检验:\n")
fit_int <- coxph(Surv(time, event) ~ trt * agegrp + trt * male, data = d)
b <- tidy(fit_int)
int_terms <- b[grepl(":", b$term), ]
print(int_terms[, c("term", "estimate", "p.value")])

# 整体交互检验（似然比，多水平必用）
fit_main <- coxph(Surv(time, event) ~ trt + agegrp + male, data = d)
cat("\n整体交互（似然比检验）:\n")
print(anova(fit_main, fit_int))

cat("\n→ 交互 p 不显著 = 没有证据说明效应被该因素修饰\n")
cat("→ 即使各亚组 HR 看起来不同（如下），也不能声称亚组效应\n")

# ---- 分层估计（描述用，必须报 CI）----
cat("\n各亚组 HR（描述性）:\n")
res <- do.call(rbind, lapply(levels(d$agegrp), function(g) {
  s <- subset(d, agegrp == g)
  f <- coxph(Surv(time, event) ~ trt, data = s)
  ci <- exp(confint(f))[1, ]
  data.frame(subgroup = paste0("年龄", g), n = nrow(s),
             hr = exp(coef(f))[1], lo = ci[1], hi = ci[2])
}))
print(res)

# ---- 森林图（对数刻度 + 交互 p）----
p <- ggplot(res, aes(x = hr, y = reorder(subgroup, hr))) +
  geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50") +
  geom_pointrange(aes(xmin = lo, xmax = hi)) +
  geom_text(aes(label = paste0("n=", n)), vjust = -0.8, size = 3) +
  scale_x_log10() + theme_bw() +
  labs(x = "HR (95% CI)", y = NULL,
       title = "亚组分析（探索性）",
       subtitle = sprintf("年龄交互 p = %.2f；性别交互 p = %.2f",
                          int_terms$p.value[1], int_terms$p.value[2]),
       caption = "交互 p 值来自 Cox 模型的交互项；各亚组点估计仅供描述")
dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
ggsave("output/figures/forest_subgroup.png", p, width = 7, height = 3.5, dpi = 300)

cat("\n=== 三条纪律 ===\n")
cat("  ① 比较亚组用交互检验，不比较 p 值\n")
cat("  ② 亚组必须预设，事后发现的只能标『探索性』\n")
cat("  ③ 报全部亚组（含阴性），森林图用对数刻度并标交互 p\n")

message("临床试验与亚组分析完成")
