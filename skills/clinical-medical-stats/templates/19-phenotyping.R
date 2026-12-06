# 日期：____ | 主题：临床表型分型（无监督聚类）| 依 skill: references/24
# 数据：模拟 CKD-MBD 队列（3 个真实亚型 + 共线变量），不含任何真实患者信息

library(mclust)
library(cluster)
library(fpc)
set.seed(2026)

# ============================================================
# 0. 模拟数据（3 个亚型，含"陷阱"：共线的肾功能指标）
# ============================================================
n_per <- 60
make_grp <- function(n, pth, phos, alb, egfr) {
  tibble::tibble(
    PTH  = rlnorm(n, log(pth), 0.35),
    Phos = rnorm(n, phos, 0.15),
    Alb  = rnorm(n, alb, 3),
    eGFR = rnorm(n, egfr, 10)
  )
}
dat <- dplyr::bind_rows(
  make_grp(n_per, 45,  1.1, 40, 55),   # 亚型 A：低 PTH、肾功能较好
  make_grp(n_per, 180, 1.6, 36, 25),   # 亚型 B：高 PTH、中度
  make_grp(n_per, 520, 2.1, 32, 12)    # 亚型 C：极高 PTH、重度
)
# 派生变量（真实项目里存在，这里故意加进来演示陷阱）
dat$CaP  <- 2.3 * dat$Phos            # 钙磷乘积 ≈ 常数×磷（r≈0.97）
dat$CysC <- 3.2 - 0.045 * dat$eGFR    # 胱抑素 C ≈ 肾功能的另一种表达
dat <- as.data.frame(dat)
cat(sprintf("模拟数据：%d 例 × %d 变量\n", nrow(dat), ncol(dat)))

# ============================================================
# 1. 变量冗余检查（聚类前必做）
# ============================================================
cat("\n=== 1. 变量冗余检查 ===\n")
cm <- cor(dat)
hi <- which(abs(cm) > 0.7 & upper.tri(cm), arr.ind = TRUE)
if (nrow(hi)) {
  cat("|r| > 0.7 的变量对：\n")
  for (i in seq_len(nrow(hi)))
    cat(sprintf("  %-6s vs %-6s : %.2f\n",
                rownames(cm)[hi[i,1]], colnames(cm)[hi[i,2]], cm[hi[i,1], hi[i,2]]))
}
cat("→ 处理原则：每个构念只留 1 个代表（此处去掉 CaP 与 CysC）\n")

keep <- c("PTH", "Phos", "Alb", "eGFR")
X_raw <- dat[, keep]

# ============================================================
# 2. 预处理：对数 + 标准化
# ============================================================
cat("\n=== 2. 预处理 ===\n")
X_raw$PTH <- log(X_raw$PTH)          # 右偏 → 对数
X <- scale(X_raw)                     # 聚类必须标准化
cat("已标准化，各变量 SD = 1:", all(abs(apply(X, 2, sd) - 1) < 1e-8), "\n")

# ============================================================
# 3. 选 K 与模型（让 BIC 同时选 G 与协方差结构）
# ============================================================
cat("\n=== 3. 选 K ===\n")
bic <- mclustBIC(X, G = 2:6)
fit <- Mclust(X, G = 2:6)             # ✅ 自动同时选 G 和 modelName
cat(sprintf("BIC 选定：%s，G = %d\n", fit$modelName, fit$G))
cat(sprintf("平均最大后验概率：%.3f（<0.8 提示归属模糊）\n",
            mean(apply(fit$z, 1, max))))

# ============================================================
# 4. 标签重命名（按临床变量排序，解决标签交换）
# ============================================================
cat("\n=== 4. 标签重命名 ===\n")
relabel_by <- function(cl, v) {
  m <- tapply(v, cl, median); map <- rank(m, ties.method = "first")
  factor(map[as.character(cl)])
}
dat$cluster <- relabel_by(fit$classification, dat$PTH)
print(table(dat$cluster))
cat("→ 命名为 Cluster 1..K 时按 PTH 中位数升序，含义可跨分析复用\n")
cat("各簇中位 PTH:", round(tapply(dat$PTH, dat$cluster, median), 1), "\n")

# ============================================================
# 5. 稳定性检查（三层）
# ============================================================
cat("\n=== 5. 稳定性 ===\n")

# ① 跨算法
km <- kmeans(X, centers = fit$G, nstart = 25)
ari_km <- adjustedRandIndex(fit$classification, km$cluster)
cat(sprintf("① GMM vs K-means ARI = %.3f  %s\n", ari_km,
            ifelse(ari_km > 0.8, "(一致，结构稳健)", "(不一致，谨慎)")))

# ② Bootstrap Jaccard
set.seed(1)
cs <- clusterboot(X, B = 50, clustermethod = claraCBI, k = fit$G)
cat(sprintf("② Bootstrap Jaccard: %s\n", paste(round(cs$bootmean, 3), collapse = " / ")))
cat("   判据: >0.75 稳定 / 0.60-0.75 谨慎 / <0.60 不可信\n")

# ③ 留一变量（必须用 ARI，不能比标签）
cat("③ 留一变量法（去掉某变量后重聚类）：\n")
for (v in keep) {
  Xl <- X[, setdiff(keep, v), drop = FALSE]
  f  <- Mclust(Xl, G = fit$G, modelNames = fit$modelName)
  a  <- adjustedRandIndex(fit$classification, f$classification)
  cat(sprintf("   去掉 %-5s → ARI = %.3f %s\n", v, a,
              ifelse(a < 0.7, "(该变量是分型支柱)", "(影响小)")))
}
cat("   ⚠️ 若直接比标签一致率会虚低（标签交换）：\n")
Xl <- X[, setdiff(keep, "eGFR"), drop = FALSE]
f  <- Mclust(Xl, G = fit$G, modelNames = fit$modelName)
cat(sprintf("     直接比: %.3f   vs   ARI: %.3f\n",
            mean(fit$classification == f$classification),
            adjustedRandIndex(fit$classification, f$classification)))

# ============================================================
# 6. 亚型画像 + 与结局的关联
# ============================================================
cat("\n=== 6. 亚型画像 ===\n")
# 模拟结局：钙化（与 PTH、eGFR 相关）
dat$calc <- rbinom(nrow(dat), 1, plogis(-2 + 0.004 * dat$PTH - 0.03 * dat$eGFR))
prof <- dat |>
  dplyr::group_by(cluster) |>
  dplyr::summarise(n = dplyr::n(), PTH = median(PTH), Phos = mean(Phos),
                   Alb = mean(Alb), eGFR = mean(eGFR),
                   calc_rate = mean(calc), .groups = "drop") |>
  dplyr::mutate(calc_rate = round(calc_rate * 100, 1))
print(as.data.frame(prof))

cat("\n分型 × 钙化（卡方）：\n")
tab <- table(dat$cluster, dat$calc)
print(tab)
exp_freq <- suppressWarnings(chisq.test(tab)$expected)
if (any(exp_freq < 5)) {
  cat("期望频数 < 5 → 用 Fisher 精确检验\n")
  print(fisher.test(tab))
} else print(chisq.test(tab))

cat("\n⚠️ 关键自我审查：\n")
cat("  eGFR 是聚类变量之一。若再『校正 eGFR』分析分型与钙化的关系，\n")
cat("  等于用 eGFR 定义分型又校正 eGFR —— 循环论证。\n")
cat("  要么从聚类变量中剔除肾功能指标，要么承认这是肾功能分层。\n")

message("\n表型分型示例完成")
