# 学习进度索引

> **外部记忆**：记录全部资源的层级与学习状态，避免上下文丢失导致重复学习或遗漏。
> 状态：`☑` 已学且有落地产出 ｜ `◐` 已读结构 ｜ `☐` 未学 ｜ `—` 索引档（不深读）
> 批次详情见 `YYYY-MM-DD_batchNN.md`；蒸馏知识见 `KNOWLEDGE.md`。

## 分层口径（为什么不是 407 项都要学）

| 层 | 含义 | 处理方式 | 数量 |
|---|---|---|---|
| **T1 临床核心** | 直接服务临床统计与预测建模 | 精读：结构 + 关键章 + 代码 | 9 |
| **T2 方法学** | 对临床建模有直接价值（因果/插补/预测/Meta） | 选读相关章 | 41 |
| **T3 通用 R** | R 语言与工程能力 | 浏览 + 抽查一章 | 39 |
| **T4 索引档** | 门户/期刊/其他语种译本/非临床领域 | **不深读**，仅作索引 | 110 |
| 包与视频 | 179 CRAN 包 + 12 官网 + 17 视频 | **按需查**，不按"学习"计 | 208 |

**真正需要学的教材：89 本**（T1+T2+T3）。其余 110 本与 208 个包/视频属查阅型资源。

## 进度

| 指标 | 值 |
|---|---|
| 已学（有落地产出） | **9** |
| 教材有效进度 | **9/89** ≈ 10% |
| 已完成批次 | 18 |

### 批次记录

| 批次 | 重点 | 状态 |
|---|---|---|
| batch01 | Epi Handbook、阿越两本、dcurves、gtsummary | ✅ |
| batch02 | Health Data Science、Harrell 自查清单、finalfit、mice | ✅ |
| batch03 | 阿越预测模型 4 章、survival tmerge | ✅ |
| batch04 | FIMD、阿越 PSM/PSW；修复 catalog 漏收 RMS/FIMD | ✅ |
| batch05 | dagitty DAG、全模板端到端跑通 7/7 | ✅ |
| batch06 | meta 包实测、T1–T4 分层归档 | ✅ |
| batch07 | The Effect 因果路径、Epi 标准化率、技能包可移植化 | ✅ |
| batch08 | epiR 诊断准确性、LR vs PPV 的患病率实测 | ✅ |
| batch09 | Advanced R 错误处理、SKILL 一致性审校、收尾口径 | ✅ |
| batch10 | Handbook of Biological Statistics：卡方 vs 精确检验的真实分歧（推翻原有建议） | ✅ |
| batch11 | boot 包 Bootstrap：5 种区间实测、返回布局坑、R 敏感性 | ✅ |
| batch12 | 收尾验证：全量跑通、完整性声明、目标评估 | ✅ |
| batch13 | 预测模型正式样本量（Riley/BMJ 2020）+ **EPV→EPP 概念纠正** | ✅ |
| batch14 | 能力扩展：纵向/复杂设计/工程/Shiny/ML，新增 6 篇 + 4 个模板 | ✅ |
| batch15 | 复查完善：修 validate 文档 bug、补临床试验与亚组分析、MNAR、Shiny 模板 | ✅ |
| batch16 | 实战验证：NHANES 骨质疏松全流程分析，暴露 3 缺口并修复 | ✅ |
| batch17 | CKD-MBD 项目学习：共线结构、小样本约束、表型分型方法论 | ✅ |
| batch18 | **无监督学习全谱**：聚类算法对比、降维、评估与 K 选择 | ✅ |

## T1 · 临床核心（9）

| ID | 名称 | 层 | 状态 | 备注 |
|---|---|---|---|---|
| B001 | Biostatistics for Biomedical Research | `T1` | ☑ | 结构 + Harrell 自查清单精读 |
| B002 | Epidemiologist R Handbook ⭐ | `T1` | ☑ | 31 章结构 + 5 章精读 |
| B003 | R语言实战医学统计 ⭐ | `T1` | ☑ | 44 章结构 + 编码/RCS/表1/logistic/PSM/PSW |
| B004 | R语言实战临床预测模型 ⭐ | `T1` | ☑ | 43 章结构 + 校准/C-index/NRI/ROC |
| B005 | R for Health Data Science ⭐ | `T1` | ☑ | 结构 + 二分/finalfit 章 |
| B006 | Handbook of Biological Statistics | `T1` | ☑ | ch13 小样本检验 + 卡方/精确检验分歧 |
| B007 | R for Epidemiology | `T1` | ◐ | 仅结构 |
| B009 | 📄 Analysis of Epidemiological Data Using R and Epicalc | `T1` | ☐ |  |
| B027 | Statistical Analysis of Clinical Trials | `T1` | ☐ |  |

