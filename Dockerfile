FROM node:22-slim

# One image for both developer CLIs; compose supplies the package, version,
# and executable name. Defaults make a standalone `docker build .` useful too.
ARG CLI_PACKAGE=@opencode/cli
ARG CLI_VERSION=2.6.3
ARG CLI_BIN=opencode

RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN npm install -g "${CLI_PACKAGE}@${CLI_VERSION}"

ENV CLI_BIN=${CLI_BIN}
WORKDIR /workspace

# exec form with an env-expanded binary name so compose's command is appended
# verbatim, e.g. `docker compose run --rm opencode --help`.
ENTRYPOINT ["/bin/sh", "-c", "exec \"$CLI_BIN\" \"$@\"", "--"]
