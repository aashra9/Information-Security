# Tools Labs

Hands-on labs accompanying the Tools book: one lab per tool. Each lab has
three parts:

- `Lab-XX-<tool>.tex` — the handout (build it with `scripts/build-latex.sh <file>` or `make labs` from the repo root)
- `Lab-XX-<tool>.ipynb` — the Python exercises
- `lab-XX.sh` — the shell walkthrough

Most tools are optional: the shell scripts check `command -v` and skip the
CLI parts that are not installed, and the notebooks do the same from Python.
Everything the labs depend on is pinned in `requirements-labs.txt` at the
repo root:

```sh
python3 -m pip install -r requirements-labs.txt
```

Then run a lab with `make notebooks` (executes every notebook) and `make labs`
(builds every lab PDF).
