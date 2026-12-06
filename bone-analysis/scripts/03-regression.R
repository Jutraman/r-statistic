# 日期：20261206 | 主题：多因素回归 + 亚组分析 | 依 skill: references/05, 12, 22
# 目标：骨质疏松危险因素的 OR（未加权 vs 加权）

library(tidyverse)
library(gtsummary)
library(flextable)
library(survey)
library(broom)

dat <- readRDS("data/derived/analysis.rds") |>
  mutate(
    sex = factor(sex, levels = c("女", "男")),   # 女性为参照（患病率高）
    osteo_f = factor(osteo, levels = c(0, 1), labels = c("否", "是"))
  )

# ---- 1. 完整病例（显式，避免 glm 删 NA 导致长度不匹配）------------
dat_m <- dat |> drop_na(osteo, age, sex, race, bmi)
cat(sprintf("完整病例 %d / %d\n", nrow(dat_m), nrow(dat)))

# ---- 2. EPV 检查（依 references/07：分母是"参数"不是"变量"）------
n_event <- sum(dat_m$osteo)
# 参数个数：age=1, sex=1, race=5(6类), bmi=1 → 8
n_param <- 1 + 1 + (nlevels(dat_m$race) - 1) + 1
cat(sprintf("事件数 %d，候选参数 %d，EPP = %.1f（>=10 合格）\n",
            n_event, n_param, n_event / n_param))

# ---- 3. 未加权 logistic -------------------------------------------
fit_u <- glm(osteo ~ age + sex + race + bmi, data = dat_m, family = binomial)

cat("\n=== 未加权 logistic：OR (95% CI) ===\n")
tu <- tidy(fit_u, exponentiate = TRUE, conf.int = TRUE) |>
  filter(term != "(Intercept)") |>
  mutate(across(c(estimate, conf.low, conf.high), ~ round(.x, 2))) |>
  select(term, OR = estimate, lo = conf.low, hi = conf.high, p.value)
print(tu)

# ---- 4. 加权 logistic（NHANES 复杂设计；依 references/16）---------
des <- svydesign(id = ~psu, strata = ~strata, weights = ~w_mec,
                 data = dat_m, nest = TRUE)
fit_w <- svyglm(osteo ~ age + sex + race + bmi, design = des, family = quasibinomial())

cat("\n=== 加权 logistic（svyglm）：OR (95% CI) ===\n")
tw <- tidy(fit_w, exponentiate = TRUE, conf.int = TRUE) |>
  filter(term != "(Intercept)") |>
  mutate(across(c(estimate, conf.low, conf.high), ~ round(.x, 2))) |>
  select(term, OR = estimate, lo = conf.low, hi = conf.high, p.value)
print(tw)

# ---- 5. 两种模型 OR 对照（评估设计效应的影响）--------------------
cmp <- tu |> select(term, OR_unweighted = OR) |>
  left_join(tw |> select(term, OR_weighted = OR), by = "term") |>
  mutate(差异 = round(OR_weighted - OR_unweighted, 2))
cat("\n=== 未加权 vs 加权 OR ===\n"); print(cmp)

# ---- 6. 共线性（未加权模型）--------------------------------------
cat("\nVIF:\n"); print(round(car::vif(fit_u), 2))

# ---- 7. 回归结果表（Word）----------------------------------------
tbl_regression(fit_u, exponentiate = TRUE,
               label = list(age ~ "年龄（每岁）", sex ~ "性别",
                            race ~ "种族", bmi ~ "BMI（每 kg/m²）")) |>
  add_global_p() |>
  bold_p(t = 0.05) |>
  as_flex_table() |>
  flextable::save_as_docx(path = "output/tables/regression_logistic.docx")

# ============================================================
# 8. 亚组分析（依 references/22：交互检验才是正解）
# ============================================================
cat("\n=== 亚组分析 ===\n")

# 考察 BMI 与年龄的效应是否被性别修饰
fit_int <- glm(osteo ~ age * sex + bmi * sex + race, data = dat_m, family = binomial)

cat("\n交互项检验（Wald）:\n")
ti <- tidy(fit_int) |> filter(grepl(":", term)) |>
  mutate(across(c(estimate, p.value), ~ signif(.x, 3)))
print(ti)

# 整体交互检验（似然比）
fit_main <- glm(osteo ~ age + sex + bmi + race, data = dat_m, family = binomial)
cat("\n整体交互（似然比检验）:\n")
print(anova(fit_main, fit_int, test = "Chisq"))

# 分层估计（描述性，必须报 CI）
cat("\n按性别分层的 BMI 效应:\n")
res <- map_dfr(c("女", "男"), function(g) {
  s <- filter(dat_m, sex == g)
  f <- glm(osteo ~ age + bmi + race, data = s, family = binomial)
  ci <- exp(confint(f))["bmi", ]
  tibble(subgroup = g, n = nrow(s), event = sum(s$osteo),
         OR = exp(coef(f)["bmi"]), lo = ci[1], hi = ci[2])
})
print(res |> mutate(across(c(OR, lo, hi), ~ round(.x, 3))))

# 森林图
p <- ggplot(res, aes(x = OR, y = subgroup)) +
  geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50") +
  geom_pointrange(aes(xmin = lo, xmax = hi)) +
  scale_x_log10() + theme_bw() +
  labs(x = "BMI 每增加 1 kg/m² 的 OR (95% CI)", y = NULL,
       title = "按性别分层的 BMI 效应（探索性）",
       subtitle = sprintf("交互 p = %.3f（整体交互 LRT 见日志）",
                          ti$p.value[grepl("bmi:sex|sex:bmi", ti$term)][1]),
       caption = "OR < 1 表示 BMI 越高骨质疏松风险越低")
ggsave("output/figures/forest_subgroup_sex.png", p, width = 6.5, height = 3, dpi = 300)

message("回归与亚组分析完成")
