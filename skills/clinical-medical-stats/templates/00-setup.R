# 日期：____ | 主题：项目初始化 | 目标：依赖、目录、全局选项就位
# 用法：每个新项目复制此文件，改第一行，跑一遍再开始分析

# ---- 1. 依赖 ----------------------------------------------------
# 分两组：core 必装；extra 按需（用不到机器学习就别装那 6 个重包）
pkgs_core <- c(
  # 数据处理
  "tidyverse", "janitor", "readxl", "haven",
  # 表格与报告
  "gtsummary", "flextable", "knitr", "rmarkdown",
  # 统计基础
  "survival", "survminer", "pROC", "rms", "emmeans", "effectsize", "car", "lmtest",
  # 缺失
  "mice", "naniar",
  # 预测与验证
  "dcurves", "boot",
  # 隐式依赖（不装会在中途报错，来自实测）
  "ResourceSelection",   # hoslem.test()
  "broom.helpers",       # gtsummary::add_global_p() 需 >= 1.20.0
  "parameters"           # 同上，anova 后端
)

pkgs_extra <- list(
  # 只想做"主分析 + 常见统计"，装这一个分组即可覆盖 08–12
  `统计基础补全（08–12）` = c("dagitty", "MatchIt", "cobalt", "PSweight",
                              "meta", "epiR", "pwr", "pmsampsize", "TrialSize"),
  `因果推断（08）`      = c("dagitty", "MatchIt", "cobalt", "PSweight"),
  `Meta 分析（09）`     = c("meta"),
  `诊断准确性（10）`    = c("epiR"),
  `样本量（12/17）`     = c("pwr", "pmsampsize", "TrialSize"),
  `纵向与复杂设计（13/14）` = c("lme4", "geepack", "survey", "performance"),
  `机器学习（16）`      = c("tidymodels", "ranger", "glmnet", "xgboost", "themis", "shapviz"),
  `工程与交付（15/18）` = c("testthat", "future", "furrr", "shiny", "plumber")
)

install_group <- function(pkgs, label) {
  new <- setdiff(pkgs, rownames(installed.packages()))
  if (!length(new)) { message("✅ ", label, "：已齐"); return(invisible(TRUE)) }
  message("安装 ", label, "：", paste(new, collapse = ", "))
  install.packages(new, repos = "https://mirrors.tuna.tsinghua.edu.cn/CRAN/")
  still <- setdiff(pkgs, rownames(installed.packages()))
  if (length(still)) warning(label, " 仍缺：", paste(still, collapse = ", "))
  invisible(!length(still))
}

# —— 第一次使用：装 core 即可跑 00–12 ——
install_group(pkgs_core, "核心包")

# —— 需要某条支线时，单独装对应组（按需取消注释）——
# install_group(pkgs_extra[["机器学习（16）"]], "机器学习")
# install_group(pkgs_extra[["纵向与复杂设计（13/14）"]], "纵向与复杂设计")
# install_group(pkgs_extra[["工程与交付（15/18）"]], "工程与交付")

# 一次性装全部（第一次用建议直接跑这行，省得中途缺包）
invisible(lapply(names(pkgs_extra), function(g) install_group(pkgs_extra[[g]], g)))

invisible(lapply(pkgs_core, function(p) {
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
