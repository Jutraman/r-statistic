# 学习进度索引

> **外部记忆**：记录 407 项资源的学习状态，避免上下文丢失导致重复学习或遗漏。
> 状态：`☐` 未学 ｜ `◐` 已读结构 ｜ `☑` 已学且有落地产出
> 批次详情见 `YYYY-MM-DD_batchNN.md`；蒸馏知识见 `KNOWLEDGE.md`。

## 统计

| 项 | 数量 |
|---|---|
| 教材 B | 199 |
| 项目 P | 191 |
| 视频 V | 17 |
| **已学 ☑** | **15** |
| 剩余 | 392 |

进度：**15/407**（3.7% 全量）
有效进度：**15/~134**（T1–T3 需真正学习的项，≈11%；其余 ~270 为 T4 索引档）

## 学习策略

| 档 | 内容 | 数量（估） | 处理方式 |
|---|---|---|---|
| **T1 精读** | 临床统计核心书 + 核心包文档 | ~37 | 结构 + 关键章 + 代码块 |
| **T2 选读** | 方法学深化（插补/因果/Meta/预测模型） | ~42 | 只读相关章 |
| **T3 浏览** | 通用 R 能力（R4DS、工程） | ~55 | 目录 + 抽查一章 |
| **T4 免读** | 生态门户、期刊、其他语种译本、非临床领域 | ~270 | 标 `—`，仅作索引 |

> **工具经验**：CRAN 的 vignette 链接常 404；**本机装好的包，`?函数名` 帮助页是最权威的文档源**。

### 批次记录

| 批次 | 重点 | 状态 |
|---|---|---|
| batch01 | Epi Handbook、阿越两本、dcurves、gtsummary | ✅ |
| batch02 | Health Data Science、Harrell 自查清单、finalfit、mice | ✅ |
| batch03 | 阿越预测模型 4 章、survival tmerge | ✅ |
| batch04 | FIMD、阿越 PSM/PSW；修复 catalog 漏收 RMS/FIMD | ✅ |
| batch05 | dagitty DAG、全模板端到端跑通 7/7、补收 dagitty/PredictABEL | ✅ |
| batch06 | Meta 分析、T3/T4 批量归档 | 待做 |

## 教材 B

