# 日期：____ | 主题：机器学习全流程 | 目标：拆分→配方→CV→调参→测试集→SHAP
# 依赖：tidymodels, ranger, shapviz, xgboost

library(tidymodels)
set.seed(2026)

# ---- 1. 数据准备（⚠️ 第一步就防泄漏）------------------------------
d <- survival::pbc |>
  subset(select = c(status, age, bili, albumin, platelet, protime)) |>
  na.omit()

d$event <- factor(ifelse(d$status == 2, "yes", "no"), levels = c("yes", "no"))
d$status <- NULL          # ⚠️ 关键：派生列必须删掉，否则 AUC 会是 1.0
cat("特征:", paste(setdiff(names(d), "event"), collapse=", "), "\n")
cat("结局分布:", paste(names(table(d$event)), table(d$event), sep="=", collapse=" "), "\n\n")

# ---- 2. 拆分（分层）-----------------------------------------------
sp <- initial_split(d, prop = 0.75, strata = event)
tr <- training(sp); te <- testing(sp)
cat("训练:", nrow(tr), " 测试:", nrow(te), "\n\n")

# ---- 3. 配方：所有预处理写在这里（自动在每折内执行，防泄漏）-------
rec <- recipe(event ~ ., data = tr) |>
  step_normalize(all_numeric_predictors()) |>
  step_zv(all_predictors())

# ---- 4. 交叉验证（小样本建议加 repeats）---------------------------
set.seed(2026)
folds <- vfold_cv(tr, v = 5, strata = event)

# ---- 5. 基线：逻辑回归 --------------------------------------------
wf_lr <- workflow() |> add_recipe(rec) |>
  add_model(logistic_reg() |> set_engine("glm"))

res_lr <- fit_resamples(wf_lr, folds,
                        metrics = metric_set(roc_auc, yardstick::sens, yardstick::spec),
                        control = control_resamples(save_pred = TRUE))
cat("=== 逻辑回归（5 折 CV）===\n")
print(collect_metrics(res_lr))

# ---- 6. 随机森林：调参 --------------------------------------------
spec_rf <- rand_forest(trees = 500, mtry = tune(), min_n = tune()) |>
  set_engine("ranger", seed = 2026) |> set_mode("classification")
wf_rf <- workflow() |> add_recipe(rec) |> add_model(spec_rf)

set.seed(2026)
grid <- grid_regular(mtry(range = c(1, ncol(rec$template) - 1)),
                     min_n(range = c(2, 20)), levels = 3)
cat("\n=== 随机森林调参（", nrow(grid), "组）===\n")
res_rf <- tune_grid(wf_rf, folds, grid = grid, metrics = metric_set(roc_auc))
print(show_best(res_rf, metric = "roc_auc", n = 3)[, c("mtry","min_n",".metric","mean","std_err")])

# ---- 7. 最终模型 + 测试集（只碰一次）------------------------------
best <- select_best(res_rf, metric = "roc_auc")
final <- finalize_workflow(wf_rf, best) |> last_fit(sp)
cat("\n=== 测试集表现 ===\n")
print(collect_metrics(final))

cat("\n=== 与基线对比 ===\n")
cat(sprintf("逻辑回归 CV AUC: %.3f\n", collect_metrics(res_lr)$mean[collect_metrics(res_lr)$.metric=="roc_auc"]))
cat(sprintf("随机森林 测试 AUC: %.3f\n", collect_metrics(final)$.estimate[collect_metrics(final)$.metric=="roc_auc"]))
cat("→ 临床数据上 ML 未必优于 LR；差异小则应选更易解释的模型\n")

# ---- 8. 可解释性：SHAP（需 xgboost 引擎）--------------------------
cat("\n=== SHAP 可解释性 ===\n")
spec_xgb <- boost_tree(trees = 200, learn_rate = 0.05) |>
  set_engine("xgboost") |> set_mode("classification")
fit_xgb <- workflow() |> add_recipe(rec) |> add_model(spec_xgb) |> fit(data = tr)

xgb <- extract_fit_engine(fit_xgb)
Xnew <- bake(prep(rec), new_data = te) |> dplyr::select(-event)
shp <- shapviz::shapviz(xgb, X_pred = as.matrix(Xnew),
                        X = te |> dplyr::select(-event), y = te$event)
cat("变量重要性（平均 |SHAP|）:\n")
# kind="no" 返回命名数值向量（默认 kind 会返回 ggplot）
imp <- shapviz::sv_importance(shp, kind = "no")
print(round(sort(imp, decreasing = TRUE), 3))
cat("\n注：SHAP 有方向性，且解释的是『模型为何这样预测』，不是因果\n")

# ---- 9. 保存（保存整个 workflow，含配方）--------------------------
dir.create("output/models", recursive = TRUE, showWarnings = FALSE)
saveRDS(final, "output/models/final_wf.rds")
cat("\n已保存 workflow（含预处理）→ output/models/final_wf.rds\n")
cat("新数据预测: predict(readRDS(...), new_data)\n")

message("机器学习流程完成")
