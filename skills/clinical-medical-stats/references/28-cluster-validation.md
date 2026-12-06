# 28 · 聚类评估与 K 选择

> 来源：本机实测（batch18）+ cluster/fpc/NbClust 官方文档
> 定位：**聚类分析没有 p 值**。它的"可信度"全靠这些指标。不报评估的聚类等于没做。

## 1. 三类评估指标

| 类型 | 需要真实标签？ | 回答什么 | 典型指标 |
|---|---|---|---|
| **内部** | 否 | 簇内紧不紧、簇间分不分得开 | 轮廓、CH、Dunn、DB、Gap |
| **外部** | 是（或两次结果对比） | 和已知分组/另一次聚类一致吗 | ARI、NMI、Jaccard |
| **稳定性** | 否 | 重抽样后还一样吗 | Bootstrap Jaccard、共识矩阵 |

## 2. 内部指标：实测对比

数据：3 个分离良好的高斯簇（150 点，3 维），真值 K=3。

```r
library(cluster); library(fpc)
d <- dist(X)
for (k in 2:5) {
  km <- kmeans(X, k, nstart = 25)
  cs <- cluster.stats(d, km$cluster)
  c(k, cs$avg.silwidth, cs$ch, cs$dunn, cs$wb.ratio)
}
```

| K | 轮廓 | CH | Dunn | WB.ratio |
|---|---|---|---|---|
| 2 | 0.637 | 376 | 0.401 | 0.326 |
| **3** | **0.764** | **1600** | **0.847** | **0.171** |
| 4 | 0.591 | 1179 | 0.091 | 0.172 |
| 5 | 0.424 | 985 | 0.091 | 0.171 |

**四个指标全部指向 K=3。**

### 2.1 各指标的方向与适用

| 指标 | 方向 | 范围 | 适用 | 备注 |
|---|---|---|---|---|
| **轮廓系数 Silhouette** | **越大越好** | −1 到 1 | **最常用**、通用 | >0.5 结构合理；<0.25 基本没结构 |
| **CH（Calinski-Harabasz）** | 越大越好 | 0 到 ∞ | 凸簇 | 随 K 单调趋势明显，需找峰值 |
| **Dunn** | 越大越好 | 0 到 ∞ | 任意 | 基于最坏情况，对离群值敏感 |
| **Davies-Bouldin** | **越小越好** | 0 到 ∞ | 凸簇 | `fpc::cluster.stats` **不提供**，需 `NbClust` |
| **Gap statistic** | 越大越好 | 可负 | 任意 | 有 SE，可做统计判断 |

### 2.2 ⚠️ `cluster.stats()` 没有 `db` 字段

我实测时写了 `cs$db`，结果返回 `NULL`，而 `sprintf("%.3f", NULL)` **静默输出空字符串**——
表格看起来"跑完了"，实际一行数据都没有。

```r
cs <- fpc::cluster.stats(d, cl)
names(cs)      # 先看有哪些字段！
# 有：ch, dunn, dunn2, avg.silwidth, wb.ratio, pearsongamma, sindex...
# 没有：db（Davies-Bouldin）
```

**纪律**：用 `$` 取字段前先 `names()` 确认；或者用 `stopifnot(!is.null(x))`。

## 3. Gap statistic：唯一能做"统计判断"的内部指标

```r
library(cluster)
set.seed(1)
g <- clusGap(X, FUNcluster = kmeans, K.max = 6, B = 50, nstart = 10)
maxSE(g$Tab[, "gap"], g$Tab[, "SE.sim"], method = "firstSEmax")
```

实测：

| K | logW | E.logW | **gap** | SE.sim |
|---|---|---|---|---|
| 1 | 5.536 | 5.432 | −0.104 | 0.030 |
| 2 | 4.845 | 4.882 | 0.038 | 0.025 |
| **3** | 4.072 | 4.644 | **0.572** | 0.019 |
| 4 | 4.014 | 4.503 | 0.488 | 0.019 |
| 5 | 3.951 | 4.416 | 0.465 | 0.020 |
| 6 | 3.894 | 4.352 | 0.459 | 0.022 |

**gap 在 K=3 处最大（0.572）**，`firstSEmax` 也给出 3。

**三种判据**：
| 方法 | 规则 | 特点 |
|---|---|---|
| `firstmax` | 第一个局部最大 | 保守 |
| `globalmax` | 全局最大 | 可能过拟合 |
| **`firstSEmax`** | 第一个满足 `gap(k) ≥ gap(k+1) − SE(k+1)` | **推荐**，平衡 |

## 4. NbClust：26 种指标投票

```r
library(NbClust)
nb <- NbClust(X, distance = "euclidean", min.nc = 2, max.nc = 6,
              method = "kmeans", index = "all")
nb$Best.nc[1, ]     # 各指标给出的 K
table(nb$Best.nc[1, ])
```

**优点**：一次看 26 种意见，避免单指标偏倚。
**缺点**：计算慢；指标之间不独立（不是真的 26 票）。

**判读**：多数指向同一 K → 可信；票数分散 → 结构不清。

## 5. 外部指标：有两组标签时