| ID | 名称 | 状态 | 备注 |
|----|------|------|------|
| B001 | Biostatistics for Biomedical Research | ☑ | 结构 + Harrell 自查清单 |
| B002 | Epidemiologist R Handbook ⭐ | ☑ | 31 章结构 + 5 章精读 |
| B003 | R语言实战医学统计 ⭐ | ☑ | 44 章结构 + 编码/RCS/表1/logistic/PSM/PSW |
| B004 | R语言实战临床预测模型 ⭐ | ☑ | 43 章结构 + 校准/C-index/NRI/ROC |
| B005 | R for Health Data Science ⭐ | ☑ | 结构 + 二分/finalfit 章 |
| B006 | Handbook of Biological Statistics | ☐ |  |
| B007 | R for Epidemiology | ☐ |  |
| B008 | Practical Statistics for Medical Research | ☐ |  |
| B009 | 📄 Analysis of Epidemiological Data Using R and Epicalc — | ☐ |  |
| B010 | 📄 Is R Suitable Enough for Biostatisticians? — Adrian Ol | ☐ |  |
| B011 | Regression Modeling Strategies (RMS) ⭐ — Frank Harrell（预 | ☑ | 结构；模板端到端实测通过 |
| B012 | Flexible Imputation of Missing Data (FIMD) ⭐ — Stef van  | ☑ | ch2.7/2.8 |
| B013 | Analysis of Survival Data | ☐ |  |
| B014 | Doing Meta-Analysis with R | ☐ |  |
| B015 | Causal Inference The Mixtape | ☐ |  |
| B016 | Causal Inference What If | ☐ |  |
| B017 | The Effect | ☐ |  |
| B018 | Tidy Modeling with R ⭐ | ☐ |  |
| B019 | ModernDive | ☐ |  |
| B020 | Exploratory Data Analysis with R | ☐ |  |
| B021 | An Introduction to Statistical Learning | ☐ |  |
| B022 | Hands-On Machine Learning with R | ☐ |  |
| B023 | The caret Package | ☐ |  |
| B024 | mlr3 book | ☐ |  |
| B025 | Interpretable Machine Learning | ☐ |  |
| B026 | Explanatory Model Analysis | ☐ |  |
| B027 | Statistical Analysis of Clinical Trials | ☐ |  |
| B028 | An Introduction to the Bootstrap | ☐ |  |
| B029 | Bayesian Data Analysis | ☐ |  |
| B030 | Doing Bayesian Data Analysis | ☐ |  |
| B031 | Econometrics with R | ☐ |  |
| B032 | Introduction to Probability and Statistics Using R | ☐ |  |
| B033 | OpenIntro Statistics | ☐ |  |
| B034 | Introduction to Modern Statistics | ☐ |  |
| B035 | Learning Statistics with R | ☐ |  |
| B036 | Statistical Thinking for the 21st Century | ☐ |  |
| B037 | Statistical Computing with R | ☐ |  |
| B038 | Modern Statistics for Modern Biology | ☐ |  |
| B039 | R Companion Handbook | ☐ |  |
| B040 | Statistical Rethinking 课程 | ☐ |  |
| B041 | Teacups Giraffes and Statistics | ☐ |  |
| B042 | Data Analysis and Visualization in R | ☐ |  |
| B043 | Data Analysis and Visualization Ecology | ☐ |  |
| B044 | R for Data Analysis in easy steps | ☐ |  |
| B045 | Discovering Statistics | ☐ |  |
| B046 | 📄 Using R for Data Analysis and Graphics | ☐ |  |
| B047 | 📄 Visual Statistics. Use R! — Alexey Shipunov | ☐ |  |
| B048 | 📄 Practical Regression and Anova using R — Julian Farawa | ☐ |  |
| B049 | 📄 Statistical Computing and Graphics Course Notes — Fran | ☐ |  |
| B050 | 📄 Introduction to the R Project for Statistical Computin | ☐ |  |
| B051 | 📄 Statistics Using R with Biological Examples — Kim Seef | ☐ |  |
| B052 | 📄 Applied Statistics for Bioinformatics Using R — Wim Kr | ☐ |  |
| B053 | 📄 Multilevel Modeling in R — Paul Bliese , a brief intro | ☐ |  |
| B054 | 📄 Statistics with R and S-Plus — Hugo Quené | ☐ |  |
| B055 | 📄 Statistics and R Reading Notes — (6th Edition) by Junx | ☐ |  |
| B056 | 📄 Statistical Analysis with R — Anastasios Katsileros ,  | ☐ |  |
| B057 | 📄 Základy pravdepodobnosti a matematickej štatistiky — ( | ☐ |  |
| B058 | 📄 Phân tích sô liêu và biêu dô băng — ("A Short Guide to | ☐ |  |
| B059 | R Graphics Cookbook 2e | ☐ |  |
| B060 | ggplot2 Elegant Graphics | ☐ |  |
| B061 | Data Visualization A Practical Introduction | ☐ |  |
| B062 | Fundamentals of Data Visualization | ☐ |  |
| B063 | ggplot2 Internals | ☐ |  |
| B064 | Data Visualization with R | ☐ |  |
| B065 | Interactive Web-Based Data Visualization | ☐ |  |
| B066 | Hands-On Data Visualization | ☐ |  |
| B067 | Data Visualization in R and Python | ☐ |  |
| B068 | STHDA ggplot2 教程 | ☐ |  |
| B069 | R Packages | ☐ |  |
| B070 | R Markdown The Definitive Guide | ☐ |  |
| B071 | R Markdown Cookbook | ☐ |  |
| B072 | bookdown Authoring Books | ☐ |  |
| B073 | Happy Git and GitHub for the useR | ☐ |  |
| B074 | Efficient R Programming | ☐ |  |
| B075 | Mastering Shiny | ☐ |  |
| B076 | Engineering Production-Grade Shiny Apps | ☐ |  |
| B077 | Hands-On Programming with R | ☐ |  |
| B078 | R Programming for Data Science | ☐ |  |
| B079 | Tidyverse Style Guide | ☐ |  |
| B080 | Quarto Guide | ☐ |  |
| B081 | 📄 R Inferno | ☐ |  |
| B082 | Data Science at the Command Line | ☐ |  |
| B083 | The Art of R Programming | ☐ |  |
| B084 | Distill for R Markdown | ☐ |  |
| B085 | R for Reproducible Scientific Analysis | ☐ |  |
| B086 | Programming with R SWC | ☐ |  |
| B087 | 📄 Creating R Packages, Using CRAN, R-Forge, And Local R  | ☐ |  |
| B088 | 📄 Construire un Package — building a package in R, eithe | ☐ |  |
| B089 | R4DS 2e ⭐ | ☐ |  |
| B090 | R4DS 1e | ☐ |  |
| B091 | R Cookbook 2e | ☐ |  |
| B092 | R语言零基础入门 | ☐ |  |
| B093 | Advanced R | ☐ |  |
| B094 | R Data Import Export | ☐ |  |
| B095 | Text Mining with R | ☐ |  |
| B096 | Geocomputation with R | ☐ |  |
| B097 | Orchestrating Single-Cell Analysis | ☐ |  |
| B098 | Flexible Regression and Smoothing | ☐ |  |
| B099 | Generalized Additive Models | ☐ |  |
| B100 | Introduction to Data Science | ☐ |  |
| B101 | Data Science in a Box | ☐ |  |
| B102 | Ecological Models and Data in R | ☐ |  |
| B103 | blogdown 建站 | ☐ |  |
| B104 | R 语言编程艺术 | ☐ |  |
| B105 | YaRrr Pirate Guide to R | ☐ |  |
| B106 | Tidyverse Cookbook | ☐ |  |
| B107 | Genomics R Intro | ☐ |  |
| B108 | Analysis of Single Cell RNA-seq Data | ☐ |  |
| B109 | Spatial Data Science | ☐ |  |
| B110 | R as GIS | ☐ |  |
| B111 | The Book of R | ☐ |  |
| B112 | 📄 R for Beginners (Paradis) | ☐ |  |
| B113 | 📄 The R Guide | ☐ |  |
| B114 | 📄 simpleR | ☐ |  |
| B115 | 📄 R Reference Card | ☐ |  |
| B116 | 📄 R 参考卡片 v2 | ☐ |  |
| B117 | 📄 R 时间序列 | ☐ |  |
| B118 | 📄 R 回归参考 | ☐ |  |
| B119 | 📄 R 分布参考 | ☐ |  |
| B120 | 📄 R 包开发参考 | ☐ |  |
| B121 | 📄 R 数据分析导论 | ☐ |  |
| B122 | R4DS 习题解答 | ☐ |  |
| B123 | 📄 An Introduction to S and the Hmisc and Design Librarie | ☐ |  |
| B124 | 📄 IcebreakeR — Andrew Robinson | ☐ |  |
| B125 | 📄 An Introduction to R — Longhow Lam | ☐ |  |
| B126 | 📄 R and Data Mining: Examples and Case Studies — Yanchan | ☐ |  |
| B127 | 📄 A Student's Guide to R — Nicholas J. Horton, Randall P | ☐ |  |
| B128 | 📄 Notes on the use of R for psychology experiments and q | ☐ |  |
| B129 | 📄 R for Windows Users (version 2.0) — Ko-Kang Wang | ☐ |  |
| B130 | 📄 Building Microsoft Windows Versions of R and R package | ☐ |  |
| B131 | 📄 A Guide for the Unwilling S User — Patrick Burns | ☐ |  |
| B132 | 📄 The R language — a short companion — Marc Vandemeulebr | ☐ |  |
| B133 | 📄 An R companion to 'Experimental Design' — Vikneswaran | ☐ |  |
| B134 | 📄 A (Not So) Short Introduction to S4 — Christophe Genol | ☐ |  |
| B135 | 📄 Guide to Credit Scoring in R — Dhruv Sharma | ☐ |  |
| B136 | 📄 R for Biologists — Marco Martinez | ☐ |  |
| B137 | 📄 R Commander: An Introduction — Natasha Karp | ☐ |  |
| B138 | 📄 Matlab® / R Reference — David Hiebeler | ☐ |  |
| B139 | 📄 An introduction to data cleaning with R — Edwin de Jon | ☐ |  |
| B140 | 📄 Introduction to visualising spatial data in R — Robin  | ☐ |  |
| B141 | 📄 R reference card — Jonathan Baron | ☐ |  |
| B142 | 📄 R reference card data mining — Yanchang Zhao | ☐ |  |
| B143 | 📄 A (very) short Introduction to R — Paul Torfs and Clau | ☐ |  |
| B144 | 📄 R reference card — : original by Tom Short, translatio | ☐ |  |
| B145 | 📄 Frequently asked questions — Sizhe Liu . A collection  | ☐ |  |
| B146 | 📄 Introduction à R — Julien Barnier, a simple introducti | ☐ |  |
| B147 | 📄 R Reader — Jörg Groß & Benjamin Peters | ☐ |  |
| B148 | 📄 Principali tecniche di regressione con R — Vito Ricci | ☐ |  |
| B149 | 📄 Creare packages per R sotto Windows XP — Fabio Frascat | ☐ |  |
| B150 | 📄 Analisi econometrica delle serie storiche con R — Serg | ☐ |  |
| B151 | 📄 El arte de programar en R — Julio Sergio Santana and E | ☐ |  |
| B152 | 📄 An introduction to R on examples — Viktor Hnatyuk | ☐ |  |
| B153 | R in Action, 3rd Edition — Robert Kabacoff（base R + tidy | ☐ |  |
| B154 | An Introduction to R（R 官方入门手册） | ☐ |  |
| B155 | The R Language Definition（R 语言规范） | ☐ |  |
| B156 | Writing R Extensions（包开发官方手册） | ☐ |  |
| B157 | A Chinese translation of the manual "An --> by Guohui Di | ☐ |  |
| B158 | Uvod u koristenje R-a — Damir Kasum and Tarzan Legovic,  | ☐ |  |
| B159 | Osnovne naredbe u R-u — Damir Kasum, a quick reference c | ☐ |  |
| B160 | Cvičení z biostatistiky: Základy práce se softwarem R —  | ☐ |  |
| B161 | Noter om R — Morten Larsen and Peter Sestoft | ☐ |  |
| B162 | R language manual in Farsi — Saeed Mousavi | ☐ |  |
| B163 | SNA in R Tutorial in Farsi — Mohsen Raeesi | ☐ |  |
| B164 | Special topics with R in Farsi — Saeed Mousavi | ☐ |  |
| B165 | R Commander: Petit guide pratique — Jean-Philippe Gaudro | ☐ |  |
| B166 | R pour les débutants — Emmanuel Paradis, the French vers | ☐ |  |
| B167 | Introduction à la programmation en R, Cinquième édition  | ☐ |  |
| B168 | Brise Glace-R (ouvrir la voie aux pôles statistiques) —  | ☐ |  |
| B169 | Aide mémoire R — Mayeul Kauffmann, a reference card in F | ☐ |  |
| B170 | Four documents by Christophe Genolini: "Petit Manuel de  | ☐ |  |
| B171 | Lire ; Compter ; Tester... avec R — reading data, univar | ☐ |  |
| B172 | R, Bonnes pratiques — R, good practices | ☐ |  |
| B173 | Aide-mémoire de statistique appliquée à la biologie — Ma | ☐ |  |
| B174 | L'Actuariat avec R — Arthur Charpentier and Christophe D | ☐ |  |
| B175 | Einführung in R — Günther Sawitzki , lecture notes for a | ☐ |  |
| B176 | Angewandte Statistik für die biologischen Wissenschaften | ☐ |  |
| B177 | Μια (πολύ) σύντομη εισαγωγή στην R — Paul Torfs and Clau | ☐ |  |
| B178 | Lecture Notes for Introduction to R — Konstantinos Fokia | ☐ |  |
| B179 | R<-...erre, erre...! (Bevezetés az R-nyelv és környzet h | ☐ |  |
| B180 | Esercitazioni di statistica biomedica — (Alcune note su  | ☐ |  |
| B181 | Japanese translations of R manuals and help pages by Shi | ☐ |  |
| B182 | Analiza i prognozowanie szeregow czasowych. Praktyczne w | ☐ |  |
| B183 | Wprowadzenie do srodowiska R — Lukasz Komsta | ☐ |  |
| B184 | Przewodnik po pakiecie R — Przemyslaw Biecek . This is t | ☐ |  |
| B185 | Statystyczna analiza danych z wykorzystaniem programu R  | ☐ |  |
| B186 | Podstawy statystyki z przykladami w R — Tomasz Gorecki | ☐ |  |
| B187 | Analiza danych jakosciowych i symbolicznych z wykorzysta | ☐ |  |
| B188 | Uogólniona miara odległosci GDM w statystycznej analizie | ☐ |  |
| B189 | Wprowadzenie do R — Artur Suchwalko, Agnieszka Suchwalko | ☐ |  |
| B190 | Wprowadzenie do R dla programistow innych jezykow — Artu | ☐ |  |
| B191 | Bioestatística usando R — Colin Robert Beasley . "Introd | ☐ |  |
| B192 | Tóppicos de Estatística utilizando R — Fernando Itano | ☐ |  |
| B193 | Guia de instalação do R — Fernando Itano | ☐ |  |
| B194 | Estatística aplicada à ecologia usando o R — Diogo Borge | ☐ |  |
| B195 | Introdução ao uso do programa R — Victor Lemes Landeiro | ☐ |  |
| B196 | R pentru Incepatori — the Romanian version of "R for Beg | ☐ |  |
| B197 | Nagljadnaja statistika. Ispoljzuem R! — A. B. Shipunov,  | ☐ |  |
| B198 | R para Principiantes — the Spanish version of "R for Beg | ☐ |  |
| B199 | Introducción al uso de R y R Commander para el análisis  | ☐ |  |

## 项目 P

| ID | 名称 | 状态 | 备注 |
|----|------|------|------|
| P001 | `DT` | ☐ |  |
| P002 | `DescTools` | ☐ |  |
| P003 | `DynNom` | ☐ |  |
| P004 | `Epi` | ☐ |  |
| P005 | `FSA` | ☐ |  |
| P006 | `GPArotation` | ☐ |  |
| P007 | `Hmisc` | ☐ |  |
| P008 | `KMsurv` | ☐ |  |
| P009 | `MASS` | ☐ |  |
| P010 | `MCMCglmm` | ☐ |  |
| P011 | `MatchIt` | ☐ |  |
| P012 | `PMCMRplus` | ☐ |  |
| P013 | `PSweight` | ☐ |  |
| P014 | `ROCR` | ☐ |  |
| P015 | `VGAM` | ☐ |  |
| P016 | `VIM` | ☐ |  |
| P017 | `WeightIt` | ☐ |  |
| P018 | `WeightedROC` | ☐ |  |
| P019 | `adjustedCurves` | ☐ |  |
| P020 | `apa` | ☐ |  |
| P021 | `apaTables` | ☐ |  |
| P022 | `arrow` | ☐ |  |
| P023 | `arsenal` | ☐ |  |
| P024 | `bookdown` | ☐ |  |
| P025 | `boot` | ☐ |  |
| P026 | `brms` | ☐ |  |
| P027 | `broom` | ☐ |  |
| P028 | `bslib` | ☐ |  |
| P029 | `car` | ☐ |  |
| P030 | `caret` | ☐ |  |
| P031 | `cmprsk` | ☐ |  |
| P032 | `cobalt` | ☐ |  |
| P033 | `coda` | ☐ |  |
| P034 | `coin` | ☐ |  |
| P035 | `compareC` | ☐ |  |
| P036 | `compareGroups` | ☐ |  |
| P037 | `corrplot` | ☐ |  |
| P038 | `cowplot` | ☐ |  |
| P039 | `data.table` | ☐ |  |
| P040 | `dcurves` | ☑ | DCA 全能力（同项目） |
| P041 | `dynamichazard` | ☐ |  |
| P042 | `earth` | ☐ |  |
| P043 | `easystats` | ☐ |  |
| P044 | `effectsize` | ☐ |  |
| P045 | `eha` | ☐ |  |
| P046 | `emmeans` | ☐ |  |
| P047 | `epiR` | ☐ |  |
| P048 | `epitools` | ☐ |  |
| P049 | `estimatr` | ☐ |  |
| P050 | `exactRankTests` | ☐ |  |
| P051 | `finalfit` | ☑ | vignette 12 个代码块（同项目） |
| P052 | `flexsurv` | ☐ |  |
| P053 | `flextable` | ☐ |  |
| P054 | `forcats` | ☐ |  |
| P055 | `forestplot` | ☐ |  |
| P056 | `forestploter` | ☐ |  |
| P057 | `frailtypack` | ☐ |  |
| P058 | `gamlss` | ☐ |  |
| P059 | `gbm` | ☐ |  |
| P060 | `geepack` | ☐ |  |
| P061 | `ggDCA` | ☐ |  |
| P062 | `ggcorrplot` | ☐ |  |
| P063 | `ggeffects` | ☐ |  |
| P064 | `ggpubr` | ☐ |  |
| P065 | `ggrepel` | ☐ |  |
| P066 | `ggsci` | ☐ |  |
| P067 | `ggstats` | ☐ |  |
| P068 | `ggstatsplot` | ☐ |  |
| P069 | `ggsurvfit` | ☐ |  |
| P070 | `ggthemes` | ☐ |  |
| P071 | `glmmTMB` | ☐ |  |
| P072 | `glmnet` | ☐ |  |
| P073 | `gt` | ☐ |  |
| P074 | `gtExtras` | ☐ |  |
| P075 | `gtsummary` | ☑ | tbl_regression add_*（同项目） |
| P076 | `haven` | ☐ |  |
| P077 | `here` | ☐ |  |
| P078 | `htmlTable` | ☐ |  |
| P079 | `incidence` | ☐ |  |
| P080 | `ipred` | ☐ |  |
| P081 | `janitor` | ☐ |  |
| P082 | `kableExtra` | ☐ |  |
| P083 | `lavaan` | ☐ |  |
| P084 | `lawstat` | ☐ |  |
| P085 | `lme4` | ☐ |  |
| P086 | `lmtest` | ☐ |  |
| P087 | `lubridate` | ☐ |  |
| P088 | `margins` | ☐ |  |
| P089 | `mboost` | ☐ |  |
| P090 | `meta` | ☐ |  |
| P091 | `metafor` | ☐ |  |
| P092 | `mgcv` | ☐ |  |
| P093 | `mice` | ☑ | overview + predictor-codes（同项目） |
| P094 | `missForest` | ☐ |  |
| P095 | `mlr3` | ☐ |  |
| P096 | `modelsummary` | ☐ |  |
| P097 | `muhaz` | ☐ |  |
| P098 | `multcomp` | ☐ |  |
| P099 | `naniar` | ☐ |  |
| P100 | `netmeta` | ☐ |  |
| P101 | `nlme` | ☐ |  |
| P102 | `nnet` | ☐ |  |
| P103 | `nomogramEx` | ☐ |  |
| P104 | `nph` | ☐ |  |
| P105 | `nphRCT` | ☐ |  |
| P106 | `nricens` | ☐ |  |
| P107 | `officer` | ☐ |  |
| P108 | `openxlsx` | ☐ |  |
| P109 | `ordinal` | ☐ |  |
| P110 | `outbreaks` | ☐ |  |
| P111 | `pROC` | ☐ |  |
| P112 | `parameters` | ☐ |  |
| P113 | `parsnip` | ☐ |  |
| P114 | `party` | ☐ |  |
| P115 | `partykit` | ☐ |  |
| P116 | `patchwork` | ☐ |  |
| P117 | `pec` | ☐ |  |
| P118 | `performance` | ☐ |  |
| P119 | `pheatmap` | ☐ |  |
| P120 | `plumber` | ☐ |  |
| P121 | `prediction` | ☐ |  |
| P122 | `prodlim` | ☐ |  |
| P123 | `psych` | ☐ |  |
| P124 | `purrr` | ☐ |  |
| P125 | `quarto` | ☐ |  |
| P126 | `randomForest` | ☐ |  |
| P127 | `ranger` | ☐ |  |
| P128 | `rcompanion` | ☐ |  |
| P129 | `readr` | ☐ |  |
| P130 | `readxl` | ☐ |  |
| P131 | `recipes` | ☐ |  |
| P132 | `regplot` | ☐ |  |
| P133 | `renv` | ☐ |  |
| P134 | `riskRegression` | ☐ |  |
| P135 | `rjags` | ☐ |  |
| P136 | `rmda` | ☐ |  |
| P137 | `rms` | ☐ |  |
| P138 | `rpart` | ☐ |  |
| P139 | `rsample` | ☐ |  |
| P140 | `rstanarm` | ☐ |  |
| P141 | `sandwich` | ☐ |  |
| P142 | `scales` | ☐ |  |
| P143 | `see` | ☐ |  |
| P144 | `semPlot` | ☐ |  |
| P145 | `shiny` | ☐ |  |
| P146 | `showtext` | ☐ |  |
| P147 | `sjPlot` | ☐ |  |
| P148 | `smd` | ☐ |  |
| P149 | `stargazer` | ☐ |  |
| P150 | `stddiff` | ☐ |  |
| P151 | `stringr` | ☐ |  |
| P152 | `survIDINRI` | ☐ |  |
| P153 | `survRM2` | ☐ |  |
| P154 | `survival` | ☐ |  |
| P155 | `survivalROC` | ☐ |  |
| P156 | `survminer` | ☐ |  |
| P157 | `sysfonts` | ☐ |  |
| P158 | `table1` | ☐ |  |
| P159 | `tableHTML` | ☐ |  |
| P160 | `tableone` | ☐ |  |
| P161 | `targets` | ☐ |  |
| P162 | `tibble` | ☐ |  |
| P163 | `tidySEM` | ☐ |  |
| P164 | `tidymodels` | ☐ |  |
| P165 | `tidyr` | ☐ |  |
| P166 | `tidyverse` | ☐ |  |
| P167 | `timeROC` | ☐ |  |
| P168 | `timereg` | ☐ |  |
| P169 | `tinytex` | ☐ |  |
| P170 | `tune` | ☐ |  |
| P171 | `twang` | ☐ |  |
| P172 | `visreg` | ☐ |  |
| P173 | `workflows` | ☐ |  |
| P174 | `writexl` | ☐ |  |
| P175 | `xgboost` | ☐ |  |
| P176 | `xtable` | ☐ |  |
| P177 | `yardstick` | ☐ |  |
| P178 | `dagitty` | ☑ | DAG API 实测（调整集/碰撞点） |
| P179 | `PredictABEL` | ☐ |  |
| P180 | ComplexHeatmap(Bioconductor) | ☐ |  |
| P181 | INLA | ☐ |  |
| P182 | mlr3 官方 | ☐ |  |
| P183 | tidymodels 官网 | ☐ |  |
| P184 | tidyverse 官网 | ☐ |  |
| P185 | gtsummary 官网 | ☑ | tbl_regression add_* |
| P186 | survival 官网 | ☐ |  |
| P187 | pROC 官网 | ☐ |  |
| P188 | mice 官网 | ☑ | overview + predictor-codes |
| P189 | MatchIt 官网 | ☐ |  |
| P190 | metafor 官网 | ☐ |  |
| P191 | dcurves 官网 | ☑ | DCA 全能力 |

## 视频 V

| ID | 名称 | 状态 | 备注 |
|----|------|------|------|
| V001 | 阿越 B站主页 | ☐ |  |
| V002 | 阿越 零基础合集 | ☐ |  |
| V003 | 阿越 医学统计合集 | ☐ |  |
| V004 | 阿越 临床预测模型合集 | ☐ |  |
| V005 | Posit 视频资源 | ☐ |  |
| V006 | Applied Epi 资源 | ☐ |  |
| V007 | Swirl 交互式R | ☐ |  |
| V008 | 机器学习-临床预测模型 B站 | ☐ |  |
| V009 | Bioconductor 视频 | ☐ |  |
| V010 | 阿越 R语言医学统计(B站) | ☐ |  |
| V011 | Posit YouTube | ☐ |  |
| V012 | StatQuest YouTube | ☐ |  |
| V013 | Riffomonas Project | ☐ |  |
| V014 | Coursera R Programming | ☐ |  |
| V015 | edX R Courses | ☐ |  |
| V016 | Statistics Globe | ☐ |  |
| V017 | Simplilearn R | ☐ |  |
