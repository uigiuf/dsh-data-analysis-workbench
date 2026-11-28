---
name: data-analysis-workbench
description: 数据分析接单工作台：识别问卷/实证、计量经济学、结构方程 SEM、AHP 层次分析法、德尔菲法、模糊综合评价、医学统计（ROC/Logistic）等分析需求，自动检索并配置固定 Python 工具链（conda survey-factory 环境），产出三线表 Word、Excel 数据表和说明复核报告并打包 zip 交付。触发词：数据分析、实证分析、计量经济学、面板数据、工具变量、结构方程、SEM、层次分析法、AHP、德尔菲、模糊综合评价、问卷分析、信度效度、因子分析、ROC、Logistic 回归、相关性分析、t检验、方差分析、回归分析、SPSS、Stata、权重计算。
whenToUse: 用户要接单或完成一份数据分析、实证研究、计量分析、结构方程建模、综合评价（AHP/德尔菲/模糊评价）或医学统计任务，需要从原始需求出发自动配置工具链并产出标准交付物时使用。与纯粹的数据整理、报表、爬虫、可视化大屏无关的任务不走本 skill。
---

# Data Analysis Workbench —— 数据分析接单工作台

## 资源索引（按需读取，不要一次全读）

| 需要什么 | 文件 |
| --- | --- |
| 固定 Python 环境路径 + 完整库清单 + 安装命令 | `references/env-and-libs.md` |
| 各分析类型（问卷/计量/SEM/AHP/德尔菲/模糊/医学）的标准做法与参数 | `references/analysis-battery.md` |
| 三线表、APA 表述、结果章节组织的输出规范 | `references/output-standard.md` |
| 交付前检查清单 | `templates/delivery-checklist.md` |
| 结果 Word 文档的文字骨架（占位符模板） | `templates/result-report-template.md` |
| 说明与复核报告骨架（占位符模板） | `templates/explanation-report-template.md` |

路径均相对本 skill 根目录。

## 0. Skill 定位

本 Skill 不是"会写统计代码"，而是一套可复用的**接单流水线**：

> 原始需求 → 任务分类 → 环境/库自检 → 数据读取 → 数据摸底 →
> 分析执行 → 标准文档产出 → 打包交付。

目标是把用户丢过来的一个"原始需求包"（可能是 .sav/.dta/.xls/.xlsx/.csv/.doc/.docx 混合 + 一段话要求），稳定转化为：

1. 三线表 Word 结果文档（论文可直接贴）；
2. Excel 数据表（分 sheet）；
3. 说明与复核报告（需求还原 + 处理过程 + 符合性核对 + 数据质量提示）；
4. 打包好的 zip 交付包。

**最终判断标准不是"跑通了"，而是"客户拿到就能交付，数值准确、格式规范、可复核"。**

## 1. 最高优先级规则（冲突时从上到下）

1. **数值真实**：所有统计量必须来自工具实际返回结果，禁止编造、禁止凭记忆填数。
2. **方向正确**：因变量编码、OR/系数方向、保护/危险因素判断必须核对后再写结论。
3. **忠实原始数据**：不擅自删除异常值、不改动缺失值；有异常时在说明报告里如实提示，由客户决定。
4. **口径对齐客户**：客户给的范文/示例口径（原始单位 vs 临床单位、单因素 P<0.05 纳入 vs 全变量纳入）优先；不确定就问，不要自作主张选口径。
5. **APA + 三线表**：显著性表述、表格样式按 `references/output-standard.md` 统一。

## 2. 工作流

### Step 0 — 需求识别与任务分类

读原始需求，判断属于哪一类（决定后续用什么库、什么流程）：

| 类型 | 典型信号词 | 走向 |
| --- | --- | --- |
| 问卷/实证 | 信度效度、Cronbach、KMO、因子、量表、均值、t检验、方差、相关、回归、Logistic | 问卷分析链路 |
| 计量经济学 | 面板、固定效应、工具变量 IV、GMM、DID、内生性、时间序列 | 计量链路 |
| 结构方程 SEM | 结构方程、潜变量、路径、拟合指标 CFI/RMSEA、AMOS | SEM 链路 |
| AHP 层次分析法 | 权重、判断矩阵、两两比较、一致性检验、层次 | AHP 链路 |
| 德尔菲法 | 专家打分、指标筛选、协调系数、Kendall's W | 德尔菲链路 |
| 模糊综合评价 | 隶属度、评价等级、优秀良好较差、综合评判 | 模糊评价链路 |
| 医学/临床统计 | ROC、AUC、敏感性特异性、病例对照、OR | 医学统计链路 |

