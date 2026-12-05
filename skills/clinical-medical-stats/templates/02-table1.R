# 日期：____ | 主题：基线表 Table 1 | 目标：output/tables/table1.docx

library(tidyverse)
library(gtsummary)
library(flextable)

dat <- readRDS("data/derived/clean.rds")

# 自包含工具（若已 source 00-setup.R 可删）
fmt_p <- function(p, digits = 3) {
  ifelse(is.na(p), NA_character_,
         ifelse(p < 0.001, "<0.001", formatC(p, digits = digits, format = "f")))
}

# ---- 1. 变量与统计量 --------------------------------------------
# 正态用 mean(sd)，偏态用 median(IQR) —— 按你的数据实际判断
vars <- c("age", "sex", "bili", "albumin", "platelet", "stage", "edema")

tbl <- dat |>
  select(all_of(vars), event) |>
  mutate(event = factor(event, levels = c(0, 1), labels = c("存活", "死亡"))) |>
  tbl_summary(
    by = event,
    statistic = list(
      all_continuous()  ~ "{median} ({p25}, {p75})",   # 偏态默认
      all_categorical() ~ "{n} ({p}%)"
    ),
    digits = all_continuous() ~ 1,
    missing_text = "缺失"
  ) |>
  add_p(
    test = list(
      all_continuous()  ~ "wilcox.test",   # 偏态用秩和
      all_categorical() ~ "chisq.test"
    ),
    pvalue_fun = ~ fmt_p(.x)
  ) |>
  add_overall() |>
  bold_labels()

tbl

# ---- 2. 导出 Word -----------------------------------------------
tbl |>
  as_flex_table() |>
  flextable::set_table_properties(layout = "autofit") |>
  flextable::save_as_docx(path = "output/tables/table1.docx")

message("已导出：output/tables/table1.docx")

# ---- 3. 补充：正态变量改 mean(sd) 的写法 -------------------------
# 先用图形判断，不要只看 Shapiro（n 大时过度敏感）
dat |>
  select(age, bili, albumin) |>
  pivot_longer(everything()) |>
  ggplot(aes(x = value)) +
  geom_histogram(bins = 30, fill = "grey75", colour = "white") +
  facet_wrap(~ name, scales = "free") +
  theme_bw() +
  labs(x = NULL, y = "例数")

ggsave("output/figures/dist_check.png", width = 8, height = 3, dpi = 300)
