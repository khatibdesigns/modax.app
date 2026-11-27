#!/bin/bash
# Deploy modax.app to Cloudflare Pages (project modax-app).
# Publishes a clean copy in dist/ — never the repo root, which holds .git, .claude-flow,
# .wrangler, README.md and other files that must not be public. functions/ stays at the
# project root, where wrangler picks it up from the working directory.
set -euo pipefail
cd "$(dirname "$0")"
# The KHD brain also ships this site (from GitHub main, on kwnas). Production must always equal
# GitHub main: a copy that is behind would undo the brain's changes, and one that is dirty or
# ahead would put live what the brain's next ship silently reverts. Commit, push, then deploy.
git fetch -q origin main
if [ -n "$(git status --porcelain)" ] || [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ]; then
  echo "deploy.sh: deploy only what is on GitHub main. Commit, git pull --rebase, git push, then run me again." >&2
  exit 1
fi
rm -rf dist
rsync -a --exclude '.*' --exclude dist/ --exclude functions/ --exclude node_modules/ \
  --exclude README.md --exclude deploy.sh ./ dist/
NODE_OPTIONS="${NODE_OPTIONS:---network-family-autoselection-attempt-timeout=3000}" \
  npx wrangler pages deploy dist --project-name=modax-app --branch=main
