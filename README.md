# R-Statistic · R 语言医学统计学习工作区

> 4 周冲刺：R4DS 基础（2 周）→ 阿越临床统计（2 周）。每日 0.5–1h，代码手抄，每日作业，笔记入脚本注释。

## 文件结构

```
R-Statistic/
├── R-Statistic.Rproj     # 双击打开项目
├── README.md
├── R学习计划.md           # 计划源文件
├── index.html             # 计划面板（GitHub Pages 首页，打卡 + 进度）
├── CODESTYLE.md          # 代码风格
├── skills/
│   └── clinical-medical-stats/   # 临床统计技能包（见下节）
├── tools/verify_links.py # 链接有效性复查工具
├── scripts/              # 每日脚本：主题_YYYYMMDD.R
├── data/                 # 数据
└── output/               # 输出：主题_YYYYMMDD.ext
```

## 技能包：临床医学统计（clinical-medical-stats）

`skills/clinical-medical-stats/` 是一套可复用的临床统计方法论 + 代码模板，**全部实测验证**。

| 内容 | 规模 | 说明 |
|---|---|---|
| `SKILL.md` | — | 入口：方法决策树、7 步工作流、质量门 |
| `catalog/books.md` | **193** | 教材与在线书（含 43 份其他语种官方文档） |
| `catalog/packages.md` | **189** | R 包与开源项目 |
| `catalog/videos.md` | **17** | 视频课程 |
| `references/` | 28 篇 | 工作流 / 数据准备 / 表1 / 描述与检验 / 回归 / 生存 / 预测模型 / 缺失值 / 报告规范 / 代码风格 / 分类变量编码 / **因果推断** / **Meta 分析** / 标准化率 / **诊断准确性** / **纵向与重复测量** / **复杂设计与整群随机** / **R 工程** / **Shiny 与 API** / **机器学习** / **临床 ML 专题** / **表型分型** / **聚类算法全谱** / **降维** / **聚类评估** / **CKD-MBD 面板** |
| `templates/` | 22 个 | 可运行的 R 脚本与 Quarto 报告，已在 R 4.6.1 实测通过 |
| `sessions/` | — | **外部记忆**：INDEX 分层进度表（T1–T4）+ KNOWLEDGE 蒸馏知识库 + 14 批学习记录 |
| `VERIFICATION.md` | — | 验证方法、通过率、剔除项、已修 bug |
| `COMPLETENESS.md` | — | **完整性声明**：交付了什么、验证到什么程度、没做什么 |

```bash
# 从模板开始一个临床分析
cp skills/clinical-medical-stats/templates/*.R scripts/
# 定期复查链接有效性
python3 tools/verify_links.py
```

**注意**：清单不是"要读完的书"，而是定向查阅索引；统计结论仍需同行与方法学审阅。

## 开始

1. 装 R + RStudio（R：<https://mirrors.tuna.tsinghua.edu.cn/CRAN/>）
2. 双击 `R-Statistic.Rproj` 打开项目
3. 浏览器打开 `index.html`；从 `scripts/w1d1_setup.R`（先重命名为 `setup_日期.R`）开始 Day 1

## 部署（GitHub Pages）

```bash
git init -b main
git add .
git commit -m "init: R医学统计4周学习计划"
git remote add origin https://github.com/jutraman/r-statistic.git
git push -u origin main
```

仓库地址：<https://github.com/jutraman/r-statistic>；
推送后仓库 Settings → Pages → Deploy from a branch → main / (root)，1–2 分钟后访问 <https://jutraman.github.io/r-statistic/>。
`.gitignore` 已排除 `data/`、`output/`（患者数据不入库）；push 前用 `git status` 再确认一遍。

国内镜像（Gitee）：<https://gitee.com/jutraman/r-statistic>；`git push` 会同时推送 GitHub 与 Gitee。

## 部署排错

Pages 部署偶发失败（`actions/deploy-pages` 步骤报错，前序 `configure-pages`/`upload-pages-artifact` 都成功）。
属于 GitHub 侧瞬时问题，**推一个空提交重跑即可**：

```bash
git commit --allow-empty -m "chore: 重新触发 Pages 部署"
git push
```

判断方法：`git ls-tree -r origin/main --name-only | grep 文件名` 若远程有该文件而网页 404，
说明是部署未落地，不是推送失败。

## 资源

| 阶段 | 资源 | 地址 |
|---|---|---|
| 第 1–2 周 | R4DS 2e 中文版 | <https://books-zh-cn.github.io/r4ds-zh-cn/> |
| | R4DS 2e 英文原版 | <https://r4ds.hadley.nz/> |
| | 习题解答（章节号 = 书 +1） | <https://mine-cetinkaya-rundel.github.io/r4ds-solutions/> |
| 第 3–4 周 | B 站教程（主教程，10 集） | <https://www.bilibili.com/video/BV1Hu2nYnEaF/> |
| | 教材《R语言实战医学统计》 | <https://ayueme.github.io/R_medical_stat/> |
| 工具书 | Epi R Handbook / R Cookbook | <https://epirhandbook.com/> / <https://rc2e.com/> |
| 毕业后 | 《R语言实战临床预测模型》 | <https://ayueme.github.io/R_clinical_model/> |

## 打卡

- 打卡存本机浏览器；换设备：页面「备份到云端」→ 复制 JSON → GitHub/Gitee 网页编辑 `progress.json` 粘贴提交 → 新设备「云端恢复」
- 每日 `git push` 学习脚本——GitHub 贡献图即打卡记录，仓库即学习成果集

## 数据

- 书配套数据：B 站第 1 集视频说明领取
- 作业数据：`survival::pbc`（R 自带临床队列）；R4DS 部分用 `nycflights13` / `palmerpenguins`
- 数据文件与建表代码可复制；分析、统计、绘图代码一律手抄