一个单子可能同时含多类（如"德尔菲 + AHP + 模糊评价"），逐类拆解、分别走流程、最后合并交付。

### Step 1 — 环境与库自检

1. 确认固定环境存在：`/Users/zhengdashi/miniconda3/envs/survey-factory/bin/python`。
2. 按 `references/env-and-libs.md` 的清单检查本次任务所需库是否已装（`importlib.import_module` 逐个探测）。
3. 缺失的库用清华镜像装：`$P -m pip install -i https://pypi.tuna.tsinghua.edu.cn/simple <包名>`。
4. **禁止用 DSH 内置 bundled Python 装统计库**（其 scipy 因签名问题加载失败）；只用 survey-factory 环境。
5. 画 SEM 路径图前，把 conda bin 加入 PATH：`export PATH=/Users/zhengdashi/miniconda3/envs/survey-factory/bin:$PATH`（否则 graphviz 找不到 dot）。

### Step 2 — 数据读取与格式转换

按扩展名选工具（详见 `references/env-and-libs.md`）：

- `.sav` / `.dta` → `pyreadstat`（保留变量标签、值标签、测度水平）
- `.xlsx` → `pandas.read_excel`（openpyxl 引擎）
- `.xls` → `xlrd`
- `.csv` → `pandas.read_csv`（先探测编码 GBK/UTF-8）
- `.doc` → macOS `textutil -convert txt`（`.docx` 用 `python-docx`）
- zip 解压遇到中文文件名乱码 → 用 `python -m zipfile` 或 `unzip -O GBK` 处理；`find` 显示的才是真实文件名

### Step 3 — 数据摸底与前置确认（不跳过）

1. 变量清单、类型、测度水平、案例数、缺失值、极值（min/max）。
2. **编码确认**：因变量 0/1 编码方向（谁是"事件/阳性"）、分类变量取值、反向计分项。
3. **定义变量排除**：如肝损定义用的 ALT/AST 不能同时作为自变量（循环论证）。
4. 遇到异常值/缺失，先记入说明报告，不擅自改。
5. 结论性选择点（口径、纳入变量集、是否需要构造数据）**先问客户再动手**——见 `templates/delivery-checklist.md`。

### Step 4 — 执行分析

按 `references/analysis-battery.md` 对应类型执行，每一步都把数值落到结构化结果（如 `results.json`），供后续文档生成引用，避免二次手抄出错。

### Step 5 — 产出标准文档

按 `references/output-standard.md`，文字骨架从 `templates/result-report-template.md` 和 `templates/explanation-report-template.md` 起手（占位符全部用 results.json 数值替换）：

1. **三线表 Word**（python-docx，真三线表：顶线粗 / 表头下线细 / 底线粗，无竖线无中间线；宋体 + Times New Roman）。
2. **Excel 数据表**（openpyxl，分 sheet：单因素 / 多因素 / 合并 / 附注）。
3. **说明与复核报告**（markdown：客户需求 / 处理过程 / 符合性核对 / 数据质量提示 / 交付物清单）。
4. **打包 zip**（用 python `zipfile` 保 UTF-8 中文文件名，避免 `zip` 命令乱码）。

### Step 6 — 交付与复核

按 `templates/delivery-checklist.md` 逐项核对后再交付；回复里讲清：① 客户需求是什么 ② 怎么处理的 ③ 是否符合需求。用 `present` 呈现 zip 与主文档。

## 3. 关键约束速记

- 统计量报告用 APA：P<0.05 / .01 / .001；t(df)、F(df1,df2)、χ²(df)、r 保留自由度。
- 结果章节顺序：描述统计 → 差异检验 → 相关/回归。
- 表格用三线表，数字与文字、Excel、results.json 三处一致。
- 交付包结构固定：`交付/{结果.docx, 数据表.xlsx, 说明报告.md, results.json, 原始数据}`。
