# 蒸馏知识库

> **外部记忆**：只存「硬事实」——数字、阈值、函数签名、默认行为、踩坑点。
> 不存叙述性内容（那些在 `references/` 里）。每条标注来源批次，便于回溯。
> 更新规则：新知识若与旧条目冲突，**保留两者并标冲突原因**（版本差异 / 口径差异）。

---

## A · 样本量与过拟合

| 事实 | 值 | 来源 |
|---|---|---|
| Logistic/Cox 的 EPV 最低要求 | 每变量 ≥ 10 个**事件**（不是样本） | 通行共识 / batch01 |
| 事件 50 例 → 最多自变量 | 5 个 | 同上 |
| 预测模型 Bootstrap 次数 | ≥ 200，正式报告建议 500 | rms 惯例 |
| 多重插补 m 的常用值 | 20（缺失比例高时 m ≥ 缺失百分比） | FIMD / batch01 |
| MICE 迭代次数 maxit | 10 通常足够；需看收敛图 | batch01 |
| **m 的选取公式** | T_m = (1 + γ₀/m)·T_∞，γ₀ = 缺失信息比例 | FIMD |
| Bodner 规则（γ₀→m） | 0.05→3, 0.1→6, 0.2→12, 0.3→24, 0.5→59, 0.7→114, 0.9→258 | FIMD |
| 临床常见 20–30% 缺失 | **m 取 20–25 合理**；>50% 缺失 → m ≥ 60 | 推算 |
| **CCA 与 MI 等价的条件** | 缺失**只在结局 Y**、X 完整时，回归系数等价 | FIMD/Von Hippel ★ |
| logistic + 缺失只在 Y 或只在 X | 若缺失只依赖 Y，CCA 系数（除截距）**无偏** | Vach 1994 ★ |
| 校准斜率合格区间 | 截距 ≈ 0，斜率 ≈ 1 | batch01 |
| C-index 与 Dxy 的换算 | **C = 0.5 + Dxy/2** | batch03 |
| logistic 的 C-statistic | **就是 AUC**，数值完全相同 | 阿越 ch25 |
| 生存 C-index | Harrell's C，与时间依赖 AUC **不相等** | 同上 |
| 生存数据转固定时点二分类 | t0 前删失者**必须排除**（结局未知） | 阿越 ch27 ★ |
| 校准曲线本质 | **分箱后"平均预测概率 vs 实际事件率"散点** | 阿越 ch29 ★ |
| **20:1 规则**（预测模型免验证门槛） | 有效样本量 ÷ **考察过的预测项数** > 20 | Harrell 清单 / batch02 |
| 20:1 的分子 | 连续结局=人数；生存=**事件数**；二分类=**事件与非事件的较小者** | 同上 |
| 20:1 的分母 | 含非线性项、交互项、试过的变换、试过的切点、被剔除变量 | 同上 ★易错 |
| 验证所需 bootstrap 次数 | Harrell 建议 **400 起**（非 200） | 同上 |
| bootstrap 必须重跑什么 | **整个建模过程**，不只是最终模型 | 同上 ★ |

## B · 统计选择阈值

| 事实 | 值 / 规则 | 来源 |
|---|---|---|
| 卡方 vs Fisher | 任一格**期望频数 < 5** → Fisher | batch01 |
| 正态性判断 | n<30 用 Shapiro；n≥30 看偏度 + 直方图，\|偏度\|<1 可近似正态 | batch01 |
| Shapiro 的陷阱 | 样本大时对微小偏离过度敏感，p<0.05 不代表不能用参数法 | batch01 |
| 方差齐性 | 不齐时用 Welch t（R 的 `t.test` 默认就是 Welch） | batch01 |
| Cohen's d 分级 | 0.2 小 / 0.5 中 / 0.8 大 | batch01 |
| η² 分级 | 0.01 / 0.06 / 0.14 | batch01 |
| VIF 警戒 | >5 关注，>10 处理 | batch01 |
| PH 假设判定 | `cox.zph` 任一 p<0.05 → 不成立 | batch01 |
| 竞争风险 1-KM 偏差方向 | 1-KM **高估**累积发生率 | batch01 |
| Hosmer-Lemeshow 判读 | p>0.05 为无显著失拟（注意：对分组数 g 敏感） | batch01 |
| **正态性检验选检验** | ❌ 站不住：秩检验平均更有力，检验本身有不确定性 | Harrell / batch02 |
| 卡方 vs Fisher（修正口径） | 卡方在**期望频数 > 1.0** 时已相当准确；Fisher 的 p 值系统性偏大 | Harrell / batch02 |
| **Wilcoxon 检验什么** | 随机序 P(X>Y)=0.5，**不是中位数/均值差** | Harrell / batch02 ★ |
| 位置差估计 | `wilcox.test(..., conf.int=TRUE)` 给 Hodges-Lehmann 估计 | batch02 |
| 均值±SD 适用性 | **不对称/右偏分布不适用**（临床检验指标多数右偏）→ 用分位数 | Harrell / batch02 |
| 结多或零点堆积时 | 中位数也不是好描述量 → 均值 + bootstrap CI | Harrell / batch02 |
| t vs Wilcoxon 效率 | 正态成立时 t 相对 Wilcoxon 效率仅 0.96 | Harrell / batch02 |

