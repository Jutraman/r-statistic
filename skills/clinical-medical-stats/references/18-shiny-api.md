# 18 · 交付形态：Shiny 与 API

> 来源：shiny / plumber 官方文档 + 本机实测（batch14）
> 定位：把分析结果从"我的电脑上能跑"变成"别人能用"。

## 1. 什么时候需要

| 场景 | 形态 |
|---|---|
| 反复给不同人算同一个指标（如 ROC、样本量） | **Shiny 小工具** |
| 护士/医生要录入数据并即时看结果 | Shiny |
| 别的系统（HIS/电子病历）要调用你的模型算风险 | **plumber API** |
| 只是给合作者看报告 | 静态 Quarto（见 ref 01/09） |

⚠️ **不要为了炫技做 Shiny**。一个 20 行的脚本能解决的事，做成 Shiny 只会增加维护负担。

## 2. Shiny：最小可用的"计算器"

### 2.1 结构

```r
library(shiny)

ui <- fluidPage(
  titlePanel("临床指标计算器"),
  sidebarLayout(
    sidebarPanel(
      numericInput("tp", "真阳性 TP", 80),
      numericInput("fp", "假阳性 FP", 20),
      numericInput("fn", "假阴性 FN", 20),
      numericInput("tn", "真阴性 TN", 880)
    ),
    mainPanel(
      textOutput("or"),
      textOutput("se")
    )
  )
)

server <- function(input, output, session) {
  stats <- reactive({
    req(input$tp, input$fp, input$fn, input$tn)
    tp <- input$tp; fp <- input$fp; fn <- input$fn; tn <- input$tn
    list(
      or = (tp * tn) / (fp * fn),
      se = tp / (tp + fn)
    )
  })

  output$or <- renderText(sprintf("OR = %.2f", stats()$or))
  output$se <- renderText(sprintf("灵敏度 = %.1f%%", stats()$se * 100))
}

shinyApp(ui, server)
```

### 2.2 三个关键概念

| 概念 | 作用 |
|---|---|
| `reactive()` | 缓存计算结果，输入不变就不重算 |
| `req()` | 输入缺失时**静默等待**，不报错 |
| `renderText()` / `renderPlot()` / `renderTable()` | 输出渲染 |

**`req()` 是必须的**：没有它，用户还没输入完就会看到一堆红色报错。

### 2.3 能测就测：`testServer`

Shiny 的传统痛点是"没法自动化测试"。现在可以：

```r
shiny::testServer(server, {
  session$setInputs(tp = 80, fp = 20, fn = 20, tn = 880)
  # 断言 output$or 的值
})
```

**实践建议**：把**计算逻辑抽成独立函数**（如 `calc_or()`），Shiny 只做输入输出的壳。
这样逻辑可以用 `testthat` 测（见 ref 17），不用依赖 Shiny 测试框架。

```r
# ✅ 推荐：逻辑与界面分离
calc_or <- function(tp, fp, fn, tn) (tp * tn) / (fp * fn)
server <- function(input, output, session) {
  output$or <- renderText(sprintf("OR = %.2f", calc_or(input$tp, input$fp, input$fn, input$tn)))
}
```

### 2.4 部署

| 方式 | 成本 | 适合 |
|---|---|---|
| `shinyapps.io` | 免费档有小时限制 | 演示、小范围使用 |
| **Shiny Server（自建）** | 需服务器 | 院内使用 |
| Posit Connect | 收费 | 企业 |
| 打包成桌面 App（`shinytest2`/`golem`） | 中 | 离线使用 |

⚠️ **患者数据不能上传到公共 shinyapps.io**。院内使用必须自建或私有部署。

## 3. plumber：把模型变成 API

### 3.1 最小示例

```r
# plumber.R
library(plumber)

#* 计算诊断指标
#* @param tp 真阳性
#* @param fp 假阳性
#* @get /diag
function(tp, fp, fn, tn) {
  tp <- as.numeric(tp); fp <- as.numeric(fp)
  fn <- as.numeric(fn); tn <- as.numeric(tn)
  list(
    sensitivity = tp / (tp + fn),
    specificity = tn / (tn + fp),
    ppv         = tp / (tp + fp)
  )
}
```

```r
pr <- plumber::pr("plumber.R")
pr_run(pr, port = 8000)
# GET http://localhost:8000/diag?tp=80&fp=20&fn=20&tn=880
```

### 3.2 预测模型 API 的标准写法

```r
#* 预测 30 天死亡风险
#* @param age 年龄
#* @param bili 胆红素
#* @param albumin 白蛋白
#* @post /predict
function(age, bili, albumin) {
  age <- as.numeric(age); bili <- as.numeric(bili); albumin <- as.numeric(albumin)

  # 校验输入（API 必须做，否则一个错误输入就 500）
  if (any(is.na(c(age, bili, albumin)))) {
    stop("参数必须是数值")
  }
  if (age < 0 || age > 120) stop("年龄超出合理范围")

  lp <- -3.5 + 0.05 * age + 0.3 * bili - 0.9 * albumin
  list(risk = plogis(lp), model = "v1.0")
}
```

### 3.3 API 设计的四条纪律

| 纪律 | 原因 |
|---|---|
| **输入校验必做** | 一个非法输入不该让服务崩溃 |
| **返回模型版本号** | 后端更新后，前端能知道结果来自哪个模型 |
| **不要返回患者标识** | API 日志会留存，泄露风险 |
| **加超时与限流** | 防止误调用打爆 |

### 3.4 部署

```bash
# 命令行启动
Rscript -e 'plumber::pr("plumber.R")$run(port=8000)'
```

生产环境用 `systemd` / Docker + 反向代理（nginx），并加 HTTPS。

## 4. 与 Quarto 报告的分工

| 需求 | 用什么 |
|---|---|
| 一次性分析报告 | Quarto（ref 01/09） |
| 定期自动出报告 | Quarto + `targets` + 定时任务 |
| 别人自助算指标 | Shiny |
| 系统集成 | plumber API |

## 5. 安全与合规

| 风险 | 措施 |
|---|---|
| 患者数据上传公网 | 院内私有部署；上传前脱敏 |
| API 无鉴权 | 加 token / 内网限制 |
| Shiny 暴露原始数据 | 只输出聚合结果，不返回明细 |
| 日志记录敏感信息 | 日志脱敏 |
| 模型版本漂移 | 返回版本号，保留历史模型 |

## 6. 常见错误

| 错误 | 后果 |
|---|---|
| 为简单计算做 Shiny | 维护成本远超收益 |
| 不抽离计算逻辑 | 无法测试 |
| 不用 `req()` | 用户看到满屏报错 |
| API 不校验输入 | 一个错参数导致 500 |
| 把模型硬编码在 API 里 | 换模型要改代码，无法回溯版本 |
| 用公共 shinyapps.io 跑患者数据 | 合规事故 |
| Shiny 里直接 `reactive` 读数据库 | 每次输入都查询，慢且可能打爆库 |
