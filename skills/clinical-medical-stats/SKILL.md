---
name: clinical-medical-stats
description: 临床医学统计 + R 工程 + 机器学习的一体化技能包。覆盖：数据清洗与编码、基线表(Table 1)、检验选择、回归、生存分析、临床预测模型(列线图/ROC/校准/DCA)、缺失插补、因果推断与倾向性评分、Meta 分析、诊断准确性、标准化率；纵向/重复测量(GEE/混合模型)、复杂设计与整群随机；R 工程(测试/调试/性能/并行/包开发/CI)；Shiny 与 API 交付；tidymodels 机器学习全流程与临床 ML 专题(不平衡/小样本/SHAP/TRIPOD+AI)；STROBE/TRIPOD 报告规范。当任务涉及临床数据的统计分析、R 代码编写与工程化、统计方法选择、预测/机器学习建模或论文统计撰写时使用。
license: 内容为原创整理，引用资源版权归原作者
---

# 临床医学统计 · R 技能包（Clinical Medical Statistics in R）

> 版本 v1.0 · 2026-12-06 · 面向：临床医生 / 医学科研人员 / 医学数据科学初学者
> 定位：把「一份临床数据」变成「一篇能过审稿的统计结果」的**可复用方法论 + 可运行代码**

## 这个技能解决什么问题

临床科研里最常见的失败不是不会写代码，而是**方法选错**：该用 Cox 的用了 logistic、连续变量硬切成两组、缺失值直接删、多组比较不做校正、模型没做校准就报 C-index。审稿人一眼看穿，返修甚至拒稿。

本技能把这条链路固化成可检查的流程：

```
数据 → 清洗编码 → 描述/表1 → 方法选择 → 建模 → 内部验证 → 报告
        ↓                                      ↓
     缺失处理                            校准/区分度/DCA
```

## 何时使用

| 场景 | 入口 |
|---|---|
| 拿到一份临床数据，不知从哪下手 | `references/01-workflow-engineering.md` |
| 数据要清洗、变量要编码、宽表要转长表 | `references/02-data-prep.md` |
| 要出基线表（Table 1）投稿 | `references/03-table1-baseline.md` |
| 不确定该用 t 检验还是秩和、卡方还是 Fisher | `references/04-descriptive-inference.md` |
| 做 logistic / 线性 / 有序回归 | `references/05-regression.md` |
| 有随访时间与结局（含竞争事件） | `references/06-survival.md` |
| 建临床预测模型（列线图/ROC/校准/DCA） | `references/07-prediction-model.md` |
| 有缺失值、要做敏感性分析 | `references/08-missing-sensitivity.md` |
| 要写方法学段落、按 STROBE/TRIPOD 报告 | `references/09-reporting-standards.md` |
| 代码风格与工程质量 | `references/10-style-quality.md` |
| **分类变量编码（哑变量/偏差/多项式）** | `references/11-encoding-contrasts.md` |
| **因果推断 / 倾向性评分（PSM、IPTW、重叠加权）** | `references/12-causal-inference.md` |
| **Meta 分析（合并/异质性/预测区间）** | `references/13-meta-analysis.md` |
| **诊断试验准确性（Se/Sp/PPV/NPV/LR）** | `references/14-diagnostic-accuracy.md` |
| 同一患者多时点随访 | `references/15-longitudinal-models.md` |
| 多中心 / 整群随机 / 抽样调查 | `references/16-complex-designs.md` |
| 写测试、调试、性能、打包、CI | `references/17-r-engineering.md` |
| 做交互工具或给系统提供模型接口 | `references/18-shiny-api.md` |
| 用 tidymodels 做机器学习 | `references/19-machine-learning.md` |
| 临床 ML 专题（不平衡/小样本/SHAP） | `references/20-clinical-ml.md` |
| **非劣效/等效试验、ITT vs PP** | `references/21-clinical-trials.md` |
| **亚组分析与效应修饰** | `references/22-subgroup-analysis.md` |
| **结局的定义与切点（T 值、eGFR、BMI…）** | `references/23-outcome-definitions.md` |
| **要做表型分型/无监督聚类** | `references/24-phenotyping-clustering.md` |
| **选哪个聚类算法（K-means/DBSCAN/GMM…）** | `references/26-clustering-algorithms.md` |
| **降维：PCA/EFA/t-SNE/UMAP/MCA/FAMD** | `references/27-dimensionality-reduction.md` |
| **聚类评估与 K 选择** | `references/28-cluster-validation.md` |
| **CKD 骨代谢（MBD）指标面板与数据坑** | `references/25-ckd-mbd-panel.md` |
| 找书 / 找包 / 找视频 | `catalog/books.md`、`catalog/packages.md`、`catalog/videos.md` |