## C · 函数与默认行为（易错）

| 函数 | 默认行为 / 陷阱 | 来源 |
|---|---|---|
| `glm()` | **自动删除含 NA 的行** → `fitted()` 长度 < 原数据，喂给 `pROC` 会报长度不匹配 | batch01（实测） |
| `rms::lrm/cph` | 不接受"有序因子 + 文本水平"，需先转**无序因子**或数值 | batch01（实测） |
| `rms::validate()` | 新版**没有** `dxy=` 参数，直接 `validate(fit, B=200)` | batch01（实测） |
| 有序因子进模型 | 默认**正交多项式**编码 → 系数是 `.L/.Q/.C` 趋势分量，**不是各水平 OR** | 阿越 ch13 |
| `contr.treatment(k)` | 截距 = **参考组均值** | 阿越 ch13 |
| `contr.sum(k)` | 截距 = **总均值**，系数 = 各水平 vs 总均值 | 阿越 ch13 |
| `contr.poly(k)` | 有序因子默认；用于线性/二次/三次**趋势检验** | 阿越 ch13 |
| `MASS::select` | 加载 MASS 后**掩盖** `dplyr::select` → `unused argument` 报错 | Epi Handbook ch47 |
| `dcurves::dca()` | 公式右侧必须是**预测概率(0–1)**，填原始协变量会报 "must be between 0 and 1" | batch01（实测） |
| `gtsummary::add_global_p()` | 需 **`broom.helpers ≥ 1.20.0` + `parameters`**，否则报 anova_fun 错误 | batch05 实测 |
| `hoslem.test()` | 需 **`ResourceSelection`** 包 | batch05 实测 |
| `dcurves::dca()` 生存版 | `dca(Surv(t,e) ~ pred, time = 1.5)`；竞争风险结局须为因子，**最低水平必须叫 `"censor"`** | dcurves 文档 |
| `survival::pbc` | 新版把 `futime` 改名 `time` | batch01（实测） |
| `survfit` 对象 | 含 `cumhaz` 元素，累积风险可直接取 | Epi Handbook ch27 |
| `forcats::fct_explicit_na()` | 把 NA 转成显式水平，否则 ggplot **静默丢点** | Epi Handbook ch20 |
| `naniar::bind_shadow()` | 为每列生成 `_NA` 影子列，用于分析缺失与其他变量的关系 | Epi Handbook ch20 |
| `str_glue()` | 图注里动态生成"因缺失排除 N 例" | Epi Handbook ch20 |
| `gtsummary` 分层 | 官方标注仍在开发中，不能指望 `tbl_strata` 做复杂分层 | Epi Handbook ch19 |
| `replace_na()` 对因子 | 直接加新值会 `invalid factor level` → 先 `fct_expand()` | Epi Handbook ch47 |
| `scale_fill_manual()` | 色数 < 因子水平数 → "Insufficient values in manual scale" | Epi Handbook ch47 |
| `pROC::plot.roc()` | 默认坐标轴与 SPSS/教科书**方向相反**，需 `legacy.axes = TRUE` | 阿越 ch25 ★ |
| `summary(coxph)$concordance` | 直接给 C 与 se(C)，无需另算 | 阿越 ch25 |
| `tmerge()` | 时间窗外记录**静默丢弃**；必须查 `attr(out,"tcount")` | survival 帮助页 ★ |
| `tmerge()` 默认 | `tstart` 从 0 起；事件时间 ≤0 会报非法区间 | 同上 |
| `tmerge()` 的 `na.rm` | 默认 TRUE = 沿用上次非缺失值（carry forward） | 同上 |
| `mice()` 的 predictorMatrix | **不校验编码**：方法不认识的码被静默忽略/误读，不报错 | mice 文档 / batch02 ★ |
| `mice` 多层编码 | `-2`=聚类，`1`=固定效应，`2`=固定+随机；**不同包含义不同** | 同上 |
| `as.integer()` 字符型 | 直接转会得 NA → 必须 `as.integer(factor(x))` | 同上 |
| `cut(x, 4)` | 按**等宽**切 4 段；按等比例要用 `quantile` 设 breaks | Health Data Sci ch8.6 |
| `finalfit()` | 一行出"单因素+多因素"合并表；Cox 结局写 `"Surv(t, e)"` 字符串 | finalfit 文档 / batch02 |
| `summary_factorlist()` | 4 行出 Table 1，`cont="median"` 切非参数 | 同上 |

