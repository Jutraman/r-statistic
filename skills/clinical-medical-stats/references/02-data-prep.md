# 02 · 数据准备：导入、类型、编码、结构

> 临床数据的 80% 时间花在这里。做对了后面顺，做错了后面全错。

## 1. 导入

| 来源 | 函数 | 注意 |
|---|---|---|
| Excel | `readxl::read_excel()` | 列类型可能被猜错；日期常是序列号 |
| CSV（UTF-8） | `readr::read_csv()` | 默认猜列类型，可用 `col_types` 指定 |
| CSV（GBK，中文老系统） | `read_csv(..., locale = locale(encoding = "GBK"))` | 乱码首选排查点 |
| SPSS | `haven::read_sav()` | 值标签需 `haven::as_factor()` 转换 |
| SAS | `haven::read_sas()` | 同上 |
| Stata | `haven::read_dta()` | 同上 |
| 数据库 | `DBI::dbGetQuery()` | 不要 `SELECT *`，显式列名 |

**导入后第一件事**：`glimpse(df)` + `summary(df)`，看清每列类型和量纲。

### ⚠️ 把"伪缺失值"转成 NA（导入阶段必做）

真实临床数据里，缺失很少是空的。常见伪装：

| 伪装形式 | 来源 |
|---|---|
| `99`、`999`、`-1`、`-9` | 老系统默认缺省码 |
| `"Missing"`、`"NA"`（带引号）、`"未查"`、`"/"` | 人工录入 |
| 空格 `" "`、全角空格 | Excel 粘贴 |
| `"<0.1"`、`">1000"`（限值报告） | 检验科仪器 |

```r
dat <- dat |>
  mutate(across(where(is.numeric), ~ ifelse(.x %in% c(99, 999, -1, -9), NA, .x)),
         across(where(is.character), ~ na_if(trimws(.x), "")))

# 限值报告：单独处理，转成半定量值并注释
dat <- dat |> mutate(scr = ifelse(scr == "<0.1", 0.05, scr))
```

**不处理的后果**：均值被 999 拉偏、回归系数爆掉、`summary()` 看不出异常。

## 2. 类型转换（最容易出错的一环）

```r
# 字符数字 → 数值（"<0.1" 这类限值报告会产生 NA，需特殊处理）
df <- df |> mutate(scr = as.numeric(scr))

# 检查转换失败
df |> filter(!is.na(scr_raw), is.na(scr)) |> count()   # 应有 0 行
```

### 分类变量：必须转因子

```r
df <- df |>
  mutate(
    sex   = factor(sex, levels = c("男","女")),
    stage = factor(stage, levels = c("I","II","III","IV"), ordered = TRUE)
  )
```

**为什么必须转**：字符型在回归里被当连续变量或按字母序排列；因子才能正确产生哑变量并指定参照组。

### 参照组选择（临床可读性）

```r
# 参照组 = 第一水平。想以"正常"为参照，就把正常放第一
df$group <- relevel(factor(df$group), ref = "正常")
```

回归系数解释依赖于参照组。选**样本量最大**或**临床基线**组作参照，读者最容易理解。

**编码方式决定系数含义**（哑变量 / 偏差 / 多项式…），详见 `11-encoding-contrasts.md`。

### 因子的 NA 要显式化

```r
# ggplot 会静默丢弃 NA 的点；转成显式水平后才能在图上看见
dat$sex <- forcats::fct_explicit_na(dat$sex, na_level = "(缺失)")
```

不转的后果：图上少了 20 个点，你却以为数据是完整的。

## 3. 变量编码

### 二分类结局：0/1 数值，且明确 1 = 事件

```r
df <- df |> mutate(event = as.integer(status == "死亡"))
```
用逻辑表达式生成，避免手写出错；`as.integer(TRUE) == 1`。

### 有序分类

```r
# 有序因子 → 有序 logistic 时用；若当哑变量用则设 ordered = FALSE
df$grade <- factor(df$grade, levels = c("低","中","高"), ordered = TRUE)
```

### 连续变量不要随意分组

```r
# ❌ 按中位数劈两半——损失信息、制造"最优切点"空间
df <- df |> mutate(bili_high = bili > median(bili))

# ✅ 保持连续
# ✅ 若临床确需分组，用公认阈值并说明
df <- df |> mutate(egfr_stage = cut(egfr, breaks = c(-Inf, 30, 60, 90, Inf),
                                    labels = c("<30","30-59","60-89","≥90"), right = FALSE))
```

## 4. 宽表 ↔ 长表

临床数据库常是「一人一行、每次随访一列」，建模需要长表。

```r
# 宽 → 长
long <- wide |>
  pivot_longer(
    cols = starts_with("followup"),
    names_to = "visit",
    names_prefix = "followup",
    values_to = "value"
  )

# 长 → 宽
wide2 <- long |>
  pivot_wider(id_cols = id, names_from = visit, values_from = value)
```

验证可逆性：`pivot_wider(pivot_longer(x))` 应还原（列顺序可能变，值应一致）。

## 5. 多表合并

```r
# 患者基本信息 + 检验结果
dat <- patients |>
  left_join(labs, by = "id")

# 排查：左表有、右表无（失访/无检验）
patients |> anti_join(labs, by = "id")

# 排查：合并后行数暴增 = 右表 id 重复
labs |> count(id) |> filter(n > 1)
```

**合并后必查行数**：`left_join` 前后 `nrow()` 应相等，否则右表有重复键。

## 6. 重复与异常值

```r
# 重复记录
df |> janitor::get_dupes(id)

# 数值范围检查（用临床常识设界）
df |> filter(bili < 0 | bili > 50 | age < 18 | age > 110)

# 单一取值列（无信息，应删）
df |> select(where(~ n_distinct(.) == 1))
```

## 7. 缺失值初探（详细处理见 08）

```r
naniar::miss_var_summary(df)          # 每列缺失数/比例
df |> group_by(group) |> miss_var_summary()   # 缺失是否与分组相关
```

**先看缺失模式再决定方法**：完全随机缺失（MCAR）可完整案例分析，非随机缺失必须插补或做敏感性分析。

## 8. 清洗后的冻结

```r
saveRDS(df_clean, "data/derived/pbc_clean.rds")
```

后续所有分析读这个文件，不再重复清洗——**保证所有分析基于同一份数据版本**。
