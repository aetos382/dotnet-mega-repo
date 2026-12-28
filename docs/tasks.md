# 次の作業

片付いた作業は、この文書から消す。決まったことで長く残すものは、[decisions.md](decisions.md) か CLAUDE.md に移す。

## 1. 情報収集（CLAUDE.md の「目的」の 1）

大文字のリポジトリの Directory.Build.props、.editorconfig、.globalconfig、Directory.Packages.props などを見比べ、共通化や再利用ができそうなものを見定める。見定めたものは、小文字のリポジトリ（csproj の設定などは msbuild-sdks の MSBuild SDK）に実装する。

各リポジトリの CLAUDE.md の記述も、絶対視せずに見比べる。複数のリポジトリで共有できる記述は、次のように分けて置く（2026-12-22 時点）。C# のビルドの約束事のうち、リポジトリを跨いで共通のものを dotfiles に入れてよいことは、ユーザーが決めた。将来、ほかのエージェントにも対応させるためである。細かい分け方は、実装の中で決める。

- ユーザー個人の作業の好みと、SDK のバージョンに関わらない C# の約束事：dotfiles のユーザー スコープ。C# の約束事は、C# 以外のリポジトリでコンテキストを使わないよう、`paths` 付きの rules にする案がある。ただし、`paths` 付きの rules は、新しいファイルを Write で作るときは書いた後に読み込まれる。そのため、ファイルを作るときに効いていてほしい約束事（プロジェクトやパッケージ参照の追加は `dotnet` コマンドで行う、など）は、`paths` を付けずに `CLAUDE.common.md` に書くか、.NET 固有のプラグインのフックに持たせる案がある。どちらにするかは、ユーザー スコープの `rules/hooks.md` に沿って決める。BlueBlaze の `.claude/rules/dotnet.md`（プロジェクトやパッケージ参照の操作は `dotnet` コマンドで行う）や、Logora の AGENTS.md の一部（警告を放置しない、抑制には理由を書く）が当たる。すでに dotfiles の `CLAUDE.common.md` には、「dotnet test」と「MSTest」の節がある。
- SDK との取り決め（`CustomAfterMicrosoftCommonTargets` は追記する、など）：SDK の文書に書き、.NET 固有のプラグインから参照する。SDK のバージョンごとに変わりうるのに、ユーザー スコープにはバージョンがないためである。
- GitHub 上で動くエージェント（Copilot のクラウドのエージェントやコード レビュー）にも効かせたいもの：リポジトリに置く。それらは dotfiles を読まないためである。Logora の `.github/copilot-instructions.md` などが当たる。
- そのリポジトリ固有のこと：各リポジトリの CLAUDE.md。

2026-12-22 に、MSBuild と NuGet の設定ファイル、.editorconfig、.globalconfig、.gitattributes、.gitignore、CI、エージェント向けの文書を見比べた。結果と共通化の候補は [survey.md](survey.md) にある。

配り方は決めた。MSBuild の設定は msbuild-sdks の SDK で、パッケージで配れないファイルは .NET 固有のプラグインの skill で配る（[decisions.md](decisions.md) の「MSBuild の設定は、msbuild-sdks の MSBuild SDK で配る」「パッケージで配れないファイルは、.NET 固有のプラグインの skill で配り、テンプレートは使わない」「aetos382/agent-plugins#19 は再開せず、.NET 固有のプラグインを別に作る」）。CI は、aetos382/actions の composite action で共通にする（「.NET の CI は、aetos382/actions の composite action で共通にする」）。

ハーネスの導入が終わったら、大文字のリポジトリを `repositories.txt` と `customizations.codespaces.repositories` から外す。

### 準備で済ませたこと

global.json を持つ 7 リポジトリ（大文字の 6 つと roslyn-skills）は、2026-12-22 に `"version": "11.0.100"`、`"rollForward": "latestFeature"` に揃え、テスト プロジェクトを net11.0 にした（[decisions.md](decisions.md) の「テスト プロジェクトは net11.0 にし、配布するライブラリは net10.0 のサポートを残す」）。この Codespace で、どのリポジトリもビルドとプロパティの評価ができる。