| 指标 | 范围 | 特点 |
|---|---|---|
| **ARI（调整兰德指数）** | −0.5 到 1 | **对标签交换免疫**，最常用 |
| NMI（标准化互信息） | 0 到 1 | 对簇数不平衡不敏感 |
| Jaccard（每簇） | 0 到 1 | 可看"哪个簇稳定" |
| Fowlkes-Mallows | 0 到 1 | 几何平均的精确率/召回率 |

### 5.1 ⚠️ 绝对不能用"标签一致率"比两次聚类

这是本篇最重要的一条，ref 26 也强调过。实测：

| 指标 | 值 | 说明 |
|---|---|---|
| 原簇大小 | 61 / 59 / 60 | |
| 去掉 1 个变量后 | 62 / 58 / 60 | 几乎没变 |
| **直接比标签一致率** | **0.361** | 看起来"彻底变了" |
| **ARI** | **0.919** | 实际几乎没变 |

**原因**：簇编号是任意的。这次 A 组叫 1、B 组叫 2，下次可能反过来。

```r
# ❌ 错误
mean(labels1 == labels2)

# ✅ 正确
mclust::adjustedRandIndex(labels1, labels2)
```

## 6. 稳定性：Bootstrap

```r
library(fpc)
set.seed(1)
cs <- clusterboot(X, B = 100, clustermethod = claraCBI, k = 3)
cs$bootmean      # 每簇的平均 Jaccard
```

实测（3 个分离良好的簇）：Jaccard = **0.953 / 1.000 / 0.951**

| Jaccard | 判读 |
|---|---|
| **> 0.75** | 稳定，可报告 |
| 0.60–0.75 | 需谨慎解释 |
| **< 0.60** | **该簇不可信** |

**注意**：Jaccard 是**每簇**一个值。可能 2 个簇稳定、1 个簇不稳定——
这时应报告"簇 C 不稳定"，而不是笼统说"聚类稳定"。

## 7. 稳定性：共识聚类

见 ref 26 §9。核心指标 **PAC**（模糊度）：

```r
pac <- mean(cons[off_diag] > 0.1 & cons[off_diag] < 0.9)   # 越低越清晰
```

实测（正确归一化后）：PAC = **0.00**，共识聚类 ARI = 1.0。

| PAC | 判读 |
|---|---|
| < 0.1 | 非常清晰 |
| 0.1–0.3 | 可接受 |
| **> 0.3** | **结构模糊，分型不可信** |

## 8. 完整评估流程（建议照做）

```r
# ① 内部指标：K = 2..K_max
sil <- sapply(2:8, function(k) {
  km <- kmeans(X, k, nstart = 25)
  mean(silhouette(km$cluster, dist(X))[, 3])
})

# ② Gap statistic
g <- clusGap(X, kmeans, K.max = 8, B = 100, nstart = 25)
k_gap <- maxSE(g$Tab[, "gap"], g$Tab[, "SE.sim"], method = "firstSEmax")

# ③ 多指标投票
nb <- NbClust(X, min.nc = 2, max.nc = 8, method = "kmeans", index = "all")

# ④ 稳定性（在选定 K 上）
cs <- clusterboot(X, B = 100, clustermethod = claraCBI, k = K_final)

# ⑤ 跨算法一致性
ari <- adjustedRandIndex(km_final$cluster, pam_final$clustering)
```

**报告必须包含**：K 的确定依据 + 至少一个稳定性数值 + 最小簇占比。

## 9. 最小簇占比：一个常被忽略的红线

| 最小簇占比 | 判读 |
|---|---|
| > 10% | 通常可接受 |
| 5–10% | 需说明，可能是真实小亚型 |
| **< 5%** | **通常是噪声或离群点**，不应命名为"亚型" |

**为什么重要**：n=200 时 5% 就是 10 个人。基于 10 个人总结"亚型特征"，不可能稳健。

## 10. 常见错误

| 错误 | 后果 |
|---|---|
| **不报任何评估指标** | 读者无法判断是不是算法产物 |
| **直接比标签一致率** | 把"编号变化"误判为"结构变化"（实测 0.361 vs ARI 0.919） |
| `$` 取不存在的字段 | 返回 NULL，`sprintf` 静默输出空，表格"看起来正常" |
| 只看一个内部指标 | 单指标偏倚 |
| 用 CH 的单调趋势选 K | CH 常在 K 单调变化，要看峰值 |
| 不报最小簇占比 | 10 人的"亚型"被当发现 |
| Bootstrap B < 50 | 稳定性估计本身不稳 |
| 不做跨算法验证 | 无法排除单算法假象 |
| 把稳定性 >0.75 当成"分型真实" | 稳定 ≠ 有意义（噪声也能稳定聚类） |

## 11. 一句话总结

**稳定性高 ≠ 分型有意义。** 噪声数据也能被稳定地切开。

真正的判据是三件事同时满足：
1. **稳定**（Bootstrap Jaccard / ARI 高）
2. **可解释**（每簇有清晰临床画像）
3. **增量**（校正已知因素后仍有信息）

只有一条的，只能叫"探索性观察"。
