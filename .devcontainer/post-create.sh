#!/usr/bin/env bash
# devcontainer / Codespaces の初期化のうち、repositories.txt のリポジトリの repos/ の下への取得と、
# 取得したリポジトリでの作業の準備。
# clone を updateContentCommand（prebuild に含まれる）ではなく postCreateCommand で行うのは、
# prebuild 中のトークンで他のリポジトリを clone できるかを確かめていないため。
# どの処理も、何度実行しても同じ結果になる。
set -euo pipefail

cd "$(dirname "$0")/.."

owner='aetos382'

# 途中のリポジトリで失敗しても、残りのリポジトリの準備は続ける。失敗はまとめて最後に報告する。
failures=()

# プロセス置換では sed の失敗が set -e にも pipefail にも拾われないので、
# いったん変数に受けて終了コードを確かめる。
if ! repository_list="$(sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' repositories.txt)"; then
  echo 'post-create: failed to read repositories.txt.' >&2
  exit 1
fi
mapfile -t repositories <<<"$repository_list"

# Config-based hooks の定義を、そのリポジトリの .gitconfig から取り込み、
# 定義した hook がすべて登録されたことを確かめる。取り込まないと hook が有効にならない。
# 各リポジトリの on-create.sh と同じ処理を、そのリポジトリの外から行う。
# 通常の clone なので、include.path の相対パスの基準は <repository>/.git/config で、
# '../.gitconfig' で届く。
enable_hooks() {
  local repository="$1"

  # git config get は該当する値がないと 1 を返す。それ以外の失敗（.git/config や、取り込み済みの
  # .gitconfig の構文エラーなど）は「未設定」と区別して止める。
  # grep へのパイプで確かめると、grep -q が先に終了して git config が SIGPIPE で落ち、
  # 「未設定」と誤判定されて重複追加されることがあるので、git config get の値フィルターを使う。
  local include_status=0
  git -C "$repository" config get --local --all --fixed-value --value='../.gitconfig' 'include.path' >/dev/null || include_status=$?
  case "$include_status" in
    0) ;;
    1) git -C "$repository" config set --append --local 'include.path' '../.gitconfig' ;;
    *)
      echo "post-create: failed to read include.path of '$repository' (exit code ${include_status}). See the git error above." >&2
      return 1
      ;;
  esac

  local hook_config
  if ! hook_config="$(git config list --file "$repository/.gitconfig")"; then
    echo "post-create: failed to read '$repository/.gitconfig'." >&2
    return 1
  fi

  # .gitconfig には hook のほかに merge ドライバーなどの定義もあるので、hook がなくても失敗にしない。
  local hook_events=()
  mapfile -t hook_events < <(sed -n 's/^hook\.\(.*\)\.event=\(.*\)$/\1 \2/p' <<<"$hook_config")

  local hook_event name event registered
  for hook_event in "${hook_events[@]}"; do
    name="${hook_event% *}"
    event="${hook_event##* }"
    if ! registered="$(git -C "$repository" hook list "$event")"; then
      echo "post-create: no hooks are registered for '$event' in '$repository'. Check that include.path in '$repository/.git/config' points to ../.gitconfig." >&2
      return 1
    fi
    if ! grep -qxF "$name" <<<"$registered"; then
      echo "post-create: hook '$name' is not registered for '$event' in '$repository'." >&2
      return 1
    fi
  done
}

# 取得済みのリポジトリで、まだ初期化していない submodule だけを取得する。
# 初期化済みの submodule は、記録されたコミットに戻すと作業中の変更を失いかねないので触らない。
init_submodules() {
  local repository="$1"

  if [ ! -f "$repository/.gitmodules" ]; then
    return 0
  fi

  local status
  if ! status="$(git -C "$repository" submodule status)"; then
    echo "post-create: failed to read the submodules of '$repository'." >&2
    return 1
  fi

  # 初期化していない submodule は、git submodule status で先頭が '-' になる。
  local uninitialized=()
  mapfile -t uninitialized < <(sed -n 's/^-[0-9a-f]* \([^ ]*\).*$/\1/p' <<<"$status")
  if [ "${#uninitialized[@]}" -eq 0 ]; then
    return 0
  fi

  if ! git -C "$repository" submodule update --init --recursive -- "${uninitialized[@]}"; then
    echo "post-create: failed to initialize the submodules of '$repository'." >&2
    return 1
  fi
}

