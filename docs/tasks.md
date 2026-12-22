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

## 2. global.json を 11.0 に上げる

情報収集の準備として、この Codespace で各リポジトリをビルドし、プロパティを評価できるようにする。global.json を持つ 7 リポジトリのうち、Logora 以外の 6 つは 2026-12-22 に `"version": "11.0.100"`、`"rollForward": "latestFeature"` に揃え、テスト プロジェクトを net11.0 にした（[decisions.md](decisions.md) の「テスト プロジェクトは net11.0 にし、配布するライブラリは net10.0 のサポートを残す」）。

残っているのは次のものである。

- **Logora**：プル リクエスト #19 で、global.json を 11.0.100 に、Logora 自身の devcontainer の SDK を 11.0.101 に上げた（2026-12-22）。マージされたら、この項目を消す。テスト プロジェクトはまだない。ビルドとテストは `bash eng/*.sh` を通す（テスト プロジェクトがないと `dotnet test` が落ちるため、直接呼ばない）。
- **BlueBlaze の Renovate のプル リクエスト #400**（「Update .NET SDK version」）：SDK 11 に上げたあと、Renovate が、global.json を 11.0.100 から 11.0.101 に、BlueBlaze 自身の devcontainer の dotnet feature を 10.0.302 から 10.0.405 に上げる内容に作り直した。BlueBlaze 自身の devcontainer は SDK 10 のままで、global.json（11.0）を満たせない。BlueBlaze の devcontainer は、このワークスペースの情報収集には使わないので、#400 は放置する（2026-12-22 にユーザーが決定）。対応は要らない。

### ビルドとテストの手順で気をつけること

- BlueBlaze のビルドには、submodule（`submodules/atproto`）と LexiconGenerator の CLI が要る。submodule は `.devcontainer/post-create.sh` が取得する。CLI は、CI と同じく `dotnet publish Generators/LexiconGenerator/Cli/LexiconGenerator.Cli.csproj -o <ディレクトリ>` で作り、`-p:BlueBlazeGeneratorCliExe=<ディレクトリ>/BlueBlaze.LexiconGenerator.Cli` で渡す。テストは、.NET Framework のテスト プロジェクトを含むので、`--framework net11.0` で流す。
- SDK 11 の `dotnet test` は、`--results-directory` を指定しないと、`UseArtifactsOutput` のリポジトリでは `artifacts/test/` の下に結果を出力する。`--results-directory` は `dotnet test` 自身のオプションとして渡す。`--` のあとにも書くと、テストの実行ファイルに 2 回渡って、終了コード 5 で終わる。
- EventSourceToolkit の `Test1.TestMethod1`（GeneratedEventListener.Tests）は、`EventListenerEmitter` が未実装で失敗するので、`[Ignore]` で一時的に無効にしてある。

## 3. 情報収集（CLAUDE.md の「目的」の 1）

大文字のリポジトリの Directory.Build.props、.editorconfig、.globalconfig、Directory.Packages.props などを見比べ、共通化や再利用ができそうなものを見定める。見定めたものは、小文字のリポジトリ（csproj の設定などは msbuild-sdks の MSBuild SDK）に実装する。

各リポジトリの CLAUDE.md の記述も、絶対視せずに見比べる。複数のリポジトリで共有できる記述は、次のように分けて置く案がある（2026-12-22 時点の案で、未決定）。

- ユーザー個人の作業の好み：dotfiles のユーザー スコープ。
- C# のビルドの約束事：msbuild-sdks の文書を正本にし、agent-plugins のプラグインで配る。Copilot にも効かせたいもの（Logora の AGENTS.md など）は、写す方式にする。
- そのリポジトリ固有のこと：各リポジトリの CLAUDE.md。

情報収集が終わったら、大文字のリポジトリを `repositories.txt` と `customizations.codespaces.repositories` から外す。
