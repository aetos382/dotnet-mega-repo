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

BlueBlaze の開いているプル リクエストの扱いは、次のとおりである（2026-12-28）。.NET SDK は、devcontainer と `global.json` の両方を 11.0.101 に上げた（aetos382/BlueBlaze#561、aetos382/BlueBlaze#400）。`rollForward` を `disable` にする aetos382/BlueBlaze#573 は、マージした。後回しにしているのは、「ビルド失敗診断」のワークフローが、Actions のポリシーを直した後に起動するかの確認と、その失敗の報告（aetos382/BlueBlaze#538、aetos382/BlueBlaze#556）にある `copilot_harness.cjs` が見つからない問題の調査である。

- aetos382/BlueBlaze#371（atproto の submodule）は、マージしない。atproto が `app.bsky` と `chat.bsky` の lexicon を bluesky-social/bsky に移したので、上げると `Client.Bluesky` の生成元が無くなる。`renovate.json` で automerge を有効にしているので、CI が通ると自動でマージされる。今は、LexiconGenerator が lexicon の新しい書式 `space-ref` に対応していないので、CI の失敗で止まっている。`space-ref` に対応する前か同時に、`app.bsky` と `chat.bsky` の取得元を bluesky-social/bsky に移す。先に対応だけを入れると、CI が通って、`Client.Bluesky` の生成元が無くなる更新が自動で入るおそれがある。
- aetos382/BlueBlaze#548（Roslyn 5.13.0）は、Roslyn 5.13 以上を含む .NET SDK に上げるまでマージしない。
- aetos382/BlueBlaze#297（TypeScript 7）は、typescript-eslint が TypeScript 6.1 以上に対応するまでマージしない。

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
      - ポリシーを各リポジトリに確実に適用する仕組みは、後の課題である。safe-settings のようなものを自作することを想定している（ユーザーの案）。今は、ユーザーがリポジトリごとに手で有効にしている。BlueBlaze では有効になっている。ほかのリポジトリの状態は、この Codespace のトークンでは読めない。
      - ポリシーは、ユーザーが手元から `POST /repos/{owner}/{repo}/actions/policies` で追加する。この Codespace のトークンには権限がなく、読み取りも 403 になる（2026-12-24 に確認）。`~ALL` が CodeQL の default setup、Dependabot、Copilot のレビューも止めるかはドキュメントに書かれていないので、agent-plugins だけで先に試す。BlueBlaze は `build-failure-analysis.lock.yml` を `exclude` に入れる。入れずに有効にしたので、「ビルド失敗診断」ワークフローが 2026-12-24 から起動に失敗していた。2026-12-28 にユーザーがポリシーを更新したが、起動するようになったかの確認は後回しにした。起動しても、`copilot_harness.cjs` が見つからない問題（aetos382/BlueBlaze#538、aetos382/BlueBlaze#556）が残っているかもしれない。
      - csharp-polyfills、roslyn-skills、Logora にもロックファイルを足した（2026-12-24）。これで、このワークスペースのどのリポジトリにもポリシーを追加できる。
   3. BlueBlaze で action を更新する Renovate のプル リクエストが出たら、`build-failure-analysis.lock.yml` まで書き換えていないかを確かめる。`gh actions-lock` を引数なしで実行すると、`gh aw` が生成したこのファイルの `uses` もタグに書き換わるためである。

SDK は、2 と 3 を待たずに、大文字のリポジトリに導入する。導入するときは、`MSTest.Sdk` も 4.5.3 に揃え、SBOM を外す。

大文字の 6 リポジトリには、すべて導入が済んでいる（2026-12-24 に Logora に 0.1.3 を入れて終えた）。

暗黙の using を一律に無効にする（[decisions.md](decisions.md) の「暗黙の using は一律に無効にし、MSTest も例外にしない」）。agent-plugins の分は aetos382/agent-plugins#91 で直した。残りは、次の順に進める。

1. msbuild-sdks で、`Sdk.props` の `Microsoft.VisualStudio.TestTools.UnitTesting` を足す `ItemGroup` と、README の `MSTestImplicitUsings` の説明を消した（aetos382/msbuild-sdks#16、2026-12-28 にマージ）。0.2.0 として公開した（2026-12-28）。
2. 利用側のリポジトリのテストに、`using Microsoft.VisualStudio.TestTools.UnitTesting;` を先に足す。足さずに SDK を 0.2.0 に上げると、テストがコンパイル エラーになる。RoslynTesting、LearnAsync、EventSourceToolkit、PSAsync2、BlueBlaze の分はマージした（2026-12-28）。
3. 利用側のリポジトリの `Aetos.Build.Sdk` を 0.2.0 に上げる。Renovate が、公開から 3 日待って（2026-12-31 頃）プル リクエストを作り、CI が通れば自動でマージする。Logora も含めて、6 リポジトリとも上がったかを確かめる。

