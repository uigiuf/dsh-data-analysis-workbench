# 各分析类型的标准做法与参数

## 1. 问卷/实证分析

**链路**：描述统计 → 信度 → 效度 → 差异检验 → 相关 → 回归（或 Logistic）

| 步骤 | 库/函数 | 关键参数与输出 |
| --- | --- | --- |
| 描述统计 | pandas describe | N、均值、SD、中位数 Q1/Q3、偏度峰度 |
| 信度 | `pingouin.cronbach_alpha` | 分维度算 Cronbach α，报告删项后 α 变化 |
| 效度 | `factor_analyzer.factor_analyzer` 的 `calculate_kmo`、`calculate_bartlett_sphericity` | KMO>0.6、Bartlett P<0.05；EFA 报告因子载荷、累计方差解释率 |
| 正态性 | `scipy.stats.shapiro` | 决定用参数/非参数 |
| 差异 | `scipy.stats.ttest_ind/ttest_rel`、`mannwhitneyu`、`f_oneway`、`kruskal` | 报告 t(df)/U/z/F(df1,df2)、效应量 |
| 相关 | `scipy.stats.pearsonr/spearmanr` | 报告 r/ρ 与 P |
| 回归 | `statsmodels.OLS` | β、SE、t、P、R²、F、VIF、D-W |
| Logistic | `statsmodels.Logit` | OR=exp(β)、95%CI、P；多因素按客户口径（单因素 P<0.05 纳入 或 全变量纳入） |

**反向计分 / 均值合成**：先确认编码（如"5=非常不同意"需反转为 1），再合成量表分，写入说明。

## 2. 计量经济学

| 任务 | 库/类 | 关键点 |
| --- | --- | --- |
| 面板固定/随机效应 | `linearmodels.panel.PanelOLS` / `RandomEffects` | `EntityEffects`/`TimeEffects`，报告 F 检验、Hausman 检验选固定/随机 |
| 工具变量 IV | `linearmodels.iv.IV2SLS` | 报告第一阶段 F>10、内生性检验、Sargan 过度识别 |
| GMM | `linearmodels.iv.IVGMM` | 动态面板 |
| DID | 手动构造交互项 + OLS/面板 | 报告平行趋势检验 |
| 时间序列 | `statsmodels.tsa`（ARIMA/VAR） | 平稳性 ADF、滞后阶、自相关 |

## 3. 结构方程 SEM（semopy）

```python
from semopy import Model, semplot
model = Model("""
F1 =~ x1 + x2 + x3        # 测量模型
F2 =~ y1 + y2 + y3
F2 ~ F1                    # 结构模型
""")
model.fit(data)
stats = semopy.calc_stats(model)   # 拟合指标：chi2/df、CFI、TLI、RMSEA、SRMR、GFI、AGFI
semplot(model, "path.png", plot_covs=True)  # 路径图（需 dot 在 PATH）
```

- 拟合判据：CFI/TLI >0.9（优 >0.95）、RMSEA <0.08（优 <0.05）、SRMR <0.08、χ²/df <3。
- 报告标准化路径系数 + 显著性 + R²。
- 路径图 = 潜变量椭圆、观测变量方框、系数标注；非 AMOS 原生可用 semopy+graphviz。

## 4. AHP 层次分析法

**流程**：构造判断矩阵 → 求权重（特征向量法）→ 一致性检验 → 层次总排序

```python
import numpy as np
A = np.array([[1,3,5,7,9],[1/3,1,3,5,7],[1/5,1/3,1,3,5],[1/7,1/5,1/3,1,3],[1/9,1/7,1/5,1/3,1]])  # 示例
eigval, eigvec = np.linalg.eig(A)
w = eigvec[:, np.argmax(eigval)].real
w = w / w.sum()          # 权重
n = len(A)
CI = (eigval.max().real - n) / (n - 1)
RI = {1:0,2:0,3:0.58,4:0.90,5:1.12,6:1.24,7:1.32,8:1.41,9:1.45,10:1.49}[n]
CR = CI / RI             # CR<0.1 通过
```

- 判断矩阵由两两比较（1-9 标度）构造；只有排序信息时，按排序构造一致/近似一致矩阵（相邻档差用 2~3 标度）。
- 层次总排序 = 各层权重逐级相乘。

## 5. 德尔菲法（指标筛选）

- 专家对指标重要性打分（如 1-5 或 1-10）。
- 计算：均值、标准差、变异系数 CV（CV<0.25 保留）、满分频率。
- 专家协调系数：Kendall's W（`pingouin` 无内置，可手写：`W = 12*S/(m²(n³-n))`，m=专家数、n=指标数，S=各指标秩和离差平方和），χ²=m(n-1)W 检验。
- 输出：保留/删除指标清单 + 依据。

## 6. 模糊综合评价

**流程**：权重向量（来自 AHP）× 隶属度矩阵 → 综合评判向量 → 定级

```python
import numpy as np
R = np.array([[0.2,0.5,0.3,0,0], ...])  # 每行一个指标，5 个等级的隶属度（专家占比）
W = np.array([0.3,0.2,0.5])             # 权重（同维度内归一化）
B = W @ R                               # 综合评判向量
grade = np.argmax(B)                    # 最大隶属度原则定级
# 或加权平均法：score = B @ [5,4,3,2,1]
```

- 隶属度 = 该指标打某等级的专家数 / 专家总数。
- 报告各维度及总体的评价等级 + 综合得分排序。

## 7. 医学/临床统计

- 组间比较：连续变量 Mann-Whitney U（报告 z、M(Q1,Q3)），分类变量 χ²/Fisher。
- Logistic 回归：单因素 + 多因素，OR + 95%CI + P。
- ROC：`scipy.stats.rankdata` 求 AUC，**SE 用 DeLong 方法**（比 Hanley-McNeil 更标准，SPSS/期刊通用），报告 AUC、SE、95%CI、P。
- DeLong 实现要点：V10/V01 结构分量，SE=√(S10/n1 + S01/n0)。

## 通用交叉验证原则

- 结果落地到 `results.json` 后，用客户范文/已知数值反向核对（如复现范文的 OR/AUC）。
- 数值出入超过 0.001 时排查编码方向、单位变换、SE 公式，不要放过。
