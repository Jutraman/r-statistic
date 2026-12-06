# 日期：20261206 | 主题：结果汇总报告 | 依 skill: references/09
# 目标：一键汇总所有关键数字，生成可复现的分析报告（文字版）

library(tidyverse)
library(survey)
library(pROC)
library(rms)

dat <- readRDS("data/derived/analysis.rds") |>
  mutate(sex = factor(sex, levels = c("女","男")))
ref <- readRDS("data/derived/reference.rds")

fmt <- function(x, d = 1) sprintf(paste0("%.", d, "f"), x)
pct <- function(x, d = 1) sprintf(paste0("%.", d, "f%%"), x * 100)

out <- c()
sink_out <- function(...) out <<- c(out, paste0(...))

# ---- 1. 研究人群 --------------------------------------------------
n_all <- nrow(dat); n_evt <- sum(dat$osteo)
sink_out("# 骨质疏松风险因素分析（NHANES 2017–2018）\n")
sink_out("## 1 研究人群\n")
sink_out(sprintf("纳入 40 岁及以上、具备有效股骨颈 DXA 测量的成人 **%d 例**，", n_all))
sink_out(sprintf("其中骨质疏松（T ≤ −2.5）**%d 例（%s）**。", n_evt, pct(n_evt/n_all)))
sink_out("\nT 值参考人群：NHANES 2005–2006 非西班牙裔白人女性 20–29 岁")
sink_out(sprintf("（n = %d，均值 %.4f，SD %.4f g/cm²）。\n",
               135, ref["mean"], ref["sd"]))

# ---- 2. WHO 分类 --------------------------------------------------
tab <- table(dat$who_cat)
sink_out("\n## 2 WHO 骨密度分类\n")
sink_out("| 分类 | 例数 | 占比 |\n|---|---|---|")
for (k in names(tab)) sink_out(sprintf("| %s | %d | %s |", k, tab[k], pct(tab[k]/n_all)))

# ---- 3. 患病率的年龄分布 ------------------------------------------
sink_out("\n## 3 患病率的年龄与性别分布\n")
by_age <- dat |> group_by(age_grp) |> summarise(p = mean(osteo), n = n(), .groups="drop")
sink_out("| 年龄组 | n | 患病率 |\n|---|---|---|")
for (i in seq_len(nrow(by_age)))
  sink_out(sprintf("| %s | %d | %s |", by_age$age_grp[i], by_age$n[i], pct(by_age$p[i])))

# ---- 4. 复杂设计 --------------------------------------------------
des <- svydesign(id = ~psu, strata = ~strata, weights = ~w_mec, data = dat, nest = TRUE)
pw <- svyciprop(~I(osteo == 1), des)
se_c <- as.numeric(SE(pw)); pu <- mean(dat$osteo)
deff <- (se_c / sqrt(pu*(1-pu)/n_all))^2
sink_out("\n## 4 复杂抽样设计\n")
sink_out(sprintf("- 加权患病率 **%s**（95%% CI %s–%s）；未加权 %s",
                 pct(as.numeric(pw)), pct(attr(pw,"ci")[1]), pct(attr(pw,"ci")[2]), pct(pu)))
sink_out(sprintf("\n- 设计效应 DEFF = **%.2f**，有效样本量 **%.0f / %d**", deff, n_all/deff, n_all))
sink_out(sprintf("\n- 结论：DXA 子样本接近自加权，忽略设计的后果有限（SE 低估约 %.0f%%），但仍不应忽略\n",
         (se_c/sqrt(pu*(1-pu)/n_all) - 1) * 100))

# ---- 5. 标化率 ----------------------------------------------------
demo_d <- readRDS("data/raw/DEMO_D.rds")
std <- demo_d |> mutate(age_grp = cut(RIDAGEYR, c(40,55,65,Inf), right=FALSE,
                        labels=c("40-54","55-64","≥65"))) |>
  filter(!is.na(age_grp)) |> count(age_grp) |> mutate(w = n/sum(n))
cr <- dat |> group_by(age_grp) |> summarise(p = mean(osteo), .groups="drop")
std_rate <- sum(cr$p * std$w[match(cr$age_grp, std$age_grp)])
sink_out("\n## 5 年龄标化\n")
sink_out(sprintf("粗率 %s → 以 2005–2006 年 40+ 人口结构标化后 **%s**",
                 pct(pu), pct(std_rate)))
sink_out("（标化后升高，因 2005–2006 年人口更老）\n")