BlueBlaze の Renovate のプル リクエスト #400（「Update .NET SDK version」）は放置する（2026-12-22 にユーザーが決定）。対応は要らない。BlueBlaze 自身の devcontainer は SDK 10 のままだが、このワークスペースの情報収集には使わない。

BlueBlaze のほかのプル リクエストを調べた結果は、次のとおりである（2026-12-28）。

- aetos382/BlueBlaze#567、aetos382/BlueBlaze#566、aetos382/BlueBlaze#561 は、そのままマージできる。#567 は `build-failure-analysis.lock.yml` を書き換えていない。
- aetos382/BlueBlaze#383（ロックファイルの更新）は、`Microsoft.DotNet.ILCompiler` のバージョンの食い違いで失敗する。Renovate は `global.json` の 11.0.100 で 10.0.15 を書き、CI は 11.0.101 で 10.0.16 を求める。`global.json` を 11.0.101 に上げれば通る見込みである。#400 がその変更を含む。
- aetos382/BlueBlaze#371（atproto の submodule）は、マージしない。atproto が `app.bsky` と `chat.bsky` の lexicon を bluesky-social/bsky に移したので、上げると `Client.Bluesky` の生成元が無くなる。
- aetos382/BlueBlaze#548（Roslyn 5.13.0）は、Roslyn 5.13 以上を含む .NET SDK に上げるまでマージしない。
- aetos382/BlueBlaze#297（TypeScript 7）は、typescript-eslint が TypeScript 6.1 以上に対応するまでマージしない。aetos382/BlueBlaze#507（`@types/node` 26）は、Node.js を 26 に上げるときにマージする。
- Dependabot の aetos382/BlueBlaze#530 と aetos382/BlueBlaze#483 は、`main` がすでに同じか新しいバージョンなので要らない。aetos382/BlueBlaze#533 は、ロックファイルが作り直されていないので通らない。

### ビルドとテストの手順で気をつけること

- BlueBlaze のビルドには、submodule（`submodules/atproto`）と LexiconGenerator の CLI が要る。submodule は `.devcontainer/post-create.sh` が取得する。CLI は、CI と同じく `dotnet publish Generators/LexiconGenerator/Cli/LexiconGenerator.Cli.csproj -o <ディレクトリ>` で作り、`-p:BlueBlazeGeneratorCliExe=<ディレクトリ>/BlueBlaze.LexiconGenerator.Cli` で渡す。テストは、.NET Framework のテスト プロジェクトを含むので、`--framework net11.0` で流す。
- Logora には、まだプロジェクトがない。ビルドとテストは `bash eng/*.sh` を通す（テスト プロジェクトがないと `dotnet test` が落ちるため、直接呼ばない）。
- SDK 11 の `dotnet test` は、`--results-directory` を指定しないと、`UseArtifactsOutput` のリポジトリでは `artifacts/test/` の下に結果を出力する。`--results-directory` は `dotnet test` 自身のオプションとして渡す。`--` のあとにも書くと、テストの実行ファイルに 2 回渡って、終了コード 5 で終わる。
- EventSourceToolkit の `Test1.TestMethod1`（GeneratedEventListener.Tests）は、`EventListenerEmitter` が未実装で失敗するので、`[Ignore]` で一時的に無効にしてある。

## 2. ハーネスの実装（CLAUDE.md の「目的」の 2）

1 で決めたものを、依存される側から順に実装する。

