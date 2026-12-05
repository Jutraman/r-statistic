# 学习进度索引

> **外部记忆**：记录 399 项资源的学习状态，避免上下文丢失导致重复学习或遗漏。
> 状态：`☐` 未学 ｜ `◐` 已读结构 ｜ `☑` 已学且有落地产出
> 批次详情见 `YYYY-MM-DD_batchNN.md`；蒸馏知识见 `KNOWLEDGE.md`。

## 统计

| 项 | 数量 |
|---|---|
| 教材 B | 193 |
| 项目 P | 189 |
| 视频 V | 17 |
| **已学 ☑** | **13** |
| 剩余 | 386 |

进度：**13/399**（3.3% 全量）
有效进度：**13/~130**（T1–T3 需真正学习的项，≈10%；其余为 T4 索引档，不作深读）

## 学习策略（分层，不平均用力）

| 档 | 内容 | 数量（估） | 处理方式 |
|---|---|---|---|
| **T1 精读** | 临床统计核心书 + 核心包文档 | ~35 | 抓结构 + 关键章 + 代码块 |
| **T2 选读** | 方法学深化（插补/因果/Meta/预测模型） | ~40 | 只读与临床建模相关的章 |
| **T3 浏览** | 通用 R 能力（R4DS、工程） | ~55 | 目录 + 抽查一章 |
| **T4 免读** | 生态门户、期刊、其他语种译本、非临床领域 | ~270 | 标 `—`，仅作索引 |

> **工具经验**：CRAN 上的 vignette 链接常 404；**本机装好的包，`?函数名` 帮助页才是最权威的文档源**。

### 批次记录

| 批次 | 重点 | 状态 |
|---|---|---|
| batch01 | Epi Handbook、阿越两本、dcurves、gtsummary | ✅ |
| batch02 | Health Data Science、Harrell 自查清单、finalfit、mice | ✅ |
| batch03 | 阿越预测模型 ch23/25/27/29、survival tmerge | ✅ |
| batch04 | FIMD 多重插补、因果推断（What If/Mixtape）、Meta 分析 | 待做 |
| batch05 | R4DS 各章、Advanced R、工程类 | 待做 |
| batch06+ | T3/T4 批量归档 | 待做 |

## 教材 B

