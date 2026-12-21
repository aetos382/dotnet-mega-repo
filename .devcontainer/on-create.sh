#!/usr/bin/env bash
# devcontainer / Codespaces の初期化のうち、ネットワークに依存しないもの。
set -euo pipefail

cd "$(dirname "$0")/.."

# clone するリポジトリの多くは Config-based hooks で pre-commit hook を定義している。
# Git 2.54 未満では hook.<name>.* が黙って無視され、hook が動かないままコミットできてしまう。
# hook の有効化は clone の後（post-create.sh）で行うが、そこで原因を取り違えないよう、
# バージョンは最初に確かめる。
git_version="$(git version)"
IFS=. read -r git_major git_minor _ <<<"${git_version#git version }"
if (( git_major < 2 || (git_major == 2 && git_minor < 54) )); then
  echo "on-create: Config-based hooks require Git 2.54 or later (${git_version})." >&2
  exit 1
fi
