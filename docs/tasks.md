# 次の作業

片付いた作業は、この文書から消す。決まったことで長く残すものは、[decisions.md](decisions.md) か CLAUDE.md に移す。

## 1. Codespace を作り直しての確認

2026-12-22 に、作り直した Codespace で次のことを確かめた。

- `dotnet --list-sdks` が 11.0.101 だけを返す。
- 全リポジトリが `repos/` の下に clone されている。
- hook を定義しているリポジトリで、`include.path` が設定され、hook が登録されている。
- gh-actions-lock v0.5.1 が入っている。
- `.claude/settings.json` のプラグインが project スコープで入っている（`install-plugins.ps1` の動作）。
- 配下のリポジトリのファイルを Read すると、そのリポジトリの CLAUDE.md が読み込まれる。

まだ確かめていないのは、ソース管理ビューに全リポジトリが並ぶことだけである。これは、ユーザーが目で確かめる。

## 2. 情報収集（CLAUDE.md の「目的」の 1）

大文字のリポジトリの Directory.Build.props、.editorconfig、.globalconfig、Directory.Packages.props などを見比べ、共通化や再利用ができそうなものを見定める。見定めたものは、小文字のリポジトリ（csproj の設定などは msbuild-sdks の MSBuild SDK）に実装する。

各リポジトリの CLAUDE.md の記述も、絶対視せずに見比べる。複数のリポジトリで共有できる記述は、次のように分けて置く案がある（2026-12-22 時点の案で、未決定）。

- ユーザー個人の作業の好み：dotfiles のユーザー スコープ。
- C# のビルドの約束事：msbuild-sdks の文書を正本にし、agent-plugins のプラグインで配る。Copilot にも効かせたいもの（Logora の AGENTS.md など）は、写す方式にする。
- そのリポジトリ固有のこと：各リポジトリの CLAUDE.md。

2026-12-22 に、MSBuild と NuGet の設定ファイル、.editorconfig、.globalconfig、.gitattributes、.gitignore、CI、エージェント向けの文書を見比べた。結果と共通化の候補は [survey.md](survey.md) にある。次は、候補のうちどれを、どの形で（msbuild-sdks の SDK、テンプレート、actions、agent-plugins）実装するかを決める。

情報収集が終わったら、大文字のリポジトリを `repositories.txt` と `customizations.codespaces.repositories` から外す。

### 準備で済ませたこと

global.json を持つ 7 リポジトリ（大文字の 6 つと roslyn-skills）は、2026-12-22 に `"version": "11.0.100"`、`"rollForward": "latestFeature"` に揃え、テスト プロジェクトを net11.0 にした（[decisions.md](decisions.md) の「テスト プロジェクトは net11.0 にし、配布するライブラリは net10.0 のサポートを残す」）。この Codespace で、どのリポジトリもビルドとプロパティの評価ができる。

BlueBlaze の Renovate のプル リクエスト #400（「Update .NET SDK version」）は放置する（2026-12-22 にユーザーが決定）。対応は要らない。BlueBlaze 自身の devcontainer は SDK 10 のままだが、このワークスペースの情報収集には使わない。

### ビルドとテストの手順で気をつけること

- BlueBlaze のビルドには、submodule（`submodules/atproto`）と LexiconGenerator の CLI が要る。submodule は `.devcontainer/post-create.sh` が取得する。CLI は、CI と同じく `dotnet publish Generators/LexiconGenerator/Cli/LexiconGenerator.Cli.csproj -o <ディレクトリ>` で作り、`-p:BlueBlazeGeneratorCliExe=<ディレクトリ>/BlueBlaze.LexiconGenerator.Cli` で渡す。テストは、.NET Framework のテスト プロジェクトを含むので、`--framework net11.0` で流す。
- Logora には、まだプロジェクトがない。ビルドとテストは `bash eng/*.sh` を通す（テスト プロジェクトがないと `dotnet test` が落ちるため、直接呼ばない）。
- SDK 11 の `dotnet test` は、`--results-directory` を指定しないと、`UseArtifactsOutput` のリポジトリでは `artifacts/test/` の下に結果を出力する。`--results-directory` は `dotnet test` 自身のオプションとして渡す。`--` のあとにも書くと、テストの実行ファイルに 2 回渡って、終了コード 5 で終わる。
- EventSourceToolkit の `Test1.TestMethod1`（GeneratedEventListener.Tests）は、`EventListenerEmitter` が未実装で失敗するので、`[Ignore]` で一時的に無効にしてある。