| ID | 名称 | 状态 | 备注 |
|----|------|------|------|
| B001 | Biostatistics for Biomedical Research | ☑ | 结构 + Harrell 自查清单精读 |
| B002 | Epidemiologist R Handbook ⭐ | ☑ | 31 章结构 + 5 章精读 |
| B003 | R语言实战医学统计 ⭐ | ☑ | 44 章结构 + 编码/RCS/表1/logistic |
| B004 | R语言实战临床预测模型 ⭐ | ☑ | 43 章结构 + 校准/C-index/NRI/ROC比较 4 章精读 |
| B005 | R for Health Data Science ⭐ | ☑ | 全书结构 + 二分/finalfit 章 |
| B006 | Handbook of Biological Statistics | ☐ |  |
| B007 | R for Epidemiology | ☐ |  |
| B008 | Practical Statistics for Medical Research | ☐ |  |
| B009 | 📄 Analysis of Epidemiological Data Using R and Epicalc — | ☐ |  |
| B010 | 📄 Is R Suitable Enough for Biostatisticians? — Adrian Ol | ☐ |  |
| B011 | Analysis of Survival Data | ☐ |  |
| B012 | Doing Meta-Analysis with R | ☐ |  |
| B013 | Causal Inference The Mixtape | ☐ |  |
| B014 | Causal Inference What If | ☐ |  |
| B015 | The Effect | ☐ |  |
| B016 | Tidy Modeling with R ⭐ | ☐ |  |
| B017 | ModernDive | ☐ |  |
| B018 | Exploratory Data Analysis with R | ☐ |  |
| B019 | An Introduction to Statistical Learning | ☐ |  |
| B020 | Hands-On Machine Learning with R | ☐ |  |
| B021 | The caret Package | ☐ |  |
| B022 | mlr3 book | ☐ |  |
| B023 | Interpretable Machine Learning | ☐ |  |
| B024 | Explanatory Model Analysis | ☐ |  |
| B025 | Statistical Analysis of Clinical Trials | ☐ |  |
| B026 | An Introduction to the Bootstrap | ☐ |  |
| B027 | Bayesian Data Analysis | ☐ |  |
| B028 | Doing Bayesian Data Analysis | ☐ |  |
| B029 | Econometrics with R | ☐ |  |
| B030 | Introduction to Probability and Statistics Using R | ☐ |  |
| B031 | OpenIntro Statistics | ☐ |  |
| B032 | Introduction to Modern Statistics | ☐ |  |
| B033 | Learning Statistics with R | ☐ |  |
| B034 | Statistical Thinking for the 21st Century | ☐ |  |
| B035 | Statistical Computing with R | ☐ |  |
| B036 | Modern Statistics for Modern Biology | ☐ |  |
| B037 | R Companion Handbook | ☐ |  |
| B038 | Statistical Rethinking 课程 | ☐ |  |
| B039 | Teacups Giraffes and Statistics | ☐ |  |
| B040 | Data Analysis and Visualization in R | ☐ |  |
| B041 | Data Analysis and Visualization Ecology | ☐ |  |
| B042 | R for Data Analysis in easy steps | ☐ |  |
| B043 | Discovering Statistics | ☐ |  |
| B044 | 📄 Using R for Data Analysis and Graphics | ☐ |  |
| B045 | 📄 Visual Statistics. Use R! — Alexey Shipunov | ☐ |  |
| B046 | 📄 Practical Regression and Anova using R — Julian Farawa | ☐ |  |
| B047 | 📄 Statistical Computing and Graphics Course Notes — Fran | ☐ |  |
| B048 | 📄 Introduction to the R Project for Statistical Computin | ☐ |  |
| B049 | 📄 Statistics Using R with Biological Examples — Kim Seef | ☐ |  |
| B050 | 📄 Applied Statistics for Bioinformatics Using R — Wim Kr | ☐ |  |
| B051 | 📄 Multilevel Modeling in R — Paul Bliese , a brief intro | ☐ |  |
| B052 | 📄 Statistics with R and S-Plus — Hugo Quené | ☐ |  |
| B053 | 📄 Statistics and R Reading Notes — (6th Edition) by Junx | ☐ |  |
| B054 | 📄 Statistical Analysis with R — Anastasios Katsileros ,  | ☐ |  |
| B055 | 📄 Základy pravdepodobnosti a matematickej štatistiky — ( | ☐ |  |
| B056 | 📄 Phân tích sô liêu và biêu dô băng — ("A Short Guide to | ☐ |  |
| B057 | R Graphics Cookbook 2e | ☐ |  |
| B058 | ggplot2 Elegant Graphics | ☐ |  |
| B059 | Data Visualization A Practical Introduction | ☐ |  |
| B060 | Fundamentals of Data Visualization | ☐ |  |
| B061 | ggplot2 Internals | ☐ |  |
| B062 | Data Visualization with R | ☐ |  |
| B063 | Interactive Web-Based Data Visualization | ☐ |  |
| B064 | Hands-On Data Visualization | ☐ |  |
| B065 | Data Visualization in R and Python | ☐ |  |
| B066 | STHDA ggplot2 教程 | ☐ |  |
| B067 | R Packages | ☐ |  |
| B068 | R Markdown The Definitive Guide | ☐ |  |
| B069 | R Markdown Cookbook | ☐ |  |
| B070 | bookdown Authoring Books | ☐ |  |
| B071 | Happy Git and GitHub for the useR | ☐ |  |
| B072 | Efficient R Programming | ☐ |  |
| B073 | Mastering Shiny | ☐ |  |
| B074 | Engineering Production-Grade Shiny Apps | ☐ |  |
| B075 | Hands-On Programming with R | ☐ |  |
| B076 | R Programming for Data Science | ☐ |  |
| B077 | Tidyverse Style Guide | ☐ |  |
| B078 | Quarto Guide | ☐ |  |
| B079 | 📄 R Inferno | ☐ |  |
| B080 | Data Science at the Command Line | ☐ |  |
| B081 | The Art of R Programming | ☐ |  |
| B082 | Distill for R Markdown | ☐ |  |
| B083 | R for Reproducible Scientific Analysis | ☐ |  |
| B084 | Programming with R SWC | ☐ |  |
| B085 | 📄 Creating R Packages, Using CRAN, R-Forge, And Local R  | ☐ |  |
| B086 | 📄 Construire un Package — building a package in R, eithe | ☐ |  |
| B087 | R4DS 2e ⭐ | ☐ |  |
| B088 | R4DS 1e | ☐ |  |
| B089 | R Cookbook 2e | ☐ |  |
| B090 | R语言零基础入门 | ☐ |  |
| B091 | Advanced R | ☐ |  |
| B092 | R Data Import Export | ☐ |  |
| B093 | Text Mining with R | ☐ |  |
| B094 | Geocomputation with R | ☐ |  |
| B095 | Orchestrating Single-Cell Analysis | ☐ |  |
| B096 | Flexible Regression and Smoothing | ☐ |  |
| B097 | Generalized Additive Models | ☐ |  |
| B098 | Introduction to Data Science | ☐ |  |
| B099 | Data Science in a Box | ☐ |  |
| B100 | Ecological Models and Data in R | ☐ |  |
| B101 | blogdown 建站 | ☐ |  |
| B102 | R 语言编程艺术 | ☐ |  |
| B103 | YaRrr Pirate Guide to R | ☐ |  |
| B104 | Tidyverse Cookbook | ☐ |  |
| B105 | Genomics R Intro | ☐ |  |
| B106 | Analysis of Single Cell RNA-seq Data | ☐ |  |
| B107 | Spatial Data Science | ☐ |  |
| B108 | R as GIS | ☐ |  |
| B109 | The Book of R | ☐ |  |
| B110 | 📄 R for Beginners (Paradis) | ☐ |  |
| B111 | 📄 The R Guide | ☐ |  |
| B112 | 📄 simpleR | ☐ |  |
| B113 | 📄 R Reference Card | ☐ |  |
| B114 | 📄 R 参考卡片 v2 | ☐ |  |
| B115 | 📄 R 时间序列 | ☐ |  |
| B116 | 📄 R 回归参考 | ☐ |  |
| B117 | 📄 R 分布参考 | ☐ |  |
| B118 | 📄 R 包开发参考 | ☐ |  |
| B119 | 📄 R 数据分析导论 | ☐ |  |
| B120 | R4DS 习题解答 | ☐ |  |
| B121 | 📄 An Introduction to S and the Hmisc and Design Librarie | ☐ |  |
| B122 | 📄 IcebreakeR — Andrew Robinson | ☐ |  |
| B123 | 📄 An Introduction to R — Longhow Lam | ☐ |  |
| B124 | 📄 R and Data Mining: Examples and Case Studies — Yanchan | ☐ |  |
| B125 | 📄 A Student's Guide to R — Nicholas J. Horton, Randall P | ☐ |  |
| B126 | 📄 Notes on the use of R for psychology experiments and q | ☐ |  |
| B127 | 📄 R for Windows Users (version 2.0) — Ko-Kang Wang | ☐ |  |
| B128 | 📄 Building Microsoft Windows Versions of R and R package | ☐ |  |
| B129 | 📄 A Guide for the Unwilling S User — Patrick Burns | ☐ |  |
| B130 | 📄 The R language — a short companion — Marc Vandemeulebr | ☐ |  |
| B131 | 📄 An R companion to 'Experimental Design' — Vikneswaran | ☐ |  |
| B132 | 📄 A (Not So) Short Introduction to S4 — Christophe Genol | ☐ |  |
| B133 | 📄 Guide to Credit Scoring in R — Dhruv Sharma | ☐ |  |
| B134 | 📄 R for Biologists — Marco Martinez | ☐ |  |
| B135 | 📄 R Commander: An Introduction — Natasha Karp | ☐ |  |
| B136 | 📄 Matlab® / R Reference — David Hiebeler | ☐ |  |
| B137 | 📄 An introduction to data cleaning with R — Edwin de Jon | ☐ |  |
| B138 | 📄 Introduction to visualising spatial data in R — Robin  | ☐ |  |
| B139 | 📄 R reference card — Jonathan Baron | ☐ |  |
| B140 | 📄 R reference card data mining — Yanchang Zhao | ☐ |  |
| B141 | 📄 A (very) short Introduction to R — Paul Torfs and Clau | ☐ |  |
| B142 | 📄 R reference card — : original by Tom Short, translatio | ☐ |  |
| B143 | 📄 Frequently asked questions — Sizhe Liu . A collection  | ☐ |  |
| B144 | 📄 Introduction à R — Julien Barnier, a simple introducti | ☐ |  |
| B145 | 📄 R Reader — Jörg Groß & Benjamin Peters | ☐ |  |
| B146 | 📄 Principali tecniche di regressione con R — Vito Ricci | ☐ |  |
| B147 | 📄 Creare packages per R sotto Windows XP — Fabio Frascat | ☐ |  |
| B148 | 📄 Analisi econometrica delle serie storiche con R — Serg | ☐ |  |
| B149 | 📄 El arte de programar en R — Julio Sergio Santana and E | ☐ |  |
| B150 | 📄 An introduction to R on examples — Viktor Hnatyuk | ☐ |  |
| B151 | A Chinese translation of the manual "An --> by Guohui Di | ☐ |  |
| B152 | Uvod u koristenje R-a — Damir Kasum and Tarzan Legovic,  | ☐ |  |
| B153 | Osnovne naredbe u R-u — Damir Kasum, a quick reference c | ☐ |  |
| B154 | Cvičení z biostatistiky: Základy práce se softwarem R —  | ☐ |  |
| B155 | Noter om R — Morten Larsen and Peter Sestoft | ☐ |  |
| B156 | R language manual in Farsi — Saeed Mousavi | ☐ |  |
| B157 | SNA in R Tutorial in Farsi — Mohsen Raeesi | ☐ |  |
| B158 | Special topics with R in Farsi — Saeed Mousavi | ☐ |  |
| B159 | R Commander: Petit guide pratique — Jean-Philippe Gaudro | ☐ |  |
| B160 | R pour les débutants — Emmanuel Paradis, the French vers | ☐ |  |
| B161 | Introduction à la programmation en R, Cinquième édition  | ☐ |  |
| B162 | Brise Glace-R (ouvrir la voie aux pôles statistiques) —  | ☐ |  |
| B163 | Aide mémoire R — Mayeul Kauffmann, a reference card in F | ☐ |  |
| B164 | Four documents by Christophe Genolini: "Petit Manuel de  | ☐ |  |
| B165 | Lire ; Compter ; Tester... avec R — reading data, univar | ☐ |  |
| B166 | R, Bonnes pratiques — R, good practices | ☐ |  |
| B167 | Aide-mémoire de statistique appliquée à la biologie — Ma | ☐ |  |
| B168 | L'Actuariat avec R — Arthur Charpentier and Christophe D | ☐ |  |
| B169 | Einführung in R — Günther Sawitzki , lecture notes for a | ☐ |  |
| B170 | Angewandte Statistik für die biologischen Wissenschaften | ☐ |  |
| B171 | Μια (πολύ) σύντομη εισαγωγή στην R — Paul Torfs and Clau | ☐ |  |
| B172 | Lecture Notes for Introduction to R — Konstantinos Fokia | ☐ |  |
| B173 | R<-...erre, erre...! (Bevezetés az R-nyelv és környzet h | ☐ |  |
| B174 | Esercitazioni di statistica biomedica — (Alcune note su  | ☐ |  |
| B175 | Japanese translations of R manuals and help pages by Shi | ☐ |  |
| B176 | Analiza i prognozowanie szeregow czasowych. Praktyczne w | ☐ |  |
| B177 | Wprowadzenie do srodowiska R — Lukasz Komsta | ☐ |  |
| B178 | Przewodnik po pakiecie R — Przemyslaw Biecek . This is t | ☐ |  |
| B179 | Statystyczna analiza danych z wykorzystaniem programu R  | ☐ |  |
| B180 | Podstawy statystyki z przykladami w R — Tomasz Gorecki | ☐ |  |
| B181 | Analiza danych jakosciowych i symbolicznych z wykorzysta | ☐ |  |
| B182 | Uogólniona miara odległosci GDM w statystycznej analizie | ☐ |  |
| B183 | Wprowadzenie do R — Artur Suchwalko, Agnieszka Suchwalko | ☐ |  |
| B184 | Wprowadzenie do R dla programistow innych jezykow — Artu | ☐ |  |
| B185 | Bioestatística usando R — Colin Robert Beasley . "Introd | ☐ |  |
| B186 | Tóppicos de Estatística utilizando R — Fernando Itano | ☐ |  |
| B187 | Guia de instalação do R — Fernando Itano | ☐ |  |
| B188 | Estatística aplicada à ecologia usando o R — Diogo Borge | ☐ |  |
| B189 | Introdução ao uso do programa R — Victor Lemes Landeiro | ☐ |  |
| B190 | R pentru Incepatori — the Romanian version of "R for Beg | ☐ |  |
| B191 | Nagljadnaja statistika. Ispoljzuem R! — A. B. Shipunov,  | ☐ |  |
| B192 | R para Principiantes — the Spanish version of "R for Beg | ☐ |  |
| B193 | Introducción al uso de R y R Commander para el análisis  | ☐ |  |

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
| P137 | `rms` | ☑ | 结构 + Harrell 自查清单精读（同项目） |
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
| P178 | ComplexHeatmap(Bioconductor) | ☐ |  |
| P179 | INLA | ☐ |  |
| P180 | mlr3 官方 | ☐ |  |
| P181 | tidymodels 官网 | ☐ |  |
| P182 | tidyverse 官网 | ☐ |  |
| P183 | gtsummary 官网 | ☑ | tbl_regression add_* |
| P184 | survival 官网 | ☐ |  |
| P185 | pROC 官网 | ☐ |  |
| P186 | mice 官网 | ☑ | overview + predictor-codes |
| P187 | MatchIt 官网 | ☐ |  |
| P188 | metafor 官网 | ☐ |  |
| P189 | dcurves 官网 | ☑ | DCA 全能力 |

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
