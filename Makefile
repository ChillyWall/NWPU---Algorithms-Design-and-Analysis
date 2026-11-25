# 算法设计与分析·期末复习资料 —— 多文件构建
#
#   make           # 生成 tex/*.tex + main.tex，并编译出 PDF
#   make tex       # 只生成分章 tex 与 main.tex
#   make pdf       # 编译 PDF（会先确保 tex 是最新的）
#   make clean     # 删除 build/ 与生成的 tex，保留 md 源文件
#
# 目录结构：
#   md/       分章 Markdown 源文件（meta.yaml 为公共元数据，main.md 为 \input 清单）
#   tex/      由 md 生成的每一章 LaTeX 片段 + main.tex
#   build/    LaTeX 中间文件与 main.pdf

PANDOC      := pandoc
TEMPLATE    := eisvogel
FILTER      := $(HOME)/.local/share/pandoc/filters/pandoc-crossref
META        := md/meta.yaml

CHAPTER_MD  := $(sort $(wildcard md/[0-9][0-9]-*.md))
CHAPTER_TEX := $(patsubst md/%.md,tex/%.tex,$(CHAPTER_MD))

PDF         := 算法设计与分析_期末复习.pdf
BUILD       := build

# luaotfload 需要可写的字体缓存目录
export TEXMFCACHE ?= $(CURDIR)/.texmf-cache
export TEXMFVAR   := $(TEXMFCACHE)

# 关闭 auto_identifiers：分文件编译时同名小节（如“本章速查”）会生成重复 \label，
# 关闭后 LaTeX 侧不再为标题生成 label，目录锚点由 hyperref 对 \section 自动建立。
PANDOC_BASE := -f markdown-auto_identifiers --filter=$(FILTER) --metadata-file=$(META) --top-level-division=section
PANDOC_DOC  := $(PANDOC_BASE) --template=$(TEMPLATE) --pdf-engine=lualatex

LATEXMK     := latexmk -lualatex -interaction=nonstopmode -halt-on-error -outdir=$(BUILD)

.PHONY: all tex pdf clean distclean

all: pdf

# --- 分章 tex（片段，无导言区） ---
tex/%.tex: md/%.md $(META) md/preamble.tex
	@mkdir -p tex
	$(PANDOC) $< -t latex -o $@ $(PANDOC_BASE)

tex: $(CHAPTER_TEX)

# --- main.tex（导言区 + 标题页 + 目录 + \input 各章） ---
main.tex: md/main.md $(META) md/preamble.tex $(CHAPTER_TEX)
	$(PANDOC) md/main.md -s -o $@ $(PANDOC_DOC)
	@# eisvogel 在 LuaTeX 下加载的 selnolig 与 luatexja 冲突，禁用之
	@sed -i 's|\\usepackage{selnolig}.*|% selnolig disabled: incompatible with luatexja on CJK text|' $@

# --- 编译 PDF ---
pdf: main.tex
	@mkdir -p $(BUILD) $(TEXMFCACHE)
	$(LATEXMK) main.tex
	@cp $(BUILD)/main.pdf "$(PDF)"
	@printf '\nOK -> %s\n' "$(PDF)"

clean:
	rm -rf $(BUILD) tex main.tex

distclean: clean
	rm -f "$(PDF)"
