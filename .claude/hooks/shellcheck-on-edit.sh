#!/usr/bin/env bash
# Claude Code の PostToolUse フック（Edit / Write）。編集されたファイルがシェル スクリプトなら
# ShellCheck を実行し、指摘があれば exit 2 で Claude に差し戻す。
#
# 対象は、clone した各リポジトリの CI が検査しているものに合わせる。
# - *.sh: どのリポジトリの CI も git ls-files '*.sh' で集めている。
# - .bash*: dotfiles の CI だけが対象にしている、拡張子を持てない dotfiles。
set -euo pipefail

# jq はローカルの Windows にない可能性があるので node で読む。
file="$(node -e '
  let s = "";
  process.stdin.on("data", (c) => (s += c)).on("end", () => {
    process.stdout.write(JSON.parse(s).tool_input?.file_path ?? "");
  });
')"

case "$(basename "$file")" in
  *.sh | .bash*) ;;
  *) exit 0 ;;
esac

# プロジェクトの外（スクラッチパッドなど）のファイルは検査しない。
case "$file" in
  "${CLAUDE_PROJECT_DIR:-$PWD}"/*) ;;
  *) exit 0 ;;
esac

if [ ! -f "$file" ]; then
  exit 0
fi

if ! command -v shellcheck >/dev/null 2>&1; then
  # 黙って何もしないと検査済みと区別が付かないので、ユーザーに知らせる。
  echo '{"systemMessage": "ShellCheck が見つからないため、編集したシェル スクリプトを検査していません。"}'
  exit 0
fi

# CI と同じく、そのファイルが属するリポジトリ（clone したリポジトリ）のルートで実行する。
# SCRIPTDIR を使わない source ディレクティブのパスは、実行したディレクトリから解決されるため。
# .shellcheckrc は ShellCheck がスクリプトの場所からさかのぼって探すので、ここでは指定しない。
dir="$(dirname "$file")"
root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$dir")"
cd "$root"

if output="$(shellcheck --color=never -- "${file#"$root"/}" 2>&1)"; then
  exit 0
fi

{
  echo "ShellCheck reported issues in ${file}. Fix them, or suppress one at its call site with a reason."
  printf '%s\n' "$output"
} >&2
exit 2