## D · 数据质量红旗

| 红旗 | 检查方式 | 来源 |
|---|---|---|
| 伪缺失值 | 99 / 999 / "Missing" / 空串 / 单空格 → 导入时转 NA | Epi Handbook ch20 |
| 合并后行数暴增 | 右表 key 重复 → `count(id) |> filter(n>1)` | batch01 |
| 左表有右表无 | `anti_join()` 找失访 | batch01 |
| 单一取值列 | `select(where(~ n_distinct(.) == 1))` | batch01 |
| 重复记录 | `janitor::get_dupes(id)` | batch01 |
| 数值越界 | 用临床常识设界（bili<0 或 >50、age 18–110） | batch01 |

## E · 报告格式

| 项 | 规则 | 来源 |
|---|---|---|
| P 值格式 | `<0.001` 而非 `0.000`；其余 3 位小数 | batch01 |
| 效应量必报 | OR/HR + 95% CI，不能只给 p | batch01 |
| 百分比 | 必须注明列百分比还是行百分比 | batch01 |
| 缺失 | 单独成行标注比例 | batch01 |
| 图分辨率 | 300 dpi；线条图 600 dpi | batch01 |
| 配色 | 色盲友好，避免红绿对比 | batch01 |
| 缩写 | 首次出现给全称 | batch01 |

## F · 常用代码片段（签名级）

```r
# 单因素全表
tbl_uvregression(dat, y = outcome, method = glm,
                 method.args = list(family = binomial), exponentiate = TRUE)

# 嵌套模型比较
lmtest::lrtest(model_small, model_big)

# Cox 森林图
survminer::ggforest(cox_fit, data = dat)

# 累积风险
summary(survfit_obj)$table  # 或 survfit_obj$cumhaz

# 外部模型 DCA 复现
dat$phat <- plogis(0.75 * dat$famhistory + 0.26 * dat$age - 17.5)
dcurves::dca(cancer ~ phat, data = dat, label = list(phat = "Brown Model")) |> plot(smooth = TRUE)

# DCA 纳入检测危害
dcurves::dca(cancer ~ s1 + s2, data = dat, harm = list(s1 = 0.0333, s2 = 0.0167))

# 竞争风险 DCA
dcurves::dca(Surv(time, event_factor) ~ pred, data = dat, time = 1.5)

# 净干预避免
dcurves::dca(cancer ~ marker, data = dat, as_probability = "marker") |>
  dcurves::net_intervention_avoided() |> plot(smooth = TRUE)

# 四行出 Table 1 + 双因素表 + OR 图
dat |> summary_factorlist(dependent, explanatory, p = TRUE, cont = "median")
dat |> finalfit(dependent, explanatory)
dat |> finalfit(dependent, explanatory, explanatory_multi = c("age", "bili"))
dat |> or_plot(dependent, explanatory)

# 插补后检查实际用的矩阵与方法
imp <- mice(dat, m = 20, print = FALSE)
imp$predictorMatrix; imp$method

# Wilcoxon 的位置差估计（不是中位数差）
wilcox.test(y ~ group, data = dat, conf.int = TRUE)

# 回归表加料
tbl_regression(fit, exponentiate = TRUE) |>
  add_global_p() |> add_vif() |> add_q() |> add_glance_source_note() |>
  bold_p(t = 0.05) |> bold_labels()
```

## AB · 无监督学习实测（batch18）

### 算法选择（同一份数据，两种结构）

| 算法 | 球形数据 ARI | 非凸（球+月牙+环）ARI |
|---|---|---|
| K-means | **1.000** | **0.078** |
| PAM | 1.000 | 0.312 |
| Ward | 1.000 | 0.191 |
| GMM | 1.000 | 0.233 |
| 模糊 C-means | 1.000 | 0.265 |
| 谱聚类 | 1.000 | 0.442 |
| **DBSCAN** | 0.969 | **0.819** |

**关键**：球形时算法选择无关紧要；非凸时差 10 倍。**聚类前必须先看结构。**

### 层次聚类 linkage（不等大小/方差 3 簇）

| linkage | ARI |
|---|---|
| ward.D2 / average / centroid | **1.000** |
| complete | 0.822 |
| single / median | 0.608 |
| mcquitty | 0.566 |

⚠️ **single linkage 最差**（链式效应）。ward 只能配欧氏距离（配 manhattan 不报错但不成立）。

### DBSCAN 参数敏感性（月牙数据，200 点）

