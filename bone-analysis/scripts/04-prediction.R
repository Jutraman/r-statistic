# 日期：20261206 | 主题：骨质疏松预测模型 | 依 skill: references/07
# 目标：logistic 模型 → 内部验证 → ROC → 校准 → DCA

library(tidyverse)
library(rms)
library(pROC)
library(dcurves)

set.seed(2026)
dat <- readRDS("data/derived/analysis.rds") |>
  mutate(sex = factor(sex, levels = c("女", "男"))) |>
  drop_na(osteo, age, sex, race, bmi)

cat(sprintf("建模样本 %d 例，事件 %d（%.1f%%）\n",
            nrow(dat), sum(dat$osteo), mean(dat$osteo) * 100))

# ---- 1. 建模（rms::lrm；datadist 需在 globalenv，见 KNOWLEDGE 的 rms 怪癖）----
dd <- datadist(dat)
assign("dd", dd, envir = globalenv())
options(datadist = "dd")

fit <- lrm(osteo ~ age + sex + race + bmi, data = dat, x = TRUE, y = TRUE)
print(fit)

# ---- 2. 表观性能 + Bootstrap 内部验证 ----------------------------
cat("\n表观 C-index:", round(fit$stats["C"], 3), "\n")

val <- validate(fit, B = 200)     # 注意：新版 rms 无 dxy 参数
idx <- val["Dxy", "index.corrected"]
cat(sprintf("校正后 Dxy = %.3f → 校正后 C-index = %.3f\n",
            idx, 0.5 + idx / 2))
cat(sprintf("乐观度 = %.3f\n", val["Dxy", "optimism"] / 2))

# ---- 3. ROC ------------------------------------------------------
phat <- predict(fit, type = "fitted")
roc_obj <- roc(dat$osteo, phat, quiet = TRUE)
cat(sprintf("\nAUC = %.3f (95%%CI %.3f–%.3f)\n",
            auc(roc_obj), ci.auc(roc_obj)[1], ci.auc(roc_obj)[3]))

best <- coords(roc_obj, "best", ret = c("threshold", "sensitivity", "specificity"))
cat("约登最优切点:\n"); print(best)

png("output/figures/roc_osteoporosis.png", width = 1600, height = 1600, res = 220)
plot(roc_obj, print.auc = TRUE, legacy.axes = TRUE,
     xlab = "1 − 特异度", ylab = "灵敏度", main = "骨质疏松预测模型 ROC")
dev.off()

# ---- 4. 校准 ------------------------------------------------------
cal <- calibrate(fit, method = "boot", B = 200)
png("output/figures/calibration.png", width = 1600, height = 1600, res = 220)
plot(cal, xlab = "预测概率", ylab = "实际发生率", main = "校准曲线（Bootstrap）")
dev.off()

# 手工校准（斜率/截距，任意模型可用）
mk_cal <- function(p, y, bins = 10) {
  b <- cut(p, seq(0, 1, length.out = bins + 1), include.lowest = TRUE)
  tibble(p = p, y = y, bin = b) |>
    group_by(bin) |> summarise(n = n(), pred = mean(p), obs = mean(y), .groups = "drop")
}
cd <- mk_cal(phat, dat$osteo)
cal_lm <- lm(obs ~ pred, data = cd, weights = n)
cat(sprintf("\n校准截距 = %.3f（理想 0），斜率 = %.3f（理想 1）\n",
            coef(cal_lm)[1], coef(cal_lm)[2]))

# ---- 5. DCA ------------------------------------------------------
dca_obj <- dca(osteo ~ phat, data = mutate(dat, phat = phat),
               thresholds = seq(0, 0.5, by = 0.01))
png("output/figures/dca.png", width = 1600, height = 1300, res = 220)
plot(dca_obj, smooth = TRUE)
dev.off()

# 净获益摘要
nb <- as_tibble(dca_obj) |>
  filter(variable == "phat", threshold %in% c(0.05, 0.10, 0.15, 0.20, 0.30)) |>
  select(threshold, net_benefit)
cat("\nDCA 净获益（阈值 vs 净获益）:\n"); print(nb)

# ---- 6. 列线图 ---------------------------------------------------
nom <- nomogram(fit, fun = plogis, fun.at = c(.02, .05, .10, .20, .40, .60),
                funlabel = "骨质疏松概率")
png("output/figures/nomogram.png", width = 2200, height = 1600, res = 200)
plot(nom)
dev.off()

# ---- 7. TRIPOD 自查 ----------------------------------------------
cat("\n=== TRIPOD 自查 ===\n")
cat("事件数:", sum(dat$osteo), " 参数数: 8  EPP:", round(sum(dat$osteo)/8, 1), "\n")
cat("内部验证: Bootstrap B=200（建议正式报告用 500–1000）\n")
cat("校准: 曲线 + 斜率/截距\n")
cat("临床效用: DCA\n")
cat("外部验证: ❌ 无（单周期数据，已写入局限）\n")

message("预测模型完成")
