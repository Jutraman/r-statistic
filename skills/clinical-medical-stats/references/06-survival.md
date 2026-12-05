# 06 · 生存分析

> 临床随访研究的核心方法。**有删失就必须用生存分析**，不能当二分类处理。

## 基本概念（先确认定义）

| 概念 | 定义 |
|---|---|
| 起点（time zero） | 入组 / 诊断 / 手术日——**必须明确** |
| 终点事件 | 死亡 / 进展 / 复发——**必须明确** |
| 删失 | 随访结束未发生事件、失访、死于其他原因 |
| 竞争风险 | 存在"阻止事件发生"的其他事件（如死于其他病则不可能再发生肾病进展） |

报告时必须写清：**随访起点、终点、删失规则、中位随访时间**。

## 构建 Surv 对象

```r
library(survival)

dat <- dat |> mutate(
  time  = as.numeric(difftime(last_visit, enroll_date, units = "days")),
  event = as.integer(status == "死亡")
)

surv_obj <- with(dat, Surv(time = time, event = event))
```

## Kaplan-Meier

```r
fit <- survfit(Surv(time, event) ~ group, data = dat)
summary(fit)                          # 中位生存 + CI
survdiff(Surv(time, event) ~ group, data = dat)   # log-rank
```

出版级图：

```r
library(survminer)

ggsurvplot(
  fit, data = dat,
  pval = TRUE, conf.int = TRUE, risk.table = TRUE, risk.table.height = .25,
  xlab = "随访时间（天）", ylab = "生存概率", legend.title = "组别",
  palette = "jco", ggtheme = theme_bw()
)
```

`ggsurvfit` 更贴合 ggplot2 语法：

```r
ggsurvfit::survfit2(Surv(time, event) ~ group, data = dat) |>
  ggsurvfit::ggsurvfit() +
  ggsurvfit::add_confidence_interval() +
  ggsurvfit::add_risktable() +
  ggsurvfit::add_pvalue()
```

## Cox 比例风险

```r
cox <- coxph(Surv(time, event) ~ age + sex + bili + albumin, data = dat)
summary(cox)
exp(cbind(HR = coef(cox), confint(cox)))
```

**HR 解释**：HR = 1.5 表示该变量每增加 1 单位，**瞬时风险**升高 50%（不是生存率）。

### PH 假设检验（必做）

```r
zph <- cox.zph(cox)
print(zph)          # 任一 p < 0.05 → PH 不成立
plot(zph)           # 看残差是否随时间漂移
```

PH 不成立的处理：

```r
# 1) 分层 Cox（对违反 PH 的变量分层）
coxph(Surv(time, event) ~ age + bili + strata(sex), data = dat)

# 2) 时依系数（交互时间）
coxph(Surv(time, event) ~ age + bili + tt(bili), data = dat, tt = function(x, t, ...) x * log(t))

# 3) 改用加性模型 / RMST
```

## 竞争风险

**判据**：CKD 研究里"死亡"会阻止"进展到终末期"，这就是竞争事件。此时 1-KM 会**高估**累积发生率。

```r
library(cmprsk)

dat <- dat |> mutate(etype = factor(status, levels = c("删失","进展","死亡")))

# 累积发生函数（CIF）
cif <- cuminc(dat$time, dat$etype, group = dat$group)
plot(cif)

# Fine-Gray 亚分布风险模型
fg <- crr(dat$time, dat$etype, cov1 = model.matrix(~ age + bili, dat)[, -1],
          failcode = "进展", cencode = "删失")
summary(fg)
```

**报告选择**：
- 关心**病因/机制**（暴露如何影响事件发生机制）→ cause-specific Cox
- 关心**绝对风险/预测**（该患者 5 年发生概率）→ Fine-Gray + CIF

## RMST（非 PH 时的替代）

当 PH 不成立或曲线交叉，限制平均生存时间比 HR 更易解释：

```r
survRM2::rmst2(dat$time, dat$event, dat$group, tau = 365)
```
含义：在 τ 时间内，平均多存活多少天。

## 参数化模型

```r
fit <- flexsurv::flexsurvreg(Surv(time, event) ~ age + sex,
                             data = dat, dist = "weibull")
# 可输出任意时点的生存概率，适合预测模型
```

## Cox 结果森林图

```r
survminer::ggforest(cox, data = dat)     # 一步出版级森林图
```