| eps | minPts | 簇数 | 噪声 |
|---|---|---|---|
| 0.15 | 10 | **0** | 200（全噪声） |
| 0.30 | 5 | **3** | 2 |
| 0.50 | 5 | 1 | 0（全并一簇） |

**可用区间很窄**，必须用 `dbscan::kNNdistplot()` 辅助。

### 其他实测

| 事实 | 内容 |
|---|---|
| 平行分析手写坑 | `svd(scale(m))$d^2` 须 **÷(n−1)**，否则随机特征值大 200 倍 → 保留 0 个 |
| `psych::fa.parallel` | 与正确手写一致（本例均 3 个） |
| **共识矩阵归一化** | 须 **÷ 共抽中次数**，不是 ÷B；否则同簇共识值最高仅 0.64，PAC 失真 |
| 共识聚类实测 | 正确归一化后 PAC=0、ARI=1.0 |
| `cluster.stats()` | **没有 `db` 字段**；`$` 取不存在的字段返回 NULL，`sprintf` 静默输出空 |
| CA 维度上限 | = min(行−1, 列−1)；4×2 表只有 1 维 |
| t-SNE 种子差异 | 3 个种子的点间距离相关仅 0.55–0.60（结构不稳定） |
| **包冲突** | `fpc::dbscan` 掩盖 `dbscan::dbscan`（参数名 `MinPts` vs `minPts`） |

## AA · CKD-MBD 项目实证（batch17）

> 来源：真实 CKD 骨代谢队列（46 例 × 18 指标）。var → 变量，r → 相关系数。

| 事实 | 数值/内容 |
|---|---|
| **肾功能四重表达** | eGFR↔CysC **−0.84**；CysC↔Cr **0.89**；Cr↔eGFR **−0.71** |
| **钙磷乘积 ≡ 血磷** | CaP↔P **0.97**（钙变异小） |
| 骨转换互相关 | CTX↔OCN 0.75；OCN↔PINP 0.79 |
| 后果 | 18 变量直接聚类 → 肾功能被计权 ~4 次，分型实为"肾功能分层" |
| 偏度 >1.5 需对数 | PTH 1.53、Cr 1.62、CTX 1.63、PINP 1.64 |
| 高缺失 | **BALP 43%**（20/46）；UA 26%；CTX/OCN/PINP 13% |
| 样本现实 | 46 例；随访记录 110 条；**每人随访中位数 1.5 次**；仅 25 例有钙化结局 |
| 可行性 | 46/18=2.5 例/变量 → 聚类不可行；多因素 logistic 事件/变量≈6 → 不可行 |
| **轨迹模型** | 中位随访 1.5 次 → **结构上不支持 LCMM 轨迹分型**（需每人 ≥3 时点） |
| GFR 分期编码 | G3a=3、**G3b=3.5**、G4=4、G5=5（保序且不跳跃） |
| 校正钙公式 | `校正钙 = 实测钙 + 0.8 × (4.0 − 白蛋白 g/dL)`，**必须写明系数** |
| `<5` 处理 | 简单去符号 → 把 "<5" 当 5；应在局限说明或按区间删失处理 |
| mclust BIC 方向 | **越大越好**；lcmm BIC **越小越好**（极易搞混） |
| 标签交换实测 | 留一变量后直接比标签一致率 0.361，但 **ARI 0.919**（结构没变） |
| Bootstrap 稳定性 | Jaccard >0.75 稳定；0.60–0.75 谨慎；**<0.60 该簇不可信** |
| 复合评分局限 | η²×\|log OR\| 无 CI/p 值，阈值人为，只能排序不能推断 |

## Z · 实战验证发现（batch16，NHANES 骨质疏松）

| 发现 | 内容 |
|---|---|
| **包冲突（静默）** | `rms` 掩盖 `survey::calibrate`；`Hmisc` 掩盖 `survey::deff` |
| 检测 | `conflicted::conflict_scout()` 或 `environmentName(environment(f))` |
| **标准化陷阱** | 用本队列自身人口结构作标准 → 标化前后完全相同（**不报错**） |
| 自查 | 标化率 == 粗率 → 标准人口选错了 |
| **T 值与 Z 值** | T 比年轻成人（诊断用）；Z 比同龄（儿童/绝经前女性用） |
| T 值公式 | `(BMD − 年轻成人均值) / 年轻成人 SD`；参考人群 = 20–29 岁健康女性 |
| **NHANES DXA 限制** | 2017–18 只测 40+；2005–06 测 8+ → 本期无法自建年轻参考人群 |
| 实测数值 | 2005–06 年轻白人女性 n=135，均值 0.8631，SD 0.1058 g/cm² |
| **C-index=AUC 再验证** | 实测 0.858 = 0.858，完全一致 |
| EPP 实测 | race 6 类计 5 个哑变量，8 个参数 → EPP 37.9（若误按 4 变量会算成 75） |

