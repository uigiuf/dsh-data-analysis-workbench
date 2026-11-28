# dsh-data-analysis-workbench

**数据分析接单工作台**：把"原始需求 → 工具配置 → 标准交付"沉淀成一套可复用的工作流知识库。

接单场景下，你丢一份数据 + 一句话要求，它自动识别分析类型、检索并配置 Python 工具链、产出**三线表 Word + Excel 数据表 + 说明复核报告**并打包 zip 交付。

> **平台无关**：这是一套通用知识库 + 工作流规范，核心内容对任何 AI 编程助手 / agent 都适用。
> [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness)（DSH）是首选宿主（原生支持 skill 自动加载），
> 但你同样可以在 Claude Code、Codex、Cursor、Windsurf 等环境里直接使用（见下文「非 DSH 平台使用」）。

## 能做什么（7 类分析）

| 类型 | 典型需求 | 覆盖 |
| --- | --- | --- |
| 问卷/实证 | 信效度、因子分析、t检验、方差、相关、回归、Logistic | 描述统计 → 信度(Cronbach α) → 效度(KMO/EFA) → 差异 → 相关/回归 |
| 计量经济学 | 面板、工具变量、DID、GMM | linearmodels：PanelOLS / IV2SLS / GMM |
| 结构方程 SEM | 潜变量、路径、拟合指标 | semopy 建模 + 拟合指标 + graphviz 路径图 |
| AHP 层次分析法 | 权重、判断矩阵、一致性检验 | 特征向量法 + CI/CR(CR<0.1) + 层次总排序 |
| 德尔菲法 | 专家打分、指标筛选 | 均值/变异系数 + Kendall's W 协调系数 |
| 模糊综合评价 | 隶属度、评价等级 | 权重向量 × 隶属度矩阵 → 综合评判 |
| 医学/临床统计 | ROC、AUC、病例对照、OR | Logistic + ROC(DeLong SE) |

## 特性

- **规范化流程**：需求分类 → 环境自检 → 读数据 → 摸底 → 分析 → 出文档 → 打包，七步走完。
- **真三线表**：顶线粗 / 表头下线细 / 底线粗，无竖线无中间线，论文可直接贴。
- **APA 表述**：P<0.05/.01/.001，t(df)、F(df1,df2)、χ²(df)、r 带自由度。
- **可复核**：所有统计量落地 `results.json`，Word = Excel = JSON 三处一致，不编造。
- **接单话术**：内置"开工前必问"清单（数据口径、纳入规则等），避免白干。

## 前置条件

- 任意 AI 编程助手 / agent 环境（DSH、Claude Code、Codex、Cursor、Windsurf 等）
- Python 3.10+ 环境

## 安装

### 在 DeepSeek Harness 中安装

#### 方式一：一键脚本

```bash
git clone https://github.com/uigiuf/dsh-data-analysis-workbench.git
cd dsh-data-analysis-workbench
./install.sh
```

#### 方式二：手动复制

```bash
git clone https://github.com/uigiuf/dsh-data-analysis-workbench.git
cp -R dsh-data-analysis-workbench/data-analysis-workbench ~/.dsh/skills/
```

安装后**重启 DSH**（或刷新会话），在可用 skill 里看到 `data-analysis-workbench` 即成功。

### 非 DSH 平台使用

核心内容都在 `data-analysis-workbench/` 目录的 markdown 文件里，平台无关。不同环境接入方式：

| 环境 | 接入方式 |
| --- | --- |
| **Claude Code** | 把仓库 clone 到项目里，在 `CLAUDE.md` 里 `@import` 引用 `SKILL.md` 及 `references/*.md`；或直接把关键章节贴进项目说明 |
| **Codex / Cursor** | 作为项目 rules / 文档：把 `references/` 下的规范加到 `.cursor/rules/` 或项目根文档，让 agent 自动遵循 |
| **通用 agent** | 直接把 `SKILL.md` + `references/*.md` + `templates/*.md` 当"知识库/提示词"喂给任意 agent，它就能按这套流程执行 |

这些平台下，把 SKILL.md 里 DSH 特有的 `~/.dsh/skills/`、`present` 等动作，对应替换为你所用 agent 的文件输出 / 展示机制即可，七步流程与规范完全通用。

## Python 工具链

安装前确认你有一套可用的 Python 环境，并装齐以下库：

```bash
pip install numpy pandas scipy statsmodels linearmodels pingouin \
    pyreadstat factor_analyzer semopy graphviz xlrd openpyxl \
    python-docx matplotlib scikit-learn
```

> ⚠️ **路径调整**：`data-analysis-workbench/references/env-and-libs.md` 里写死了作者机器的 conda 环境路径
> `/Users/zhengdashi/miniconda3/envs/survey-factory/bin/python`。
> 拉下来后请改成你自己的解释器路径（或统一用 `python` 命令）。一键替换：
>
> ```bash
> cd data-analysis-workbench
> sed -i '' 's#/Users/zhengdashi/miniconda3/envs/survey-factory/bin/python#python#g' references/env-and-libs.md
> ```

> 另：DSH 内置的 bundled Python 因 macOS 代码签名问题无法加载 scipy 扩展，**不要用它装统计库**，用你自己独立的 Python 环境。

## 使用方法

对 agent 直接说需求即可，例如：

- "以肝损状态为因变量做单因素+多因素 Logistic，出三线表和 ROC"
- "这个面板数据做固定效应 + 工具变量"
- "帮我算这套指标的 AHP 权重和一致性检验"
- "做结构方程模型，出拟合指标和路径图"

它会自动走完流程并产出打包交付物。

## 目录结构

```
dsh-data-analysis-workbench/
├── data-analysis-workbench/          # 工作流知识库本体
│   ├── SKILL.md                      # 主工作流
│   ├── references/
│   │   ├── env-and-libs.md           # 环境路径 + 库清单 + 读文件对照表
│   │   ├── analysis-battery.md       # 7 类分析标准打法
│   │   └── output-standard.md        # 三线表/APA/打包规范
│   └── templates/
│       ├── delivery-checklist.md     # 交付检查 + 接单话术
│       ├── result-report-template.md # 结果文档骨架
│       └── explanation-report-template.md # 说明报告骨架
├── install.sh                        # DSH 一键安装脚本
└── README.md
```

## License

MIT
