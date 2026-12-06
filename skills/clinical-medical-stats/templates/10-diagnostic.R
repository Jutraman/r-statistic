# 日期：____ | 主题：诊断试验准确性 | 目标：Se/Sp/PPV/NPV/LR + 患病率影响 + ROC
# 依赖：epiR, pROC

library(epiR)
library(pROC)

# ---- 1. 2×2 四格表 ------------------------------------------------
# ⚠️ 布局：行 = 检验结果(Test+, Test-)，列 = 真实疾病(D+, D-)
# 例：1000 人中 TP=80, FP=20, FN=90, TN=810
TP <- 80; FP <- 20; FN <- 90; TN <- 810

tab <- matrix(c(TP, FP,
                FN, TN), nrow = 2, byrow = TRUE)
dimnames(tab) <- list(c("Test+", "Test-"), c("D+", "D-"))
print(tab)

# ---- 2. 全套指标（含 95% CI）--------------------------------------
res <- epi.tests(tab, method = "exact", digits = 3)
print(res)

# 结构化提取（字段名是短码！）
d <- res$detail
get_stat <- function(code) {
  i <- which(d$statistic == code)
  if (!length(i)) return(NA_real_)
  d$est[i]
}
cat("\n=== 关键指标 ===\n")
cat(sprintf("灵敏度 Se : %.3f  (%.3f-%.3f)\n",
    get_stat("se"), d$lower[d$statistic=="se"], d$upper[d$statistic=="se"]))
cat(sprintf("特异度 Sp : %.3f  (%.3f-%.3f)\n",
    get_stat("sp"), d$lower[d$statistic=="sp"], d$upper[d$statistic=="sp"]))
cat(sprintf("PPV       : %.3f   ← 依赖患病率\n", get_stat("pv.pos")))
cat(sprintf("NPV       : %.3f   ← 依赖患病率\n", get_stat("pv.neg")))
cat(sprintf("LR+       : %.2f   ← 不依赖患病率\n", get_stat("lr.pos")))
cat(sprintf("LR-       : %.3f   ← 不依赖患病率\n", get_stat("lr.neg")))
cat(sprintf("约登指数  : %.3f\n", get_stat("youden")))

# ---- 3. 患病率对 PPV/NPV 的影响（核心演示）------------------------
se_val <- get_stat("se"); sp_val <- get_stat("sp"); N <- 10000
cat("\n=== 同一检验在不同患病率下（Se/Sp 不变）===\n")
cat(sprintf("%-8s %7s %7s %8s %8s\n", "患病率", "PPV", "NPV", "LR+", "LR-"))
for (prev in c(0.005, 0.01, 0.05, 0.10, 0.30, 0.50)) {
  D  <- round(N * prev); ND <- N - D
  tp <- round(D * se_val); fn <- D - tp
  fp <- round(ND * (1 - sp_val)); tn <- ND - fp
  dd <- epi.tests(matrix(c(tp, fp, fn, tn), nrow = 2, byrow = TRUE), digits = 4)$detail
  g  <- function(k) dd$est[dd$statistic == k]
  cat(sprintf("%-8s %7.3f %7.3f %8.2f %8.3f\n",
      paste0(round(prev * 100, 1), "%"), g("pv.pos"), g("pv.neg"),
      g("lr.pos"), g("lr.neg")))
}
cat("→ LR 理论上恒定（这里的微小波动来自四格表取整），PPV/NPV 则剧变。\n")
cat("   含义：低患病率下，阳性结果的临床意义非常弱。\n")

# ---- 4. 用 LR 更新个体验后概率 ------------------------------------
update_prob <- function(pre, lr) {
  o <- pre / (1 - pre) * lr
  o / (1 + o)
}
cat(sprintf("\n验前 20%%, 阳性(LR+=%.1f) → 验后 %.1f%%\n",
            get_stat("lr.pos"), update_prob(0.20, get_stat("lr.pos")) * 100))

# ---- 5. ROC 与切点选择 -------------------------------------------
set.seed(2026)
n <- 400
dat <- data.frame(
  disease = rep(c(1, 0), c(round(n * 0.2), n - round(n * 0.2)))
)
dat$marker <- rnorm(n, mean = ifelse(dat$disease == 1, 1.2, 0), sd = 1)

roc_obj <- roc(dat$disease, dat$marker, quiet = TRUE)
cat("\nAUC:", round(auc(roc_obj), 3),
    " 95%CI:", paste(round(ci.auc(roc_obj)[c(1, 3)], 3), collapse = "-"), "\n")

# 约登最优切点（注意：必须固定后到验证集使用）
best <- coords(roc_obj, "best",
               ret = c("threshold", "sensitivity", "specificity"))
print(best)

# 筛查场景：取 Se >= 0.95 的切点（宁可假阳性）
scr <- coords(roc_obj, x = 0.95, input = "sensitivity",
              ret = c("threshold", "sensitivity", "specificity"))
cat("\n筛查用切点（Se≥0.95）:\n"); print(scr)

# ---- 6. 绘图 ------------------------------------------------------
png("output/figures/roc_diagnostic.png", width = 1600, height = 1600, res = 200)
plot(roc_obj, print.auc = TRUE, legacy.axes = TRUE,  # legacy.axes 才是传统 ROC 方向
     xlab = "1 - 特异度", ylab = "灵敏度")
dev.off()

message("诊断准确性分析完成")
