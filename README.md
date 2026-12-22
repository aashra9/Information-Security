# Information Security

This is my journey from theoretical to practical aspects of information security.

## Repository layout

- `01-Mathematical-Preliminaries/` — number theory, algebra, probability, information theory, coding theory, complexity (LaTeX + Jupyter notebooks).
- `Cryptosystems/` — symmetric/asymmetric cryptosystems (LaTeX).
- `Public-Key-Infrastructure/` — PKI (LaTeX).
- `Transport-Layer-Security/` — TLS (LaTeX).
- `Network-Layers/` — network layer notes (LaTeX).
- `Post-Quantum-Cryptography/` — PQC threats (HNDL, zero trust), NIST algorithms (ML-KEM, ML-DSA, SLH-DSA), MTCs, VPNs, QRNGs (LaTeX).
- `Interview/` — notes on systems thinking, risk, maturity, and communication (LaTeX).
- `Tools/` — practical tooling: OpenSSH, OpenSSL, Terraform, Vault, CFSSL, Smallstep, Wireshark, Docker, Kubernetes, liboqs, oqs-provider, SoftHSM, Trivy, Semgrep, Z3, and Lean 4 (LaTeX).
- `Resources/` — online resources and the abbreviation glossary (LaTeX).
- `Files/Style/` — shared LaTeX style (`InfoSec.sty`).
- `Files/Figures/` — images shared by the LaTeX documents.
- `Bibliography/references.bib` — single canonical bibliography for every document.
- `Online-Resources/` — useful links.
- `*/Labs/` — hands-on labs in every content directory (handout + notebook + shell script).
- `.github/workflows/` — CI for LaTeX books, labs, notebooks, lint/spell, and secret scanning.

## Building

| Target | Requires |
| --- | --- |
| `make pdf` | TeX distribution with `pdflatex`, `bibtex`, `makeindex`, and `minted` (needs `-shell-escape`) |
| `make labs` | the same TeX setup as `make pdf` |
| `make combined` | the same TeX setup as `make pdf`, plus `pdfunite` (poppler) or `gs` |
| `make notebooks` | Python 3 with `01-Mathematical-Preliminaries/Labs/requirements.txt` and `requirements-labs.txt` (pinned versions) |

From the repository root:

```sh
make            # build all LaTeX books and the labs
make pdf        # LaTeX books only
make labs       # build every lab handout in */Labs/
make combined   # build all books, then merge them into Information-Security.pdf
make notebooks  # execute all notebooks (output in .notebook-check/)
make clean      # remove generated LaTeX artifacts
```

To build one document manually:

```sh
scripts/build-latex.sh Cryptosystems/Cryptosystems.tex
```

The script runs a fixed `pdflatex → bibtex → makeindex → pdflatex × 2` sequence, starts from a clean auxiliary state, and fails on undefined citations/references. It also adds `Files/Style` to `TEXINPUTS` and `Bibliography` to `BIBINPUTS`/`BSTINPUTS`, so all books use the single shared style file and bibliography. Do not duplicate the style, figures, or bibliography into chapter directories. LaTeX is configured with plain BibTeX (`\bibliographystyle{alpha}`), so no `biber` step is needed.

All generated files are gitignored. `make clean` removes LaTeX outputs; to drop every ignored file (Lean `.lake` caches, `_minted/`, executed notebooks), preview with `git clean -nfdX` before running `git clean -fdX`. CI checks Lean, LaTeX, notebooks, and secrets on pushes and pull requests that touch the relevant paths.

## Labs

Every content directory has a `Labs/` folder with numbered hands-on labs. Each
lab consists of a LaTeX handout, a Python notebook, and a shell script:

- `make labs` builds all lab handouts (same toolchain as the books);
- `make notebooks` executes all notebooks, including the lab ones, into
  `.notebook-check/`;
- the shell scripts run standalone (`./lab-01.sh` in the lab directory) and
  never touch anything outside a temporary directory. Scripts that call
  `openssl` honour `OPENSSL=/path/to/openssl` if the binary on your `PATH` is
  broken.

Install the dependencies once:

```sh
python3 -m pip install -r requirements-labs.txt
python3 -m pip install -r 01-Mathematical-Preliminaries/Labs/requirements.txt
```

## VS Code

Install the recommended LaTeX Workshop extension. `.vscode/settings.json` defines a custom **Build current book** recipe that calls `scripts/build-latex.sh` with the open document and runs it from `%WORKSPACE_FOLDER%`; open a chapter's `.tex` and build it with `ctrl+alt+b` or the LaTeX Workshop build button. A **Build all books** recipe runs `make pdf`. `.vscode/tasks.json` provides matching tasks: "LaTeX: Build current book" (`ctrl+shift+b`), "LaTeX: Build all books", and "LaTeX: Clean artifacts".

The workspace also overrides `latex-workshop.latex.outDir` to `%DIR%` so the PDF viewer watches the PDF produced next to each `.tex` file (`Public-Key-Infrastructure/PKI.pdf`, not `Public-Key-Infrastructure/build/PKI.pdf`). Auto-build is disabled in this workspace; use the explicit build recipes/tasks instead.

## Containers

`compose.yml` provides two interactive developer containers with the repository mounted at `/workspace`. Both are built from the same `Dockerfile`; the CLI package, version, and binary are passed as build args and pinned in `compose.yml`:

```sh
docker compose run --rm opencode   # OpenCode CLI
docker compose run --rm kilo       # Kilo CLI
```

## Python notebooks

The mathematical notebooks live in `01-Mathematical-Preliminaries/Labs/Notebooks/` and are numbered in the order they appear in the notes. Dependencies are pinned in `01-Mathematical-Preliminaries/Labs/requirements.txt`; notebook 08 reads the adjacent `hash_input.txt`.

```sh
cd 01-Mathematical-Preliminaries/Labs
pip install -r requirements.txt
jupyter lab
```

## License

MIT — see `LICENSE`.
