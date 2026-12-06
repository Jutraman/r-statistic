# 日期：____ | 主题：聚类算法全谱对比 | 依 skill: references/26, 28
# 数据：模拟（球形 + 非凸两种结构），不含真实患者信息

suppressPackageStartupMessages({
  library(mclust); library(cluster); library(dbscan); library(e1071)
  library(kernlab); library(fpc)
})
set.seed(2026)

# ============================================================
# 0. 两种结构的数据
# ============================================================
n <- 80
# ① 球形、分离良好
X_sph <- rbind(matrix(rnorm(n*3, 0, 1), n, 3),
               matrix(rnorm(n*3, 4, 1), n, 3),
               matrix(rnorm(n*3, -4, 1), n, 3))
truth_sph <- rep(1:3, each = n)

# ② 非凸：球 + 月牙 + 环
m <- 100
X_non <- rbind(cbind(rnorm(m, 0, .6), rnorm(m, 0, .6)),
               cbind(cos(seq(0, pi, length = m))*2 + rnorm(m, 0, .1),
                     sin(seq(0, pi, length = m))*2 + rnorm(m, 0, .1)),
               cbind(cos(seq(0, 2*pi, length = m))*4 + rnorm(m, 0, .1),
                     sin(seq(0, 2*pi, length = m))*4 + rnorm(m, 0, .1)))
truth_non <- rep(1:3, each = m)

# ============================================================
# 1. 七种算法，同一套接口
# ============================================================
run_all <- function(X, k = 3) {
  list(
    kmeans = kmeans(X, k, nstart = 25)$cluster,
    pam    = pam(X, k)$clustering,
    ward   = cutree(hclust(dist(X), "ward.D2"), k),
    gmm    = Mclust(X, G = k, verbose = FALSE)$classification,
    # ⚠️ 必须用 dbscan:: —— fpc 也导出 dbscan()，会掩盖它（参数名 MinPts 而非 minPts）
    dbscan = dbscan::dbscan(X, eps = if (ncol(X) > 2) 1.5 else 0.35, minPts = 8)$cluster,
    fuzzy  = cmeans(X, k, iter.max = 100)$cluster,
    specc  = as.integer(specc(X, centers = k)@.Data)
  )
}

evaluate <- function(res, truth) {
  sapply(res, function(lab) {
    k <- length(unique(lab[lab != 0]))
    if (k < 2) return(NA_real_)
    adjustedRandIndex(truth, lab)
  })
}

cat("=== ① 球形分离良好的数据 ===\n")
r1 <- run_all(X_sph); a1 <- evaluate(r1, truth_sph)
print(round(a1, 3))

cat("\n=== ② 非凸结构（球 + 月牙 + 环）===\n")
r2 <- run_all(X_non); a2 <- evaluate(r2, truth_non)
print(round(a2, 3))

cat("\n=== 对比结论 ===\n")
cmp <- data.frame(算法 = names(a1), 球形 = round(a1,3), 非凸 = round(a2,3))
print(cmp, row.names = FALSE)
cat("\n→ 球形时几乎全对；非凸时只有 DBSCAN/谱聚类还行\n")
cat("→ 结论：聚类前必须先看数据结构（见 21-dimensionality-reduction.R）\n")

# ============================================================
# 2. 层次聚类：linkage 对比（ref 26 §4）
# ============================================================
cat("\n=== ③ 层次聚类：7 种 linkage ===\n")
d <- dist(X_sph)
for (lk in c("ward.D2","average","complete","single","mcquitty","median","centroid")) {
  cl <- cutree(hclust(d, lk), 3)
  cat(sprintf("  %-10s ARI = %.3f\n", lk, adjustedRandIndex(truth_sph, cl)))
}
cat("  → ward.D2 / average 最优；single 最易产生链式效应\n")

# ============================================================
# 3. DBSCAN 参数敏感性
# ============================================================
cat("\n=== ④ DBSCAN 参数敏感性（非凸数据）===\n")
cat(sprintf("  %-6s %-7s %6s %6s\n", "eps", "minPts", "簇数", "噪声"))
for (e in c(0.15, 0.3, 0.5, 0.8)) for (mp in c(5, 10)) {
  r <- dbscan::dbscan(X_non, eps = e, minPts = mp)
  cat(sprintf("  %-6.2f %-7d %6d %6d\n", e, mp,
      length(unique(r$cluster[r$cluster != 0])), sum(r$cluster == 0)))
}
cat("  → eps 太小全噪声，太大全并一簇；可用区间很窄\n")
dbscan::kNNdistplot(X_non, k = 5); title("kNN distance plot: choose eps at the knee")
cat("  （已画 kNN 距离图，窗口看拐点）\n")

# ============================================================
# 4. 共识聚类（ref 26 §9，归一化是关键）
# ============================================================
cat("\n=== ⑤ 共识聚类 ===\n")
set.seed(1)
n2 <- nrow(X_sph); B <- 100; K <- 3; prop <- .8
co <- matrix(0, n2, n2); samp <- matrix(0, n2, n2)
for (b in seq_len(B)) {
  idx <- sample(n2, round(prop * n2))
  cl <- pam(X_sph[idx, ], K)$clustering
  samp[idx, idx] <- samp[idx, idx] + 1
  for (k in seq_len(K)) {
    mm <- idx[cl == k]
    if (length(mm) > 1) co[mm, mm] <- co[mm, mm] + 1
  }
}
cons <- co / samp                     # ⚠️ 除以共抽中次数，不是 B
diag(cons) <- 1
off <- cons[row(cons) != col(cons)]
pac <- mean(off > 0.1 & off < 0.9)
final <- cutree(hclust(as.dist(1 - cons), "average"), K)
cat(sprintf("  共识矩阵 PAC = %.3f（越低越清晰）\n", pac))
cat(sprintf("  共识聚类 ARI = %.3f\n", adjustedRandIndex(truth_sph, final)))
cat("  ⚠️ 若除以 B 而非共抽中次数，同簇共识值最高只到 0.64，PAC 失真\n")

# ============================================================
# 5. 内部指标选 K（ref 28）
# ============================================================
cat("\n=== ⑥ 内部指标 ===\n")
dd <- dist(X_sph)
cat(sprintf("  %-3s %8s %8s %7s\n","K","轮廓","CH","Dunn"))
for (k in 2:5) {
  km <- kmeans(X_sph, k, nstart = 25)
  cs <- cluster.stats(dd, km$cluster)
  cat(sprintf("  %-3d %8.3f %8.0f %7.3f\n", k, cs$avg.silwidth, cs$ch, cs$dunn))
}
cat("  ⚠️ cluster.stats() 没有 db 字段，用前先 names() 确认\n")

message("\n聚类算法对比完成")