## T2 · 方法学（41）

| ID | 名称 | 层 | 状态 | 备注 |
|---|---|---|---|---|
| B008 | Practical Statistics for Medical Research | `T2` | ☐ |  |
| B011 | Regression Modeling Strategies (RMS) ⭐ — Frank Harrell | `T2` | ☑ | 结构；模板端到端实测 |
| B012 | Flexible Imputation of Missing Data (FIMD) ⭐ — Stef va | `T2` | ☑ | ch2.7/2.8 精读 |
| B013 | Analysis of Survival Data | `T2` | ☐ |  |
| B014 | Doing Meta-Analysis with R | `T2` | ☐ |  |
| B015 | Causal Inference The Mixtape | `T2` | ☐ |  |
| B016 | Causal Inference What If | `T2` | ☐ |  |
| B017 | The Effect | `T2` | ☑ | ch8 因果路径精读（好/坏路径、碰撞点是路径属性） |
| B018 | Tidy Modeling with R ⭐ | `T2` | ☐ |  |
| B021 | An Introduction to Statistical Learning | `T2` | ☐ |  |
| B022 | Hands-On Machine Learning with R | `T2` | ☐ |  |
| B024 | mlr3 book | `T2` | ☐ |  |
| B025 | Interpretable Machine Learning | `T2` | ☐ |  |
| B026 | Explanatory Model Analysis | `T2` | ☐ |  |
| B028 | An Introduction to the Bootstrap | `T2` | ☐ |  |
| B029 | Bayesian Data Analysis | `T2` | ☐ |  |
| B030 | Doing Bayesian Data Analysis | `T2` | ☐ |  |
| B034 | Introduction to Modern Statistics | `T2` | ☐ |  |
| B037 | Statistical Computing with R | `T2` | ☐ |  |
| B038 | Modern Statistics for Modern Biology | `T2` | ☐ |  |
| B039 | R Companion Handbook | `T2` | ☐ |  |
| B040 | Statistical Rethinking 课程 | `T2` | ☐ |  |
| B041 | Teacups Giraffes and Statistics | `T2` | ☐ |  |
| B044 | R for Data Analysis in easy steps | `T2` | ☐ |  |
| B045 | Discovering Statistics | `T2` | ☐ |  |
| B049 | 📄 Statistical Computing and Graphics Course Notes — Fr | `T2` | ☐ |  |
| B050 | 📄 Introduction to the R Project for Statistical Comput | `T2` | ☐ |  |
| B072 | bookdown Authoring Books | `T2` | ☐ |  |
| B079 | Tidyverse Style Guide | `T2` | ☐ |  |
| B080 | Quarto Guide | `T2` | ☐ |  |
| B082 | Data Science at the Command Line | `T2` | ☐ |  |
| B085 | R for Reproducible Scientific Analysis | `T2` | ☐ |  |
| B086 | Programming with R SWC | `T2` | ☐ |  |
| B092 | R语言零基础入门 | `T2` | ☐ |  |
| B098 | Flexible Regression and Smoothing | `T2` | ☐ |  |
| B099 | Generalized Additive Models | `T2` | ☐ |  |
| B103 | blogdown 建站 | `T2` | ☐ |  |
| B105 | YaRrr Pirate Guide to R | `T2` | ☐ |  |
| B106 | Tidyverse Cookbook | `T2` | ☐ |  |
| B110 | R as GIS | `T2` | ☐ |  |
| B111 | The Book of R | `T2` | ☐ |  |

## T3 · 通用 R 能力（39）

