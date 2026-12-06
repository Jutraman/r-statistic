# 日期：____ | 主题：复杂设计与整群随机 | 目标：设计效应、有效样本量、svyglm
# 数据：survey::apiclus1（183 所学校，按学区整群 + 分层）

library(survey)

data(api, package = "survey")

# ---- 1. 定义复杂设计 ----------------------------------------------
des <- svydesign(
  id      = ~dnum,      # 聚类：学区
  strata  = ~stype,     # 分层：学校类型
  weights = ~pw,        # 抽样权重
  fpc     = ~fpc,       # 有限总体校正
  data    = apiclus1,
  nest    = TRUE        # ⚠️ 聚类嵌套于层内时必须 TRUE，否则报错
)

cat("观测数:", nrow(apiclus1), "\n")
cat("聚类数:", length(unique(apiclus1$dnum)), "\n")
cat("层数:  ", length(unique(apiclus1$stype)), "\n\n")

# ---- 2. 设计效应：这个样本"实际有多大" ----------------------------
m   <- svymean(~api00, des)
se_c <- as.numeric(SE(m))
se_s <- sd(apiclus1$api00) / sqrt(nrow(apiclus1))   # 朴素 SE
deff <- (se_c / se_s)^2
ess  <- nrow(apiclus1) / deff

cat("=== 设计效应 ===\n")
cat(sprintf("复杂设计 SE : %.2f\n", se_c))
cat(sprintf("朴素 SE     : %.2f  （忽略设计会低估 %.1f 倍）\n", se_s, se_c / se_s))
cat(sprintf("DEFF        : %.2f\n", deff))
cat(sprintf("有效样本量  : %.0f / %d\n", ess, nrow(apiclus1)))
cat("→ 结论：忽略设计会过度自信\n\n")

# ---- 3. 描述统计 --------------------------------------------------
cat("=== 描述 ===\n")
print(svymean(~api00, des))
print(svytotal(~enroll, des))
print(svyquantile(~api00, des, quantiles = c(.25, .5, .75)))
cat("\n比例 + 95%CI:\n")
print(svyciprop(~I(api00 > 700), des))
cat("\n按学校类型分组:\n")
print(svyby(~api00, ~stype, des, svymean))

# ---- 4. 回归：svyglm（拟二项分布）---------------------------------
cat("\n=== svyglm 回归 ===\n")
# 连续结局用默认 gaussian()；二分类结局才用 quasibinomial()
fit_g <- svyglm(api00 ~ ell + meals + stype, design = des)
print(summary(fit_g)$coefficients)

cat("\n整体检验某变量（不能直接用 anova）:\n")
print(regTermTest(fit_g, ~stype))

# ---- 5. 整群随机的样本量放大（设计阶段用）-------------------------
cat("\n=== 整群随机的 DEFF 与样本量放大 ===\n")
cat(sprintf("%-8s %-8s %-10s %-14s\n", "每群人数", "ICC", "DEFF", "若SRS需400例"))
for (m_size in c(10, 30, 50, 100)) {
  for (icc in c(0.01, 0.05, 0.1)) {
    d <- 1 + (m_size - 1) * icc
    cat(sprintf("%-8d %-8.2f %-10.2f %-14.0f\n", m_size, icc, d, 400 * d))
  }
}
cat("公式: DEFF = 1 + (m-1) × ICC；总样本 = 个体随机的 n × DEFF\n")

# ---- 6. 替代方案：聚类稳健标准误 ----------------------------------
cat("\n=== 聚类稳健 SE（聚类数 >= 30 时可用）===\n")
if (requireNamespace("sandwich", quietly = TRUE) && requireNamespace("lmtest", quietly = TRUE)) {
  fit_naive <- glm(I(api00 > 700) ~ ell + meals, data = apiclus1, family = quasibinomial())
  cat("朴素 SE:\n"); print(summary(fit_naive)$coefficients[, 1:2])
  cat("聚类稳健 SE:\n")
  print(lmtest::coeftest(fit_naive, vcov = sandwich::vcovCL(fit_naive, cluster = ~ dnum))[, 1:2])
  cat("→ 聚类稳健 SE 通常更大；聚类 <20 时仍建议用混合模型\n")
} else cat("  （未安装 sandwich/lmtest，跳过）\n")

message("复杂设计分析完成")
