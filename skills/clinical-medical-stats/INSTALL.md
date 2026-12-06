# 使用与安装

本技能包是**纯文档 + R 脚本**，不依赖私有运行时。三种用法：

## A · 直接当文档读（零安装）

```bash
open skills/clinical-medical-stats/SKILL.md
```

`SKILL.md` 是入口，含方法决策树与 7 步工作流。按需跳进 `references/`。

**推荐阅读顺序**：
1. `SKILL.md` 的「核心决策树」——先定方法，再写代码
2. `sessions/KNOWLEDGE.md`——全是踩过才知道的坑，性价比最高
3. 需要哪块看哪块：`references/01`–`13`

## B · 在 RStudio 里用模板

```r
# 1. 复制模板到你的项目
file.copy(
  list.files("path/to/skills/clinical-medical-stats/templates",
             full.names = TRUE, pattern = "\\.R$"),
  "scripts/", overwrite = FALSE
)

# 2. 从 00-setup.R 开始，按 01→09 顺序跑
```

模板设计为**开箱可跑**：用 `survival::pbc` 内置数据演示，换成你的数据只改「导入」一节。

## C · 作为 AI 技能（Agent Skills 约定）

本目录遵循通用的 skill 结构（`SKILL.md` + `references/` + `templates/`），
`SKILL.md` 带 YAML frontmatter（`name` / `description`）。

| 工具 | 用法 |
|---|---|
| DeepSeek Harness | DSH 的 skill 通过 bundle 插件分发，**不能直接放入**。可先把 `SKILL.md` 内容作为项目规则/记忆文件引用。 |
| Claude Code / 同类 | 将整个 `clinical-medical-stats/` 目录放入 skills 目录即可 |
| Cursor / Cline | 把 `SKILL.md` 内容加入 `.cursorrules` 或项目说明 |
| 任意 LLM 对话 | 直接粘贴 `SKILL.md`，需要细节时再粘对应 `references/` 文件 |

**关键设计**：所有知识都是纯 Markdown，不锁定任何平台。换工具不用重写。

## 依赖

`templates/00-setup.R` 会检查并安装全部依赖。最小必需集：

```r
c("tidyverse", "gtsummary", "survival", "rms", "pROC", "mice", "naniar")
```

完整清单（含各模板的隐式依赖）：

```r
c("tidyverse","janitor","gtsummary","flextable","survival","survminer",
  "pROC","rms","mice","naniar","emmeans","pmsampsize",
  "ResourceSelection",   # hoslem.test()
  "broom.helpers",       # gtsummary::add_global_p() 需要 >=1.20.0
  "parameters",          # 同上
  "dagitty",             # DAG 调整集
  "meta",                # Meta 分析
  "epiR",                # 诊断准确性
  # 纵向与复杂设计
  "lme4","geepack","survey","performance",
  # 机器学习
  "tidymodels","ranger","glmnet","xgboost","themis","shapviz",
  # 工程
  "testthat","profvis","future","furrr",
  # 交付
  "shiny","plumber")
```

> 这几个"隐式依赖"是被实测逼出来的：不装会在分析跑到一半才报错。

## 验证环境

想知道模板在你机器上能不能跑：

```bash
# 在仓库根目录
python3 tools/verify_links.py     # 检查资源链接是否仍有效
```

R 模板的实测记录（含基准数值）见 `VERIFICATION.md`。

## 目录速查

```
clinical-medical-stats/
├── SKILL.md            ← 先读这个
├── VERIFICATION.md     ← 验证方法与已修的 bug
├── catalog/            ← 199 教材 / 191 项目 / 17 视频（全部实测）
├── references/         ← 13 篇方法论
├── templates/          ← 9 个可运行 R 脚本
└── sessions/           ← INDEX 进度 + KNOWLEDGE 蒸馏知识 + 7 批学习记录
```
