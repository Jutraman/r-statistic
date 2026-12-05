# 09 · 报告规范与投稿

## 按研究类型选规范

| 研究类型 | 规范 | 用途 |
|---|---|---|
| 观察性研究（队列/病例对照/横断面） | **STROBE** | 22 条清单 |
| 预测模型 | **TRIPOD**（2024 有 +AI 版） | 建模报告清单 |
| 随机对照试验 | CONSORT | 试验报告 |
| 诊断准确性 | STARD | 诊断研究 |
| Meta 分析 | PRISMA | 系统评价 |
| 质量改进 | SQUIRE | QI 研究 |
| 病例报告 | CARE | 个案 |

投稿前把对应清单下载下来逐条打勾——多数期刊要求**随投稿提交清单**。

## 方法学段落模板（观察性研究）

> 本研究遵循 STROBE 声明。连续变量以均数 ± 标准差或中位数（四分位间距）描述，分类变量以频数（百分比）描述。组间比较采用 t 检验 / Mann-Whitney U 检验 / 卡方检验。缺失数据采用链式方程多重插补（MICE，m = 20）处理。采用多因素 logistic 回归分析 XXX 与 YYY 的关联，结果以比值比（OR）及 95% 置信区间表示。所有检验为双侧，P < 0.05 认为差异有统计学意义。统计分析使用 R 4.4.1（R Foundation, Vienna, Austria）完成。

**要写清**：软件与版本、具体检验、效应量类型、缺失处理、显著性水平、是否校正多重比较。

## 结果段落：效应量优先

❌ 差："两组差异有统计学意义（P = 0.003）。"
✅ 好："干预组 30 天死亡率显著低于对照组（8.2% vs 15.6%；RR 0.53，95% CI 0.35–0.79；P = 0.002）。"

## 图的标准

| 要素 | 要求 |
|---|---|
| 分辨率 | 300 dpi（线条图 600 dpi） |
| 格式 | TIFF/EPS/PDF，期刊常要求矢量 |
| 字体 | Arial/Helvetica，≥ 8 pt |
| 配色 | 色盲友好（viridis / ggsci），不用红绿对比 |
| 坐标轴 | 必须带单位 |
| 图注 | 独立成段，读者不看正文也能懂 |

```r
ggsave("output/figures/km_20261206.tiff", width = 6, height = 4,
       dpi = 300, compression = "lzw", units = "in")
```

## 表格的标准

- 三线表（顶线、表头线、底线），无竖线
- 表注写清缩写、统计方法、缺失情况
- 小数位统一（一般 1–2 位；P 值 <0.001 写 "<0.001"，不写 0.000）

```r
# P 值格式化：要求精确到 3 位小数，不用 "NS" 或 "P<0.05"
fmt_p <- function(p) ifelse(p < 0.001, "<0.001", sprintf("%.3f", p))
```

期刊通行要求（Harrell 建议）：
- **报告精确 P 值到 3 位小数**，而不是 `NS` 或 `P<0.05`；仅 `P<0.001` 例外
- **每个 P 值都要标明用了什么检验**（表注/图注里写清）
- 所有重要结果给 **95% CI**；若给 SE 必须说明理由

## 术语纠正（Harrell 清单）

这些混用在国内稿件里极其普遍，是审稿人一眼能看出的硬伤。

| 常见错误 | 正确表述 | 原因 |
|---|---|---|
| 用 "risk" 描述 OR | **odds**（比值） | OR=0.8 是"比值降低 20%"，**不是风险降低 20%** |
| 用 "risk ratio" 描述 Cox 的 HR | **hazard ratio（风险率比）** | HR 是**瞬时事件率**之比，不是累积风险之比 |
| **multivariate** 模型（多因素） | **multivariable**（多变量） | multivariable = 一个结局 + 多个预测因子；multivariate = **多个结局变量**同时建模 |
| "rate" 与 "probability" 混用 | 区分 | rate 是单位时间发生数，probability 是概率 |
| 百分比不写分母 | 写清列/行百分比 | — |

