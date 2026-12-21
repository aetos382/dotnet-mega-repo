#!/usr/bin/env bash
# 開発ツールの導入。
# - devcontainer CLI: devcontainer-lock.json の作成（`devcontainer upgrade`）と、
#   devcontainer-features での `devcontainer features test` に使う。
# postCreateCommand ではなく updateContentCommand で入れるのは、Codespaces の
# prebuild にこの結果を含めるため。
# gh-actions-lock はバージョンを actions から読むので、clone の後の post-create.sh で入れる。
set -euo pipefail

npm install -g '@devcontainers/cli'
devcontainer --version
