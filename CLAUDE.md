# dotnet-mega-repo

aetos382 の C# 関係のリポジトリを、1 つの Codespace でまとめて作業できるようにする集約リポジトリです。aetos382/mega-repo（非 C# のハーネス群を束ねたもの）の C# 版です。リポジトリを束ねるだけで、このリポジトリ自体には成果物も CI も Renovate も置きません。

## 言語

私に対しては日本語で応答してください。

## 目的

複数の C# リポジトリで共有できるベスト プラクティス（csproj の共通設定、アナライザー設定など）を、ハーネス系のリポジトリで一元管理する。

- 命名規則: kebab-case（小文字始まり）はハーネス系、PascalCase（大文字始まり）はハーネスを使う側のプロダクション コード。
- 進め方: 大文字のリポジトリから再利用できる要素を抽出してハーネスに移し、大文字のリポジトリに導入して生きたサンプルにする。
- 共有する csproj の設定などは、`msbuild-sdks` に MSBuild SDK として置く。手本は [microsoft/MSBuildSdks](https://github.com/microsoft/MSBuildSdks)。
- `dotnet-harness-test` は、ハーネスを利用する側の暫定サンプル。大文字のリポジトリが生きたサンプルになったら廃止する。

## 道具のリポジトリの扱い

`dotfiles`、`devcontainer-features`、`agent-plugins`、`renovate-presets`、`actions` は道具である。本題に必要な改善はするが、道具の改善だけを続けることはしない。

- 道具の改善を自分から提案するのは、本題に要るときだけにする。作業の途中で気づいたことは、作業の報告の中で 1 行で触れるだけにする。

## 利用側のリポジトリの扱い

このリポジトリは、利用側のリポジトリ（BlueBlaze、EventSourceToolkit、LearnAsync、Logora、PSAsync2、RoslynTesting、dotnet-harness-test）を仕上げる場所ではない。それらから共通部分を抽出するための場所である。

- 利用側のリポジトリへの変更は、共通部分の抽出と、抽出したものの導入に要るものだけにする。この Codespace でビルドできるようにするための変更（global.json の更新など）は、抽出の準備として含める。
- 利用側のリポジトリの中身（未実装の機能、失敗するテスト、文書の誤りなど）に作業の途中で気づいたときは、直さず、作業の報告の中で 1 行で触れるだけにする。

## このリポジトリへのコミット

このリポジトリには branch protection をかけていない。このリポジトリ自体の変更は、トピック ブランチを作らずに `main` へ直接コミットしてよい。`repos/` の下のリポジトリの変更は別で、下の「`repos/` の下での作業」に従う。

決まったことや、次の作業に引き継ぐことは、このリポジトリに書いて push する。Codespace を作り直すと、ローカルの変更も `~/.claude` の下の Claude Code のメモリも消えるため。

- 構成を決めたときの判断とその根拠は [docs/decisions.md](docs/decisions.md) にある。決定済みの事柄は蒸し返さない。
- 次の作業は [docs/tasks.md](docs/tasks.md) にある。作業を始める前に読み、片付いたら更新する。

## リポジトリ

`repositories.txt` のリポジトリを、`.devcontainer/post-create.sh` が `repos/` の下に clone する。`repos/` は gitignore してある。取得済みのものは clone し直さず、各リポジトリは自分の `main` で作業する。コミットの固定はしない。

| ディレクトリ | 内容 | 権限 |
| --- | --- | --- |
| `repos/msbuild-sdks` | 共有する MSBuild SDK の置き場。中身はまだない。 | ハーネス |
| `repos/roslyn-skills` | Roslyn アナライザー開発用の Claude Code プラグインと補助ツール。 | ハーネス |
| `repos/actions` | 共通の GitHub Actions の action。 | ハーネス |
| `repos/agent-plugins` | Claude Code プラグインの marketplace（`aetos382`）。 | ハーネス |
| `repos/devcontainer-features` | Dev Container Features。このリポジトリの `devcontainer.json` もここの feature を使う。 | ハーネス |
| `repos/dotfiles` | dotfiles。private。 | ハーネス（書き込みは下の制約あり） |
| `repos/renovate-presets` | Renovate の共有 preset。 | ハーネス |
| `repos/dotnet-harness-test` | ハーネスを利用する側の暫定サンプル（旧 common-harness-test）。 | 利用側 |
| `repos/BlueBlaze` | 利用側。 | 利用側 |
| `repos/EventSourceToolkit` | 利用側。 | 利用側 |
| `repos/LearnAsync` | `Task` を模倣して C# の非同期メソッドを理解するための Toy-code。 | 利用側 |
| `repos/Logora` | 利用側。実装のルールは `AGENTS.md` にある。 | 利用側 |
| `repos/PSAsync2` | 利用側。 | 利用側 |
| `repos/RoslynTesting` | 利用側。 | 利用側 |

Codespaces のトークンの権限は `.devcontainer/devcontainer.json` の `customizations.codespaces.repositories` に書いてある。ハーネスは contents、workflows、issues、pull_requests、actions が write。利用側は contents、workflows、pull_requests が write（global.json を上げるときに、SDK のバージョンを直接書いたワークフローも直すため）。

リポジトリを足すときは、`repositories.txt` と `customizations.codespaces.repositories` の両方に足す。権限の変更は、Codespace を作り直さないと効かない。

## `repos/` の下での作業

- 各リポジトリは独立したリポジトリである。git の操作は `git -C repos/<名前>` か、そのディレクトリに移動して行う。コミット、ブランチ、プル リクエストは、そのリポジトリのものとして作る。
- そのリポジトリの `CLAUDE.md`、`.claude/rules/*.md`、`.claude/skills/` は、そのリポジトリのファイルを Read・Edit・Write したときに自動で読み込まれる。rules の `paths` は、そのリポジトリのルートからの相対パスとして照合される。Bash での書き込み（`sed -i`、ヒアドキュメントなど）では読み込まれず、Write で新しいファイルを作るときは書いた後に読み込まれる。作業を始める前に、そのリポジトリのファイルを 1 つ Read で読み、ファイルの変更には Edit と Write を使う。
- そのリポジトリの `.claude/settings.json` は自動では読み込まれない。権限、プラグイン、MCP サーバー、フックのうち、ここから作業するのに要るものは、このリポジトリの `.claude/settings.json` と `.mcp.json` に写してある。そのリポジトリ側を変えたら、こちらにも反映する。roslyn-skills の `validate-plugin.sh` と、BlueBlaze の `.cs` の変更でビルドするフックは、`$CLAUDE_PROJECT_DIR` やカレント ディレクトリを基準にしているので写していない。
- そのリポジトリの `.claude/agents/*.md` も自動では読み込まれない。スキルがそのエージェントを指定しているときは、定義ファイルを読んで、その内容をプロンプトにして汎用のサブエージェントを起動する。
- 多くのリポジトリが `main` への直接コミットを pre-commit hook で止めている。どのリポジトリでも、トピック ブランチを作ってからコミットする。hook の定義（各リポジトリの `.gitconfig`）は、post-create.sh が `include.path` で取り込んである。
- 複数のリポジトリにまたがる変更は、リポジトリごとに別のブランチとプル リクエストにする。依存される側（SDK、preset、feature、プラグイン）を先に発行しないと、依存する側では使えない。
- `repos/BlueBlaze` の pre-commit hook は `npx lint-staged` なので、`node_modules` が要る。post-create.sh が、なければ `npm ci` で入れる。依存関係が変わったら、そのディレクトリで `npm ci` を実行する。
- 各リポジトリは自分の直下に `.editorconfig`（`root = true`）、Directory.Build.props などを持ち、親を参照しない。このリポジトリの直下には、MSBuild と NuGet の設定ファイル（Directory.Build.*、Directory.Packages.props、NuGet.config、Directory.Build.rsp、global.json）を置かない。

## .NET SDK

devcontainer には .NET SDK 11.0 だけを入れる。global.json で 10.x や 11.0 の preview に固定しているリポジトリは、11.0 に上げるまでビルドできない。上げるときは、`"version": "11.0.100"` と `"rollForward": "latestFeature"` に揃え、そのリポジトリでビルドとテストを通してから、ブランチとプル リクエストで入れる。

## `dotfiles` への書き込み

`aetos382/dotfiles` は Codespaces の個人用 dotfiles にも指定しているため、Codespace からは push も API での書き込み（`gh pr merge` など）もできない（[community discussion #209613](https://github.com/orgs/community/discussions/209613)）。設定の誤りではないので、`devcontainer.json` や credential helper を調べ直さない。`gh auth login` で credential helper を差し替える方法も、GitHub MCP サーバーなど別の経路で書き込む方法も使わない。`dotfiles` の変更が要るときは、トピック ブランチにコミットしたうえで、私に手動で頼む。
