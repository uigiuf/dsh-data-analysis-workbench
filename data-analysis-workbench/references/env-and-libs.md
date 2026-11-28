# 环境与库清单

## 固定环境

- 解释器：`/Users/zhengdashi/miniconda3/envs/survey-factory/bin/python`（Python 3.12，arm64）
- 包管理器：`$P -m pip`，国内镜像 `https://pypi.tuna.tsinghua.edu.cn/simple`
- conda：`/Users/zhengdashi/miniconda3/condabin/conda`，已配清华 channel

**禁止使用**：DSH 内置 bundled Python（`~/.dsh/dsh-runtimes/dsh-primary-runtime/...`）装统计库——其 scipy 扩展因 macOS 代码签名（Team ID）冲突加载失败，pyreadstat 同样失败。只用 survey-factory。

## 完整库清单（按任务类型）

| 类别 | 库 | 版本参考 | 用途 | 必须？ |
| --- | --- | --- | --- | --- |
| 数据处理 | numpy / pandas | 2.x / 3.x | 数据读写、清洗、计算 | ✅ 全类 |
| 基础统计 | scipy | 1.x | t检验、方差、Mann-Whitney、秩和、卡方 | ✅ 全类 |
| 回归/推断 | statsmodels | 0.15 | OLS、Logit/Probit、GLM、时间序列 | ✅ 全类 |
| 计量经济 | linearmodels | 7.x | 面板 PanelOLS/RandomEffects、工具变量 IV2SLS、GMM、系统方程 | 计量类 |
| 便捷检验 | pingouin | 0.7 | Cronbach α、t/ANOVA 带效应量、正态性 | 问卷类 |
| 因子分析 | factor_analyzer | - | KMO、Bartlett、EFA | 问卷类 |
| 结构方程 | semopy | 2.3 | SEM 建模、拟合指标、路径图 semplot | SEM 类 |
| 画路径图 | graphviz（二进制 + py 包） | - | SEM 路径图渲染（需在 PATH 上） | SEM 类 |
| 读 .sav/.dta | pyreadstat | 1.3 | 读 SPSS/Stata 数据（保留标签/测度） | 数据类 |
| 读 .xls | xlrd | 2.x | 老 Excel | 数据类 |
| 读写 .xlsx | openpyxl | 3.x | Excel 读写 | ✅ 输出 |
| 写 Word | python-docx | 1.x | 生成 .docx 三线表 | ✅ 输出 |
| 绘图 | matplotlib | 3.x | ROC、诊断图 | 需要图时 |
| 机器学习 | scikit-learn | 1.x | 可选 | 可选 |

## 环境自检脚本（每次开工先跑）

```bash
P=/Users/zhengdashi/miniconda3/envs/survey-factory/bin/python
$P - <<'EOF'
import importlib
for m in ['numpy','pandas','scipy','statsmodels','linearmodels','pingouin',
          'pyreadstat','factor_analyzer','semopy','graphviz','xlrd',
          'openpyxl','docx','matplotlib','sklearn']:
    try:
        mod=importlib.import_module(m); print(f'{m}: OK', getattr(mod,'__version__','?'))
    except Exception as e:
        print(f'{m}: MISSING')
EOF
```

缺失项安装（示例）：

```bash
$P -m pip install -i https://pypi.tuna.tsinghua.edu.cn/simple linearmodels pyreadstat pingouin factor_analyzer semopy graphviz xlrd
```

graphviz 的 `dot` 二进制若缺失，用 conda 装并加 PATH：

```bash
/Users/zhengdashi/miniconda3/condabin/conda install -y -n survey-factory graphviz
export PATH=/Users/zhengdashi/miniconda3/envs/survey-factory/bin:$PATH
```

## 数据文件读取对照表

| 扩展名 | 读取方式 | 注意 |
| --- | --- | --- |
| `.sav` | `pyreadstat.read_sav(path)` 或 `pandas.read_spss` | 返回 df + meta（值标签/测度） |
| `.dta` | `pyreadstat.read_dta(path)` 或 `pandas.read_stata` | Stata 版本 |
| `.xlsx` | `pandas.read_excel(path, sheet_name=None)` | openpyxl 引擎，多 sheet 用 dict |
| `.xls` | `xlrd.open_workbook` 或 `pandas.read_excel(engine='xlrd')` | 老格式 |
| `.csv` | `pandas.read_csv`，先 `open(...,'rb').read(2000)` 探测 GBK/UTF-8 | 中文编码 |
| `.doc` | `textutil -convert txt -output out.txt in.doc` | macOS 系统自带，最稳 |
| `.docx` | `python-docx`（段落 + 表格） | 老 .doc 不能用 python-docx |
| `.zip` | `python -m zipfile` 解压（UTF-8 中文名）；`unzip -O GBK` 处理 GBK 压缩包 | 避免 `unzip` 默认乱码 |

## 路径约定

- 每个单子在 workspace 下建独立目录：`<订单名>/`，原始数据、脚本、results.json、交付物都放里面。
- 结果统一存 `results.json`（结构化统计量，供 Word/Excel 生成引用，避免手抄）。