## 核心决策树（先定方法，再写代码）

### -1. 先把结局定义钉死

```
你的结局有公认的标准化定义吗？（骨质疏松 T≤−2.5、CKD eGFR<60、贫血 Hb 阈值…）
├── 有 → 照用，方法学里写出处（ref 23）
│   └── 同时报连续变量的分析，别只报切点分类
└── 没有 → 自定义必须说明依据，并在局限里讨论
```

⚠️ 结局定错，后面全白做。见 `references/23-outcome-definitions.md`。

### 0. 先看数据结构（决定用哪套方法）

```
观测之间独立吗？
├── 不独立：同一患者多时点 ──────────→ ref 15（GEE / 混合模型）
├── 不独立：同一中心/整群 ──────────→ ref 16（复杂设计 / 混合模型）
└── 独立 ────────────────────────────→ 继续往下

你是在"解释"还是在"预测"？
├── 解释（要报调整 OR/HR）──────────→ 统计建模：ref 05 / 07（rms 体系）
└── 预测（要最高精度）──────────────→ 机器学习：ref 19 / 20（tidymodels）
                                       注意：临床数据上 ML 未必优于 LR
```

### 0.5 如果这是**干预性研究**（RCT）

```
优效 / 非劣效 / 等效？     ← 完全不同的假设与样本量公式（ref 21）
├── 非劣效：H0 是"有劣效"，界值 δ 必须有历史依据
└── 优效试验 p>0.05 ≠ 等效

要做亚组分析吗？
└── 必须用**交互检验**，不能比较各亚组 p 值（ref 22）
```

### 0.8 如果你要做「表型分型」（无监督）

```
你有预设分组吗？
├── 有 → 用预设分组做有监分析
└── 没有 → 无监督聚类（ref 24），但先答三个问题：
    ① 变量有冗余吗？（共线变量会重复计权 —— CKD 面板实测肾功能 4 重表达）
    ② 样本量够吗？（每变量 10–20 例是底线；46 例最多 6–8 个变量）
    ③ 有稳定性证据吗？（Bootstrap Jaccard / 跨算法 ARI，缺一不可）
    ④ 簇形状是凸的吗？→ 非凸要用 DBSCAN/谱聚类（ref 26）
    ⑤ 变量超过 10 个？→ 先降维看清楚（ref 27）
```

⚠️ 聚类"分出来了"≠"分得对"。见 `references/24-phenotyping-clustering.md`。

### 1. 结局变量是什么类型？

```
结局
├── 连续变量 ──────────────→ 线性回归 / 混合模型（纵向）
├── 二分类 ────────────────→ logistic 回归
│   └── 有随访时间 + 删失 ──→ Cox 或 logistic（按时点）★ 见下
├── 有序多分类 ────────────→ 有序 logistic（比例优势）
├── 无序多分类 ────────────→ 多项 logistic
├── 计数 / 率 ─────────────→ Poisson / 负二项（过离散时）
├── 生存时间（事件+时间）──→ Cox 比例风险
│   ├── 竞争事件存在 ──────→ Fine-Gray 或 cause-specific Cox
│   ├── PH 假设不成立 ─────→ 分层 Cox、时依系数、Aalen 加性模型
│   └── 只想报组间差异 ────→ RMST（限制平均生存时间）
└── 重复测量 ──────────────→ GEE（群体效应）/ 混合模型（个体效应）
```

**最常见的选错**：有随访 + 删失却用 logistic。判据是——**你的结局有没有"随访了 3 年没死"这种人不算事件的情况？** 有 → 必须用生存分析，删失信息不能丢。

### 2. 自变量怎么处理？

```
连续变量
├── 线性关系成立 ──────────→ 直接入模
├── 怀疑非线性 ────────────→ RCS（限制性立方样条，3–5 节点）
└── 临床要分组 ────────────→ 尽量不切；必须切时用公认切点并说明理由
```

⚠️ **禁止**：把连续变量按中位数/三分位任意切成组再建模——人为制造信息损失和"最优切点"的 p 值操纵。除外部公认阈值（如 eGFR 60、BMI 25）外，一律优先用连续形式 + RCS。

