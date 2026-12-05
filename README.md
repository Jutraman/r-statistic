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
├── scripts/              # 每日脚本：主题_YYYYMMDD.R
├── data/                 # 数据
└── output/               # 输出：主题_YYYYMMDD.ext
```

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