| ID | 名称 | 层 | 状态 | 备注 |
|---|---|---|---|---|
| B019 | ModernDive | `T3` | ☐ |  |
| B020 | Exploratory Data Analysis with R | `T3` | ☐ |  |
| B023 | The caret Package | `T3` | ☐ |  |
| B032 | Introduction to Probability and Statistics Using R | `T3` | ☐ |  |
| B033 | OpenIntro Statistics | `T3` | ☐ |  |
| B035 | Learning Statistics with R | `T3` | ☐ |  |
| B036 | Statistical Thinking for the 21st Century | `T3` | ☐ |  |
| B059 | R Graphics Cookbook 2e | `T3` | ☐ |  |
| B060 | ggplot2 Elegant Graphics | `T3` | ☐ |  |
| B061 | Data Visualization A Practical Introduction | `T3` | ☐ |  |
| B062 | Fundamentals of Data Visualization | `T3` | ☐ |  |
| B063 | ggplot2 Internals | `T3` | ☐ |  |
| B064 | Data Visualization with R | `T3` | ☐ |  |
| B065 | Interactive Web-Based Data Visualization | `T3` | ☐ |  |
| B066 | Hands-On Data Visualization | `T3` | ☐ |  |
| B067 | Data Visualization in R and Python | `T3` | ☐ |  |
| B069 | R Packages | `T3` | ☐ |  |
| B070 | R Markdown The Definitive Guide | `T3` | ☐ |  |
| B071 | R Markdown Cookbook | `T3` | ☐ |  |
| B073 | Happy Git and GitHub for the useR | `T3` | ☐ |  |
| B074 | Efficient R Programming | `T3` | ☐ |  |
| B075 | Mastering Shiny | `T3` | ☐ |  |
| B076 | Engineering Production-Grade Shiny Apps | `T3` | ☐ |  |
| B077 | Hands-On Programming with R | `T3` | ☐ |  |
| B078 | R Programming for Data Science | `T3` | ☐ |  |
| B083 | The Art of R Programming | `T3` | ☐ |  |
| B084 | Distill for R Markdown | `T3` | ☐ |  |
| B089 | R4DS 2e ⭐ | `T3` | ☐ |  |
| B090 | R4DS 1e | `T3` | ☐ |  |
| B091 | R Cookbook 2e | `T3` | ☐ |  |
| B093 | Advanced R | `T3` | ☐ |  |
| B094 | R Data Import Export | `T3` | ☐ |  |
| B100 | Introduction to Data Science | `T3` | ☐ |  |
| B101 | Data Science in a Box | `T3` | ☐ |  |
| B122 | R4DS 习题解答 | `T3` | ☐ |  |
| B153 | R in Action, 3rd Edition — Robert Kabacoff（base R + ti | `T3` | ☐ |  |
| B154 | An Introduction to R（R 官方入门手册） | `T3` | ☐ |  |
| B155 | The R Language Definition（R 语言规范） | `T3` | ☐ |  |
| B156 | Writing R Extensions（包开发官方手册） | `T3` | ☐ |  |

## T4 · 索引档（110，不深读）

> 含：门户/期刊/索引、其他语种官方译本、非临床领域书籍与通用入门文档。完整清单见 `catalog/books.md` 附录与各节末尾。

| 类别 | 数量 |
|---|---|
| CRAN 文档·通用/其他领域 | 55 |
| 语种译本存档 | 43 |
| 非临床领域 | 10 |
| CRAN 通用入门文档 | 1 |
| 门户/索引 | 1 |

## 收尾口径

89 本需学教材不可能全部读完，也不应硬凑。完成标准看三条：

1. **方法覆盖**：14 篇 references 已覆盖清洗→表1→检验→回归→生存→预测→缺失→因果→Meta→诊断→标准化→编码→报告→工程
2. **可执行**：11 个模板全部在本机 R 4.6.1 实测通过
3. **可追溯**：每条论断有来源或实测；冲突观点保留双方；未验证项明确标注

**停止条件**：新学的资源若不再产出"现有 references 没有、且能改变实践"的内容，即应收尾。

## 工具索引（按需查，不按学习计）

- **CRAN 包 179 个** + 官网 12 个：见 `catalog/packages.md`（含一句话用途）
- **视频 17 项**：见 `catalog/videos.md`

> 工具经验：CRAN 的 vignette 链接常 404；**本机装好的包，`?函数名` 帮助页是最权威的文档源**。
