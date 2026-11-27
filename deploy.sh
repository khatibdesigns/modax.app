#!/bin/bash
# Deploy modax.app to Cloudflare Pages (project modax-app).
# Publishes a clean copy in dist/ — never the repo root, which holds .git, .claude-flow,
# .wrangler, README.md and other files that must not be public. functions/ stays at the
# project root, where wrangler picks it up from the working directory.
set -euo pipefail
cd "$(dirname "$0")"
# The KHD brain also ships this site (from GitHub main, on kwnas). A copy that is behind
# origin/main would silently undo its changes on production, so deploy only an up-to-date copy.
git fetch -q origin main
if [ "$(git rev-list --count HEAD..origin/main)" != 0 ]; then
  echo "deploy.sh: this copy is behind origin/main (the brain may have shipped). Run: git pull --rebase" >&2
  exit 1
fi
rm -rf dist
rsync -a --exclude '.*' --exclude dist/ --exclude functions/ --exclude node_modules/ \
  --exclude README.md --exclude deploy.sh ./ dist/
NODE_OPTIONS="${NODE_OPTIONS:---network-family-autoselection-attempt-timeout=3000}" \
  npx wrangler pages deploy dist --project-name=modax-app --branch=main