## 累积风险

`survfit()` 对象里含 `cumhaz` 元素，不必自己算 1−S(t)：

```r
km <- survfit(Surv(time, event) ~ group, data = dat)
km$cumhaz          # 或 summary(km)$table 看各组
```

## 时依协变量（time-dependent covariates）

有些变量在随访中会变（如用药、并发症），**不能直接当基线变量加进 Cox**，
需要把数据重构成"计数过程/长格式"，用 `tmerge()` 拼接区间：

```r
# 概念流程（实际用法见 survival 包 tmerge vignette）
# 1) 基线数据 base：id, tstart, tstop, event
# 2) 事件数据 edata：id, time, 新变量值
# 3) dat2 <- tmerge(base, base, id = id, tstart = 0, tstop = futime,
#                   event = event(futime, status))
# 4) dat2 <- tmerge(dat2, edata, id = id, 用药 = tdc(用药起始时间))
# 5) coxph(Surv(tstart, tstop, event) ~ 用药 + ..., data = dat2)
```

**关键**：`Surv()` 变成三参数 `Surv(tstart, tstop, event)`，这才是时依分析的正确写法。

### tmerge 的权威语义（读 survival 包帮助页确认）

```r
tmerge(data1, data2, id = id, ..., tstart = , tstop = , options = )
```

`data1` 是主数据集（提供每人一行），`data2` 的其余参数提供新增内容。**第一次调用定义结构，后续调用叠加变量**。

四种操作：

| 操作 | 含义 |
|---|---|
| `newname = tdc(y, x, init)` | 时依协变量：在时间 y 之后，x 的新值生效。`x` 缺省时，事件前为 0、事件后为 1 |
| `newname = cumtdc(y, x, init)` | 累积计数（x 须为数值） |
| `newname = event(y, x)` | 事件标记（0/1），对应生存结局 |
| `newname = cumevent(y, x)` | 累积事件数 |

输出自动新增 `tstart`、`tstop`、`id` 三列；可用 `options(idname=, tstartname=, tstopname=)` 改名。

**默认 `tstart` 从 0 开始**——若事件时间 ≤ 0 会得到非法区间并报错。

### ⚠️ 静默丢弃：最危险的陷阱

`tmerge` 会把**时间窗之外**的记录直接丢掉，且**不报错**：

| 类型 | 含义 |
|---|---|
| `early` | 新时间早于该受试者的第一个区间 |
| `late` | 新时间晚于最后一个区间 |
| `gap` | 落在区间的空隙里 |
| `missid` | data2 的 id 在 data1 里找不到 |

只有 `within` 会被正常使用。**跑完必须查计数**：

```r
out <- tmerge(...)
attr(out, "tcount")     # 看各类型的条数；early/late/gap/missid 应接近 0
```

`missid` 不为 0 通常意味着 ID 类型不一致（因子 vs 字符 vs 数值）或前后空格。

### `na.rm` 的默认行为

默认 `na.rm = TRUE`：data2 中某行变量缺失时**忽略该行**，即沿用上一次的非缺失值
（"carry forward"）。若你想让缺失真实地产生 NA，需显式 `na.rm = FALSE`。

`options(delay = )` 可让时依变量的新值延迟生效（如药物需要洗脱期），细节见
`?tmerge` 与 survival 包的时依变量 vignette。

## 中位随访时间怎么报

- 用**反向 KM 法**（把"删失"当事件）比简单取平均更严谨
- 简单版：`median(dat$time[dat$event == 0])` 或 `summary(survfit(Surv(time, 1-event) ~ 1))`

## 常见错误

| 错误 | 后果 | 正确 |
|---|---|---|
| 有删失却用 logistic | 丢失随访信息、偏倚 | Cox/KM |
| 忽略竞争风险 | 1-KM 高估发生率 | CIF + Fine-Gray |
| 不做 PH 检验就报 HR | HR 无效 | `cox.zph` |
| 起点定义不一致 | 幸存者偏倚 | 统一 time zero |
| 样本量按 Cox 却按 logistic 算 | 检验力不足 | 事件数 ≥ 10×变量数 |
| 图上不标风险人数 | 长尾区不可信 | 加 risk table |

## 样本量（Cox）

粗略规则：**事件数 ≥ 10 × 自变量个数**。事件数不足时优先减少变量，而非延长随访。
