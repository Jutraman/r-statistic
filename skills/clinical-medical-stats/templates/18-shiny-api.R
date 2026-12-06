# 日期：____ | 主题：Shiny 与 API 交付 | 目标：计算器 + 模型接口，且可测试
# 依赖：shiny, plumber

# ============================================================
# 一、核心原则：计算逻辑与界面分离
# ============================================================
# 逻辑抽成纯函数 → 可用 testthat 测（见 15-testing.R）
# Shiny / plumber 只做输入输出的壳

calc_diag <- function(tp, fp, fn, tn) {
  stopifnot(all(c(tp, fp, fn, tn) >= 0), tp + fn > 0, tn + fp > 0)
  se  <- tp / (tp + fn)
  sp  <- tn / (tn + fp)
  list(
    sensitivity = se,
    specificity = sp,
    ppv         = tp / (tp + fp),
    npv         = tn / (tn + fn),
    lr_pos      = se / (1 - sp)
  )
}

predict_risk <- function(age, bili, albumin) {
  if (any(is.na(c(age, bili, albumin)))) stop("参数必须是数值")
  if (age < 0 || age > 120) stop("年龄超出合理范围")
  lp <- -3.5 + 0.05 * age + 0.3 * bili - 0.9 * albumin
  list(risk = plogis(lp), model = "v1.0")
}

# ============================================================
# 二、先测逻辑（不需要启动任何服务）
# ============================================================
cat("=== 逻辑层测试 ===\n")
if (requireNamespace("testthat", quietly = TRUE)) {
  library(testthat)
  test_that("calc_diag 正确", {
    r <- calc_diag(80, 20, 20, 880)
    expect_equal(r$sensitivity, 0.8)
    expect_equal(r$specificity, 880 / 900)   # tn/(tn+fp) = 880/900
    expect_equal(r$ppv, 0.8)
  })
  test_that("predict_risk 拒绝非法输入", {
    expect_error(predict_risk(NA, 1, 3))
    expect_error(predict_risk(200, 1, 3))
  })
  cat("  逻辑层测试通过\n")
}
cat(sprintf("  predict_risk(60, 2, 4) = %.3f\n", predict_risk(60, 2, 4)$risk))

# ============================================================
# 三、Shiny 应用（构建但不启动）
# ============================================================
ui <- shiny::fluidPage(
  shiny::titlePanel("诊断指标计算器"),
  shiny::sidebarLayout(
    shiny::sidebarPanel(
      shiny::numericInput("tp", "真阳性 TP", 80, min = 0),
      shiny::numericInput("fp", "假阳性 FP", 20, min = 0),
      shiny::numericInput("fn", "假阴性 FN", 20, min = 0),
      shiny::numericInput("tn", "真阴性 TN", 880, min = 0)
    ),
    shiny::mainPanel(shiny::tableOutput("out"))
  )
)

server <- function(input, output, session) {
  r <- shiny::reactive({
    shiny::req(input$tp, input$fp, input$fn, input$tn)
    tryCatch(calc_diag(input$tp, input$fp, input$fn, input$tn),
             error = function(e) NULL)
  })
  output$out <- shiny::renderTable({
    x <- r(); if (is.null(x)) return(NULL)
    data.frame(指标 = names(x), 值 = round(unlist(x), 4), row.names = NULL)
  })
}

app <- shiny::shinyApp(ui, server)

# 用 testServer 无头验证服务端逻辑（不需要浏览器）
if (requireNamespace("shiny", quietly = TRUE) && interactive() == FALSE) {
  cat("\n=== Shiny testServer 验证 ===\n")
  shiny::testServer(server, {
    session$setInputs(tp = 80, fp = 20, fn = 20, tn = 880)
    cat("  服务端计算灵敏度:", round(r()$sensitivity, 3), "\n")
  })
  cat("  ✅ testServer 通过（未启动浏览器）\n")
}

cat("\n启动应用: shiny::runApp(app)  或  print(app)\n")

# ============================================================
# 四、plumber API（构建路由但不启动）
# ============================================================
cat("\n=== plumber 路由 ===\n")
if (requireNamespace("plumber", quietly = TRUE)) {
  pr <- plumber::pr() |>
    plumber::pr_post("/predict", function(age, bili, albumin) {
      predict_risk(as.numeric(age), as.numeric(bili), as.numeric(albumin))
    }) |>
    plumber::pr_get("/health", function() list(status = "ok"))

  cat("  路由数:", length(pr$routes), "\n")
  cat("  POST /predict?age=60&bili=2&albumin=4 →",
      sprintf("risk=%.3f", predict_risk(60, 2, 4)$risk), "\n")
  cat("  启动: plumber::pr_run(pr, port = 8000)\n")
}

cat("\n=== 交付三条纪律 ===\n")
cat("  ① 逻辑抽成纯函数（可测）\n")
cat("  ② API 必须校验输入、返回模型版本号\n")
cat("  ③ 患者数据不得上传公共 shinyapps.io，须院内私有部署\n")

message("Shiny/API 示例完成")