## Y · rms 的环境怪癖（batch15 实测）

| 事实 | 内容 |
|---|---|
| 现象 | 在**非全局环境**（函数/`new.env()`）里 `options(datadist="dd")` 报 `dataset dd not found` |
| 原因 | rms 按**名字**在 globalenv 里找 datadist 对象 |
| 修复 | `assign("dd", dd, envir = globalenv())` 后再设 options |
| 影响 | 脚本在全局跑没问题；一旦被函数包裹或 `source(local=new.env())` 就崩 |

## X · 临床试验与亚组（batch15 实测）

| 事实 | 内容 |
|---|---|
| 非劣效的 H₀ | **有劣效**（差值 ≤ −δ），与优效相反 |
| 优效 p>0.05 | **不能**推出等效/非劣效 |
| 非劣效界值原则 | δ < 对照药相对安慰剂的疗效 × 保留比例（常保留 ≥50%） |
| 样本量公式 | n/组 = (z₁₋α+z₁₋β)²[p₁(1−p₁)+p₂(1−p₂)]/(p₁−p₂−δ)² |
| 实测校验 | TrialSize 与手算均为 200.1（p=.85/.85, δ=.10, α=.025 单侧, power .8） |
| δ 敏感性 | δ=.15→89；**.10→200**；.075→356；.05→801（δ 减半 ≈ n 翻 4 倍） |
| ITT vs PP | 优效时 ITT 保守；**非劣效时 ITT 反而可能偏乐观**，必须两者一致 |
| 期中分析 | 必须事前规定；O'Brien-Fleming 最常用；用 `gsDesign` |
| **亚组最大陷阱** | 比较各亚组 p 值 ≠ 有交互作用 |
| 实测反例 | 年龄<50 HR=0.90、≥50 HR=1.11，但**交互 p=0.611**、LRT p=0.419 |
| 正确做法 | 交互项 + 似然比检验；分层估计只作描述 |
| 森林图规范 | **对数刻度** + 标交互 p + 标 n + 注明探索性 |

## V · 纵向与复杂设计（batch14 实测）

| 事实 | 内容 |
|---|---|
| **GEE vs GLMM 的 OR 不同** | 同一数据：GEE smoke OR=1.304，GLMM OR=1.514 |
| 规律 | 非线性链接下 **GLMM 的 OR 总是更远离 1**（marginal attenuation） |
| 两者含义 | GEE = 总体平均；GLMM = 个体条件，**不能混说** |
| GEE 聚类数要求 | 稳健 SE 依赖大样本，**聚类 <10–15 不可靠** |
| GEE 缺失 | 完整案例分析；MAR 下有偏（需 IPW 或先插补） |
| 混合模型缺失 | 似然法在 **MAR 下无偏** |
| `QIC(g)` 返回 | 命名数值向量，取 `unname(QIC(g)["QIC"])` |
| `svydesign` 必须设 | `nest = TRUE`（聚类嵌套于层内时），否则报错 |
| **实测 DEFF** | 183 例整群样本 DEFF=5.38 → **有效样本量仅 34** |
| 朴素 SE 低估 | 复杂 SE 18.13 vs 朴素 7.82（低估 2.3 倍） |
| 整群随机样本量放大 | `DEFF = 1 + (m−1)×ICC`；m=50, ICC=0.05 → 放大 3.45 倍 |
| `svyglm` 二分类 | 用 `quasibinomial()`，不能用 `binomial()` |
| svyglm 变量检验 | 用 `regTermTest()`，**不能 `anova()`** |

## W · 机器学习（batch14 实测）

| 事实 | 内容 |
|---|---|
| **数据泄漏实测** | 特征里留 `status` → AUC **1.000**；去掉后 **0.805** |
| 泄漏信号 | 临床数据 AUC > 0.95 先怀疑泄漏 |
| **ML vs LR 实测** | LR 交叉验证 AUC 0.827；RF 测试集 AUC 0.789（**LR 更好**） |
| **SMOTE 实测** | AUC 不变（0.827→0.827）；Sens 0.591→0.687，Spec 0.920→0.851 |
| SMOTE 本质 | 不提升判别力，只把决策点往"多报阳性"推 |
| 保存模型 | 保存 **workflow**（含配方），不能只保存模型对象 |
| `fit_resamples` 限制 | 有 `tune()` 参数会报错，须用 `tune_grid()` |
| `sv_importance(kind="no")` | 返回**命名数值向量**，不是数据框 |
| shapviz 支持 | xgboost/lightgbm 原生；**ranger 不支持**（需 kernelshap） |
| SHAP 实测重要性 | bili 1.416 > protime 1.082 > age 0.673 > albumin 0.407 > platelet 0.294 |
| SHAP ≠ 因果 | 解释"模型为何这样预测"，不是"变量如何影响结局" |

