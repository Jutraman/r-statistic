# 日期：____ | 主题：回归分析 | 目标：OR 表 + 模型诊断
# 结局：pbc 队列中"死亡 vs 存活"（二分类）；演示 logistic 主分析

library(tidyverse)
library(gtsummary)
library(flextable)

dat <- readRDS("data/derived/clean.rds")

# ---- 1. 显式完整病例（关键：glm 会删含 NA 的行，直接 fitted() 会长度不匹配）----
dat_m <- dat |>
  tidyr::drop_na(event, age, sex, bili, albumin, stage)

cat("完整病例:", nrow(dat_m), "/", nrow(dat), "\n")

# 建模（预先指定变量，不做 stepwise）
# 变量选择依据：临床已知影响预后的因素（年龄、胆红素、白蛋白、分期）
fit <- glm(event ~ age + sex + bili + albumin + stage,
           data = dat_m, family = binomial)

summary(fit)

# ---- 2. OR 与 95% CI --------------------------------------------
or_tab <- broom::tidy(fit, exponentiate = TRUE, conf.int = TRUE) |>
  mutate(across(c(estimate, conf.low, conf.high), ~ round(.x, 2)))
print(or_tab)

# ---- 3. 共线性 --------------------------------------------------
car::vif(fit)

# ---- 4. 区分度 --------------------------------------------------
roc_obj <- pROC::roc(dat_m$event, fitted(fit), quiet = TRUE)
pROC::auc(roc_obj)
pROC::ci.auc(roc_obj)

# ---- 5. 校准（Hosmer-Lemeshow）----------------------------------
hl <- ResourceSelection::hoslem.test(dat_m$event, fitted(fit), g = 10)
print(hl)

# ---- 6. 出版级回归表 --------------------------------------------
tbl <- tbl_regression(fit, exponentiate = TRUE,
                      label = list(age ~ "年龄", sex ~ "性别",
                                   bili ~ "胆红素", albumin ~ "白蛋白", stage ~ "分期")) |>
  add_global_p() |>
  bold_p(t = 0.05)

tbl

tbl |>
  as_flex_table() |>
  save_as_docx(path = "output/tables/regression_logistic.docx")

# ---- 7. 连续变量的量纲可读性 ------------------------------------
# OR 按"每 10 单位"报告，更贴近临床阅读
fit10 <- glm(event ~ age + sex + I(bili / 10) + albumin + stage,
             data = dat_m, family = binomial)
broom::tidy(fit10, exponentiate = TRUE, conf.int = TRUE) |>
  filter(term == "I(bili/10)") |>
  mutate(across(c(estimate, conf.low, conf.high), ~ round(.x, 2)))

message("已导出：output/tables/regression_logistic.docx")
