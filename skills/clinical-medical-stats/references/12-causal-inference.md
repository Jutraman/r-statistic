# 12 · 因果推断与倾向性评分

> 来源：阿越《R语言实战医学统计》ch36–38 + FIMD + Causal Inference: What If
> 为什么重要：临床数据几乎都是**观察性**的。不做混杂控制，"A 药比 B 药好"这句话根本站不住——你比较的可能只是两组病人的基线差异。

## 1. 先想清楚：你要估的是什么效应？

| 目标 | 含义 | 适用 |
|---|---|---|
| **ATE**（平均处理效应） | 全人群如果都接受治疗 vs 都不接受的平均差异 | 政策/指南层面决策 |
| **ATT**（处理组平均效应） | 实际接受治疗的那部分人，治疗带来的效应 | "该不该给这类病人用" |
| **ATO**（重叠人群效应） | 两组都有机会接受治疗的那部分人（PS 分布重叠区） | **观察性研究最稳**，权重天然有界 |

**这不是学术细节**——不同目标对应不同的加权公式，报出来的数字不一样。

## 2. 混杂控制的三条路线

| 方法 | 做法 | 优点 | 缺点 |
|---|---|---|---|
| **回归调整** | 把混杂放进模型 | 简单、保留全部样本 | 依赖函数形式；外推风险 |
| **倾向性评分匹配（PSM）** | 按 PS 匹配，再比较 | 直观、平衡可检验 | 丢弃未匹配样本、样本量损失 |
| **倾向性评分加权（IPTW/重叠）** | 按 PS 加权 | **保留全部样本**、可查平衡 | 极端权重不稳 |

> 阿越书中的提醒值得记住：**控制混杂的方法很多，不要拘泥于 PSM**。协方差分析、多因素回归、标准化都能做。PSM 不是"更高级"，只是另一种选择。

## 2.5 先画 DAG：决定"该调整什么"（dagitty）

**这是整章最重要的一节。** 临床研究最常见的错误不是方法选错，而是**"把所有基线变量都放进模型"**。
在没有因果图的情况下调整，可能引入比不调整更严重的偏倚。

### 2.5.1 为什么"调整一切"是错的

DAG（有向无环图）里有三种路径：

| 结构 | 形态 | 调整后 |
|---|---|---|
| **链（chain）** | A → M → Y | **阻断**混杂，必要 |
| **分叉（fork）** | A ← C → Y | **阻断**混杂，必要（C 就是混杂因素） |
| **碰撞（collider）** | A → K ← Y | **打开**虚假路径，**绝不能调** ⚠️ |
| 对撞的下游 | A → K ← Y → D | 调 D 同样打开偏倚（M-bias 类） |

**碰撞点偏倚**（collider bias / Berkson's bias）在临床上极常见：
- 只研究"住院病人"（住院同时受暴露和结局影响 → 住院是碰撞点）
- 调整"是否做过某检查"（检查与否取决于病情）
- 只分析"完成随访者"（失访是碰撞点）

### 2.5.2 用 dagitty 自动算调整集

```r
library(dagitty)

# 用 DAG 语法描述你的因果假设
g <- dagitty("dag {
  age -> ckd;    age -> death
  sex -> ckd;    sex -> death
  ckd -> death
  ckd -> hosp;   death -> hosp      # hosp 是碰撞点
}")

# 最小充分调整集
adjustmentSets(g, exposure = "ckd", outcome = "death")
#> { age, sex }
```

### 2.5.3 检验某组变量是否合法

```r
isAdjustmentSet(g, c("age", "sex"),        exposure = "ckd", outcome = "death")  # TRUE
isAdjustmentSet(g, c("age", "sex", "hosp"), exposure = "ckd", outcome = "death")  # FALSE
```

**实测输出**（dagitty 0.3.4）：调整碰撞点 `hosp` 会被正确判定为**无效调整集**。
这就是"该不该调整某个变量"的客观依据——不用争论，让 DAG 回答。

### 2.5.4 还能做两件有用的事

```r
# ① 列出 DAG 蕴含的可检验独立关系（用于数据检验 DAG 是否可信）
impliedConditionalIndependencies(g)
#> age _||_ hosp | ckd, deth
#> age _||_ sex
#> hosp _||_ sex | ckd, deth

# ② 可视化（也可用网页版 https://www.dagitty.net/）
plot(graphLayout(g))
```

### 2.5.5 临床 DAG 的最小清单

画 DAG 时至少要问自己：