## U · 预测模型样本量（batch12 实测）

| 事实 | 内容 |
|---|---|
| 权威依据 | Riley et al., BMJ 2020 (10.1136/bmj.m441)；R 包 `pmsampsize` |
| **EPV 的 V 是错的** | 应为 **EPP**（events per candidate predictor **parameter**） |
| 为什么 | 三分类变量=2 个 β；样条=多个 β；交互项=额外 β |
| "候选"的重要性 | 过拟合取决于**考察过**的参数数，不是最终留下的 |
| 开发 vs 验证 | `pmsampsize` 只算**开发集**；外部验证另有 Riley/Collins 2021–22 三篇 |
| 参数数影响 | 5→333 / 10→666 / 20→1332 / 30→1998（**线性**） |
| **预期 C 的影响（反直觉）** | C=0.85→246；C=0.75→333；**C=0.65→982（3 倍）** |
| 患病率影响 | 5%→n=1073；20%→333；50%→385 |
| `type="s"` 的参数 | 要 `csrsquared` 或 `nagrsquared`，**不能传 `cstatistic`** |
| `type="b"/"c"/"s"` 只能选一个 R² 参数 | 同时给 csrsquared 和 cstatistic 会报错 |

## T · Bootstrap（batch11 实测）

| 事实 | 内容 |
|---|---|
| `boot.ci()` 返回布局 | `normal` 区间在 **2:3**；`basic`/`percent`/`bca` 在 **4:5** |
| 取错索引的后果 | basic 会取到偏差值（实测得到 1950.97，点估计仅 1.4）且不报错 |
| BCa 何时失败 | R 太小时加速常数 `a` 估不出 → `estimated adjustment 'a' is NA` |
| 实测 R 影响 | R=200 失败；R=500 下界 1.200；R=2000 下界 **1.242** |
| 偏态数据四法差异 | normal 宽 0.41 / perc 0.40 / **bca 0.36**（BCa 最窄且校正偏差） |
| 对称数据四法差异 | 几乎一致（差 <4%） |
| AUC：DeLong vs Bootstrap | n≈400 时高度一致（[0.7177,0.8146] vs [0.7155,0.8148]） |
| 何时该用 Bootstrap | DeLong 覆盖不了的统计量：C-index、NRI、校准斜率、净获益 |
| R 推荐 | 一般 1000–2000；BCa 发表级 **≥2000**；乐观度校正 200–500 |

## S · 卡方 vs 精确检验的真实分歧（batch10）

> 两位权威方向相反，因为关注的是**不同的错误**。都真实存在，在 p≈0.05 时最要命。

| | 关注 | 主张 |
|---|---|---|
| Harrell | 精确检验**检验力损失**（p 偏大） | 别过度依赖 Fisher；卡方在期望>1.0 已够准 |
| McDonald | 卡方 **I 类错误膨胀**（p 偏小） | 总 n < 1000 一律用精确检验 |

**McDonald 反例（n=11，观察 9:2），本机复现**：

| 方法 | p 值 |
|---|---|
| 精确二项 | **0.0654** |
| 卡方 | **0.0348**（仅为精确的 53%） |
| G 检验 | 0.0282 |

**2×2 的 Yates 实测**（8/2 vs 2/8）：

| 方法 | p 值 |
|---|---|
| 卡方（R 默认 Yates） | 0.0253 |
| 卡方（`correct=FALSE`） | **0.0073** ← 反保守，低估 3.5 倍 |
| Fisher 精确 | 0.0230 |

| 事实 | 内容 |
|---|---|
| R `chisq.test` 在 2×2 时 | **默认开 Yates 校正**（`correct=TRUE`） |
| 关掉校正的风险 | 上例 p 从 0.025 掉到 0.007，结论可能翻转 |
| 实用规则 | n<1000 且稀疏 → 精确检验并说明偏保守；p 在 0.03–0.07 且稀疏 → **两种都报** |
| 稀疏多分类 | **合并稀有类别**（df 减少、检验力升），但合并规则必须事前定 |

## R · 错误处理（batch09 实测）

| 事实 | 内容 |
|---|---|
| `tryCatch()` 行为 | handler 跑完后**退出**代码块，后续语句不执行 |
| `withCallingHandlers()` 行为 | handler 跑完后**继续**执行后续语句 |
| 不 muffle 的后果 | 条件仍会冒泡，最终照样打印警告 |
| 抑制警告 | `invokeRestart("muffleWarning")` |
| 批量失败兜底 | `fail_with(expr, value)` = `tryCatch(error=function(c) value, expr)` |
| 按类捕获 | `rlang::abort("class_name", message=, ...)` + `tryCatch(..., class_name = function(e)...)` |
| 为什么不用文字匹配 | 消息会随版本/语言/标点变化而失效 |
| 批量原则 | 不中断整批、失败可量化、不吞 warning |

