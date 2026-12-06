# 日期：____ | 主题：降维方法对比 | 依 skill: references/27
# 数据：模拟（3 个潜在因子 + 混合类型），不含真实患者信息

suppressPackageStartupMessages({
  library(FactoMineR); library(psych); library(umap); library(Rtsne); library(MASS)
})
set.seed(2026)

# ============================================================
# 0. 模拟数据：8 个连续变量由 3 个潜在因子驱动
# ============================================================
n <- 200
F1 <- rnorm(n); F2 <- rnorm(n); F3 <- rnorm(n)
X <- scale(cbind(
  V1 = F1 + rnorm(n, 0, .3), V2 = F1*.9 + rnorm(n, 0, .3), V3 = F1*.8 + rnorm(n, 0, .3),
  V4 = F2 + rnorm(n, 0, .3), V5 = F2*.9 + rnorm(n, 0, .3),
  V6 = F3 + rnorm(n, 0, .3), V7 = F3*.7 + rnorm(n, 0, .3), V8 = F3*.6 + rnorm(n, 0, .3)
))
cat("真值：3 个潜在因子\n\n")

# ============================================================
# 1. PCA
# ============================================================
cat("=== ① PCA ===\n")
p <- prcomp(X)
cat("各 PC 解释方差%:", paste(round(summary(p)$importance[2, 1:4]*100, 1), collapse = " / "), "\n")
cat("前 3 累计:", round(summary(p)$importance[3, 3]*100, 1), "%\n")
cat("载荷（变量 → PC1/PC2，前 4 个变量）:\n")
print(round(p$rotation[1:4, 1:2], 2))

# ============================================================
# 2. 平行分析（定保留几个成分）
# ============================================================
cat("\n=== ② 平行分析 ===\n")
fa_par <- fa.parallel(X, fa = "pc", plot = FALSE, n.iter = 50)
cat("psych::fa.parallel 建议保留:", fa_par$ncomp, "个成分\n")

# 手写版（注意必须除以 n-1）
ev <- p$sdev^2
set.seed(1)
sim <- replicate(200, {
  m <- matrix(rnorm(n * ncol(X)), n, ncol(X))
  svd(scale(m))$d^2 / (n - 1)          # ← 关键
})
crit <- apply(sim, 1, mean)
cat("手写平行分析（已除 n-1）保留:", sum(ev > crit), "个\n")
cat("  ⚠️ 若忘除 (n-1)，随机特征值会大 200 倍，结果恒为 0\n")

# ============================================================
# 3. EFA 因子分析（与 PCA 的区别）
# ============================================================
cat("\n=== ③ EFA ===\n")
fa_res <- fa(X, nfactors = 3, rotate = "promax", fm = "ml")
cat("累积解释方差:", round(fa_res$Vaccounted["Cumulative Var", 3], 3), "\n")
cat("载荷矩阵（前 4 变量）:\n"); print(round(fa_res$loadings[1:4, ], 2))
cat("→ EFA 区分共同/独特方差；PCA 不区分\n")

# ============================================================
# 4. MDS
# ============================================================
cat("\n=== ④ MDS ===\n")
mds <- cmdscale(dist(X), k = 2, eig = TRUE)
cat("经典 MDS 前 2 维解释:", round(sum(mds$eig[1:2]) / sum(abs(mds$eig[mds$eig > 0])) * 100, 1), "%\n")
nm <- isoMDS(dist(X), k = 2)
cat("非度量 MDS stress:", round(nm$stress, 4), "（<0.1 拟合良好）\n")

# ============================================================
# 5. 非线性：t-SNE / UMAP
# ============================================================
cat("\n=== ⑤ t-SNE / UMAP ===\n")
ts <- Rtsne(X, dims = 2, perplexity = 30)$Y
um <- umap(X, n_neighbors = 15, min_dist = 0.1)$layout
cat("t-SNE:", paste(dim(ts), collapse = "x"), " UMAP:", paste(dim(um), collapse = "x"), "\n")
cat("⚠️ 二者只保邻域：\n")
cat("   - 不能解释轴含义\n   - 不能算方差解释率\n   - 簇间距离不可比\n   - 有随机性，需多种子重复\n")

# 多种子稳定性（t-SNE 的必做检查）
cat("\n多种子 t-SNE 的邻域一致性（简化检查）：\n")
ks <- lapply(1:3, function(s) {
  set.seed(s); Rtsne(X, dims = 2, perplexity = 30)$Y
})
for (i in 1:2) for (j in (i+1):3) {
  d1 <- as.matrix(dist(ks[[i]])); d2 <- as.matrix(dist(ks[[j]]))
  cat(sprintf("  种子 %d vs %d：点间距离相关 = %.3f\n", i, j, cor(as.vector(d1), as.vector(d2))))
}
cat("  （相关高说明不同种子给出相似结构）\n")

# ============================================================
# 6. 分类 / 混合数据：MCA / FAMD / CA
# ============================================================
cat("\n=== ⑥ 分类与混合数据 ===\n")
d2 <- data.frame(
  sex   = factor(sample(c("M","F"), n, TRUE)),
  stage = factor(sample(c("I","II","III","IV"), n, TRUE, prob = c(.3,.3,.25,.15))),
  dm    = factor(sample(c("no","yes"), n, TRUE, prob = c(.7,.3))),
  age   = rnorm(n, 60, 12), bmi = rnorm(n, 24, 4), egfr = rnorm(n, 55, 25)
)

mca <- MCA(d2[, c("sex","stage","dm")], graph = FALSE)
cat("MCA 前 2 维解释:", paste(round(mca$eig[1:2, 2], 1), collapse = " / "), "%\n")

famd <- FAMD(d2, graph = FALSE)
cat("FAMD 前 3 维累计:", round(famd$eig[3, 3], 1), "%\n")
cat("第 1 维贡献 top3:", paste(names(sort(famd$var$contrib[, 1], dec = TRUE))[1:3], collapse = ", "), "\n")

tab <- table(d2$stage, d2$dm)
ca <- CA(tab, graph = FALSE)
cat(sprintf("CA：表 %dx%d → 只能提取 %d 维（= min(行-1, 列-1)）\n",
            nrow(tab), ncol(tab), nrow(ca$eig)))

cat("\n=== 选型总结 ===\n")
cat("  全连续 → PCA / EFA\n  全分类 → MCA\n  混合   → FAMD（临床最常用）\n  只有列联表 → CA\n  非线性展示 → t-SNE / UMAP（仅看图）\n")

message("\n降维方法对比完成")