1. **暴露 → 结局**的直接路径是什么？
2. 哪些变量**同时影响暴露和结局**？（→ 混杂，必须调整）
3. 哪些变量**只受暴露和结局影响**？（→ 碰撞点，不能调整）
4. 哪些变量在**暴露之后、结局之前**？（→ 中介，调整会掩盖总效应）
5. 有没有**未测量的混杂**？（→ 写进局限）

**中介变量特别要注意**：调整中介会得到"直接效应"而非"总效应"。若你想报总效应（如"用药对死亡的总影响"），**不要调整发生在暴露之后的变量**。

### 2.5.6 写进论文

> 我们基于临床先验构建因果图（附图 S1，dagitty），据此确定最小充分调整集为年龄、性别、
> 基线 eGFR、白蛋白。住院状态作为碰撞点未纳入调整。分析使用 dagitty 0.3.4 计算调整集。

有这张图，审稿人就不会问"为什么选这些变量"。

## 3. 倾向性评分匹配（PSM）

### 3.1 计算 PS

```r
library(MatchIt)

# distance 指定 PS 的算法
m.out <- matchit(
  Smoke ~ Age + Gender,          # 处理变量 ~ 混杂因素
  data = dat,
  distance = "logit",            # logit（默认）/ gam / rpart / nnet
  method   = "nearest",          # nearest / exact / full / optimal / cardinality
  ratio    = 1,                  # 1:1
  replace  = FALSE,              # 无放回
  caliper  = 0.2                 # 卡钳：PS 标准差的 0.2 倍（常用）
)
summary(m.out)
```

**PS 本身可以是任何模型输出的概率**——随机森林、GAM、甚至外部给的分数都行：

```r
rf <- randomForest::randomForest(factor(Smoke) ~ Age + Gender, data = dat)
dat$ps_rf <- predict(rf, type = "prob")[, "1"]
matchit(Smoke ~ Age + Gender, data = dat, distance = dat$ps_rf)
```

### 3.2 匹配方法怎么选

| method | 含义 | 何时用 |
|---|---|---|
| `nearest` | 最近邻（默认） | 最常用，需配 caliper |
| `exact` | 精确匹配 | 分类变量完全一致才配 |
| `optimal` | 全局最优配对 | 比贪婪最近邻平衡更好 |
| `full` | 全匹配（每个处理组个体都配上） | 处理组小、对照组充裕 |
| `cardinality` | 基数匹配 | 多分类处理 |

**caliper 必须设**：不设卡钳的最近邻匹配会强行配上差异很大的个体，产生"坏匹配"。
常用 0.2 × SD(logit PS)。

### 3.3 平衡性检验（这一步比匹配本身更重要）

```r
library(cobalt)
bal.tab(m.out, m.threshold = 0.1, un = TRUE)   # un=TRUE 同时显示匹配前
love.plot(m.out, thresholds = c(m = 0.1))      # 可视化
```

### 3.4 判据（关键数字）

| 指标 | 判据 | 说明 |
|---|---|---|
| **SMD**（标准化均数差） | **< 0.1 理想；< 0.25 可接受** | 不看 p 值！ |
| **VR**（方差比） | 越接近 1 越好；**> 2.0 或 < 0.5 为严重失衡** | 常被忽略，但很重要 |
| 统计检验（t/卡方） | 可参考，但**没有统一标准** | 匹配后样本小，检验力低，p>0.05 不代表平衡 |

⚠️ **不要用匹配后的 p 值论证平衡**：匹配后样本量减少，检验力下降，p>0.05 很容易出现，
这与"协变量平衡"不是一回事。**SMD 与 VR 才是公认判据。**

### 3.5 取出匹配数据做后续分析

```r
mdata <- match.data(m.out)

# 配对数据的结局分析：需考虑配对结构
library(survival)
coxph(Surv(time, event) ~ Smoke + strata(subclass), data = mdata, weights = weights)
```

⚠️ **匹配后的分析不是普通回归**：要处理配对/分层结构（`strata(subclass)`）和权重。
直接对 `mdata` 跑 `glm` 会低估标准误。

## 4. 倾向性评分加权（IPTW）

### 4.1 经典 IPTW（目标：ATE）