## Q · 诊断试验（batch08 实测）

| 事实 | 内容 |
|---|---|
| **不依赖患病率的指标** | Se、Sp、**LR+、LR−** ← 可跨人群迁移 |
| **依赖患病率的指标** | **PPV、NPV** ← 不能跨人群套用 |
| 实测（Se .9/Sp .95） | 患病率 0.5% → PPV **0.083**；50% → PPV 0.947；LR+ 恒 ≈18 |
| `epi.tests()` 表布局 | **行=检验结果，列=疾病状态**；`matrix(c(TP,FP,FN,TN), byrow=TRUE)` |
| 写反的后果 | 灵敏度与特异度互换 |
| `epi.tests()` 返回字段 | 短码：`se`/`sp`/`pv.pos`/`pv.neg`/`lr.pos`/`lr.neg`/`diag.ac`/`diag.or`/`nndx`/`youden` |
| CI 方法 | `exact`(默认)/`wilson`/`agresti`/`clopper-pearson`/`jeffreys` |
| 病例对照设计的限制 | 患病率被人为设定 → **PPV/NPV 不可用**，Se/Sp/LR 仍有效 |
| 配对比较 | 同一批样本比两个检验用 **McNemar**，不是卡方 |
| AUC 比较 | `pROC::roc.test(method="delong")` |
| 约登指数 | Se + Sp − 1，`coords(roc, "best")` 默认按此选点 |

## P · 标准化率（batch07）

| 事实 | 内容 |
|---|---|
| 直接标准化需要 | 每层的**人口数 + 事件数**（比较双方都要有） |
| 间接标准化（SMR）需要 | 只需**总事件数** + 各层人口结构 |
| 何时用间接 | 各层事件数太少（<20/层）或缺少分层率 |
| SMR 定义 | 实际观察数 / 期望数；期望 = Σ(各层人口 × 参考率) |
| `dsr` 包 | **只做直接标准化**，`dsr()` 算率、`dsrr()` 算率比 |
| 参考数据要求 | 单位数列必须命名为 `"pop"` |
| 报告要求 | 必须同时报**粗率与标准化率** + 参考人群 + 分层变量 |
| 常见错误 | 直接比较粗率 → 结论可能被人口结构完全颠倒 |

## O · Meta 分析（batch06 实测）

| 事实 | 内容 |
|---|---|
| `meta` 9.0 默认 τ² 估计 | **REML**（不是老的 DL） |
| `meta` 9.0 术语 | 用 **common effect** 取代 "fixed effect" |
| `hakn = TRUE` | **已废弃**，改用 `method.random.ci = "HK"` |
| `prediction` 默认 | **FALSE**，需显式开启 |
| HK 修正效果（5 研究） | CI 0.941–1.264 → **0.886–1.343**（变宽=更保守） |
| 异质性分级 | I² 25% 低 / 50% 中 / **75% 高** |
| 实测：低异质 | I²=8.6%，CI 0.96–1.25 vs **PI 0.93–1.28** |
| 实测：高异质 | I²=86.1%，CI 0.81–2.05 vs **PI 0.28–5.86**（宽 6 倍） |
| 漏斗图/Egger | **需 ≥10 项研究**，否则假阳性 |
| Meta 回归 | 每协变量**需 ≥10 项研究** |

## M · DAG 与调整集（batch05）

| 事实 | 内容 |
|---|---|
| **碰撞点绝不能调整** | 调整会打开虚假路径，比不调整更糟 |
| 临床常见碰撞点 | 住院、是否做某检查、是否完成随访（失访） |
| 中介变量 | 暴露之后、结局之前；调整 = 直接效应，非总效应 |
| `adjustmentSets(g, exposure=, outcome=)` | 返回最小充分调整集 |
| `isAdjustmentSet(g, set, exposure=, outcome=)` | 验证某集合是否合法，返回 TRUE/FALSE |
| `impliedConditionalIndependencies(g)` | DAG 蕴含的独立关系，可用于检验 DAG 是否可信 |
| dagitty 实测版本 | 0.3.4 |

## N · 模板实测基准值（pbc 数据，可作回归测试基线）

| 指标 | 值 | 来源模板 |
|---|---|---|
| 表观 C-index（lrm） | 0.826 | 05 |
| AUC（pROC） | 0.826（95% CI 0.785–0.867） | 05 |
| Bootstrap(200) 校正 C-index | 0.809 | 05 |
| 手工校准 截距 / 斜率 | −0.003 / 1.008 | 05 |
| EPV | 31.4（157 事件 / 5 变量） | 05 |
| 最小充分调整集（示例 DAG） | {age, album, bili, sex} | 08 |
| IPTW 权重范围 | 1.37–3.23 | 08 |
| 重叠加权范围 | 0.27–0.69 | 08 |

