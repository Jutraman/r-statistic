# 日期：____ | 主题：分类变量编码 | 目标：看清"换编码 = 换系数含义"
# 数据：survival::pbc 的 stage（I–IV 有序分期）

library(tidyverse)

dat <- survival::pbc |>
  as_tibble() |>
  mutate(
    stage_raw = stage,
    stage_f   = factor(stage, levels = 1:4, labels = c("I","II","III","IV")),
    event     = as.integer(status == 2)
  ) |>
  tidyr::drop_na(stage_f, bili, event)

cat("各分期例数：\n"); print(table(dat$stage_f))

# ---- 1. 哑变量编码（默认）：系数 = 各期 vs I 期 ------------------
contrasts(dat$stage_f) <- contr.treatment(4, base = 1)
print(contrasts(dat$stage_f))

fit_dummy <- glm(event ~ stage_f, data = dat, family = binomial)
cat("\n[dummy] OR（vs I 期）：\n")
print(round(exp(coef(fit_dummy)), 3))

# ---- 2. 偏差编码：系数 = 各期 vs 总平均 --------------------------
contrasts(dat$stage_f) <- contr.sum(4)
print(contrasts(dat$stage_f))

fit_dev <- glm(event ~ stage_f, data = dat, family = binomial)
cat("\n[deviation] exp(coef)（vs 总平均）：\n")
print(round(exp(coef(fit_dev)), 3))

# ---- 3. 有序因子（默认正交多项式）：系数 = 趋势分量 --------------
dat$stage_ord <- factor(dat$stage_raw, levels = 1:4,
                        labels = c("I","II","III","IV"), ordered = TRUE)
cat("\n有序因子的默认对比矩阵（正交多项式）：\n")
print(contrasts(dat$stage_ord))

fit_poly <- glm(event ~ stage_ord, data = dat, family = binomial)
cat("\n[poly] 系数含义 = 线性(.L)/二次(.Q)/三次(.C) 趋势，不是各期 OR：\n")
print(round(summary(fit_poly)$coefficients, 4))

# ---- 4. 想要线性趋势，用等级当连续变量最直观 ---------------------
fit_trend <- glm(event ~ stage_raw, data = dat, family = binomial)
cat("\n[trend] 分期每升一级的 OR：",
    round(exp(coef(fit_trend))["stage_raw"], 3), "\n")

# ---- 5. 临床常用的写法：无序因子 + 指定参照 ----------------------
dat$stage_f2 <- factor(dat$stage_raw, levels = 1:4, labels = c("I","II","III","IV"))
dat$stage_f2 <- relevel(dat$stage_f2, ref = "II")   # 以 II 期为参照
fit_ref2 <- glm(event ~ stage_f2, data = dat, family = binomial)
cat("\n[ref=II] OR（vs II 期）：\n")
print(round(exp(coef(fit_ref2)), 3))

# ---- 6. 小结：同一份数据，四种系数 -------------------------------
cat("\n结论：数据没变，编码变了，系数含义全变。论文里必须写清参照组。\n")
