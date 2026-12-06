# 日期：20261206 | 主题：数据清洗与结局定义 | 数据：NHANES 2017-2018
# 目标：产出 data/derived/analysis.rds（40 岁以上、有股骨颈 BMD 的成人）
# 依 skill: references/02-data-prep.md

library(tidyverse)

# ---- 1. 导入（只读本地缓存，不联网）-------------------------------
demo <- readRDS("data/raw/DEMO_H.rds")
bmx  <- readRDS("data/raw/BMX_H.rds")
fem  <- readRDS("data/raw/DXXFEM_H.rds")
ohq  <- readRDS("data/raw/OHQ_H.rds")

cat(sprintf("原始：DEMO %d / BMX %d / DXA %d / OHQ %d 行\n",
            nrow(demo), nrow(bmx), nrow(fem), nrow(ohq)))

# ---- 2. 合并（left_join 以 DEMO 为主，检查行数不暴增）-------------
# skill 铁律：合并前后行数要能解释
n0 <- nrow(demo)
dat <- demo |>
  left_join(bmx |> select(SEQN, BMXBMI, BMXWT, BMXHT), by = "SEQN") |>
  left_join(fem |> select(SEQN, DXXNKBMD, DXXOFBMD, DXAFMRST), by = "SEQN") |>
  left_join(ohq |> select(SEQN, OHQ030, OHQ770), by = "SEQN")

stopifnot(nrow(dat) == n0)   # 合并不应增加行（右表 SEQN 唯一）
cat("合并后行数不变：", nrow(dat), "\n")

# ---- 3. 变量编码 --------------------------------------------------
dat <- dat |>
  mutate(
    age    = RIDAGEYR,                                     # 80 = 80 岁以上（顶编码）
    sex    = factor(RIAGENDR, levels = c(1, 2), labels = c("男", "女")),
    race   = factor(RIDRETH3,
                    levels = c(3, 4, 1, 2, 6, 7),
                    labels = c("非西班牙裔白人", "非西班牙裔黑人",
                               "墨西哥裔", "其他西班牙裔",
                               "非西班牙裔亚裔", "其他/多种")),
    bmi    = BMXBMI,
    pir    = INDFMPIR,                                     # 贫困收入比
    bmd_fn = DXXNKBMD,                                     # 股骨颈 BMD (g/cm²)
    bmd_tf = DXXOFBMD,                                     # 全髋 BMD
    # 调查设计变量（NHANES 复杂抽样，见 references/16）
    w_mec  = WTMEC2YR,
    psu    = SDMVPSU,
    strata = SDMVSTRA
  )

# ---- 4. 分析人群：≥40 岁 + 有效 BMD ------------------------------
# 排除理由要能交代清楚（STROBE 要求流程图思路）
step1 <- dat |> filter(age >= 40)
step2 <- step1 |> filter(!is.na(bmd_fn))

cat(sprintf("≥40 岁：%d 例；有股骨颈 BMD：%d 例（DXA 未做/无效 %d 例）\n",
            nrow(step1), nrow(step2), nrow(step1) - nrow(step2)))

# ---- 5. T 值：用 NHANES 2005-2006 的年轻白人女性作参考 -------------
# 为什么不用本期数据：2017-2018 的股骨 DXA 只测 40 岁以上，本周期没有 20-29 岁参考人群
# 标准做法：T = (BMD − 年轻成人均值) / 年轻成人 SD，参考人群取 20-29 岁非西班牙裔白人女性
fem_d  <- readRDS("data/raw/DXXFEM_D.rds")
demo_d <- readRDS("data/raw/DEMO_D.rds")

ref <- merge(fem_d[, c("SEQN", "DXXNKBMD")],
             demo_d[, c("SEQN", "RIDAGEYR", "RIAGENDR", "RIDRETH1")],
             by = "SEQN") |>
  filter(RIDAGEYR >= 20, RIDAGEYR <= 29, RIAGENDR == 2,
         RIDRETH1 == 3, !is.na(DXXNKBMD))

ref_mean <- mean(ref$DXXNKBMD); ref_sd <- sd(ref$DXXNKBMD)
cat(sprintf("参考人群（2005-06 年轻白人女性 n=%d）：均值 %.4f，SD %.4f g/cm2\n",
            nrow(ref), ref_mean, ref_sd))

# ---- 5b. 计算 T 值与 WHO 分类 -------------------------------------
dat2 <- step2 |>
  mutate(
    t_score = (bmd_fn - ref_mean) / ref_sd,
    # WHO 分类（right = FALSE：区间左闭右开）
    who_cat = cut(t_score, c(-Inf, -2.5, -1.0, Inf),
                  labels = c("骨质疏松", "低骨量", "正常"), right = FALSE),
    osteo   = as.integer(t_score <= -2.5),        # 主结局
    age_grp = cut(age, c(40, 55, 65, Inf), right = FALSE,
                  labels = c("40-54", "55-64", "≥65")),
    bmi_cat = cut(bmi, c(-Inf, 18.5, 25, 30, Inf), right = FALSE,
                  labels = c("<18.5", "18.5-24.9", "25-29.9", "≥30")),
    pir_low = as.integer(!is.na(pir) & pir < 1.3)   # 低收入：< 联邦贫困线 130%
  )

cat("WHO 分类分布：\n"); print(table(dat2$who_cat, useNA = "ifany"))

# ---- 6. 断言校验（skill 要求：数据换版本立即暴露）-----------------
stopifnot(
  nrow(dat2) > 0,
  !any(duplicated(dat2$SEQN)),
  all(dat2$age >= 40 & dat2$age <= 80),
  all(dat2$bmd_fn > 0.2 & dat2$bmd_fn < 2),
  all(dat2$osteo %in% c(0L, 1L)),
  all(dat2$t_score >= -6 & dat2$t_score <= 6)
)

# ---- 7. 缺失概览 --------------------------------------------------
cat("\n关键变量缺失：\n")
dat2 |>
  summarise(across(c(age, sex, race, bmi, pir, bmd_fn, osteo),
                   ~ sum(is.na(.x)))) |>
  pivot_longer(everything(), names_to = "变量", values_to = "缺失数") |>
  filter(缺失数 > 0) |>
  print()

# ---- 8. 输出 ------------------------------------------------------
out <- dat2 |>
  select(SEQN, age, age_grp, sex, race, bmi, bmi_cat, pir, pir_low,
         bmd_fn, bmd_tf, t_score, who_cat, osteo, w_mec, psu, strata)

saveRDS(out, "data/derived/analysis.rds")
saveRDS(c(mean = ref_mean, sd = ref_sd), "data/derived/reference.rds")
message(sprintf("已保存：%d 例 × %d 列 → data/derived/analysis.rds", nrow(out), ncol(out)))
