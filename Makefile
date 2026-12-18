PYTHON ?= python3
LAKE    ?= lake
BUILD  := ./scripts/build-latex.sh

BOOKS := \
	Cryptosystems/Cryptosystems.tex \
	Mathematical-Preliminaries/Mathematical\ Preliminaries.tex \
	Network-Layers/Network-Layers.tex \
	OpenSSL/OpenSSL.tex \
	Public-Key-Infrastructure/PKI.tex \
	Transport-Layer-Security/TLS.tex

.PHONY: all pdf lean notebooks clean help

all: pdf lean

pdf:
	@set -e; for book in $(BOOKS); do \
		$(BUILD) "$$book"; \
	done

lean:
	cd Mathematical-Preliminaries/Lean-Files && $(LAKE) build

notebooks:
	mkdir -p .notebook-check
	cd Mathematical-Preliminaries/Python-Files && $(PYTHON) -m jupyter nbconvert --to notebook --execute Notebooks/*.ipynb --output-dir ../../.notebook-check

clean:
	@set -e; for book in $(BOOKS); do \
		base="$${book%.tex}"; \
		rm -f -- "$$base.aux" "$$base.bbl" "$$base.blg" "$$base.bcf" \
			"$$base.idx" "$$base.ilg" "$$base.ind" "$$base.log" \
			"$$base.out" "$$base.toc" "$$base.fls" "$$base.fdb_latexmk" \
			"$$base.synctex.gz" "$$base.pdf" "$$base.pass1.log" \
			"$$base.pass2.log" "$$base.pass3.log" "$$base.bibtex.log" \
			"$$base.makeindex.log" "$$base-blx.bib"; \
	done
	rm -rf -- Mathematical-Preliminaries/_minted

help:
	@echo "Targets: all, pdf, lean, notebooks, clean"
