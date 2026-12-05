# 日期：____ | 主题：生存分析 | 目标：KM 曲线 + Cox + PH 检验
# 数据：pbc（time_m 月，event 死亡=1）

library(tidyverse)
library(survival)
library(survminer)

dat <- readRDS("data/derived/clean.rds")

# ---- 1. 构建 Surv 对象 ------------------------------------------
# 起点：入组；终点：死亡；删失：末次随访/移植
surv_obj <- with(dat, Surv(time = time_m, event = event))

# ---- 2. Kaplan-Meier --------------------------------------------
km <- survfit(Surv(time_m, event) ~ stage, data = dat)
summary(km)$table          # 各组中位生存时间

logrank <- survdiff(Surv(time_m, event) ~ stage, data = dat)
logrank

# ---- 3. 出版级 KM 图 --------------------------------------------
p_km <- ggsurvplot(
  km, data = dat,
  pval = TRUE, conf.int = TRUE, risk.table = TRUE,
  risk.table.height = 0.28,
  xlab = "随访时间（月）", ylab = "生存概率",
  legend.title = "病理分期", palette = "jco",
  ggtheme = theme_bw()
)
print(p_km)

# 存图（ggsurvplot 需用 ggsave 的 plot 参数）
ggsave("output/figures/km_by_stage.png", plot = print(p_km), width = 7, height = 6, dpi = 300)

# ---- 4. Cox 比例风险 --------------------------------------------
cox <- coxph(Surv(time_m, event) ~ age + sex + bili + albumin + stage, data = dat)
summary(cox)

# HR + 95% CI
broom::tidy(cox, exponentiate = TRUE, conf.int = TRUE) |>
  mutate(across(c(estimate, conf.low, conf.high), ~ round(.x, 2)))

# ---- 5. PH 假设检验（必做）--------------------------------------
zph <- cox.zph(cox)
print(zph)
png("output/figures/ph_assumption.png", width = 1800, height = 1200, res = 200)
plot(zph)
dev.off()

# PH 不成立时的两种处理：
# (1) 对违反 PH 的变量分层
# coxph(Surv(time_m, event) ~ age + bili + albumin + strata(sex), data = dat)
# (2) 加时依交互项
# coxph(Surv(time_m, event) ~ age + bili + tt(bili), data = dat,
#       tt = function(x, t, ...) x * log(t + 1))

# ---- 6. 中位随访时间（反向 KM 法）-------------------------------
rev <- survfit(Surv(time_m, 1 - event) ~ 1, data = dat)
cat("中位随访时间（月）：", summary(rev)$table["median"], "\n")

# ---- 7. 竞争风险提示 --------------------------------------------
# pbc 中"移植"是竞争事件。若关注真实死亡发生概率，应改用：
# cmprsk::cuminc(dat$time_m, dat$status, group = dat$stage)
# 并报 CIF 而非 1-KM

message("生存分析完成")