### 3. 数据是观察性的，怎么做混杂控制？

```
第一步：画 DAG（dagitty），让图决定"该调整什么"
  ├── adjustmentSets() 给出最小充分调整集
  ├── isAdjustmentSet() 验证你的方案
  └── 绝不能调整：碰撞点（住院/检查/失访）、暴露后的中介

第二步：你要估什么效应？
├── 只是想"调整后的关联" ──────────→ 多因素回归（把混杂放进模型）
├── 想估"处理效应"，且已测量混杂齐全 ─→ 倾向性评分
│   ├── 样本量充足、要直观展示平衡 ──→ PSM（MatchIt + cobalt）
│   ├── 不想丢样本 ──────────────────→ IPTW（注意极端权重）
│   └── PS 重叠差 / 要最稳 ──────────→ 重叠加权 ATO（权重天然有界）★
└── 怀疑有未测量混杂 ────────────────→ IV / DID / RDD（本 skill 不覆盖）
```

⚠️ 无论哪种方法，都要报告**残余混杂**这一局限。详见 `references/12-causal-inference.md`。

### 4. 变量筛选怎么做？

```
样本量足够（EPV ≥ 10）→ 全模型（full model）优先，避免 stepwise
样本量不足          → 预先设定候选变量（临床知识 + 单因素 p<0.1 仅作初筛）
高维（变量 > 事件/10）→ Lasso / 惩罚回归 + 内部验证
```

⚠️ **stepwise 是审稿雷区**：它导致系数偏倚、CI 过窄、p 值失真。若必须用，须在方法里声明并在验证集中重估。

### 5. 模型怎么评价？（预测模型必做三件套）

| 维度 | 指标 | 工具 |
|---|---|---|
| 区分度 | AUC / C-index | `pROC`、`rms::validate` |
| 校准 | 校准曲线、Hosmer-Lemeshow、校准斜率 | `rms::calibrate`、`dcurves` |
| 临床效用 | DCA 决策曲线 | `dcurves`、`rmda` |
| 增值 | NRI / IDI | `nricens`、`survIDINRI` |
| 内部验证 | Bootstrap 乐观度校正 | `rms::validate`、`boot` |

**只报 AUC 不报校准 = 不合格的预测模型论文。**

## 标准工作流与模板索引

```
00-setup.R       项目骨架、依赖、路径          → templates/00-setup.R
01-clean.R       导入 → 类型 → 编码 → 缺失     → templates/01-clean.R
02-table1.R      基线表 + 组间比较             → templates/02-table1.R
03-regression.R  主分析模型 + 结果表           → templates/03-regression.R
04-survival.R    KM + Cox + PH 检验            → templates/04-survival.R
05-prediction.R  列线图 + ROC + 校准 + DCA     → templates/05-prediction.R
06-report.qmd    Quarto 报告，图表自动生成      → templates/06-report.qmd
07-contrasts.R   分类变量编码对比（看清系数含义） → templates/07-contrasts.R
08-causal.R      DAG 定调整集 → PS 估计 → 平衡诊断 → templates/08-causal.R
09-meta.R        Meta 合并 + 异质性 + 预测区间 + 森林图 → templates/09-meta.R
10-diagnostic.R  诊断准确性 + 患病率影响 + ROC 切点 → templates/10-diagnostic.R
11-bootstrap.R   Bootstrap CI（偏态/复杂统计量/校准斜率）→ templates/11-bootstrap.R
12-samplesize.R  样本量：Riley 法 / 两组比较 / 诊断精度 → templates/12-samplesize.R
13-longitudinal.R GEE vs 混合模型 + ICC + 工作相关结构 → templates/13-longitudinal.R
14-complex-survey.R 设计效应/有效样本量/svyglm/整群随机 → templates/14-complex-survey.R
15-testing.R     testthat 测试 + 断言 + 可追溯 nrow  → templates/15-testing.R
16-ml-tidymodels.R 拆分→配方→CV→调参→SHAP → templates/16-ml-tidymodels.R
17-trials-subgroup.R 非劣效样本量 + 交互检验 + 森林图 → templates/17-trials-subgroup.R
19-phenotyping.R 表型分型：冗余检查→GMM→稳定性→亚型画像 → templates/19-phenotyping.R
20-clustering-algorithms.R 7 种算法对比 + linkage + DBSCAN 敏感 + 共识 → templates/20-clustering-algorithms.R
21-dimensionality-reduction.R PCA/EFA/MDS/t-SNE/UMAP/MCA/FAMD → templates/21-dimensionality-reduction.R
18-shiny-api.R   计算器/API（含 testServer 验证）→ templates/18-shiny-api.R
```

