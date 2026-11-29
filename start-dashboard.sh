#!/usr/bin/env bash
set -eu

cd "${RENKU_WORKING_DIR:-/home/renku/work}/ogb-hiraku"
git fetch origin refs/heads/renku:refs/remotes/origin/renku
if git show-ref --verify --quiet refs/heads/renku; then
    git switch renku
else
    git switch --no-track -c renku refs/remotes/origin/renku
fi

exec hiraku dashboard serve \
    --host 0.0.0.0 \
    --port "${RENKU_SESSION_PORT:?Renku session port is required}" \
    --no-browser \
    --base-url "${RENKU_BASE_URL_PATH:?Renku session URL prefix is required}"
