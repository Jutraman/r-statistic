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
| 校准斜率合格区间 | 截距 ≈ 0，斜率 ≈ 1 | batch01 |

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
| `dcurves::dca()` 生存版 | `dca(Surv(t,e) ~ pred, time = 1.5)`；竞争风险结局须为因子，**最低水平必须叫 `"censor"`** | dcurves 文档 |
| `survival::pbc` | 新版把 `futime` 改名 `time` | batch01（实测） |
| `survfit` 对象 | 含 `cumhaz` 元素，累积风险可直接取 | Epi Handbook ch27 |
| `forcats::fct_explicit_na()` | 把 NA 转成显式水平，否则 ggplot **静默丢点** | Epi Handbook ch20 |
| `naniar::bind_shadow()` | 为每列生成 `_NA` 影子列，用于分析缺失与其他变量的关系 | Epi Handbook ch20 |
| `str_glue()` | 图注里动态生成"因缺失排除 N 例" | Epi Handbook ch20 |
| `gtsummary` 分层 | 官方标注仍在开发中，不能指望 `tbl_strata` 做复杂分层 | Epi Handbook ch19 |
| `replace_na()` 对因子 | 直接加新值会 `invalid factor level` → 先 `fct_expand()` | Epi Handbook ch47 |
| `scale_fill_manual()` | 色数 < 因子水平数 → "Insufficient values in manual scale" | Epi Handbook ch47 |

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

# 回归表加料
tbl_regression(fit, exponentiate = TRUE) |>
  add_global_p() |> add_vif() |> add_q() |> add_glance_source_note() |>
  bold_p(t = 0.05) |> bold_labels()
```

## G · 待验证 / 存疑

| 项 | 状态 | 说明 |
|---|---|---|
| `validate()` 的 B 值对 C-index 稳定性的影响 | 未实测 | 文献建议 ≥200；未在本机做敏感性对比 |
| RCS 节点数 3/4/5 的选择 | 未实测 | 文献常用 4；实际应按 AIC 或生物学合理性定 |
| `tbl_strata` 分层表 | 未验证 | Epi Handbook 称开发中；需实测当前版本 |
| NRI/IDI 的临床价值 | 争议 | 方法学界质疑其对阈值敏感；应用时配 DCA |
