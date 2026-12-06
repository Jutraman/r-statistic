# 怎么用这个 skill

> 三种用法，按你的场景选一种。**多数人应该从「用法 A」开始。**

---

## 用法 A · 我要做一份临床数据分析（最常见）

### A1 · 五分钟跑通第一个例子

```r
# ① 复制模板到你的项目
file.copy(
  list.files("path/to/skills/clinical-medical-stats/templates",
             pattern = "\\.R$", full.names = TRUE),
  "scripts/"
)

# ② 跑初始化（会装依赖 + 建目录）
source("scripts/00-setup.R")
```

第一次跑 `00-setup.R` 会装 **47 个包（去重后）**（10–20 分钟）。分两组：

| 组 | 包数 | 覆盖的模板 |
|---|---|---|
| **核心** | 23 | 00–07、11 |
| **支线**（7 组） | 24 | 08 因果 / 09 Meta / 10 诊断 / 12 样本量 / 13–14 纵向 / 15–18 工程与交付 |

⚠️ 注意：**08–12 也需要支线包**，不是"核心就够"。

默认会把全部 47 个装上（省得中途缺包）。想精简：

```r
# 编辑 00-setup.R，把这行注释掉（它一次性装全部支线）
# invisible(lapply(names(pkgs_extra), function(g) install_group(pkgs_extra[[g]], g)))

# 然后按需只装你要的
install_group(pkgs_extra[["统计基础补全（08–12）"]], "统计补全")
```

```r
# ③ 跑清洗（用内置 pbc 数据演示）
source("scripts/01-clean.R")   # → data/derived/clean.rds

# ④ 出表 1
source("scripts/02-table1.R")  # → output/tables/table1.docx
```

**这就是完整的一个最小闭环。** 后面 03→06 依次是回归、生存、预测模型、报告。

### A2 · 换成你自己的数据

只改 **`01-clean.R` 的第 1、2 节**，后面全部不动：

```r
# ---- 1. 导入（三选一）----
dat_raw <- readr::read_csv("data/raw/yourdata.csv")
# dat_raw <- readxl::read_excel("data/raw/yourdata.xlsx")
# dat_raw <- haven::read_sav("data/raw/yourdata.sav")   # SPSS

# ---- 2. 清洗 ----
dat <- dat_raw |>
  mutate(
    event = as.integer(status == "死亡"),   # 结局编码
    sex   = factor(sex, levels = c("男","女")),
    ...
  ) |>
  select(id, time, event, age, sex, bili, ...)   # 只留分析变量
```

⚠️ **两个必改**：
1. 结局变量名要统一成 `event`（0/1），否则 03–06 全要改
2. `select()` 里的变量名要与后面模板一致；不一致就同步改后面

**改完先跑 `stopifnot()` 那一段**——它会替你检查有无重复 ID、越界值、非法结局编码。

### A3 · 不知道该用哪个模板

对照你的问题查：

| 你要做的事 | 模板 | 参考文档 |
|---|---|---|
| 清洗数据、编码变量 | 01 | `02-data-prep.md` |
| 出基线表 Table 1 | 02 | `03-table1-baseline.md` |
| 做回归、算 OR/HR | 03 | `05-regression.md` |
| 随访数据、生存分析 | 04 | `06-survival.md` |
| 建预测模型、列线图、ROC 校准 DCA | 05 | `07-prediction-model.md` |
| 出可重复报告 | 06 | `09-reporting-standards.md` |
| 搞不清哑变量怎么编 | 07 | `11-encoding-contrasts.md` |
| 观察性数据要控混杂 | 08 | `12-causal-inference.md` |
| 做 Meta 分析 | 09 | `13-meta-analysis.md` |
| 评价诊断试验 | 10 | `14-diagnostic-accuracy.md` |
| 给统计量算置信区间 | 11 | `04-descriptive-inference.md` |
| 研究设计阶段算样本量 | 12 | `07` §样本量 / `21` |
| 同一病人多次随访 | 13 | `15-longitudinal-models.md` |
| 多中心、整群随机 | 14 | `16-complex-designs.md` |
| 要给代码写测试 | 15 | `17-r-engineering.md` |
| 上机器学习 | 16 | `19-machine-learning.md` |
| 非劣效试验、亚组分析 | 17 | `21` / `22` |
| 做计算器或给系统接模型 | 18 | `18-shiny-api.md` |

### A4 · 遇到具体统计问题

**不要从头读 22 篇。** 按这个顺序查：

```
① sessions/KNOWLEDGE.md        ← 先查这里（23 节硬事实：阈值、函数陷阱、代码签名）
② SKILL.md 的「核心决策树」     ← 方法选不出来时看
③ 对应主题的 references/xx.md  ← 具体做法
④ catalog/                     ← 找某本书/某个包
```