中文里对应关系：
- **多因素分析** → multivariable analysis（一个结局）
- **多变量分析** → multivariate analysis（多个结局，如 MANOVA）

## 图形规范（期刊级）

| 规则 | 说明 |
|---|---|
| **不要用饼图** | 人眼比较角度能力极差 |
| **慎用带误差棒的柱状图** | 柱长无意义（基线不是 0）；偏态分布或每组 <15 例时应**展示原始数据点** |
| **点图优于柱图** | 可容纳更多类别、类名可读、误差棒双向不产生视觉错觉 |
| **直接标注类别名** | 尽量不用图例，减少来回查找 |
| **多面板优于同图多色** | 分面图比"一图 8 种颜色"更易读 |
| **保持连续变量连续** | 不要为了画图而分组 |

```r
# 替代柱状图：点图 + 误差棒 + 原始点
ggplot(dat, aes(x = group, y = value)) +
  geom_jitter(width = 0.12, alpha = 0.35, size = 1) +
  stat_summary(fun = median, fun.min = ~quantile(.x, .25),
               fun.max = ~quantile(.x, .75), geom = "pointrange") +
  theme_bw() + labs(x = NULL, y = "胆红素 (mg/dL)")
```

## 常见审稿意见与应对

| 审稿意见 | 根本原因 | 应对 |
|---|---|---|
| "Why did you dichotomize continuous variables?" | 任意切点 | 改连续 + RCS，重做分析 |
| "How did you handle missing data?" | 未报告 | 补 MICE + 敏感性分析 |
| "Please show calibration" | 只报 AUC | 补校准曲线 + 斜率 |
| "Sample size seems insufficient" | EPV 不足 | 减变量，或降级为探索性 |
| "Stepwise selection is problematic" | 用了 stepwise | 改全模型，或补 bootstrap 验证 |
| "Confounders not justified" | 变量选择无依据 | 用 DAG 说明选择逻辑 |
| "Is the association causal?" | 过度解读 | 改为关联表述，讨论残余混杂 |
| "P value for baseline table?" | 基线表争议 | 可保留但说明不作为筛选依据 |

## 因果表述的克制

| 数据来源 | 可以说 | 不可以说 |
|---|---|---|
| RCT | "导致""降低" | — |
| 前瞻队列 | "与……相关""与……风险增加有关" | "导致" |
| 横断面 | "与……相关" | "影响""导致" |
| 病例对照 | "与……相关（OR）" | "风险"（OR ≠ 风险） |

## 常用报告工具

```r
# 回归表
gtsummary::tbl_regression(fit, exponentiate = TRUE)
modelsummary::modelsummary(models, stars = TRUE)

# 描述表
gtsummary::tbl_summary(by = group)

# 拼接多表
gtsummary::tbl_merge(list(t1, t2), tab_spanner = c("**总体**", "**亚组**"))
```

## Quarto 报告（可重复）

```yaml
---
title: "临床数据分析报告"
format:
  html: {toc: true, code-fold: true}
  docx: default
execute:
  echo: false
  warning: false
---
```

正文里 `{r}` 直接引用结果，**数字永不用手抄**——改数据后一键重出报告，避免"正文数字和表格对不上"的低级错误。

```r
# 文中引用
n_total <- nrow(dat)
```
`共 `r n_total` 例患者纳入分析。`

## 投稿前最后自查

- [ ] 摘要数字与正文、表格一致
- [ ] 图表编号连续、正文都有引用
- [ ] 所有缩写首次出现给全称
- [ ] P 值格式统一，无 "P = 0.000"
- [ ] 样本量流程图（STROBE 要求）
- [ ] 伦理批号与知情同意声明
- [ ] 数据可得性声明
- [ ] 利益冲突声明
- [ ] 补充材料与正文对应
