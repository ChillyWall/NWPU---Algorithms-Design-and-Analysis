# 算法设计与分析 · 期末复习资料

根据课程 `资料/` 目录中的 PPT、Reading 与历年考题整理的分章节复习资料，采用**多文件构建**：
Markdown 按章拆分，LaTeX 也按章拆分，`main.tex` 只负责导言区与 `\input` 汇总。

## 目录结构

```
.
├── md/                     # Markdown 源文件（按章拆分）
│   ├── meta.yaml           # 公共元数据（标题、字体、eisvogel 选项、交叉引用前缀）
│   ├── preamble.tex        # 代码块高亮所需的导言区定义（见下文“三个坑”）
│   ├── main.md             # 构建入口：只有一个 \input 清单
│   ├── 00-前言.md
│   ├── 01-算法基础与复杂度分析.md
│   ├── 02-规格说明与契约式设计.md
│   ├── 03-递归与分治法.md
│   ├── 04-蛮力法.md
│   ├── 05-动态规划.md
│   ├── 06-贪心算法.md
│   ├── 07-回溯法.md
│   ├── 08-分支限界法.md
│   ├── 09-遗传算法.md
│   ├── 10-横向对比与考点速查.md
│   ├── 11-附录A-公式速查卡.md
│   ├── 12-附录B-伪代码模板库.md
│   ├── 13-附录C-反例集.md
│   └── 14-附录D-名词解释答题模板.md
├── tex/                    # 由 md 生成的 LaTeX 片段（每章一个，无导言区）
├── main.tex                # 由 md/main.md 生成：导言区 + 标题页 + 目录 + \input 各章
├── build/                  # LaTeX 中间文件与 build/main.pdf
├── 算法设计与分析_期末复习.pdf   # 最终成品（125 页，A4）
├── Makefile
├── build.sh                # make 的便捷包装
└── 资料/                    # 原始课件与考题
```

## 构建

```bash
./build.sh          # 等价于 make
make tex            # 只生成 tex/*.tex 与 main.tex
make pdf            # 编译 PDF（自动先生成过期的 tex）
make clean          # 删除 build/、tex/、main.tex
make distclean      # 连 PDF 一起删
```

增量构建：改某一章的 `.md` 后只会重新生成该章的 `.tex`；`main.tex` 依赖全部章节片段，
任何一章变化都会重新汇总一次（很快），然后 `latexmk` 补齐所需遍数。

## 实现要点

| 项目 | 做法 |
|:--|:--|
| 分章 Markdown | 每章一个文件，不含 YAML；公共元数据集中在 `md/meta.yaml`，用 `--metadata-file` 注入 |
| 分章 LaTeX | `pandoc -t latex`（非 standalone）只输出正文片段，`#` 映射为 `\section` |
| 汇总 | `md/main.md` 里只有一段 `{=latex}` 原始块，内容是 `\clearpage` + `\input{tex/…}` 清单 |
| 导言区 | 由 `pandoc -s` 依据 `md/meta.yaml` 生成（eisvogel 模板），标题页/目录/字体/页眉页脚只维护一份 |
| 目录 | LaTeX 原生 `\tableofcontents`，编译时汇总全部 `\input`，所以分文件不影响页码 |
| 交叉引用 | `pandoc-crossref` 为跨文件引用生成 `\ref{…}`，由 LaTeX 第二遍解析，跨章引用正常 |
| 中文前缀 | `eqnPrefix`/`tblPrefix` 取“式/表”，表题编号用 `\AtBeginDocument` 重定义 `\tablename` |
| 引擎 | `latexmk -lualatex`，`-outdir=build` 保持根目录干净 |

### 三个必须处理的“坑”

1. **代码块导言区**：单文件构建时 pandoc 会把 `Shaded`/`Highlighting` 环境与各
   `\*Tok` 命令自动注入导言区；但本工程的 `main.md` 里没有代码块，pandoc 便不注入，
   分章片段里的代码块会报环境未定义。因此把这些定义抽到 `md/preamble.tex`，通过
   `header-includes` 显式 `\input`。该文件内容与 pandoc 自动生成的一致，末尾额外用
   `fvextra` 允许长行折行。
2. **`selnolig` 与 `luatexja` 冲突**：eisvogel 在 LuaTeX 下会 `\usepackage{selnolig}`，
   处理中英混排时崩溃。Makefile 在生成 `main.tex` 后用 `sed` 注释掉该行。
3. **重复标题的 `\label`**：分文件编译时同名小节（如各章的“本章速查”）会生成相同
   `\label`。构建时加 `-f markdown-auto_identifiers` 关闭自动 id；前言另给显式 id
   `{#sec-preface}` 以获得正确的目录锚点。

## 排版设置

| 项目 | 取值 |
|:--|:--|
| 模板 | `eisvogel`（`~/.local/share/pandoc/templates/eisvogel.latex`） |
| 中文 | Noto Serif CJK SC / Noto Sans CJK SC / Noto Sans Mono CJK SC |
| 西文 | Libertinus Serif / Sans / Mono |
| 数学 | Libertinus Math（`unicode-math`） |
| 纸张字号 | A4，10.5pt，页边距 2.1cm |
| 过滤器 | `~/.local/share/pandoc/filters/pandoc-crossref` |

## 说明

- 若字体缓存目录只读，`luaotfload` 会报 `no writeable cache path`；Makefile 默认把缓存
  写到项目内 `.texmf-cache/`，可用 `TEXMFCACHE=/your/cache make` 覆盖。
- 新增一章：在 `md/` 下按 `NN-名字.md` 命名（`NN` 决定顺序），再在 `md/main.md` 的
  原始块里加一行 `\clearpage` 与 `\input{tex/NN-名字}`。
