# 输出规范：三线表 / APA / 文档格式

## 1. 真三线表（python-docx 实现要点）

标准三线表只有三条横线，**无竖线、无中间横线**：

- 顶线：粗（w:sz=12，即 1.5pt）
- 表头下横线：细（w:sz=6，即 0.75pt）
- 底线：粗（w:sz=12）

实现要点（勿用 `Table Grid` 样式，那是全网格表，客户会退回）：

```python
def _tc_border(cell, top=None, bottom=None, left=None, right=None):
    tc = cell._tc; tcPr = tc.get_or_add_tcPr()
    tcBorders = tcPr.find(qn('w:tcBorders'))
    if tcBorders is None:
        tcBorders = OxmlElement('w:tcBorders'); tcPr.append(tcBorders)
    for edge, spec in (('top',top),('bottom',bottom),('left',left),('right',right)):
        el = tcBorders.find(qn('w:'+edge))
        if el is None:
            el = OxmlElement('w:'+edge); tcBorders.append(el)
        if spec == 'none':
            el.set(qn('w:val'),'nil'); el.set(qn('w:sz'),'0')
        else:
            el.set(qn('w:val'),'single'); el.set(qn('w:sz'),str(spec))
            el.set(qn('w:space'),'0'); el.set(qn('w:color'),'000000')
# 表头：top=12, bottom=6, left/right='none'
# 数据行：top/bottom='none'，末行 bottom=12
```

- 字体：西文 Times New Roman + 中文宋体（run 设 `w:rFonts eastAsia=宋体`）。
- 表标题居中加粗（如"表1 xxx"），表注在表下、小号灰色字。
- 数字列右对齐或居中对齐，变量名列左对齐。

## 2. APA 统计量表述

- P 值：报告三位小数，`P<0.001` 时写 `<0.001`；显著标注 `* P<0.05，** P<0.01，*** P<0.001`。
- t 检验：`t(df)=x.xx, P=...`；方差：`F(df1, df2)=...`；卡方：`χ²(df, N=...)=...`；相关：`r=..., P=...`。
- OR 报告三位小数 + 95%CI；CI 区间用 `～` 或 `–` 连接，格式 `1.023～1.133`。
- 连续变量 OR 优先用"临床有意义单位"（每翻倍/每10/每50），除非客户明确要原始单位。

## 3. 结果章节组织顺序

固定顺序（论文惯例）：

1. 描述统计（N、M(SD) 或 M(Q1,Q3)、频数/构成比）
2. 差异检验（组间比较）
3. 相关 / 回归（或 Logistic / SEM / AHP / 模糊评价）

结论写法：**先给统计量，再给结论**（"…差异有统计学意义（t(112)=2.34, P=0.021）"）。

## 4. 文档格式统一

- 正文：宋体 + Times New Roman，五号（10.5pt），1.3 倍行距，首行缩进 2 字符（21pt）。
- 标题：黑体/加粗，层级清晰（一、二、三…）。
- 多因素表常数项放**最末行**（对齐医学论文惯例）。
- 三处一致：Word 表 = Excel 表 = results.json，数字不能各写各的。

## 5. 交付包固定结构

```
交付/
├── <标题>_结果.docx       # 三线表 + 文字
├── <标题>_数据表.xlsx      # 分 sheet
├── 分析说明与复核报告.md     # 需求/处理/符合性/数据质量提示
├── results.json           # 全部统计量原始数值（可审计）
└── <原始数据文件>           # 留存备查
```

打包用 `python -m zipfile`（UTF-8 中文文件名），不要用系统 `zip` 命令（会乱码）。
