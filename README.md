# Information Security

This is my journey from theoretical to practical aspects of information security.

## Repository layout

- `Mathematical-Preliminaries/` — number theory, algebra, probability, information theory, coding theory, complexity (LaTeX + Jupyter notebooks + Lean 4 proofs).
- `Cryptosystems/` — symmetric/asymmetric cryptosystems (LaTeX).
- `Public-Key-Infrastructure/` — PKI (LaTeX).
- `Transport-Layer-Security/` — TLS (LaTeX).
- `Network-Layers/` — network layer notes (LaTeX).
- `OpenSSL/` — OpenSSL notes (LaTeX).
- `OpenSSH/` — placeholder for future OpenSSH notes.
- `Files/Style/` — shared LaTeX style (`InfoSec.sty`).
- `Files/Figures/` — images shared by the LaTeX documents.
- `Bibliography/references.bib` — single canonical bibliography for every document.
- `Online-Resources/` — useful links.
- `.github/workflows/` — CI for the Lean proofs.

## Building

Requirements: a TeX distribution with `pdflatex`, `bibtex`, `makeindex`, and `minted` (needs `-shell-escape`), plus `elan`/`lake` for Lean and Python 3 for the notebooks.

From the repository root:

```sh
make            # build all LaTeX books and the Lean proofs
make pdf        # LaTeX books only
make lean       # Lean proofs only
make notebooks  # execute all notebooks (output in .notebook-check/)
make clean      # remove generated LaTeX artifacts
```

To build one document manually:

```sh
scripts/build-latex.sh Cryptosystems/Cryptosystems.tex
```

The script runs a fixed `pdflatex → bibtex → makeindex → pdflatex × 2` sequence, starts from a clean auxiliary state, and fails on undefined citations/references. It also adds `Files/Style` to `TEXINPUTS` and `Bibliography` to `BIBINPUTS`/`BSTINPUTS`, so all books use the single shared style file and bibliography. Do not duplicate the style, figures, or bibliography into chapter directories. LaTeX is configured with plain BibTeX (`\bibliographystyle{alpha}`), so no `biber` step is needed.

## VS Code

Install the recommended LaTeX Workshop extension. `.vscode/settings.json` defines a custom **Build current book** recipe that calls `scripts/build-latex.sh` with the open document and runs it from `%WORKSPACE_FOLDER%`; open a chapter's `.tex` and build it with `ctrl+alt+b` or the LaTeX Workshop build button. A **Build all books** recipe runs `make pdf`. `.vscode/tasks.json` provides matching tasks: "LaTeX: Build current book" (`ctrl+shift+b`), "LaTeX: Build all books", and "LaTeX: Clean artifacts".

The workspace also overrides `latex-workshop.latex.outDir` to `%DIR%` so the PDF viewer watches the PDF produced next to each `.tex` file (`Public-Key-Infrastructure/PKI.pdf`, not `Public-Key-Infrastructure/build/PKI.pdf`). Auto-build is disabled in this workspace; use the explicit build recipes/tasks instead.

## Containers

`compose.yml` provides two interactive developer containers with the repository mounted at `/workspace`:

```sh
docker compose run --rm opencode   # OpenCode CLI
docker compose run --rm kilo       # Kilo CLI
```

## Python notebooks

Notebooks live in `Mathematical-Preliminaries/Python-Files/Notebooks/` and are numbered in the order they appear in the notes.

```sh
cd Mathematical-Preliminaries/Python-Files
pip install -r requirements.txt
jupyter lab
```

## Lean 4 proofs

```sh
cd Mathematical-Preliminaries/Lean-Files
lake build
lake exe lean-files
```

The toolchain in `lean-toolchain` is pinned to match the mathlib revision in `lake-manifest.json`; update both together.

## License

MIT — see `LICENSE`.