**另有 18-shiny-api 的参考代码**（见 `references/18-shiny-api.md`，含 testServer 与 plumber 片段）。

**核心主线（00→06）**：任何项目都走这 7 步。

**按需分支**：
| 分支 | 模板 |
|---|---|
| 编码方案要看清系数含义 | 07 |
| 观察性数据要做因果 | 08 |
| 要做 Meta 分析 | 09 |
| 要做诊断准确性 | 10 |
| 要给统计量算 CI | 11 |
| 研究设计阶段算样本量 | 12 |
| 有纵向/重复测量 | 13 |
| 有多中心/整群设计 | 14 |
| 要保证代码可信 | 15 |
| 要用机器学习 | 16 |

每步的产物落 `output/`，文件名 `主题_YYYYMMDD.ext`；脚本可**从零整体重跑**。

## 不可妥协的质量门（每次交出结果前自查）

- [ ] 结局定义有**出处**（指南名称 + 年份），不是"我们定义为"
- [ ] 结局定义、随访起点/终点、删失规则写清楚（TRIPOD 要求）
- [ ] 连续变量没被随意二分化；分组有外部依据或明确说明
- [ ] 缺失比例已报告，缺失机制已讨论，未直接 `na.omit()` 了事
- [ ] 多组比较做了多重校正（`emmeans`/`multcomp`），或声明为探索性
- [ ] 回归报告 **效应量 + 95% CI**，不只报 p 值
- [ ] 生存分析做了 **PH 假设检验**（`cox.zph`）
- [ ] 预测模型做了**校准**与**内部验证**（Bootstrap ≥ 500 次）
- [ ] 样本量/EPV 已核对，未过拟合还硬报性能
- [ ] 图：坐标轴有单位、配色考虑色盲、导出 300 dpi
- [ ] 代码可重跑，不含 `setwd()` 与绝对路径
- [ ] **纵向/聚类数据**：说明了相关结构（GEE 的工作相关矩阵 / 混合模型的随机效应），并报 ICC 或 DEFF
- [ ] **机器学习**：检查过数据泄漏（AUC>0.95 先怀疑）；预处理在每折内完成；测试集只用一次
- [ ] **可解释性**：若用 SHAP，明确它不是因果
- [ ] **非劣效/等效试验**：写明设计类型、界值 δ 及其依据；ITT 与 PP 都报
- [ ] **亚组分析**：用交互检验而非比较 p 值；事后亚组标为探索性
- [ ] **聚类分型**：报变量冗余检查、最小簇占比、稳定性（Bootstrap Jaccard / ARI）
- [ ] **聚类标签**：按临床变量排序命名（否则"Cluster 1"含义会漂移）
- [ ] **聚类评估**：报 K 的确定依据 + 至少一个稳定性数值 + 最小簇占比（<5% 不可信）
- [ ] **降维**：PCA 前已标准化；t-SNE/UMAP 未用于解释方差

## 常用最小包集

```r
# 数据
tidyverse, janitor, haven, readxl
# 表与报告
gtsummary, flextable, gt, quarto, patchwork, ggsci
# 统计
rms, survival, survminer, pROC, cmprsk, emmeans, effectsize
# 缺失
mice, naniar
# 预测/验证
dcurves, boot, riskRegression, pmsampsize
# 因果
dagitty, MatchIt, cobalt, PSweight
# 纵向 / 复杂设计
lme4, geepack, survey, performance
# Meta / 诊断
meta, epiR
# 表型分型（无监督）
mclust, cluster, fpc, factoextra, lcmm
# 聚类算法全谱
dbscan, e1071, kernlab, kohonen, NbClust, clValid
# 降维
FactoMineR, psych, umap, Rtsne, NMF, MASS
# 机器学习
tidymodels, ranger, glmnet, xgboost, themis, shapviz
# 工程
testthat, profvis, future, furrr, renv
# 交付
shiny, plumber
```

完整清单与用途见 `catalog/packages.md`（189 项，均已实测）。

## 学习记录与外部记忆

