# 验证报告

> 完整的覆盖范围与已知局限见 `COMPLETENESS.md`。本文件聚焦"如何验证"与"验证结果"。

> 生成日期：2026-12-06 | 环境：macOS · R 4.6.1 · Python 3
> 原则：**每一条链接都实际请求过，每一个代码模板都实际运行过。** 未通过的剔除，不虚列。

## 一、资源链接验证

### 方法

- 并发 HTTP GET（12~8 线程），`User-Agent` 伪装常规浏览器，跟随重定向，超时 25~30 s
- 判定通过 = `HTTP 200` **且**成功解析 `<title>` **且** 标题不是人机验证页
- 对 gzip 压缩响应完整解压后再解析（早期版本因截断解压失败，导致 B 站等页面标题丢失，已修正重验）

### 结果

| 类别 | 候选 | 通过 | 处理 |
|---|---|---|---|
| 教材 / 在线书 | 约 300 条 | **193** | 主表 150（英/中）+ 附录 43（CRAN 其他语种译本） |
| R 包 / 开源项目 | 184 个 CRAN + 16 官网 | **189** | 181 个 CRAN 包 + 8 个生态入口/官网 |
| 视频 / 课程 | 20 条 | **17** | 阿越 B 站系列、Posit、StatQuest、Coursera 等 |

**剔除说明**（重要的诚实性细节）：

| 剔除原因 | 典型 | 数量级 |
|---|---|---|
| Cloudflare 人机验证（`Client Challenge`） | Springer、Wiley、SAGE、Cambridge 的书籍页 | 约 20 |
| 404 / 域名失效 | 部分出版社商品页已改版 | 约 25 |
| 403 反爬 | `statmethods.net`、`stat.auckland.ac.nz`、DataCamp | 约 6 |
| 书名猜错（我构造 URL 时文件名不对） | 早期 CRAN 贡献文档页 | 约 15（已改用官方索引重抓修正） |
| 非教材（纯索引/门户/期刊） | CRAN Task View、R Journal、R-bloggers | 约 15（移出书籍表） |

**没有把无法验证的书硬列进去**——这是本次工作最重要的取舍。

### 关于"100 本教材"的实际含义

- 100+ 条**已验证的教材/书稿**确实存在（193 条，多为 open access 在线书与 CRAN 官方文档）
- 但**不可能在单次会话内读完 193 本书**。本技能的实际做法是：
  1. 把书目按主题归入 8 类，与 `references/` 的方法章节一一对应
  2. 抽取**核心方法论**（检验选择、缺失机制、生存分析、预测模型三件套、报告规范）写入 references
  3. 书单作为**定向查阅索引**，不是待读清单

## 二、代码模板验证

全部 7 个模板在 R 4.6.1 上**实际运行通过**：

| 模板 | 状态 | 关键验证点 | 产物 |
|---|---|---|---|
| `00-setup.R` | ✅ | 依赖检查、目录创建、`fmt_p()` 工具 | — |
| `01-clean.R` | ✅ | 418 行清洗 + `stopifnot()` 断言 + 缺失概览 | `data/derived/clean.rds` |
| `02-table1.R` | ✅ | gtsummary 基线表 + Word 导出 | `output/tables/table1.docx`、`dist_check.png` |
| `03-regression.R` | ✅ | logistic + OR/CI + VIF + ROC + H-L 检验 | `regression_logistic.docx` |
| `04-survival.R` | ✅ | KM + log-rank + Cox + `cox.zph` + 反向 KM 中位随访 | `km_by_stage.png`、`ph_assumption.png` |
| `05-prediction.R` | ✅ | `lrm` + Bootstrap 校正 C-index + 校准曲线 + 列线图 + DCA + Cox 列线图 | 5 张图 |
| `06-report.qmd` | ⚠️ 部分 | **qmd 内 R 代码块全部执行通过**；但本机未装 Quarto CLI，**整篇渲染未验证** | — |

### 批次 14 · 能力扩展后的全量复测

本机（R 4.6.1）**16 个 R 模板 + 1 个 Quarto 模板全部通过**：

```
✅ 00–12（原有 13 个）
✅ 13-longitudinal   GEE vs GLMM / ICC / 工作相关结构
✅ 14-complex-survey DEFF / 有效样本量 / svyglm / 整群随机放大
✅ 15-testing        testthat / 断言 / 可追溯 nrow
✅ 16-ml-tidymodels  拆分→配方→CV→调参→SHAP
```

**过程中抓到的真实问题**：

| 问题 | 现象 | 修复 |
|---|---|---|
| **跨模板变量污染** | 全量连跑时 `16` 报 `metric_set()` 参数不是函数 | `10-diagnostic.R` 曾定义全局 `sens`/`spec` 数值 → 16 改用 `yardstick::sens` 并给 10 的变量改名 |
| testthat 断言写错 | `expect_equal(se, 0)` 失败，实际是 `0/0 = NaN` | 改为 `expect_true(is.nan(se))`，并把这个边界写成教学点 |
| `svydesign` 报错 | "Clusters not nested in strata" | 必须 `nest = TRUE` |
| `QIC()` 取值 | `$QIC` 不存在 | 返回命名数值向量，用 `unname(QIC(g)["QIC"])` |
| `sv_importance(kind="no")` | 以为是数据框 | 实为**命名数值向量** |
| shapviz 不支持 ranger | "No default method available" | 改用 xgboost 引擎（原生支持） |
| `fit_resamples` 带 tune() | 报 "Please use tune_grid" | 有调参参数必须用 `tune_grid()` |