> **"logistic 的 C-index = AUC"在实测中得到数值印证**（两者都是 0.826）。

## H · 术语纠正（稿件硬伤）

| 错误写法 | 正确 | 说明 |
|---|---|---|
| 用 risk 描述 OR | **odds** | OR=0.8 是比值降 20%，不是风险降 20% |
| 用 risk ratio 描述 Cox HR | **hazard ratio** | HR 是**瞬时事件率**之比 |
| multivariate（多因素）模型 | **multivariable** | multivariable=一个结局+多因子；multivariate=**多个结局** |
| 秩和检验比较中位数 | 比较**分布位置/随机序** | 见 B 节 |
| rate 与 probability 混用 | 区分 | rate=单位时间发生数 |
| 只报 P<0.05 / NS | 报**精确 P 到 3 位** | 仅 P<0.001 例外 |

## I · 图表规范（期刊级）

| 规则 | 来源 |
|---|---|
| 饼图 = 视觉灾难，不用 | Harrell |
| 柱状图误差棒常不科学；偏态或每组<15 例应画**原始点** | Harrell |
| **点图优于柱图**（类别多、名称可读、误差棒不产生视觉错觉） | Harrell |
| 直接标注类别，少用图例 | Harrell |
| 多面板图 > 一图多色 | Harrell |
| 连续变量保持连续，别为画图而分组 | Harrell |

## J · 预测模型评价工具选型

| 需求 | 工具 | 备注 |
|---|---|---|
| 校准·内部 bootstrap | `rms::calibrate(fit, method="boot", B=500)` | 最经典 |
| 校准·外部验证集 | `rms::val.prob(phat, y)` | 一次给多项指标 |
| 校准·训练+测试带 CI | `riskRegression::Score()` + `plotCalibration()` | 可出 AUC/Brier |
| 校准·任意模型、ggplot2 风格 | `probably::cal_plot_breaks/logistic/windowed` | 作者当前推荐 |
| C-index·logistic | `pROC` / `ROCR` / `Hmisc::somers2` / `lrm$stats["C"]` | 四者结果应一致 |
| C-index·Cox | `summary(cox)$concordance` | 最简 |
| NRI·二分类+生存 | `nricens` | **唯一两者都支持** |
| NRI+IDI·logistic | `PredictABEL` | 一次给两个 |
| IDI·生存 | `survIDINRI` | — |
| ROC 比较·二分类 | `pROC::roc.test(method="delong")` | DeLong 检验 |
| ROC 比较·生存 | `timeROC::compare()` | — |

## K · 校准曲线的三种画法（probably）

| 函数 | 方法 | 特点 |
|---|---|---|
| `cal_plot_breaks(num_breaks=)` | 等宽分箱的平均 | 传统论文图；对分箱数敏感 |
| `cal_plot_windowed()` | 滑动窗口 | 受分箱数影响小 |
| `cal_plot_logistic()` | 平滑 logistic | 假设 logit 线性 |

图注必须写清用的是哪一种，否则读者无法判断。

## L · 倾向性评分关键数字

| 项 | 值 | 来源 |
|---|---|---|
| SMD 判据 | **<0.1 理想，<0.25 可接受** | 阿越 ch36 |
| 方差比 VR | 接近 1 好；**>2.0 或 <0.5 严重失衡** | 同上 ★常被忽略 |
| caliper 常用值 | 0.2 × SD(logit PS) | 惯例 |
| 匹配后能否用 p 值判平衡 | **不能**（样本变小、检验力低） | 同上 |
| IPTW 权重（ATE） | 处理组 1/ps；对照组 1/(1−ps) | 阿越 ch38 |
| 重叠加权（ATO） | 处理组 1−ps；对照组 ps | 同上 |
| 重叠加权优势 | 权重**天然 ≤1**，不需截断 | 同上 ★ |
| PS 模型能否放结局 | **绝不能**，会破坏因果结构 | 通识 |
| 匹配后分析 | 需 `strata(subclass)` + weights，不能普通回归 | 通识 |

## G · 待验证 / 存疑

| 项 | 状态 | 说明 |
|---|---|---|
| `validate()` 的 B 值对 C-index 稳定性的影响 | 未实测 | 文献建议 ≥200；未在本机做敏感性对比 |
| RCS 节点数 3/4/5 的选择 | 未实测 | 文献常用 4；实际应按 AIC 或生物学合理性定 |
| `tbl_strata` 分层表 | 未验证 | Epi Handbook 称开发中；需实测当前版本 |
| NRI/IDI 的临床价值 | 争议 | 方法学界质疑其对阈值敏感；应用时配 DCA |
