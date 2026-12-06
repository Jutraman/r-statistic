# 骨质疏松风险因素分析（NHANES 2017–2018）

> 用真实公共数据完整走一遍 `clinical-medical-stats` skill 的全流程，作为 skill 的实战验证。

## 数据

**NHANES 2017–2018**（美国国家健康与营养调查）——权威的骨骼健康人群数据。

| 组件 | 内容 | 行数 |
|---|---|---|
| DEMO_H | 人口学 + 抽样权重 | 10,175 |
| BMX_H | 体格测量（BMI） | 9,813 |
| DXXFEM_H | 股骨 DXA（骨密度） | 3,708 |
| DXXFEM_D + DEMO_D | 2005–2006 周期，用于建立 T 值参考人群 | 7,720 |

**分析人群**：40 岁以上、有有效股骨颈 BMD 者 **3,127 例**，骨质疏松 **306 例（9.8%）**。

**结局定义**：按 WHO 标准，T 值 ≤ −2.5 为骨质疏松。
T = (BMD − 参考均值)/参考 SD，参考人群取 2005–2006 周期非西班牙裔白人女性 20–29 岁
（n = 135，均值 0.8631，SD 0.1058 g/cm²）。

## 怎么跑

```r
# 首次：下载数据（约 1–2 分钟）
source("scripts/00-fetch-data.R")

# 依次执行
source("scripts/01-clean.R")       # → data/derived/analysis.rds
source("scripts/02-table1.R")      # → 表 1 + 复杂设计 + 标准化 + 2 图
source("scripts/03-regression.R")  # → 回归 + 亚组 + 森林图
source("scripts/04-prediction.R")  # → 内部验证 + ROC + 校准 + DCA + 列线图
source("scripts/05-report.R")      # → output/report.md
```

`.Rprofile` 里配了库路径；真实项目应改用 `renv::init()`。

## 主要结果

| 指标 | 值 |
|---|---|
| 骨质疏松患病率（加权） | 9.1%（95% CI 7.9–10.5%） |
| 未加权 | 9.8% |
| 设计效应 DEFF | 1.31（有效样本量 2396/3127） |
| 年龄标化率（2005–06 人口结构） | 10.6% |
| BMI 的 OR（每 kg/m²） | 0.89（0.86–0.91） |
| 年龄的 OR（每岁） | 1.09（1.07–1.10） |
| 模型 C-index / AUC | 0.858 / 0.858 |
| Bootstrap 校正 C-index | 0.854（乐观度 0.004） |
| 校准 截距 / 斜率 | 0.004 / 0.959 |
| 性别交互检验 | p = 0.269（无效应修饰） |

## 产物

```
output/
├── report.md                    完整分析报告
├── tables/
│   ├── table1_unweighted.docx   基线表
│   └── regression_logistic.docx 回归表
└── figures/
    ├── bmd_distribution.png     BMD 分布与 WHO 界值
    ├── prevalence_by_age_sex.png
    ├── roc_osteoporosis.png
    ├── calibration.png
    ├── dca.png
    ├── nomogram.png
    └── forest_subgroup_sex.png
```

## 局限（已写入报告）

- 横断面设计，不能推断因果
- 单周期数据，无外部验证
- 未纳入钙/维 D 摄入、体力活动、激素使用
- T 值参考人群取自另一周期，与 WHO 惯用的 NHANES III 参考值有轻微差异

## skill 效果复查

见 [`SKILL-REVIEW.md`](SKILL-REVIEW.md)。
