# 日期：____ | 主题：临床预测模型 | 目标：列线图 + ROC + 校准 + DCA + 内部验证
# 模型：预测死亡风险（logistic）+ 预测生存（Cox）

library(tidyverse)
library(rms)
library(pROC)

dat <- readRDS("data/derived/clean.rds") |> as.data.frame()

# rms 的 lrm/cph 不接受"有序因子 + 非数值水平"，建模前转为无序因子
dat$stage <- factor(dat$stage, ordered = FALSE)
dat <- dat |> tidyr::drop_na(event, age, sex, bili, albumin, stage)

# ---- 0. rms 要求 ------------------------------------------------
dd <- datadist(dat)
options(datadist = "dd")

# ---- 1. Logistic 预测模型 ---------------------------------------
fit <- lrm(event ~ age + sex + bili + albumin + stage,
           data = dat, x = TRUE, y = TRUE)
print(fit)

# 表观 C 统计量
cat("表观 C-index:", round(fit$stats["C"], 3), "\n")

# ---- 2. Bootstrap 内部验证（乐观度校正）-------------------------
set.seed(2026)
val <- validate(fit, B = 200)   # 新版 rms 无 dxy 参数；Dxy 行已包含在结果中
print(val)
cat("校正后 Dxy:", round(val["Dxy", "index.orig"] - val["Dxy", "optimism"], 3), "\n")
cat("校正后 C-index:", round(0.5 + (val["Dxy", "index.orig"] - val["Dxy", "optimism"]) / 2, 3), "\n")

# ---- 3. ROC -----------------------------------------------------
p_hat <- predict(fit, type = "fitted")
roc_obj <- roc(dat$event, p_hat, quiet = TRUE)
cat("AUC:", round(auc(roc_obj), 3),
    " 95% CI:", paste(round(ci.auc(roc_obj)[c(1, 3)], 3), collapse = "-"), "\n")

png("output/figures/roc.png", width = 1600, height = 1600, res = 220)
plot(roc_obj, print.auc = TRUE, main = "预测死亡风险的 ROC 曲线")
dev.off()

# ---- 4. 校准曲线 ------------------------------------------------
cal <- calibrate(fit, method = "boot", B = 200)
png("output/figures/calibration.png", width = 1600, height = 1600, res = 220)
plot(cal, xlab = "预测概率", ylab = "实际概率", main = "校准曲线（Bootstrap 校正）")
dev.off()

# ---- 5. 列线图 --------------------------------------------------
nom <- nomogram(
  fit,
  fun       = plogis,
  fun.at    = c(0.05, 0.1, 0.25, 0.5, 0.75, 0.9),
  funlabel  = "死亡风险"
)
png("output/figures/nomogram.png", width = 2000, height = 1600, res = 200)
plot(nom)
dev.off()

# ---- 6. DCA 决策曲线 --------------------------------------------
# 注意：dcurves 的公式接口要求右侧是"预测概率"（0–1），不能填原始协变量
dat$p_hat <- as.numeric(predict(fit, type = "fitted"))
dat$p_simple <- plogis(-3 + 0.05 * dat$age + 0.3 * dat$bili)   # 对照：简化模型

dca_obj <- dcurves::dca(event ~ p_hat + p_simple,
                        data = dat, thresholds = seq(0, 0.6, by = 0.01))
png("output/figures/dca.png", width = 1600, height = 1300, res = 220)
plot(dca_obj, smooth = TRUE)
dev.off()

# ---- 7. Cox 预测模型（若关注时间维度）---------------------------
cox_fit <- cph(Surv(time_m, event) ~ age + sex + bili + albumin,
               data = dat, x = TRUE, y = TRUE, surv = TRUE)
print(cox_fit)
validate(cox_fit, B = 200)

# 1 年（12 月）生存率列线图
# rms 标准做法：Survival(fit) 返回 f(time, lp)，nomogram 传入的 x 是线性预测值
surv_fun <- Survival(cox_fit)
surv_1y  <- function(x) surv_fun(12, lp = x)
nom_cox <- nomogram(cox_fit, fun = surv_1y, funlabel = "12 个月生存率")
png("output/figures/nomogram_cox.png", width = 2000, height = 1600, res = 200)
plot(nom_cox)
dev.off()

# ---- 8. 报告清单自查 --------------------------------------------
cat("\n--- TRIPOD 自查 ---\n")
cat("事件数:", sum(dat$event), " 候选变量:", 5,
    " EPV:", round(sum(dat$event) / 5, 1), "\n")
cat("EPV ≥ 10 ?", sum(dat$event) / 5 >= 10, "\n")

message("预测模型分析完成，图已存 output/figures/")
