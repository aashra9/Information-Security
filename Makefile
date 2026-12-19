PYTHON ?= python3
LAKE    ?= lake
BUILD  := ./scripts/build-latex.sh

BOOKS := \
	Cryptosystems/Cryptosystems.tex \
	Interview/Interview.tex \
	Mathematical-Preliminaries/Mathematical-Preliminaries.tex \
	Network-Layers/Network-Layers.tex \
	Post-Quantum-Cryptography/Post-Quantum-Cryptography.tex \
	Public-Key-Infrastructure/PKI.tex \
	Transport-Layer-Security/TLS.tex \
	Tools/Tools.tex

LABS := $(wildcard */Labs/*.tex)

.PHONY: all pdf labs lean notebooks clean help

all: pdf labs lean

pdf:
	@set -e; for book in $(BOOKS); do \
		$(BUILD) "$$book"; \
	done

labs:
	@set -e; for lab in $(LABS); do \
		$(BUILD) "$$lab"; \
	done

lean:
	cd Mathematical-Preliminaries/Lean-Files && $(LAKE) build && $(LAKE) exe lean-files

notebooks:
	mkdir -p .notebook-check
	cd Mathematical-Preliminaries/Labs && \
		$(PYTHON) -m jupyter nbconvert --to notebook --execute Notebooks/*.ipynb --output-dir ../../.notebook-check
	@set -e; for nb in */Labs/*.ipynb; do \
		d="$$(dirname "$$nb")"; \
		mkdir -p ".notebook-check/$$d"; \
		$(PYTHON) -m jupyter nbconvert --to notebook --execute "$$nb" --output-dir ".notebook-check/$$d"; \
	done

clean:
	@set -e; for book in $(BOOKS) $(LABS); do \
		base="$${book%.tex}"; \
		rm -f -- "$$base.aux" "$$base.bbl" "$$base.blg" "$$base.bcf" \
			"$$base.idx" "$$base.ilg" "$$base.ind" "$$base.log" \
			"$$base.out" "$$base.toc" "$$base.fls" "$$base.fdb_latexmk" \
			"$$base.run.xml" "$$base.synctex.gz" "$$base.pdf" "$$base.pass1.log" \
			"$$base.pass2.log" "$$base.pass3.log" "$$base.bibtex.log" \
			"$$base.makeindex.log" "$$base-blx.bib"; \
	done
	find . -type d -name _minted -prune -exec rm -rf -- {} +
	rm -rf -- .notebook-check

help:
	@echo "Targets: all, pdf, labs, lean, notebooks, clean"