**跨模板污染这条最值得记**：单独跑每个模板都通过，**全量连跑才暴露**。
原因是 R 的全局环境被前一个脚本污染——这在真实项目里也常见
（多个脚本 `source()` 到同一 session）。

### 补充：全量模板复测（批次 05）

在 R 4.6.1 上装齐 `rms` / `pROC` / `dcurves` / `flextable` / `naniar` /
`janitor` / `ResourceSelection` / `broom.helpers` / `parameters` 后，
**7 个模板全部端到端通过**，产出 10 个文件（8 图 + 2 表）：

```
✅ 00-setup.R   ✅ 01-clean.R    ✅ 02-table1.R
✅ 03-regression.R  ✅ 04-survival.R  ✅ 05-prediction.R  ✅ 07-contrasts.R
```

关键数值（pbc 数据，证明代码真的算出了合理结果）：

| 指标 | 值 |
|---|---|
| 表观 C-index | 0.826 |
| Bootstrap(200) 校正 Dxy / C-index | 0.618 / 0.809 |
| AUC (95% CI) | 0.826 (0.785–0.867) |
| EPV（157 事件 / 5 变量） | 31.4 |
| 手工校准 截距 / 斜率 | −0.003 / 1.008 |

**又抓出 3 个隐式依赖**（不装到中途才报错，极影响体验）：`ResourceSelection`（H-L 检验）、
`broom.helpers ≥ 1.20.0` 与 `parameters`（gtsummary 的 `add_global_p` 后端）。
已全部写入 `templates/00-setup.R`。

### 实测中发现并修复的真实 bug（这些是模板可用的证据）

| # | 问题 | 根因 | 修复 |
|---|---|---|---|
| 1 | `01-clean.R` 报"列不存在" | 新版 `survival` 把 `pbc` 的 `futime` 改名为 `time` | 加版本兼容判断 |
| 2 | `02-table1.R` 列名不存在 | 我误写成 `prothrombin`，实际列名 `protime` | 改用 `platelet`，删错误列 |
| 3 | `03-regression.R` "长度不匹配" | `glm` 自动删除含 NA 行，`fitted()` 长度短于原数据 → `pROC` 报错 | 显式 `drop_na()` 构造完整病例 |
| 4 | `03-regression.R` `add_global_p()` 失败 | 缺 `parameters` 包（gtsummary 依赖链） | 补装 |
| 5 | `05-prediction.R` "有序因子非数值水平" | `rms::lrm` 不接受 ordered factor + 文本水平 | 建模前转无序因子 |
| 6 | `05-prediction.R` `validate(dxy=TRUE)` 报错 | 新版 `rms` 已移除该参数 | 改为 `validate(fit, B=200)` |
| 7 | `05-prediction.R` DCA 报"协变量须在 0-1 之间" | `dcurves` 公式右侧要**预测概率**，不是原始变量 | 先算 `p_hat` 再传入 |
| 8 | `05-prediction.R` Cox 列线图"x/y 长度不等" | `survest(newdata=)` 用法不适用 nomogram | 改用 `Survival(fit)(t, lp=)` 标准写法 |

第 3、7 条是**临床统计里极其常见的坑**（NA 导致的长度错位、把协变量当概率喂给 DCA），已在对应 `references/` 中说明。

## 二·补 · 已修复的收录缺陷（2026-12-06 批次 04 发现）

### 缺陷

初次生成 catalog 时，脚本按"`HTTP 200` **且**抓到 `<title>`"判定通过。
**部分页面标题为空**（PDF、纯跳转页、标题在压缩流较后位置），被静默丢弃。

后果：**两本最重要的方法学著作未进目录**——

| 漏收 | 为什么严重 |
|---|---|
| Regression Modeling Strategies（Harrell） | 预测模型与列线图的方法学权威 |
| Flexible Imputation of Missing Data（van Buuren） | 多重插补的权威 |

批次 04 学习 FIMD 时按关键词检索 catalog 才发现——**这是"学习过程反过来校验索引"的实例**。

### 修复

1. 用改进版验证器（完整读取响应并解压后再解析标题）重验 6 个曾被丢弃的链接，全部 200
2. 补回 6 条：RMS、FIMD、R in Action 3e、An Introduction to R、The R Language Definition、Writing R Extensions
3. 全表重新编号并同步各节计数：**193 → 199 条**

### 教训

判定标准不能只依赖"能否解析标题"。对**已知重要的资源**，应额外用关键词反向检索 catalog 做交叉校验：

```bash
grep -i "关键词" catalog/books.md   # 若为空，说明该资源没被收录
```

## 三、未验证 / 局限

| 项 | 状态 | 说明 |
|---|---|---|
| Quarto 整篇渲染 | ❌ 未验证 | 本机无 Quarto CLI；R 代码块已验证，YAML 与渲染参数按官方文档编写 |
| 教材内容的"读过" | ❌ 不可能 | 见上文"关于 100 本教材的实际含义" |
| 链接长期有效性 | ⚠️ 时效性 | 验证时点为 2026-12-06；书站迁移/改版会导致失效，建议每季度重跑一次验证脚本 |
| 统计方法学正确性 | ⚠️ 需同行评议 | 方法论基于主流教科书与指南（TRIPOD/STROBE），但**不能替代统计学家审阅** |
| 多语言 CRAN 文档 | ✅ 已验证 | 43 份其他语种译本全部 200，单独归档，未计入主表 |

## 四、复现验证

验证脚本保留在仓库根目录 `tools/verify_links.py`（用法见文件内注释）。重跑方式：

```bash
cd R-Statistic
python3 tools/verify_links.py catalog/books.md    # 抽查或全量重验
```
