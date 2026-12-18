# OpenSSL Labs

Hands-on labs accompanying the OpenSSL book. Each lab has three parts:

- `Lab-0X-<topic>.tex` — the handout (build it with `scripts/build-latex.sh <file>` or `make labs` from the repo root)
- `Lab-0X-<topic>.ipynb` — the Python exercises
- `lab-0X.sh` — the shell walkthrough

The shell scripts honour `OPENSSL=/path/to/openssl` in case the binary on your
`PATH` is broken.

Install the shared dependencies once from the repo root:

```sh
python3 -m pip install -r requirements-labs.txt
```

Then run a lab with `make notebooks` (executes every notebook) and `make labs`
(builds every lab PDF).
