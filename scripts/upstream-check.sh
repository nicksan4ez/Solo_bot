#!/usr/bin/env bash
set -euo pipefail

UPSTREAM_REMOTE="${UPSTREAM_REMOTE:-upstream}"
UPSTREAM_BRANCH="${UPSTREAM_BRANCH:-main}"
LOCAL_BRANCH="${LOCAL_BRANCH:-dev}"

git fetch "$UPSTREAM_REMOTE" "$UPSTREAM_BRANCH"

local_ref="refs/heads/${LOCAL_BRANCH}"
upstream_ref="refs/remotes/${UPSTREAM_REMOTE}/${UPSTREAM_BRANCH}"

if ! git show-ref --verify --quiet "$local_ref"; then
  echo "Local branch not found: ${LOCAL_BRANCH}" >&2
  exit 2
fi

behind_count="$(git rev-list --count "${local_ref}..${upstream_ref}")"
ahead_count="$(git rev-list --count "${upstream_ref}..${local_ref}")"

echo "local=${LOCAL_BRANCH}"
echo "upstream=${UPSTREAM_REMOTE}/${UPSTREAM_BRANCH}"
echo "behind=${behind_count}"
echo "ahead=${ahead_count}"

if [ "$behind_count" -gt 0 ]; then
  echo
  echo "New upstream commits:"
  git log --oneline --decorate --max-count=20 "${local_ref}..${upstream_ref}"
fi
