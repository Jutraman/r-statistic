# 日期：20261206 | 主题：基线表 + 复杂设计 | 依 skill: references/03, 16
# 目标：Table 1（按骨质疏松分组）+ 设计效应评估

library(tidyverse)
library(gtsummary)
library(flextable)
library(survey)

dat <- readRDS("data/derived/analysis.rds") |>
  mutate(osteo_f = factor(osteo, levels = c(0, 1), labels = c("无骨质疏松", "骨质疏松")))

# ============================================================
# 一、未加权 Table 1（gtsummary）
# ============================================================
fmt_p <- function(p) ifelse(is.na(p), NA, ifelse(p < 0.001, "<0.001", sprintf("%.3f", p)))

vars <- c("age", "sex", "race", "bmi", "bmi_cat", "pir_low", "bmd_fn")

tbl <- dat |>
  select(all_of(vars), osteo_f) |>
  tbl_summary(
    by = osteo_f,
    statistic = list(all_continuous() ~ "{median} ({p25}, {p75})",
                     all_categorical() ~ "{n} ({p}%)"),
    digits = all_continuous() ~ 2,
    missing_text = "缺失"
  ) |>
  add_p(test = list(all_continuous() ~ "wilcox.test",
                    all_categorical() ~ "chisq.test"),
        pvalue_fun = fmt_p) |>
  add_overall() |>
  bold_labels()

print(tbl)
tbl |> as_flex_table() |>
  flextable::save_as_docx(path = "output/tables/table1_unweighted.docx")

# ============================================================
# 二、复杂抽样设计（NHANES 权重；依 references/16）
# ============================================================
cat("\n=== 复杂抽样设计评估 ===\n")

des <- svydesign(id = ~psu, strata = ~strata, weights = ~w_mec,
                 data = dat, nest = TRUE)

# 加权骨质疏松患病率
prev_w <- svyciprop(~I(osteo == 1), des)
prev_u <- mean(dat$osteo)
cat(sprintf("未加权患病率: %.1f%%\n", prev_u * 100))
cat(sprintf("加权患病率  : %.1f%% (95%%CI %.1f–%.1f%%)\n",
            as.numeric(prev_w) * 100,
            attr(prev_w, "ci")[1] * 100, attr(prev_w, "ci")[2] * 100))

# 设计效应
se_c <- as.numeric(SE(prev_w))
se_s <- sqrt(prev_u * (1 - prev_u) / nrow(dat))
deff  <- (se_c / se_s)^2
cat(sprintf("SE: 复杂 %.4f vs 朴素 %.4f（朴素低估 %.1f 倍）\n", se_c, se_s, se_c / se_s))
cat(sprintf("DEFF = %.2f  →  有效样本量 = %.0f / %d\n", deff, nrow(dat) / deff, nrow(dat)))

# 加权 vs 未加权的均数（示范差距）
cat("\n加权 vs 未加权（股骨颈 BMD）:\n")
cat(sprintf("  未加权均值 %.4f\n", mean(dat$bmd_fn, na.rm = TRUE)))
print(svymean(~bmd_fn, des))

# 加权 Table 1（关键变量）
cat("\n加权基线（按骨质疏松）:\n")
wf <- svyglm(osteo ~ age + sex + race + bmi, design = des, family = quasibinomial())
print(summary(wf)$coefficients)

# ============================================================
# 三、年龄标化患病率（依 references/04 标准化率）
# ============================================================
# ⚠️ 用本队列自己的年龄结构作标准 = 标化前后不变，没有意义
# 改用 2005-2006 周期 40+ 人口结构作标准，才能体现年龄结构的影响
cat("\n=== 年龄标化患病率 ===\n")

demo_d <- readRDS("data/raw/DEMO_D.rds")
std_structure <- demo_d |>
  mutate(age_grp = cut(RIDAGEYR, c(40, 55, 65, Inf), right = FALSE,
                       labels = c("40-54", "55-64", "≥65"))) |>
  filter(!is.na(age_grp)) |>
  count(age_grp) |>
  mutate(w = n / sum(n))

crude_by_age <- dat |>
  group_by(age_grp) |>
  summarise(p = mean(osteo), .groups = "drop")

std_rate <- sum(crude_by_age$p *
                std_structure$w[match(crude_by_age$age_grp, std_structure$age_grp)])

print(crude_by_age)
print(std_structure)
cat(sprintf("\n粗率 %.2f%%  ->  年龄标化率 %.2f%%\n",
            mean(dat$osteo) * 100, std_rate * 100))

# ============================================================
# 四、图：BMD 分布与 WHO 分类
# ============================================================
p1 <- ggplot(dat, aes(x = bmd_fn, fill = who_cat)) +
  geom_histogram(bins = 40, colour = "white", alpha = .85) +
  geom_vline(xintercept = c(0.8631 - 2.5 * 0.1058, 0.8631 - 1.0 * 0.1058),
             linetype = "dashed", colour = "grey30") +
  scale_fill_brewer(palette = "Set2") +
  theme_bw() +
  labs(x = "股骨颈骨密度 (g/cm²)", y = "例数", fill = "WHO 分类",
       title = "股骨颈 BMD 分布与骨质疏松界值",
       caption = "虚线：T = −2.5 与 T = −1.0（参考人群：2005-06 年轻白人女性）")
ggsave("output/figures/bmd_distribution.png", p1, width = 7, height = 4.5, dpi = 300)

p2 <- dat |>
  group_by(age_grp, sex) |>
  summarise(prev = mean(osteo), n = n(), .groups = "drop") |>
  ggplot(aes(age_grp, prev, fill = sex)) +
  geom_col(position = "dodge") +
  geom_text(aes(label = sprintf("%.1f%%", prev * 100)),
            position = position_dodge(.9), vjust = -0.4, size = 3) +
  scale_y_continuous(labels = scales::percent, limits = c(0, .35)) +
  theme_bw() +
  labs(x = "年龄组", y = "骨质疏松患病率", fill = NULL,
       title = "骨质疏松患病率的年龄与性别分布")
ggsave("output/figures/prevalence_by_age_sex.png", p2, width = 6.5, height = 4, dpi = 300)

message("Table 1 与设计分析完成")
