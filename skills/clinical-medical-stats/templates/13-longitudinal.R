# 日期：____ | 主题：纵向/重复测量 | 目标：GEE 与混合模型对比
# 数据：geepack::ohio（537 名儿童 × 4 时点）

library(geepack)
library(lme4)

data(ohio, package = "geepack")
ohio$obese <- as.integer(ohio$resp)

cat("数据结构:", nrow(ohio), "行 /", length(unique(ohio$id)), "个个体 /",
    length(unique(ohio$age)), "个时点\n\n")

# ---- 1. 先看 ICC：个体差异有多大 --------------------------------
# 空模型估组内相关（ICC）；ICC 高说明不能忽略聚类
m0 <- glmer(obese ~ 1 + (1 | id), data = ohio, family = binomial)
icc <- performance::icc(m0)$ICC_adjusted
cat(sprintf("ICC（组内相关系数）= %.3f\n", icc))
cat(if (icc > 0.1) "  → 个体差异明显，忽略聚类会严重低估 SE\n" else "  → 个体差异较小，但仍应说明聚类结构\n")
cat("\n")

# ---- 2. GEE：总体平均效应 --------------------------------------
cat("=== GEE（总体平均效应）===\n")
gee <- geeglm(obese ~ age + smoke, id = id, data = ohio,
              family = binomial, corstr = "exchangeable")
print(summary(gee)$coefficients)

cat("\nOR:\n")
for (k in c("age", "smoke")) {
  cat(sprintf("  %-6s OR = %.3f (%.3f-%.3f)\n", k,
      exp(coef(gee)[k]),
      exp(coef(gee)[k] - 1.96 * summary(gee)$coefficients[k, "Std.err"]),
      exp(coef(gee)[k] + 1.96 * summary(gee)$coefficients[k, "Std.err"])))
}

# ---- 3. GLMM：个体条件效应 --------------------------------------
cat("\n=== GLMM（个体条件效应）===\n")
glmm <- glmer(obese ~ age + smoke + (1 | id), data = ohio, family = binomial)
print(summary(glmm)$coefficients)

cat("\nOR:\n")
ci <- exp(confint(glmm, method = "Wald", parm = c("age", "smoke")))
for (k in c("age", "smoke")) {
  cat(sprintf("  %-6s OR = %.3f (%.3f-%.3f)\n", k, exp(fixef(glmm)[k]), ci[k, 1], ci[k, 2]))
}

cat(sprintf("\n随机效应 SD = %.3f\n", as.numeric(VarCorr(glmm)$id[1])))

# ---- 4. 关键对比：两种效应不同，且 GLMM 更远离 1 ------------------
cat("\n=== 对比 ===\n")
cat(sprintf("%-8s %16s %16s\n", "变量", "GEE 总体平均", "GLMM 个体条件"))
for (k in c("age", "smoke")) {
  cat(sprintf("%-8s OR=%-13.3f OR=%-13.3f\n", k, exp(coef(gee)[k]), exp(fixef(glmm)[k])))
}
cat("\n推理：logit 非线性 → 人群中平均后效应被压向 1，故 GEE < GLMM（对 OR>1）\n")

# ---- 5. 工作相关结构的选择 -------------------------------------
cat("\n=== 工作相关结构比较（QIC 越小越好）===\n")
for (cs in c("independence", "exchangeable", "ar1")) {
  g <- geeglm(obese ~ age + smoke, id = id, data = ohio,
              family = binomial, corstr = cs)
  cat(sprintf("  %-14s QIC = %.1f\n", cs, unname(QIC(g)["QIC"])))
}

# ---- 6. 连续结局示例（lmer）-------------------------------------
cat("\n=== 连续结局：lmer（sleepstudy）===\n")
suppressMessages(data(sleepstudy, package = "lme4"))
m_cont <- lmer(Reaction ~ Days + (Days | Subject), data = sleepstudy)
print(summary(m_cont)$coefficients)
cat(sprintf("随机截距 SD = %.1f, 随机斜率 SD = %.1f\n",
    as.numeric(VarCorr(m_cont)$Subject[1, 1]),
    as.numeric(VarCorr(m_cont)$Subject[2, 1])))
cat("注：混合模型的 CI 建议用 bootstrap（confint(m, method='boot')），勿用默认 Wald\n")

message("纵向分析完成")