参照の起点になるプロジェクトで、NuGet のロックファイルを既定で有効にする（[decisions.md](decisions.md) の「NuGet のロックファイルは、参照の起点になるプロジェクトだけで使う」）。aetos382/msbuild-sdks#17 で、マージした（2026-12-28）。次のマイナー バージョン（0.3.0）で公開する。公開は、利用側の 6 リポジトリが 0.2.0 に上がった後にする。nupkg に入る文章とメッセージを英語にした aetos382/msbuild-sdks#18（2026-12-28 にマージ）も、0.3.0 に入る。msbuild-sdks の Release ワークフローは `--generate-notes` で日本語のリリース ノートを作るので、公開する前に英語に書き直す。利用側では、SDK を上げた後に restore し、できたロックファイルをコミットする。csproj の `RestorePackagesWithLockFile` は消し、`MSTest.Sdk` を使うテストの `OutputType` も、`MSTest.Sdk` が `Exe` にするので消す（BlueBlaze に 8、PSAsync2 に 3、EventSourceToolkit に 2、agent-plugins に 1 プロジェクト）。参照されるだけのプロジェクトのロックファイル（PSAsync2 のアナライザー）も消す。

リポジトリのテキスト ファイルの改行を LF に統一することを、ツールで支援する（2026-12-28 に決定）。どういう形で実装するかは決めていない。今は、多くのリポジトリが `.gitattributes` の `* text=auto eol=lf` と `.editorconfig` の `end_of_line = lf` で揃えている。csharp-polyfills、MetaAnalyzers、ResxSourceGenerator には `.gitattributes` が無く、csharp-polyfills には CRLF で登録されたファイルが 2 つある（2026-12-28 に確認）。

`.gitattributes` のロックファイルの行は、`*.lock.json` も `*-lock.json` も `-merge` に揃える。`*-lock.json` に `-text` が効いているリポジトリ（agent-plugins、devcontainer-features、Logora、dotfiles、renovate-presets）は、別の変更で触るときに合わせて直す。msbuild-sdks は aetos382/msbuild-sdks#17 で直した。

WPF、Windows Forms、WinUI 3、MAUI のアプリで SDK を使えるかの検証は、aetos382/msbuild-sdks#9 で扱う。着手の時期は決めていない。

`Aetos.Build.Sdk` で、ライブラリのプロジェクトの `IsAotCompatible` を既定で `true` にする（[decisions.md](decisions.md) の「SBOM は付けず、IsAotCompatible はライブラリだけで既定にする」）。aetos382/msbuild-sdks#19 で、マージした（2026-12-28）。0.3.0 で公開する。利用側で 0.3.0 に上げるときは、新しく対象になる PSAsync2、LearnAsync、RoslynTesting のライブラリで IL の警告が出ないかを確かめる。リフレクションを使う PSAsync2 では、`false` にすることになる見込みである。EventSourceToolkit、BlueBlaze、Logora では、Directory.Build.targets の同じ設定を消す。

csharp-polyfills の trusted publishing を、msbuild-sdks と同じ形に直す（2026-12-28 にユーザーが希望）。着手の時期は決めていない。

- environment を使わない。`publish.yml` の `environment: publish` を消し、nuget.org のポリシーの environment も空欄にする（ポリシーはユーザーが直す）。`NUGET_USER` が environment の secret なら読めなくなるので、msbuild-sdks と同じくユーザー名を直接書く。
- `dotnet nuget push` で直接公開するのをやめ、`dotnet package stage push` でステージする。公開は、nuget.org で Promote して行う。

気をつけること。

- SDK は .NET SDK 10 でも動くようにする。devcontainer には .NET SDK 11 しか入っていないので、10 で確かめるときは、作業用ディレクトリに入れる。`curl -fsSL https://dot.net/v1/dotnet-install.sh -o <取得用のディレクトリ>/dotnet-install.sh` で取得し、`bash <取得用のディレクトリ>/dotnet-install.sh --channel 10.0 --install-dir <入れ先> --no-path` で入れる。使うときは、`DOTNET_ROOT` を入れ先にし、`PATH` の先頭に入れ先を足す。2026-12-22 には 10.0.405 が入った。
- 試験用の SDK を同じ ID とバージョンで作り直すと、NuGet のキャッシュに残った前の中身が使われる（[decisions.md](decisions.md) の「調査で分かった事実」）。

