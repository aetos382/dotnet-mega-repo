# 次の作業

片付いた作業は、この文書から消す。決まったことで長く残すものは、[decisions.md](decisions.md) か CLAUDE.md に移す。

## 1. 情報収集（CLAUDE.md の「目的」の 1）

大文字のリポジトリの Directory.Build.props、.editorconfig、.globalconfig、Directory.Packages.props などを見比べ、共通化や再利用ができそうなものを見定める。見定めたものは、小文字のリポジトリ（csproj の設定などは msbuild-sdks の MSBuild SDK）に実装する。

各リポジトリの CLAUDE.md の記述も、絶対視せずに見比べる。複数のリポジトリで共有できる記述は、次のように分けて置く案がある（2026-12-22 時点の案で、未決定）。

- ユーザー個人の作業の好み：dotfiles のユーザー スコープ。
- C# のビルドの約束事：msbuild-sdks の文書を正本にし、agent-plugins のプラグインで配る。Copilot にも効かせたいもの（Logora の AGENTS.md など）は、写す方式にする。
- そのリポジトリ固有のこと：各リポジトリの CLAUDE.md。

2026-12-22 に、MSBuild と NuGet の設定ファイル、.editorconfig、.globalconfig、.gitattributes、.gitignore、CI、エージェント向けの文書を見比べた。結果と共通化の候補は [survey.md](survey.md) にある。

パッケージで配れないファイルの配り方は決めた（[decisions.md](decisions.md) の「パッケージで配れないファイルは、.NET 固有のプラグインの skill で配り、テンプレートは使わない」と「aetos382/agent-plugins#19 は再開せず、.NET 固有のプラグインを別に作る」）。まだ決めていないのは、次のことである。

- MSBuild の設定（props、targets、.globalconfig、パッケージのバージョン）を msbuild-sdks の SDK で配り、Renovate で追従させるか。Claude は、SDK と skill の併用を勧めた。aetos382/agent-plugins#19 を閉じたときのコメントには、.NET の方針の案がある。SDK に入れる globalconfig の `global_level` を、リポジトリの `.globalconfig`（100）より小さくすること、一部のリポジトリだけで使う設定は SDK の中で MSBuild のプロパティで切り替えること、などである。
- SDK と skill のバージョンを独立にするか。Claude は、独立にすることを勧めた。その場合は、2 つの間の取り決めを公開 API として扱う。取り決めとは、SDK が読むプロパティの名前、SDK が前提にするファイルの場所、.globalconfig の命名スタイルの名前である。skill は、前提にする SDK のバージョンの範囲を持つ。
- skill の正本をどこに置くか。Claude は、msbuild-sdks に置いて agent-plugins の marketplace から参照する案を勧めた。取り決めの変更を 1 つのプル リクエストに収められるためである。
- CI を actions の共通の action にするか。

情報収集が終わったら、大文字のリポジトリを `repositories.txt` と `customizations.codespaces.repositories` から外す。

### 準備で済ませたこと

global.json を持つ 7 リポジトリ（大文字の 6 つと roslyn-skills）は、2026-12-22 に `"version": "11.0.100"`、`"rollForward": "latestFeature"` に揃え、テスト プロジェクトを net11.0 にした（[decisions.md](decisions.md) の「テスト プロジェクトは net11.0 にし、配布するライブラリは net10.0 のサポートを残す」）。この Codespace で、どのリポジトリもビルドとプロパティの評価ができる。

BlueBlaze の Renovate のプル リクエスト #400（「Update .NET SDK version」）は放置する（2026-12-22 にユーザーが決定）。対応は要らない。BlueBlaze 自身の devcontainer は SDK 10 のままだが、このワークスペースの情報収集には使わない。

### ビルドとテストの手順で気をつけること

- BlueBlaze のビルドには、submodule（`submodules/atproto`）と LexiconGenerator の CLI が要る。submodule は `.devcontainer/post-create.sh` が取得する。CLI は、CI と同じく `dotnet publish Generators/LexiconGenerator/Cli/LexiconGenerator.Cli.csproj -o <ディレクトリ>` で作り、`-p:BlueBlazeGeneratorCliExe=<ディレクトリ>/BlueBlaze.LexiconGenerator.Cli` で渡す。テストは、.NET Framework のテスト プロジェクトを含むので、`--framework net11.0` で流す。
- Logora には、まだプロジェクトがない。ビルドとテストは `bash eng/*.sh` を通す（テスト プロジェクトがないと `dotnet test` が落ちるため、直接呼ばない）。
- SDK 11 の `dotnet test` は、`--results-directory` を指定しないと、`UseArtifactsOutput` のリポジトリでは `artifacts/test/` の下に結果を出力する。`--results-directory` は `dotnet test` 自身のオプションとして渡す。`--` のあとにも書くと、テストの実行ファイルに 2 回渡って、終了コード 5 で終わる。
- EventSourceToolkit の `Test1.TestMethod1`（GeneratedEventListener.Tests）は、`EventListenerEmitter` が未実装で失敗するので、`[Ignore]` で一時的に無効にしてある。
