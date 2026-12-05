# 日期：____ | 主题：Meta 分析 | 目标：合并效应 + 异质性 + 预测区间 + 森林图
# 数据：模拟 8 项研究（换成你自己提取的 TE / seTE 即可）

library(meta)

# ---- 1. 数据（每行一个研究）-------------------------------------
dat <- data.frame(
  study = paste0("Study ", 1:8),
  TE    = c(0.12, 0.35, -0.08, 0.42, 0.05, 0.28, 0.61, -0.15),  # 对数 OR
  seTE  = c(0.18, 0.22,  0.15, 0.31, 0.12, 0.25, 0.40,  0.20),
  year  = c(2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022)
)

# ---- 2. 合并（随机效应 + 预测区间 + HK 修正）---------------------
m <- metagen(
  TE, seTE,
  studlab   = study,
  data      = dat,
  sm        = "OR",            # 效应量类型
  method.tau     = "REML",     # τ² 估计（9.0 起默认）
  method.random.ci = "HK",     # Hartung-Knapp，研究少时更稳（hakn=TRUE 已废弃）
  prediction = TRUE            # 预测区间：默认 FALSE，务必显式开
)

print(m)

# ---- 3. 关键数字 -------------------------------------------------
cat("\n=== 结果摘要 ===\n")
cat(sprintf("研究数: %d\n", m$k))
cat(sprintf("合并 OR: %.3f (95%% CI %.3f-%.3f)\n",
            exp(m$TE.random), exp(m$lower.random), exp(m$upper.random)))
cat(sprintf("预测区间: %.3f-%.3f  ← 新人群的效应可能范围\n",
            exp(m$lower.predict), exp(m$upper.predict)))
cat(sprintf("I2 = %.1f%%   tau2 = %.4f   Q = %.2f (p = %.4f)\n",
            m$I2 * 100, m$tau2, m$Q, m$pval.Q))

# 异质性判读
i2 <- m$I2 * 100
cat(sprintf("异质性: %s\n",
  if (i2 < 25) "低" else if (i2 < 50) "中" else if (i2 < 75) "较高（建议报 PI 并做亚组）" else "高（慎合并）"))

# ---- 4. 敏感性分析：换 tau2 估计方法 -----------------------------
cat("\n=== 敏感性分析（τ² 估计方法）===\n")
for (mt in c("REML", "DL", "PM")) {
  mm <- metagen(TE, seTE, studlab = study, data = dat, sm = "OR", method.tau = mt)
  cat(sprintf("  %-5s: OR %.3f (%.3f-%.3f)  tau2=%.4f\n",
              mt, exp(mm$TE.random), exp(mm$lower.random),
              exp(mm$upper.random), mm$tau2))
}

# ---- 5. 森林图 ---------------------------------------------------
png("output/figures/forest_meta.png", width = 2000, height = 1400, res = 200)
forest(m,
       sortvar = TE,
       prediction = TRUE,
       label.e = "试验组", label.c = "对照组",
       xlab = "OR (95% CI)",
       print.I2 = TRUE, print.tau2 = TRUE, print.pval.Q = TRUE)
dev.off()

# ---- 6. 发表偏倚（研究数 ≥10 才有意义）---------------------------
if (m$k >= 10) {
  png("output/figures/funnel_meta.png", width = 1600, height = 1400, res = 200)
  funnel(m)
  dev.off()
  print(metabias(m, method = "egger"))
} else {
  cat("\n研究数 <10，不做漏斗图/Egger 检验（假阳性率高），在方法学中说明即可。\n")
}

# ---- 7. 亚组分析（需事先规定）------------------------------------
# dat$region <- c("Asia","Europe",...)
# m_sub <- metagen(TE, seTE, studlab = study, data = dat, sm = "OR", subgroup = region)
# forest(m_sub)

message("Meta 分析完成")