# clone したリポジトリを、このリポジトリの変更として拾わないため。
if ! git check-ignore --quiet --no-index -- 'repos/'; then
  echo "post-create: 'repos/' is not ignored. Add '/repos/' to .gitignore." >&2
  exit 1
fi

# 以降、gh-actions-lock の導入までは repos/ の下で作業する。
mkdir -p repos
cd repos

for repository in "${repositories[@]}"; do
  if [ ! -e "$repository" ]; then
    # 取得済みのものは clone し直さない。作業中のブランチや変更を残すため。
    # 空のリポジトリ（msbuild-sdks など）は警告が出るが、clone 自体は成功する。
    # submodule も取得する。BlueBlaze は submodule（submodules/atproto）がないとビルドできない。
    if ! git clone --recurse-submodules "https://github.com/${owner}/${repository}.git" "$repository"; then
      echo "post-create: failed to clone '${owner}/${repository}'." >&2
      failures+=("$repository")
      continue
    fi
  elif ! git -C "$repository" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "post-create: '$repository' exists but is not a Git repository." >&2
    failures+=("$repository")
    continue
  elif ! init_submodules "$repository"; then
    failures+=("$repository")
    continue
  fi

  if [ -f "$repository/.gitconfig" ] && ! enable_hooks "$repository"; then
    failures+=("$repository")
    continue
  fi

  # pre-commit hook で npx を使うリポジトリ（BlueBlaze の lint-staged）は node_modules を必要とする。
  # npm ci は node_modules を消してから入れ直すので、既にあるときは実行しない。
  # 依存関係が変わったときは、そのディレクトリで npm ci を実行する。
  if [ -f "$repository/package-lock.json" ] && [ ! -d "$repository/node_modules" ]; then
    if ! npm ci --prefix "$repository"; then
      echo "post-create: npm ci failed in '$repository'." >&2
      failures+=("$repository")
      continue
    fi
  fi
done

# gh-actions-lock: actions などの pre-commit hook（verify-actions-lock）が使う。
# バージョンはこのリポジトリでは持たず、actions のものを使う。このリポジトリには Renovate を
# 導入しておらず、ここに書いても更新されないため。actions を clone した後でないと読めないので、
# updateContentCommand ではなくここで入れる。
if [ -f actions/.devcontainer/versions.sh ]; then
  # shellcheck source=/dev/null # actions は clone するまで存在しない。
  source actions/.devcontainer/versions.sh

  # github-cli feature の extensions オプションではバージョンを固定できないので、ここで入れる。
  # 別のバージョンが入っているときは、外してから入れ直す。導入済みの拡張機能に対して install は
  # --pin を見ないため。--force を付けると最新版に上げて固定も外し、付けないと何もしない。
  installed="$(gh extension list | awk -F'\t' '$2 == "github/gh-actions-lock" { print $3 }')"
  if [ "$installed" != "$GH_ACTIONS_LOCK_VERSION" ]; then
    if [ -n "$installed" ]; then
      gh extension remove 'actions-lock'
    fi
    gh extension install 'github/gh-actions-lock' --pin "$GH_ACTIONS_LOCK_VERSION"
  fi

  # pre-commit hook がこの拡張機能を使うので、動かないことにコミットの時点ではなく作成の時点で
  # 気付けるよう、起動できることも確かめる。
  if ! gh actions-lock --help >/dev/null 2>&1; then
    echo "post-create: gh actions-lock does not run after installing gh-actions-lock ${GH_ACTIONS_LOCK_VERSION}." >&2
    failures+=('gh-actions-lock')
  fi
else
  echo 'post-create: repos/actions/.devcontainer/versions.sh is missing; gh-actions-lock is not installed.' >&2
  failures+=('gh-actions-lock')
fi

cd ..

# .claude/settings.json に書かれている marketplace / plugin をプロジェクト スコープで
# インストールする。ローカル（Windows を含む）でも同じ処理を使うので、本体は PowerShell で書いてある。
if ! pwsh -NoProfile -File .claude/install-plugins.ps1; then
  echo 'post-create: .claude/install-plugins.ps1 failed.' >&2
  failures+=('install-plugins.ps1')
fi

if [ "${#failures[@]}" -gt 0 ]; then
  echo "post-create: failed: ${failures[*]}" >&2
  exit 1
fi