```r
ps_fit <- glm(treat ~ age + sex + bili + albumin, data = dat, family = binomial)
dat$ps <- fitted(ps_fit)

# 处理组权重 1/ps；对照组权重 1/(1-ps)
dat <- dat |> mutate(
  w_iptw = ifelse(treat == 1, 1 / ps, 1 / (1 - ps))
)

# 加权回归（必须用稳健标准误）
library(survey)
des <- svydesign(ids = ~1, weights = ~w_iptw, data = dat)
svyglm(event ~ treat + age + sex, design = des, family = quasibinomial())
```

⚠️ **权重不稳**：PS 接近 0 或 1 的个体会得到极大权重，主导整个估计。
处理办法：截断（如 1%/99% 分位）、稳定化权重，或改用**重叠权重**。

### 4.2 重叠加权（目标：ATO）★ 观察性研究推荐

```r
# 处理组权重 (1 - ps)；对照组权重 ps
dat <- dat |> mutate(
  w_ato = ifelse(treat == 1, 1 - ps, ps)
)
```

**为什么重叠加权更稳**：
- 权重**天然有界**（0 到 1 之间），不需要截断，不会出现极端权重
- 估计的是"两组都有可比机会"的人群效应，外推性更好
- 在 PS 分布重叠差时，自动把权重压向重叠区

```r
library(PSweight)
PSweight(ps.formula = treat ~ age + sex + bili,
         yname = "event", data = dat,
         weight = "overlap")     # 多分类也支持
```

### 4.3 加权后的平衡诊断

```r
# cobalt 直接支持加权对象
bal.tab(ps_fit, treat = dat$treat, weights = dat$w_iptw,
        method = "weighting", m.threshold = 0.1)
```

## 5. 三种估计量的对照

| 方法 | 目标人群 | 处理组权重 | 对照组权重 | 权重上界 |
|---|---|---|---|---|
| IPTW | 全人群（ATE） | 1/ps | 1/(1−ps) | **无界** ⚠️ |
| ATT 加权 | 处理组 | 1 | ps/(1−ps) | 无界 |
| **重叠加权** | 重叠人群（ATO） | 1−ps | ps | **≤1** ✅ |

## 6. 必须警惕的坑

| 坑 | 后果 | 应对 |
|---|---|---|
| **调整碰撞点**（住院、检查、失访） | **引入偏倚，比不调整更糟** | 先画 DAG，`isAdjustmentSet()` 验证 |
| 调整暴露之后的中介 | 得到直接效应，却当总效应报 | 想报总效应就不要调中介 |
| 把"结局"放进 PS 模型 | 破坏因果结构、引入偏倚 | PS 模型**只放混杂**，绝不放结局 |
| 只匹配不查平衡 | 匹配可能完全失败 | `bal.tab` + `love.plot` 必须看 |
| 用匹配后 p 值论证平衡 | 检验力不足导致假"平衡" | 用 SMD/VR |
| 匹配后直接普通回归 | 标准误被低估 | 分层/聚类稳健标准误 |
| 极端权重不处理 | 估计被少数个体主导 | 截断或改重叠权重 |
| 丢弃未匹配样本后不报告 | 结果外推性被掩盖 | 报告匹配前后样本量、未匹配者特征 |
| 声称"PSM 消除了混杂" | 只能控制**已测量**的混杂 | 明确写"残余混杂"局限 |
| 用 PS 做"校正"却按普通回归解读 | 系数含义不同 | 加权/匹配后按各自框架解读 |

## 7. 报告模板

> 为控制混杂，我们采用倾向性评分匹配。倾向性评分通过多因素 logistic 回归估计，
> 协变量包括年龄、性别、基线 eGFR、白蛋白、合并糖尿病（依据临床先验选定，见附录 DAG）。
> 采用 1:1 无放回最近邻匹配，卡钳值设为 0.2 × logit(PS) 的标准差。
> 匹配后共 XX 对纳入分析。所有协变量的标准化均数差（SMD）均 < 0.1，方差比在 0.6–1.7 之间
> （附表 S1，图 S1）。生存分析采用按匹配对分层的 Cox 模型。
> **局限**：倾向性评分仅能控制已测量的混杂因素，未测量混杂（如生活方式、依从性）可能仍存在。

## 8. 与工具变量、DID 的关系

PSM/IPTW 处理的是"**可观测混杂**"。若能找到**工具变量**（与处理相关、与结局仅通过处理相关）
可用 IV 处理未观测混杂；有**政策/时间断点**可用双重差分（DID）；有**阈值规则**可用断点回归（RDD）。

这些超出本 skill 当前范围，但知道边界很重要：**PSM 不是万能的因果解决方案**。
