# 03 · 基线表（Table 1）

> 论文第一张表，审稿人判断数据质量的第一眼。做得好显专业，做错了直接怀疑整个研究的严谨性。

## 原则

1. **按暴露/分组列**，不是按结局（除非是病例对照设计）
2. **连续变量**：正态报 `均值 ± 标准差`，偏态报 `中位数 (IQR)`
3. **分类变量**：报 `n (%)`，百分比的分母写清楚（列百分比还是行百分比）
4. **组间比较**：正态用 t/ANOVA，偏态用秩和，分类用卡方/Fisher
5. **不报 p 值也可以**（观察性研究有争议），但要一致
6. **缺失单独一行标注**

## 方案 A：gtsummary（推荐，灵活 + 出版级）

```r
library(gtsummary)

tbl <- dat |>
  select(group, age, sex, bili, albumin, stage) |>
  tbl_summary(
    by = group,
    statistic = list(
      all_continuous()  ~ "{mean} ({sd})",
      all_categorical() ~ "{n} ({p}%)"
    ),
    digits = all_continuous() ~ 2,
    missing_text = "缺失"
  ) |>
  add_p(test = list(
    all_continuous()  ~ "t.test",
    all_categorical() ~ "chisq.test"
  )) |>
  add_overall() |>
  bold_labels()
```

偏态变量单独指定：

```r
tbl_summary(
  by = group,
  type = list(bili ~ "continuous2"),          # 显示多行
  statistic = list(bili ~ c("{median} ({p25}, {p75})"))
)
```

导出 Word：

```r
tbl |> as_flex_table() |> flextable::save_as_docx(path = "output/tables/table1_20261206.docx")
```

## 方案 B：compareGroups（一行出表）

```r
library(compareGroups)
res <- compareGroups(group ~ age + sex + bili + albumin + stage, data = dat)
export2word(createTable(res, show.all = TRUE), file = "output/tables/table1.docx")
```

## 方案 C：tableone

```r
library(tableone)
vars  <- c("age", "sex", "bili", "albumin", "stage")
fvars <- c("sex", "stage")
print(CreateTableOne(vars = vars, strata = "group", data = dat, factorVars = fvars),
      nonnormal = c("bili"), showAllLevels = TRUE)
```

### 表格修饰函数（gtsummary 通用）

`add_global_p()` 分类整体 p ｜ `add_q()` 多重比较校正 ｜ `add_vif()` 共线性 ｜
`add_n()` 各水平样本量 ｜ `add_glance_source_note()` 模型统计量进表注 ｜
`add_significance_stars()` 星号 ｜ `modify_caption()` / `modify_footnote_*()` / `modify_spanning_header()` 表头与脚注。

### 一个已知限制

gtsummary 的**分层分析**（`tbl_strata`）官方仍标注"正在完善"。复杂分层表建议用
`compareGroups`（`compareGroups(group ~ x | stratifier, data = dat)`）或手工 `group_split()` + `tbl_merge()`。

## 检验方法怎么选

| 变量类型 | 两组 | 多组 |
|---|---|---|
| 正态连续 | t 检验 | 单因素方差分析 |
| 偏态连续 | Wilcoxon 秩和 | Kruskal-Wallis |
| 分类（期望频数 ≥ 5） | 卡方 | 卡方 |
| 分类（期望频数 < 5） | Fisher 精确 | Fisher / 蒙特卡洛 |
| 有序分类 | Wilcoxon | Kruskal-Wallis |

期望频数检查：

```r
chisq.test(table(dat$group, dat$sex))$expected   # 任一 < 5 改用 Fisher
fisher.test(table(dat$group, dat$sex))
```

## 常见错误

| 错误 | 后果 | 正确做法 |
|---|---|---|
| 连续变量全按 ± SD 报 | 偏态变量均值失真 | 先做正态性/看直方图 |
| 三组以上两两 t 检验 | 假阳性膨胀 | ANOVA + 事后校正，或 Kruskal + Dunn |
| 百分比分母不明 | 数字对不上 | 表注写明"列百分比" |
| 缺失值直接删导致组间样本不等 | 比较偏倚 | 报告缺失数，考虑插补 |
| p 值列全部 <0.05 | 审稿怀疑筛选 | 如实报告，讨论基线不均衡 |

## 正态性怎么判

```r
# 大样本（n>50 每组）看图形比看检验更可靠，Shapiro 对微小偏离过度敏感
dat |> ggplot(aes(x = bili)) + geom_histogram(bins = 30) + facet_wrap(~group)
dat |> group_by(group) |> summarise(p = shapiro.test(bili)$p.value)
```

判据建议：**n < 30 用 Shapiro；n ≥ 30 看偏度与直方图**，`|偏度| < 1` 可近似正态。
