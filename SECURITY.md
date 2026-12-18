# Security Policy

The code in this repository (e.g. the Caesar cipher and hashing examples) is for **educational purposes only** and is not intended for production use.

Please do not commit real credentials, private keys, or sensitive data. Example passwords and test hashes are fine; real ones are not.

CI runs a Gitleaks scan on pushes and pull requests as a backstop, but it is not a substitute for review before committing.

If you find a security issue or accidental secret exposure, report it privately through GitHub's [private vulnerability reporting](https://github.com/aashra9/Information-Security/security/advisories/new) rather than opening a public issue. If a secret was committed, rotate it first, then ask for help scrubbing it from the Git history.
