# R 学习计划 · 4 周冲刺版（0.5–1 小时/天）

## 目标

- **专业**：熟悉 R 与临床统计——独立完成「导入 → 清洗 → 检验 → 回归 → 表 1 → 图 → 报告」
- **工程**：熟悉编程基本能力——规范命名、脚本可整体重跑、代码风格统一

## 资源

**基础阶段（第 1–2 周）**
- R4DS 2e 中文版：<https://books-zh-cn.github.io/r4ds-zh-cn/>
- R4DS 2e 英文原版：<https://r4ds.hadley.nz/>
- 习题解答：<https://mine-cetinkaya-rundel.github.io/r4ds-solutions/>（章节号 = 书 +1）

**临床统计阶段（第 3–4 周）**
- B 站教程（主教程，10 集）：<https://www.bilibili.com/video/BV1Hu2nYnEaF/>
- 教材《R语言实战医学统计》：<https://ayueme.github.io/R_medical_stat/>
- 书配套数据：B 站第 1 集视频说明领取

**工具书 / 毕业后**
- Epi R Handbook：<https://epirhandbook.com/> · R Cookbook 2e：<https://rc2e.com/>
- 阿越《R语言实战临床预测模型》：<https://ayueme.github.io/R_clinical_model/>

## 每日规则

- 每日 60 分钟：热身 5' → 学习手抄 25' → 作业 20' → 笔记 10'
- 代码全部手抄；数据文件与建表代码可复制
- 作业优先教材自带：R4DS = 节末 Exercises（每节 ≥ 2 题）；阿越教材无习题 → 书数据复现 + pbc 重做
- 笔记写在当日脚本底部注释：三要点 / 报错 / 疑问
- 从 `.Rproj` 打开项目；不用 `setwd()` 与绝对路径；风格见 CODESTYLE.md

## 目录与命名

```
R-Statistic/
├── scripts/    # 每日脚本（主题_YYYYMMDD.R）
├── data/       # 数据
└── output/     # 输出（主题_YYYYMMDD.ext）
```

- 命名格式：`主题_YYYYMMDD`，如 `r4ds-ch03-dplyr_20261208.R`、`table1-pbc_20261226.docx`
- 脚本头部注释：日期 / 章节 / 目标

## 第 1 周 · R4DS 数据科学核心

| 天 | 学习内容 | 作业 |
|---|---|---|
| 1 | 环境搭建（`w1d1_setup.R`，先重命名为 `setup_日期.R`）；Introduction；第 2 章工作流 | 第 2 章节末 Exercises |
| 2 | 第 1 章 数据可视化 | 各节 Exercises ≥ 2 题 |
| 3 | 第 3 章 数据转换（filter / arrange / select） | 节末 Exercises；pbc 筛 stage=3/4 且 age>60 |
| 4 | 第 3 章 数据转换（mutate / group_by / summarise） | 节末 Exercises；pbc 按 stage 汇总 age/bili/albumin |
| 5 | 第 4 章代码风格 + 第 5 章数据整洁 | 节末 Exercises；按 CODESTYLE.md 重排 D2–D4 脚本 |
| 6 | 第 6 章脚本与项目 + 第 7 章数据导入 | 节末 Exercises；自造 Excel 读入另存 csv |
| 7 | **复盘** | 重做 D4 作业；汇总本周笔记 |

## 第 2 周 · 进阶整理与报告

| 天 | 学习内容 | 作业 |
|---|---|---|
| 8 | 第 9 章 图层 | 节末 Exercises |
| 9 | 第 10 章 探索性数据分析 | 节末 Exercises；pbc 找 bili 离群值 |
| 10 | 第 16 章 因子 | 节末 Exercises；pbc 的 sex/stage 转因子重排绘图 |
| 11 | 第 18 章 缺失值 | 节末 Exercises；pbc 缺失概览 |
| 12 | 第 19 章 数据连接 | 节末 Exercises；患者表 + 检验表合并 |
| 13 | 第 28 章 Quarto | 建 report.qmd 渲染 HTML |
| 14 | **R4DS 毕业** | 无提示完成「导入 → 清洗 → 汇总 → 3 图 → qmd 渲染」 |

## 第 3 周 · 基础统计检验（B 站 1–7 集）

| 天 | 学习内容 | 作业 |
|---|---|---|
| 15 | B 站第 1 集「课程介绍和资料领取」→ 拿书配套数据；教材前言 | 整理 data/；记录章节-集数对应 |
| 16 | 第 2 集 t 检验 ↔ 教材第 1 章 | 书数据复现；pbc 两组 bili 的 t 检验 |
| 17 | 第 3 集 方差分析 ↔ 教材第 2 章 | 书数据复现；pbc 按 stage 多组比较 + 事后检验 |
| 18 | 第 4 集卡方 + 第 5 集更新 ↔ 教材第 4 章 | pbc：sex × stage 卡方 + 构成比图 |
| 19 | 第 6 集 CMH 卡方 | pbc：按 sex 分层卡方 |
| 20 | 第 7 集 非参数检验 ↔ 教材第 5 章 | pbc：bili 按 stage 秩和检验，与 D17 对比 |
| 21 | **复盘** | 重做 D16 作业；写「参数 vs 非参数」三行注释 |

## 第 4 周 · 回归与毕业（B 站 8–10 集 + 教材）

| 天 | 学习内容 | 作业 |
|---|---|---|
| 22 | 第 8 集 回归和相关 ↔ 教材第 6 章 | pbc：bili 与 age 相关 + 简单线性回归 |
| 23 | 第 9 集 比较两条回归直线 | pbc：按 sex 分组比较（交互项） |
| 24 | 第 10 集 非线性拟合 | pbc：age 与 bili 多项式拟合 |
| 25 | 教材第 7 章 三线表 | pbc Table 1 + 导出 Word 到 output/ |
| 26 | 教材第 20 章 多元线性回归 | pbc：bili ~ age + sex + albumin |
| 27 | **毕业闭环** | pbc 全流程：清洗 → 检验 → 回归 → 表 1 → 图 → Quarto 报告 |
| 28 | **总复盘** | 重跑 D27 流程；规划下阶段（临床预测模型书） |

## 毕业标准

陌生数据 2 小时内独立完成「导入 → 清洗 → 检验 → 回归 → 表 1 → 图 → 报告」。