```
sessions/
├── INDEX.md                  # 399 项资源的学习进度（☐未学 / ◐读结构 / ☑已学）
├── KNOWLEDGE.md              # 蒸馏知识库：阈值、函数陷阱、代码签名
└── YYYY-MM-DD_batchNN.md     # 每批的学习记录：增量知识 + 落地位置
```

**先读 `COMPLETENESS.md`**——它说清了本 skill 覆盖什么、不覆盖什么、验证到什么程度。

`KNOWLEDGE.md` 是**性价比最高的文件**——里面全是"踩过才知道"的硬事实
（`glm` 删 NA 导致长度不匹配、`MASS::select` 掩盖 `dplyr::select` 等）。
新人上手先读它，能省掉大量试错。

## 参考文档全表（20 篇）

| # | 主题 | 一句话 |
|---|---|---|
| 01 | 工作流与工程化 | 项目骨架、renv、可重跑 |
| 02 | 数据准备 | 导入、类型、编码、宽长表、合并 |
| 03 | 基线表 Table 1 | gtsummary / compareGroups / finalfit |
| 04 | 描述与推断 | 检验选择、效应量、Bootstrap、标准化率 |
| 05 | 回归 | 线性/logistic/有序/多项/泊松、结果表 |
| 06 | 生存分析 | KM / Cox / 竞争风险 / RMST / 时依 |
| 07 | 预测模型 | 列线图/ROC/校准/DCA/C-index/NRI/样本量 |
| 08 | 缺失数据 | MCAR/MAR/MNAR、MICE、CCA 等价性 |
| 09 | 报告规范 | STROBE/TRIPOD、术语纠正、图表规范 |
| 10 | 代码风格与质量 | 命名、结构、错误处理 |
| 11 | 分类变量编码 | 哑变量/偏差/多项式 |
| 12 | 因果推断 | DAG、PSM、IPTW、重叠加权 |
| 13 | Meta 分析 | 合并、异质性、预测区间 |
| 14 | 诊断准确性 | Se/Sp/PPV/NPV/LR、患病率影响 |
| **15** | **纵向与重复测量** | GEE vs 混合模型、ICC、收敛问题 |
| **16** | **复杂设计与整群随机** | DEFF、有效样本量、svyglm |
| **17** | **R 工程能力** | 测试、调试、性能、并行、包开发、CI |
| **18** | **Shiny 与 API** | 计算器、模型接口、部署与合规 |
| **19** | **机器学习全流程** | tidymodels、调参、数据泄漏 |
| **20** | **临床机器学习专题** | 不平衡、小样本、SHAP、TRIPOD+AI |
| **21** | **临床试验统计** | 非劣效/等效、界值、ITT vs PP、期中分析 |
| **22** | **亚组分析** | 交互检验、森林图、可信度判据 |
| **23** | **临床结局定义** | T 值/eGFR/BMI/贫血等标准定义与切点纪律 |
| **24** | **临床表型分型** | 无监督聚类、K 选择、标签交换、稳定性、LCMM |
| **25** | **CKD-MBD 指标面板** | 18 项骨代谢指标、共线结构、46 例的现实约束 |
| **26** | **聚类算法全谱** | K-means/PAM/层次/GMM/DBSCAN/谱/共识，含选型依据 |
| **27** | **降维与可视化** | PCA/EFA/MDS/t-SNE/UMAP/MCA/FAMD/CA |
| **28** | **聚类评估与 K 选择** | 内部/外部指标、稳定性、最小簇占比 |

## 与其他资源的关系

- **教材**：`catalog/books.md`（193 本，含中英文与官方文档）。核心三本：阿越《R语言实战医学统计》（中文操作）、Epi R Handbook（英文速查）、Regression Modeling Strategies（方法学权威）。
- **视频**：`catalog/videos.md`（17 项）。
- **验证记录**：`VERIFICATION.md` —— 每个链接的实测状态与统计口径。

## 使用纪律

1. **方法先于代码**：先在决策树里定位，再打开模板改写。
2. **对照真实数据**：模板用 `survival::pbc` 演示，替换成你的数据时必须重跑每一步。
3. **不确定就问**：统计假设拿不准时，先查 `references/` 对应章节，再查 Epi R Handbook，最后才问 AI——且要求解释而不是给答案。
4. **别把 p<0.05 当结论**：临床意义、效应大小、置信区间、外部可推广性，四者缺一不可。