`KNOWLEDGE.md` 是性价比最高的文件——里面全是"踩过才知道"的坑，比如：

- `glm()` 会删含 NA 的行 → `fitted()` 变短 → `pROC` 报长度不匹配
- `MASS::select` 掩盖 `dplyr::select`
- `boot.ci` 返回布局按 type 不同，取错索引不报错
- 有序因子进模型默认正交多项式编码，系数是趋势分量不是各水平 OR

---

## 用法 B · 我只要查资料（不用代码）

```bash
open skills/clinical-medical-stats/SKILL.md          # 入口：决策树 + 工作流
open skills/clinical-medical-stats/COMPLETENESS.md   # 边界：能做什么、不能做什么
```

**推荐阅读顺序**：
1. `COMPLETENESS.md` —— 先知道边界，避免误用
2. `SKILL.md` 的「核心决策树」—— 5 步定方法
3. `sessions/KNOWLEDGE.md` —— 快速避坑
4. 按需跳 `references/`

**找资源**：`catalog/books.md`（199 本）、`packages.md`（191 个包）、`videos.md`（17 个课程），
全部经过实测验证，可直接点开。

---

## 用法 C · 作为 AI 技能

本目录遵循通用的 Agent Skills 结构（`SKILL.md` 带 YAML frontmatter + `references/` + `templates/`）。

| 工具 | 怎么用 |
|---|---|
| **DeepSeek Harness** | DSH 的 skill 走 bundle 插件分发，**不能直接放目录**。变通：把 `SKILL.md` 内容贴进项目规则/记忆文件 |
| **Claude Code / 兼容 Agent Skills 的工具** | 整个 `clinical-medical-stats/` 目录放进 skills 目录 |
| **Cursor / Cline / Windsurf** | 把 `SKILL.md` 内容加进 `.cursorrules` 或项目说明 |
| **任意对话式 AI** | 粘贴 `SKILL.md`；需要细节时再粘对应 `references/xx.md` |

**关键设计**：全是纯 Markdown + R 脚本，不锁定任何平台。换工具不用重写。

---

## 第一次用最容易踩的 5 个坑

| 坑 | 现象 | 解决 |
|---|---|---|
| **没跑 00-setup 就跑 05** | `there is no package called 'rms'` | 先 `source("00-setup.R")` |
| **不在 RStudio 项目里** | 路径找不到 `data/derived/clean.rds` | 双击 `.Rproj` 打开，或 `setwd()` 到项目根（仅临时） |
| **改了 01 的变量名但没改 03** | 03 报 `object 'xxx' not found` | 变量名在 01–06 之间是共享契约，改一处要全局搜 |
| **rms 的 datadist 报错** | `dataset dd not found` | 已在模板里用 `assign("dd", dd, envir = globalenv())` 处理；自己写时也要加 |
| **Quarto 报告渲染不出** | `quarto` 命令不存在 | 装 Quarto CLI（<https://quarto.org>），或用 `rmarkdown::render()` |

---

## 文件说明（哪个该看，哪个不用管）

```
clinical-medical-stats/
├── SKILL.md            ★ 入口。决策树 + 工作流 + 质量门
├── COMPLETENESS.md     ★ 先读。范围、验证程度、不覆盖什么
├── INSTALL.md            本文件
├── VERIFICATION.md       验证记录（想知道"这些结论靠谱吗"再看）
│
├── references/         ★ 22 篇方法论，按需查，不用通读
├── templates/          ★ 19 个可运行脚本，复制即用
├── sessions/
│   ├── KNOWLEDGE.md   ★★★ 硬事实库，性价比最高
│   ├── INDEX.md          399 项资源的分层与学习进度
│   └── batch*.md         学习记录（想知道某结论怎么来的再看）
│
├── catalog/              资源索引（书/包/视频），找东西时用
└── tools/                链接验证脚本（定期复查用）
```

**日常只用三个**：`SKILL.md`（定方法）、`KNOWLEDGE.md`（避坑）、`templates/`（抄代码）。

---

## 验证这套东西真能跑

```bash
# 检查资源链接是否还有效（书站会迁移）
python3 tools/verify_links.py
```

模板的实测记录（含基准数值，可作回归测试基线）在 `VERIFICATION.md`。

**基准值**（`survival::pbc`，你跑出来应该接近）：

| 指标 | 期望值 |
|---|---|
| 表观 C-index | 0.826 |
| Bootstrap 校正 C-index | 0.809 |
| AUC (95% CI) | 0.826 (0.785–0.867) |
| 校准斜率 | 1.008 |
| 诊断 PPV（患病率 0.5%） | 0.083 |
| 数据泄漏时的 AUC | 1.000（**出现即说明特征里混入了结局信息**） |

跑出来的数和这里差很多，先怀疑数据或变量编码，不是模板的问题。
