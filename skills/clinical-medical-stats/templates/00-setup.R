# 日期：____ | 主题：项目初始化 | 目标：依赖、目录、全局选项就位
# 用法：每个新项目复制此文件，改第一行，跑一遍再开始分析

# ---- 1. 依赖 ----------------------------------------------------
pkgs <- c(
  "tidyverse",   # 数据操作与绘图
  "janitor",     # 表格清洗
  "gtsummary",   # 出版级表格
  "flextable",   # Word 表格输出
  "survival",    # 生存分析
  "survminer",   # KM 图美化
  "pROC",        # ROC / AUC
  "rms",         # 列线图 / 校准 / C-index
  "mice",        # 多重插补
  "naniar",      # 缺失值探查
  "emmeans",     # 事后比较 / 边际均值
  # —— 以下为实测中发现"不装就会在中途报错"的隐式依赖 ——
  "ResourceSelection",  # Hosmer-Lemeshow 检验（03 用到）
  "broom.helpers",      # gtsummary 的 add_global_p 依赖（>= 1.20.0）
  "parameters",         # gtsummary add_global_p 的 anova 后端
  "dagitty"             # DAG 调整集计算（references/12）
)

new_pkgs <- setdiff(pkgs, rownames(installed.packages()))
if (length(new_pkgs) > 0) {
  message("安装缺失包：", paste(new_pkgs, collapse = ", "))
  install.packages(new_pkgs, repos = "https://mirrors.tuna.tsinghua.edu.cn/CRAN/")
}

invisible(lapply(pkgs, function(p) {
  suppressPackageStartupMessages(library(p, character.only = TRUE))
}))

# ---- 2. 目录 ----------------------------------------------------
dirs <- c("data/raw", "data/derived", "output/tables", "output/figures", "output/reports")
invisible(lapply(dirs, dir.create, recursive = TRUE, showWarnings = FALSE))

# ---- 3. 全局选项 ------------------------------------------------
options(
  stringsAsFactors = FALSE,
  dplyr.summarise.inform = FALSE,
  scipen = 999
)
set.seed(2026)   # 复现性：bootstrap / 插补 / 交叉验证前统一设定

# ---- 4. 小工具 --------------------------------------------------
fmt_p <- function(p, digits = 3) {
  ifelse(is.na(p), NA_character_,
         ifelse(p < 0.001, "<0.001", formatC(p, digits = digits, format = "f")))
}

fmt_ci <- function(est, lo, hi, digits = 2) {
  sprintf(paste0("%.", digits, "f (%.", digits, "f–%.", digits, "f)"), est, lo, hi)
}

message("环境就绪：R ", getRversion(), " | 工作目录 ", getwd())
