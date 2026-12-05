# 日期：____ | 主题：因果推断 | 目标：DAG 定调整集 → PS 估计 → 平衡诊断
# 数据：survival::pbc（用 trt 作为"处理"，演示观察性数据的因果分析流程）
# 说明：这里把随机化的 trt 当作"处理"来演示方法；真实观察性数据中处理不是随机的

library(tidyverse)
library(dagitty)

dat <- survival::pbc |> as_tibble() |>
  mutate(
    event = as.integer(status == 2),
    treat = as.integer(trt == 1),          # 1 = D-penicillamine, 0 = placebo
    sex   = factor(sex)
  ) |>
  tidyr::drop_na(treat, event, age, bili, albumin, sex)

# ---- 1. 画 DAG，让图决定调整集 ----------------------------------
# 假设：age/sex 同时影响处理与结局（混杂）；
#       bili/albumin 是基线严重度（混杂）；
#       "是否住院" 视为碰撞点（此处仅示意，pbc 无住院变量）
g <- dagitty("dag {
  age   -> treat;  age   -> event
  sex   -> treat;  sex   -> event
  bili  -> treat;  bili  -> event
  album -> treat;  album -> event
  treat -> event
}")

cat("== 最小充分调整集 ==\n")
print(adjustmentSets(g, exposure = "treat", outcome = "event"))

# 检验某个集合是否合法：只调 age/sex 会漏掉 bili/albumin 的混杂 → FALSE
cat("\n{age,sex} 是否足够:",
    isAdjustmentSet(g, c("age", "sex"), "treat", "event"), "（应 FALSE，漏了 bili/album）\n")
cat("{age,sex,bili,album} 是否足够:",
    isAdjustmentSet(g, c("age", "sex", "bili", "album"), "treat", "event"), "（应 TRUE）\n")

# ---- 2. 估计倾向性评分 ------------------------------------------
ps_fit <- glm(treat ~ age + sex + bili + albumin,
              data = dat, family = binomial)
dat$ps <- fitted(ps_fit)
summary(dat$ps)

# ---- 3. 两种加权：IPTW（ATE）与重叠加权（ATO）-------------------
dat <- dat |> mutate(
  w_ate = ifelse(treat == 1, 1 / ps, 1 / (1 - ps)),
  w_ato = ifelse(treat == 1, 1 - ps, ps)
)

cat("\nIPTW 权重范围:", round(range(dat$w_ate), 2), "\n")
cat("重叠权重范围:", round(range(dat$w_ato), 2), " ← 天然有界\n")

# ---- 4. 平衡诊断：SMD（标准化均数差）----------------------------
smd_cont <- function(x, g, w = rep(1, length(x))) {
  # 加权 SMD：处理组 vs 对照组
  m1 <- weighted.mean(x[g == 1], w[g == 1], na.rm = TRUE)
  m0 <- weighted.mean(x[g == 0], w[g == 0], na.rm = TRUE)
  v1 <- sum(w[g == 1] * (x[g == 1] - m1)^2, na.rm = TRUE) / sum(w[g == 1])
  v0 <- sum(w[g == 0] * (x[g == 0] - m0)^2, na.rm = TRUE) / sum(w[g == 0])
  (m1 - m0) / sqrt((v1 + v0) / 2)
}

balance <- tibble(
  var = c("age", "bili", "albumin"),
  SMD_raw = sapply(c("age", "bili", "albumin"),
                   function(v) smd_cont(dat[[v]], dat$treat)),
  SMD_ate = sapply(c("age", "bili", "albumin"),
                   function(v) smd_cont(dat[[v]], dat$treat, dat$w_ate)),
  SMD_ato = sapply(c("age", "bili", "albumin"),
                   function(v) smd_cont(dat[[v]], dat$treat, dat$w_ato))
)
print(balance |> mutate(across(starts_with("SMD"), ~ round(.x, 3))))

cat("\n判据：|SMD| < 0.1 理想，< 0.25 可接受\n")

# ---- 5. 加权结局模型 --------------------------------------------
# ATE：IPTW + 稳健标准误（这里用 quasibinomial 近似）
fit_ate <- glm(event ~ treat, data = dat, family = quasibinomial(),
               weights = w_ate)
cat("\n[ATE / IPTW] 处理组 OR:",
    round(exp(coef(fit_ate)["treat"]), 3), "\n")
print(exp(cbind(OR = coef(fit_ate), confint(fit_ate))))

# ATO：重叠权重
fit_ato <- glm(event ~ treat, data = dat, family = quasibinomial(),
               weights = w_ato)
cat("\n[ATO / 重叠加权] 处理组 OR:",
    round(exp(coef(fit_ato)["treat"]), 3), "\n")

# ---- 6. 权重分布的稳定性 ----------------------------------------
w_summary <- tibble(
  方法 = c("IPTW (ATE)", "重叠加权 (ATO)"),
  最大权重 = c(max(dat$w_ate), max(dat$w_ato)),
  权重的99分位 = c(quantile(dat$w_ate, .99), quantile(dat$w_ato, .99)),
  有效样本量 = c(
    sum(dat$w_ate)^2 / sum(dat$w_ate^2),
    sum(dat$w_ato)^2 / sum(dat$w_ato^2)
  )
)
print(w_summary |> mutate(across(where(is.numeric), ~ round(.x, 2))))

cat("\n注：有效样本量远小于实际例数，说明权重不稳（IPTW 常见问题）。\n")
cat("    重叠加权的权重天然 ≤1，通常更稳。\n")