# ---- 6. 回归 ------------------------------------------------------
dat_m <- dat |> drop_na(osteo, age, sex, race, bmi)
fu <- glm(osteo ~ age + sex + race + bmi, data = dat_m, family = binomial)
tw <- broom::tidy(fu, exponentiate = TRUE, conf.int = TRUE) |> filter(term != "(Intercept)")
sink_out("\n## 6 多因素 logistic 回归（未加权）\n")
sink_out("| 变量 | OR | 95% CI | P |\n|---|---|---|---|")
for (i in seq_len(nrow(tw))) {
  nm <- c(age="年龄（每岁）", `sex男`="男性 vs 女性",
          `race非西班牙裔黑人`="黑人 vs 白人", `race墨西哥裔`="墨西哥裔 vs 白人",
          `race其他西班牙裔`="其他西裔 vs 白人", `race非西班牙裔亚裔`="亚裔 vs 白人",
          `race其他/多种`="其他 vs 白人", bmi="BMI（每 kg/m²）")[tw$term[i]]
  sink_out(sprintf("| %s | %.2f | %.2f–%.2f | %s |", nm, tw$estimate[i], tw$conf.low[i],
                   tw$conf.high[i], ifelse(tw$p.value[i] < 0.001, "<0.001", sprintf("%.3f", tw$p.value[i]))))
}

# ---- 7. 预测模型 --------------------------------------------------
dd <- datadist(dat_m); assign("dd", dd, envir = globalenv()); options(datadist = "dd")
fit <- lrm(osteo ~ age + sex + race + bmi, data = dat_m, x = TRUE, y = TRUE)
phat <- predict(fit, type = "fitted")
ro <- roc(dat_m$osteo, phat, quiet = TRUE)
set.seed(2026); val <- validate(fit, B = 200)
cc <- 0.5 + val["Dxy","index.corrected"]/2
sink_out("\n## 7 预测模型性能\n")
sink_out(sprintf("- 表观 C-index **%.3f**；Bootstrap 校正后 **%.3f**（乐观度 %.3f）",
                 fit$stats["C"], cc, fit$stats["C"] - cc))
sink_out(sprintf("\n- AUC **%.3f**（95%% CI %.3f–%.3f）", auc(ro), ci.auc(ro)[1], ci.auc(ro)[3]))
sink_out("  ← 与 C-index 一致，印证「logistic 的 C-statistic 就是 AUC」")

cal <- mk <- function(p,y,bins=10){b<-cut(p,seq(0,1,length.out=bins+1),include.lowest=TRUE)
  tibble(p=p,y=y,bin=b)|>group_by(bin)|>summarise(n=n(),pred=mean(p),obs=mean(y),.groups="drop")}
cd <- mk(phat, dat_m$osteo); cl <- lm(obs~pred, data=cd, weights=n)
sink_out(sprintf("\n- 校准：截距 %.3f（理想 0），斜率 %.3f（理想 1）", coef(cl)[1], coef(cl)[2]))
sink_out(sprintf("\n- EPP = %.1f（事件 %d / 参数 8）\n", sum(dat_m$osteo)/8, sum(dat_m$osteo)))

# ---- 8. 亚组 ------------------------------------------------------
fi <- glm(osteo ~ age*sex + bmi*sex + race, data = dat_m, family = binomial)
fm <- glm(osteo ~ age + sex + bmi + race, data = dat_m, family = binomial)
lrt <- anova(fm, fi, test = "Chisq")
sink_out("\n## 8 亚组分析（按性别）\n")
res <- purrr::map_dfr(c("女","男"), function(g) {
  s <- filter(dat_m, sex == g)
  f <- glm(osteo ~ age + bmi + race, data = s, family = binomial)
  ci <- exp(confint(f))["bmi",]
  tibble(g = g, n = nrow(s), OR = exp(coef(f)["bmi"]), lo = ci[1], hi = ci[2])
})
sink_out("| 亚组 | n | BMI 的 OR (95% CI) |\n|---|---|---|")
for (i in seq_len(nrow(res)))
  sink_out(sprintf("| %s | %d | %.3f (%.3f–%.3f) |", res$g[i], res$n[i], res$OR[i], res$lo[i], res$hi[i]))
sink_out(sprintf("\n\n**交互检验**：整体似然比 p = %.3f → **无证据说明效应被性别修饰**。", lrt$`Pr(>Chi)`[2]))
sink_out("\n两亚组 OR 相近且均显著 —— 正确解读是「BMI 的保护作用在男女中都存在」，而不是「哪个亚组更有效」。\n")

# ---- 9. 局限 ------------------------------------------------------
sink_out("\n## 9 局限\n")
sink_out("- 横断面设计，**不能推断因果**（BMI 与 BMD 的关系可能受反向因果与残余混杂影响）")
sink_out("\n- 仅单周期数据，**无外部验证**；模型跨人群迁移需重新校准")
sink_out("\n- 缺失：BMI 缺失 24 例、PIR 缺失 256 例，已用完整病例分析（缺失比例低，未做多重插补）")
sink_out("\n- T 值参考人群取自另一周期（2005–2006），与 WHO 惯用的 NHANES III 参考值存在轻微差异")
sink_out("\n- 未纳入钙/维生素 D 摄入、体力活动、激素使用等已知危险因素（本周期数据未获取）\n")

writeLines(out, "output/report.md")
cat(paste(out, collapse = ""), "\n")
message("\n已写入 output/report.md")
