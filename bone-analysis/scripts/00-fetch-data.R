# NHANES 2017-2018 骨健康数据获取
# 用法：source("scripts/00-fetch-data.R")
# 说明：需联网；首次运行约 1–2 分钟。下载后存 data/raw/，后续分析不再联网。

.libPaths(c("/Users/jutraman/Desktop/workspace/.rlib2", .libPaths()))
suppressPackageStartupMessages(library(nhanesA))

files <- c(DEMO_H = "demographics", BMX_H = "body measures",
           DXXFEM_H = "femur DXA", OHQ_H = "osteoporosis questionnaire")

for (code in names(files)) {
  out <- file.path("data/raw", paste0(code, ".rds"))
  if (file.exists(out)) { message("已存在，跳过：", code); next }
  message("下载 ", code, "（", files[[code]], "）…")
  d <- nhanes(code, translated = FALSE)
  saveRDS(d, out)
  cat(sprintf("  %s: %d 行 × %d 列\n", code, nrow(d), ncol(d)))
}
message("数据就绪")
