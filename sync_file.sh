#!/usr/bin/env bash
set -euo pipefail

SRC_REPO="https://github.com/htchboy-beep/private-code-review.git"
DST_REPO="https://github.com/htchboy-beep/code-review.git"
BRANCH="main"

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

git clone --depth 1 --branch "$BRANCH" "$SRC_REPO" "$WORKDIR/src"
git clone --depth 1 --branch "$BRANCH" "$DST_REPO" "$WORKDIR/dst"

# Első (és egyetlen) .txt fájl a gyökérből
SRC_FILE="$(ls -1 "$WORKDIR/src"/*.txt | head -n 1)"
FILE_NAME="$(basename "$SRC_FILE")"

cp "$SRC_FILE" "$WORKDIR/dst/$FILE_NAME"

cd "$WORKDIR/dst"
git config user.name "htchboy-beep"
git config user.email "htchboy-beep@users.noreply.github.com"

if git diff --quiet -- "$FILE_NAME" && [[ -z "$(git ls-files --others --exclude-standard -- "$FILE_NAME")" ]]; then
  echo "Nincs valtozas, nem kell commit."
  exit 0
fi

git add "$FILE_NAME"
git commit -m "Sync ${FILE_NAME} from private-code-review"
git push origin "$BRANCH"

echo "Kesz: htchboy-beep/code-review:${FILE_NAME}"