1. msbuild-sdks の MSBuild SDK。`Aetos.Build.Sdk` を nuget.org で公開している（最新は、2026-12-24 に公開した 0.1.3）。直すところが見つかったら、新しいバージョンを出す。
2. agent-plugins の .NET 固有のプラグイン。パッケージで配れないファイルを配る skill を持つ。`dotnet-repo` として、agent-plugins の `plugins/dotnet-repo/` に実装した（2026-12-23、aetos382/agent-plugins#87）。2026-12-24 までに、RoslynTesting、BlueBlaze、EventSourceToolkit、LearnAsync、PSAsync2、Logora への適用が済んだ。Renovate の GitHub App は、CI の無いリポジトリでは、CI ができてから入れる。
3. aetos382/actions の .NET の CI の composite action。`dotnet-test` として、v1.3.0 で公開した（2026-12-24）。PSAsync2 と BlueBlaze の CI を置き換え、CI の無かった EventSourceToolkit、LearnAsync、RoslynTesting に CI を足した。どれも SDK は 0.1.3 に上げた。残りは、次のとおりである。
   1. EventSourceToolkit、LearnAsync、RoslynTesting で、Renovate が動き始めた（2026-12-24 に確認）。Roslyn を 5.13.0 に上げるプル リクエスト（aetos382/EventSourceToolkit#8、aetos382/RoslynTesting#9）は、Roslyn 5.13 以上を含む .NET SDK に上げるまでマージしない（[decisions.md](decisions.md) の「Roslyn の更新は automerge せず、Renovate の設定は共有 preset に揃える」）。
   2. ロックファイルの検査をやめ、Actions のポリシーで守る（[decisions.md](decisions.md) の「ロックファイルでの固定は、CI の検査ではなく Actions のポリシーで守る」）。
      - 検査のジョブ、pre-commit hook、`verify-actions-lock` action は、どのリポジトリからも消した（2026-12-24）。action の `v1.4.0` と `v1.5.0` のタグは残してある。ワークスペースの外の textlint-asciidoc と aetos.blog には、同じ pre-commit hook が残っている。
      - ポリシーを各リポジトリに確実に適用する仕組みは、後の課題である。safe-settings のようなものを自作することを想定している（ユーザーの案）。それまで、ポリシーは有効になっていない。
      - ポリシーは、ユーザーが手元から `POST /repos/{owner}/{repo}/actions/policies` で追加する。この Codespace のトークンには権限がなく、読み取りも 403 になる（2026-12-24 に確認）。`~ALL` が CodeQL の default setup、Dependabot、Copilot のレビューも止めるかはドキュメントに書かれていないので、agent-plugins だけで先に試す。BlueBlaze は `build-failure-analysis.lock.yml` を `exclude` に入れる。
      - csharp-polyfills、roslyn-skills、Logora にもロックファイルを足した（2026-12-24）。これで、このワークスペースのどのリポジトリにもポリシーを追加できる。
   3. BlueBlaze で action を更新する Renovate のプル リクエストが出たら、`build-failure-analysis.lock.yml` まで書き換えていないかを確かめる。`gh actions-lock` を引数なしで実行すると、`gh aw` が生成したこのファイルの `uses` もタグに書き換わるためである。

SDK は、2 と 3 を待たずに、大文字のリポジトリに導入する。導入するときは、`MSTest.Sdk` も 4.5.3 に揃え、SBOM を外す。

大文字の 6 リポジトリには、すべて導入が済んでいる（2026-12-24 に Logora に 0.1.3 を入れて終えた）。

暗黙の using を一律に無効にする（[decisions.md](decisions.md) の「暗黙の using は一律に無効にし、MSTest も例外にしない」）。agent-plugins の分は aetos382/agent-plugins#91 で直した。残りは、次の順に進める。

1. msbuild-sdks で、`Sdk.props` の `Microsoft.VisualStudio.TestTools.UnitTesting` を足す `ItemGroup` と、README の `MSTestImplicitUsings` の説明を消した（aetos382/msbuild-sdks#16、2026-12-28 にマージ）。GitHub の v0.2.0 のリリースは公開した。nuget.org に 0.2.0 が並んでいるかを確かめてから、次に進む。
2. 利用側のリポジトリのテストに、`using Microsoft.VisualStudio.TestTools.UnitTesting;` を先に足す。足さずに SDK を 0.2.0 に上げると、テストがコンパイル エラーになる。aetos382/RoslynTesting#13、aetos382/LearnAsync#10、aetos382/EventSourceToolkit#12 はマージした。aetos382/PSAsync2#10 と aetos382/BlueBlaze#568 は、マージを待っている（2026-12-28）。
3. 利用側のリポジトリの `Aetos.Build.Sdk` を 0.2.0 に上げる。Renovate のプル リクエストで行う。

