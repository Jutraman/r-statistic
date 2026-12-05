# 日期：____ | 主题：数据清洗 | 目标：产出 data/derived/clean.rds
# 演示数据：survival::pbc（梅奥诊所原发性胆汁性肝硬化队列，418 例）
# 换成自己的数据时：只改「1. 导入」和「2. 清洗」两节，后面不动

library(tidyverse)

# ---- 1. 导入 ----------------------------------------------------
# 真实项目（任选其一）：
# dat_raw <- readr::read_csv("data/raw/yourdata.csv")
# dat_raw <- readxl::read_excel("data/raw/yourdata.xlsx")
# dat_raw <- haven::read_sav("data/raw/yourdata.sav")

# 演示（开箱可跑）：
dat_raw <- survival::pbc |> as_tibble()

# 兼容不同 survival 版本：旧版列名 futime，新版改名 time
if (!"time" %in% names(dat_raw) && "futime" %in% names(dat_raw)) {
  dat_raw <- rename(dat_raw, time = futime)
}
dat_raw <- janitor::clean_names(dat_raw)

glimpse(dat_raw)

# ---- 2. 清洗 ----------------------------------------------------
dat <- dat_raw |>
  # 生存结局：status 0=删失 1=移植 2=死亡；此处比较"死亡 vs 其他"
  mutate(
    event  = as.integer(status == 2),
    time_m = time / 30.44,                       # 天 → 月
    sex    = factor(sex, levels = c("m", "f"), labels = c("男", "女")),
    stage  = factor(stage, levels = 1:4,
                    labels = c("I", "II", "III", "IV"), ordered = TRUE),
    edema  = factor(edema, levels = c(0, 0.5, 1),
                    labels = c("无", "轻度", "中重度"), ordered = TRUE),
    age_grp = cut(age, breaks = c(-Inf, 50, 60, Inf),
                  labels = c("<50", "50-59", "≥60"), right = FALSE)
  ) |>
  select(id, time_m, event, age, age_grp, sex,
         bili, albumin, platelet, stage, edema)

# ---- 3. 校验（断言：数据换版本时立即暴露）------------------------
stopifnot(
  nrow(dat) > 0,
  !any(duplicated(dat$id)),
  all(dat$age > 0 & dat$age < 120),
  all(dat$event %in% c(0L, 1L)),
  all(dat$time_m > 0),
  is.factor(dat$sex)
)

# ---- 4. 缺失概览 ------------------------------------------------
print(naniar::miss_var_summary(dat))

# ---- 5. 输出 ----------------------------------------------------
saveRDS(dat, "data/derived/clean.rds")
message("已保存：", nrow(dat), " 行 × ", ncol(dat), " 列 → data/derived/clean.rds")