## 3. roslyn-skills の agent-plugins への統合

[decisions.md](decisions.md) の「roslyn-skills を agent-plugins に統合し、補助ツールを file-based app に戻す」の作業。統合は 2026-12-28 に終えた。aetos382/agent-plugins#91 をマージし、roslyn-skills をアーカイブして、nuget.org の `Aetos.RoslynSkills.Tools` を非推奨にした。roslyn-skills は、このワークスペースからも外した。配布するものは `plugins/roslyn-analyzer/`、テスト、evals、.NET のビルド設定は `dev/roslyn-analyzer/` にある。

agent-plugins で残っていることは、次のとおりである。

- agent-plugins の dev container をリビルドしたら、書き換わった `devcontainer-lock.json` をコミットする。.NET SDK の feature を足したためである（aetos382/agent-plugins#96、2026-12-28 にマージ）。

次は、アナライザーをチェックするアナライザー（MetaAnalyzer。`Microsoft.CodeAnalysis.Analyzers` を補うもの）を作る。検査の候補は agent-plugins の `dev/roslyn-analyzer/TODO.md` にある。診断を足すのに `add-diagnostic` スキルを使い、スキルの確認も兼ねる。人間が手で書いた ID の間違いなど、アナライザーで見つけられるものは MetaAnalyzer に任せ、補助ツールの検査には足さない（2026-12-25 に決定）。

名前、スクリプトの決まりの例外、履歴の扱いは決まった（decisions.md の同じ節）。

## 4. 自前の ResxSourceGenerator

`Microsoft.CodeAnalysis.ResxSourceGenerator` は 1 年以上更新がなく、正式版が出る気配もないので、自前のソース ジェネレーターに移す（2026-12-25 にユーザーが決定）。リポジトリは `repos/ResxSourceGenerator`（aetos382/ResxSourceGenerator）である。

方針は [decisions.md](decisions.md) の「自前の ResxSourceGenerator は、Microsoft 版の仕様に合わせて新しく書く」にある。次の順に進める。

1. README（仕様）とプロジェクトの骨組みを作る。終わった（2026-12-28、aetos382/ResxSourceGenerator#1）。README では `Microsoft.CodeAnalysis.ResxSourceGenerator` に言及しない（2026-12-28 にユーザーが決定）。csproj の `RestorePackagesWithLockFile` は、`Aetos.Build.Sdk` を 0.3.0 に上げたら消す。
2. ジェネレーターとテストを実装する。終わった（2026-12-28、aetos382/ResxSourceGenerator#2）。
3. 0.1.0 を nuget.org に公開する。終わった（2026-12-28）。生成するフィールドの名前の修正（aetos382/ResxSourceGenerator#4、2026-12-28 にマージ）は 0.1.0 に入っていないので、次のバージョンで公開する。
4. EventSourceToolkit、PSAsync2、RoslynTesting、Logora、BlueBlaze に 1 つずつ導入する。BlueBlaze では、`ResourcesRoslyn` を使っている 2 か所を書き換え、`EmitFormatMethods` を指定する。EventSourceToolkit は終わった（2026-12-28、aetos382/EventSourceToolkit#13）。PSAsync2 も終わった（2026-12-28、aetos382/PSAsync2#12）。RoslynTesting も終わった（2026-12-28、aetos382/RoslynTesting#14）。Logora も終わった（2026-12-28、aetos382/Logora#26）。BlueBlaze は aetos382/BlueBlaze#574 で導入する（2026-12-28 に作成、マージ待ち）。BlueBlaze の `Generators/ResxSourceGenerator` は、マージするとソリューションの中では使われなくなる。`BlueBlaze.ResxSourceGenerator` としてパッケージにもなるので、消すかどうかはユーザーに確認する。

- agent-plugins の `add-diagnostic` スキルは、当面 `Microsoft.CodeAnalysis.ResxSourceGenerator` のままにし、自前のものは使わない（2026-12-25 にユーザーが決定）。
- `Microsoft.CodeAnalysis.ResxSourceGenerator` を使っていた EventSourceToolkit、Logora、PSAsync2、RoslynTesting は、すべて移した（2026-12-28）。