リポジトリのテキスト ファイルの改行を LF に統一することを、ツールで支援する（2026-12-28 に決定）。どういう形で実装するかは決めていない。今は、多くのリポジトリが `.gitattributes` の `* text=auto eol=lf` と `.editorconfig` の `end_of_line = lf` で揃えている。csharp-polyfills、MetaAnalyzers、ResxSourceGenerator には `.gitattributes` が無く、csharp-polyfills には CRLF で登録されたファイルが 2 つある（2026-12-28 に確認）。

WPF、Windows Forms、WinUI 3、MAUI のアプリで SDK を使えるかの検証は、aetos382/msbuild-sdks#9 で扱う。着手の時期は決めていない。

気をつけること。

- SDK は .NET SDK 10 でも動くようにする。devcontainer には .NET SDK 11 しか入っていないので、10 で確かめるときは、作業用ディレクトリに入れる。`curl -fsSL https://dot.net/v1/dotnet-install.sh -o <取得用のディレクトリ>/dotnet-install.sh` で取得し、`bash <取得用のディレクトリ>/dotnet-install.sh --channel 10.0 --install-dir <入れ先> --no-path` で入れる。使うときは、`DOTNET_ROOT` を入れ先にし、`PATH` の先頭に入れ先を足す。2026-12-22 には 10.0.405 が入った。
- 試験用の SDK を同じ ID とバージョンで作り直すと、NuGet のキャッシュに残った前の中身が使われる（[decisions.md](decisions.md) の「調査で分かった事実」）。

## 3. roslyn-skills の agent-plugins への統合

[decisions.md](decisions.md) の「roslyn-skills を agent-plugins に統合し、補助ツールを file-based app に戻す」の作業。統合は 2026-12-28 に終えた。aetos382/agent-plugins#91 をマージし、roslyn-skills をアーカイブして、nuget.org の `Aetos.RoslynSkills.Tools` を非推奨にした。roslyn-skills は、このワークスペースからも外した。配布するものは `plugins/roslyn-analyzer/`、テスト、evals、.NET のビルド設定は `dev/roslyn-analyzer/` にある。

agent-plugins で残っていることは、次のとおりである。

- agent-plugins の dev container に .NET SDK を入れる。
- agent-plugins の `dev/roslyn-analyzer/` に `Aetos.Build.Sdk` を導入する。aetos382/agent-plugins#91 の統合の後に、別のプル リクエストで行う（2026-12-28 に決定）。今の `.globalconfig` と `Directory.Build.props` は、SDK とほとんど同じ設定を自前で書いているので、無くせる見込みである。SDK のバージョンの書き方は、`.claude/rules/roslyn-analyzer.md` にある Renovate とロックファイルの制約（リポジトリの直下にない `global.json` の更新では、ロックファイルが作り直されない）に合うかを確かめて決める。

次は、アナライザーをチェックするアナライザー（MetaAnalyzer。`Microsoft.CodeAnalysis.Analyzers` を補うもの）を作る。検査の候補は agent-plugins の `dev/roslyn-analyzer/TODO.md` にある。診断を足すのに `add-diagnostic` スキルを使い、スキルの確認も兼ねる。人間が手で書いた ID の間違いなど、アナライザーで見つけられるものは MetaAnalyzer に任せ、補助ツールの検査には足さない（2026-12-25 に決定）。

名前、スクリプトの決まりの例外、履歴の扱いは決まった（decisions.md の同じ節）。

## 4. 自前の ResxSourceGenerator

`Microsoft.CodeAnalysis.ResxSourceGenerator` は 1 年以上更新がなく、正式版が出る気配もないので、自前のソース ジェネレーターに移す（2026-12-25 にユーザーが決定）。リポジトリは `repos/ResxSourceGenerator`（aetos382/ResxSourceGenerator）で、2026-12-25 の時点では空である。

- BlueBlaze の `Generators/ResxSourceGenerator` に、自作のソース ジェネレーターがすでにある。これを出発点にするかは決めていない。
- agent-plugins の `add-diagnostic` スキルは、当面 `Microsoft.CodeAnalysis.ResxSourceGenerator` のままにし、自前のものは使わない（2026-12-25 にユーザーが決定）。
- 今のパッケージは、EventSourceToolkit、Logora、PSAsync2、RoslynTesting が使っている。
