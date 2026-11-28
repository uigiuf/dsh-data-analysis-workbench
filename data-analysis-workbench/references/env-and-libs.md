# 环境与库（Agent 自动配置，用户零操作）

> 本文件是**给 Agent 的操作指令**，不是给用户的安装手册。
> 环境探测、依赖安装、路径选择全部由 Agent 按需自动完成；
> **绝不要求用户手动装库、手动改路径、手动跑命令**。
> 用户只提供数据 + 需求，其余由 Agent 处理。

## 核心原则

1. **按需检索**：先判定任务类型 → 确定所需库 → 只探测/安装缺失项，不无脑全装。
2. **自动安装**：缺失库直接 `pip install` 补上，装完 `import` 验证；失败的换源重试。
3. **不写死路径**：不假设任何机器有固定的 conda 环境；每次开工都现场探测可用解释器。
4. **结果固化**：探测到的解释器路径 + 已装库，写进 `results.json` 或会话上下文，后续步骤复用，不重复探测。

## 1. 探测可用 Python 解释器（按优先级）

依次尝试，取第一个**能正常加载 scipy 扩展**的：

| 顺序 | 候选 | 探测命令 |
| --- | --- | --- |
| 1 | conda 环境（含 base 与各 env） | `conda env list` 取各 env 的 `bin/python` |
| 2 | Homebrew Python | `/opt/homebrew/bin/python3*`、`/usr/local/bin/python3*` |
| 3 | uv / 其他 | `which uv python3 python` |
| 4 | 系统 Python | `/usr/bin/python3` |

**验证（每个候选都要做，能 import 才算可用）**：

```python
import numpy, pandas, scipy, statsmodels
print('OK')
```

**排除规则**：`import scipy` 抛「extension modules cannot be imported」或「code signature / Team ID」类错误 → 该解释器不可用，跳过下一个。DSH 内置 bundled Python（`~/.dsh/dsh-runtimes/...`）通常在此被排除，**不要用它**。

**候选优先级理由**：conda 装预编译包最稳（避开编译/签名问题），优先；纯 venv 亦可；关键只看「scipy 能加载」。

## 2. 库清单（按任务类型，按需装）

| 类别 | 库 | 用途 | 触发条件 |
| --- | --- | --- | --- |
| 基础 | numpy, pandas, scipy, statsmodels | 数据、统计、回归 | 全部任务必装 |
| 计量 | linearmodels | 面板/IV/GMM | 计量类需求 |
| 问卷 | pingouin, factor_analyzer | Cronbach α、KMO/EFA | 问卷/效度需求 |
| SEM | semopy, graphviz | SEM 建模 + 路径图 | 结构方程需求 |
| 读数据 | pyreadstat, xlrd, openpyxl | .sav/.dta/.xls/.xlsx | 按数据文件扩展名 |
| 输出 | python-docx, openpyxl | Word/Excel 文档 | 全部任务必装 |
| 绘图 | matplotlib | ROC、诊断图 | 需要出图时 |
| 可选 | scikit-learn | 机器学习 | 明确要求时 |

## 3. 自动安装与验证

```bash
# 1) 探测缺失
P=<选定的解释器>
$P -c "import importlib,sys; [print(m,'MISSING') for m in sys.argv[1:] if __import__('importlib').util.find_spec(m) is None]" <库名列表>

# 2) 安装（先默认源，超时/失败自动切清华镜像）
$P -m pip install <缺失库列表>  2>&1 | tail -20
# 失败则：
$P -m pip install -i https://pypi.tuna.tsinghua.edu.cn/simple <缺失库列表>

# 3) 装完逐一 import 验证，仍失败的记录并继续（不阻塞主线）
```

- graphviz 需 `dot` 二进制：`conda install -n <env> graphviz` 或 `brew install graphviz`；
  画图前把其 bin 加入 PATH：`export PATH=<env>/bin:$PATH`。
- 镜像选择：默认 PyPI 超时（>30s 无进展）即切清华镜像；网络环境由安装结果自适应，不问用户。

## 4. 无可用解释器时自动创建

- 有 conda：`conda create -n analysis python=3.12 -y` 后进环境装库。
- 无 conda：`python3 -m venv <工作目录>/.venv` 后 `pip` 装库。
- 创建 + 装库全程自动，完成后再做分析。

## 5. 数据文件读取对照表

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

## 6. 路径约定（Agent 内部，用户无感）

- 每个单子在 workspace 下建独立目录：`<订单名>/`，原始数据、脚本、`results.json`、交付物都放里面。
- 选定解释器路径、已装库清单写入 `results.json` 的 `_env` 字段，本单后续步骤直接复用。
- 结果统一存 `results.json`（结构化统计量，供 Word/Excel 生成引用，避免手抄）。
