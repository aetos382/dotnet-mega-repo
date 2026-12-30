# 設計判断と根拠

このリポジトリの構成を決めたときの判断と、その根拠にした調査結果をまとめる。決定済みの事柄は蒸し返さない。前提が変わったときだけ見直す。

## 決定事項

### 各リポジトリを submodule にせず、`repos/` の下に clone する

`repositories.txt` に一覧を書き、`.devcontainer/post-create.sh` が未取得のものだけを `repos/<名前>` に clone する。`.gitignore` は `/repos/` の 1 行で済む。各リポジトリは自分の `main` で作業し、コミットの固定はしない。

submodule を使わない理由は次のとおり。

- 新しいリポジトリ（このリポジトリ、msbuild-sdks）は object format を sha256 にしてある。sha256 の親に sha1 の submodule は入らない（実験で確認済み）。
- subtree も使えない。sha256 のリポジトリに sha1 のリポジトリを fetch すると `fatal: mismatched algorithms: client sha256; server sha1` で失敗し、`git subtree add` も内部で fetch するため（2026-12-21 に確認）。subtree では、各リポジトリが独立した作業コピーにもならない。
- aetos382/mega-repo で submodule が担っていたのは、配下の CLAUDE.md の読み込みと VS Code での表示だけである。どちらも、配下に clone すれば同じように効く。

### multi-root workspace と、`/workspaces` 直下に並べる方式は使わない

- 追加ディレクトリの CLAUDE.md は、既定では読み込まれない。`CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1` を設定しても、`paths:` 付きの rules は読み込まれない。各リポジトリの CLAUDE.md が、単体で開いたときと同じようには効かない。
- フォルダーを 1 つ開いたウィンドウにフォルダーを足すと、拡張機能ホストが再起動して Claude Code のセッションが切れる。ワークスペースを保存したときも同じである。
- devcontainer.json で特定の `.code-workspace` を開かせる公式の方法はない（microsoft/vscode-remote-release#3665 が未解決）。

### .NET SDK は 11.0 だけを入れ、global.json の側を上げる

dotnet feature の `version` に `11.0` を指定する。`additionalVersions` で 10.x は足さない。

global.json の `rollForward: disable` は完全一致を求める。`latestFeature` は、メジャーとマイナーが同じものしか選ばない。移行前の global.json のままだと、10.0.302、10.0.400、11.0.100-preview.7.26381.103 を完全一致で抱えることになる。そのため、global.json を持つリポジトリを `"version": "11.0.100"` と `"rollForward": "latestFeature"` に揃える。

大文字のリポジトリでは、この Codespace でビルドやプロパティの評価をして、情報を集めるために上げる。global.json が 10.x のままだと、評価の時点で SDK の解決に失敗する。

SDK のメジャーが上がると、同梱のアナライザーも変わる。そのため、各リポジトリでビルドを通してから、ブランチとプル リクエストで入れる。大文字のリポジトリへの Codespaces の権限に contents、workflows、pull_requests の write を入れたのは、この作業のためである。

### テスト プロジェクトは net11.0 にし、配布するライブラリは net10.0 のサポートを残す

devcontainer にはランタイム 11 しかないので、net10.0 のテストは起動しない。net10.0 でビルドしたものの `runtimeconfig.json` は Microsoft.NETCore.App 10.0 を求め、既定の `rollForward`（`Minor`）ではメジャーをまたいで 11 へは進まないためである。ランタイム 10 は devcontainer に入れず、テスト プロジェクトの TFM を net11.0 にする（2026-12-22 に決定）。

- 配布するライブラリとツールは、net10.0 のサポートを残す。.NET 11 は LTS ではないため。net11.0 のテストから net10.0 のライブラリを参照するのは問題ない。その代わり、配布物を、ランタイム 10 の上でテストする場所はなくなる。
- LearnAsync は学習用なので、.NET 10 をサポートしなくてよい。

### ハーネスは、大文字のリポジトリに直接導入して確かめる

ハーネスの使い方は、dotnet-harness-test で試さず、このワークスペースの中で、大文字のリポジトリに直接導入して確かめる（2026-12-23 に決定）。2026-12-22 には「大文字のリポジトリは情報収集のためだけに入れ、dotnet-harness-test で成熟させてから、dotnet-mega-repo の外で導入する」と決めていたが、改めた。

- SDK の動作は msbuild-sdks のテストで確かめているので、dotnet-harness-test の小さなソリューションで試しても、新しく分かることが少ない。既定値の過不足や、増える警告の量は、実際のコードに入れないと分からない。
- 導入は 1 つずつ行う。ハーネスの直しが見つかるたびに、導入済みのリポジトリをすべて直すことになるのを避けるためである。nuget.org での検証は、0.1.0 で約 30 分、0.1.1 で約 50 分かかった。
- 大文字のリポジトリへの Codespaces の権限は、ハーネスのリポジトリと同じにする（2026-12-25 にユーザーが決定。それまでは contents、workflows、pull_requests の write だけだった）。
- dotnet-harness-test は役目がなくなったので、2026-12-23 に、ユーザーがリポジトリごと削除した。

このリポジトリの直下には、MSBuild と NuGet の設定ファイルを置かない。

### 道具のリポジトリは凍結しない

aetos382/mega-repo では、道具のリポジトリ（dotfiles、devcontainer-features、agent-plugins、renovate-presets、actions）を 2026-12-21 に凍結している。壊れたときと依存関係の更新を除いて触らず、改善も提案しない、というルールである。このリポジトリでは、そのルールを引き継がない。本題に必要な改善はする。ただし、道具の改善だけを続けることはしない（CLAUDE.md の「道具のリポジトリの扱い」）。

### msbuild-sdks は空のまま clone する

msbuild-sdks にはまだコミットがない。一覧には入れて clone し、空のリポジトリの clone で出る警告はエラーにしない。

### パッケージで配れないファイルは、.NET 固有のプラグインの skill で配り、テンプレートは使わない

.editorconfig、.gitattributes、.gitignore、NuGet.config のように、各リポジトリの直下にファイルとして要るものは、.NET 固有のプラグインの skill で配る。初回の展開も、その後の追従も、同じ skill で行う。`dotnet new` のテンプレートは使わない（2026-12-22 に決定）。

- `dotnet new` は、パラメーターをコマンドのオプションで受け取るだけで、途中でユーザーに問い合わせて分岐できない。必須のパラメーターが欠けていると、エラーで終わる。
- 配る先の多くは既存のリポジトリで、リポジトリごとに手が入っている（[survey.md](survey.md)）。正本の変更を取り込むときに、その部分を残すかどうかの判断が要る。
- テンプレートで初回を作り、追従を skill で行うと、同じ正本から 2 通りの形で配ることになる。

aetos382/agent-plugins#19 を not planned で閉じたときのコメント（2026-12-21）は、パッケージで配れないものを「変えたときに手で配る」としていた。この決定はそれを置き換える。

### aetos382/agent-plugins#19 は再開せず、.NET 固有のプラグインを別に作る

#19 は、`dev-container-feature-development:init-repository` を Feature 固有の層と汎用の層に分け、汎用の層を新しいプラグインに移す計画だった。2026-12-21 に not planned で閉じられている。これを再開せず、.NET 固有のプラグインを別に作る（2026-12-22 に決定）。

- init-repository と .NET のリポジトリで重なるのは、renovate.json の preset の参照、.gitattributes の土台、LICENSE、ruleset と ask ルールの案内くらいで、小さい。
- 共通の層を作るには、init-repository を分けて別のプラグインに移す必要がある。プラグインのスキルが `${CLAUDE_PLUGIN_ROOT}` で参照できるのは、自分のプラグインのファイルだけだからである。
- 調査、計画（Create、Update、Keep）、適用、手作業の案内という init-repository の流れには、.NET 固有のプラグインでもならう。

.NET 固有のプラグインを作っていく中で、init-repository との重複が多くなったら、別に検討する。

.NET 固有のプラグインは、agent-plugins の `plugins/<名前>/` に置く（2026-12-22 に決定）。msbuild-sdks に置いて、agent-plugins の marketplace から `git-subdir` で参照する案もあった。

- agent-plugins は、多数のプラグインを置く前提のリポジトリである（「roslyn-skills を agent-plugins に統合し、補助ツールを file-based app に戻す」）。
- agent-plugins の CLAUDE.md にあるプラグインの開発の決まりが、そのまま効く。
- skill が配るのは .editorconfig などのテキストなので、agent-plugins に .NET のビルドは要らない。
- msbuild-sdks に置く利点は、SDK と skill の取り決めを変えるときに 1 つのプル リクエストに収まることだった。SDK と skill は別々にバージョンを付け、skill は前提にする SDK のバージョンの範囲を持つので（「SDK と skill は別々にバージョンを付ける」）、SDK を先に出して、あとから skill を出せば足りる。

### .NET 固有のプラグインは dotnet-repo とし、skill は setup の 1 つにする

プラグインの名前は `dotnet-repo`、skill の名前は `setup` とする（2026-12-23 に決定）。`sync` は、リポジトリどうしのコードの同期に見えるので避けた。

- 配るのは、.editorconfig、.gitattributes、.gitignore、NuGet.config、global.json、renovate.json、LICENSE と、最小の形の Directory.Build.props と Directory.Packages.props である。dev container があるリポジトリには、features を更新する .github/dependabot.yml も配る。
- renovate.json は最初から配る。Renovate の GitHub App を入れるかどうかは、リポジトリごとに決める。
- ロックファイルのマージは、.gitattributes の `merge=ours` をやめて `-merge` にする。`merge=ours` は、`.gitconfig` にマージ ドライバーの定義が無いと効かず、定義があると、両側で変わったときに片側の内容が黙って残る。`-merge` は定義が要らず、両側で変わると必ず競合になるので、ロックファイルを作り直す。
- .editorconfig のロックファイルのセクションは `[**/*[.-]lock.json]` と書く。これまでの `[**/*{.-}lock.json]` は、コンマの無い波括弧が文字どおりに扱われるため、どのロックファイルにも一致していなかった。
- 既存のプロジェクトか Directory.Build.props があるのに SDK が入っていないリポジトリでは、skill は止まり、SDK の導入を先に済ませるよう伝える。重複したプロパティを消す判断は、リポジトリごとに要るためである。
- `main` へのコミットを止めるフックは、.NET に固有ではないので配らない。

### roslyn-skills を agent-plugins に統合し、補助ツールを file-based app に戻す

roslyn-skills のプラグインを agent-plugins に移し、roslyn-skills はアーカイブする（2026-12-22 に決定）。agent-plugins は、多数のプラグインを置く前提で名付けたリポジトリで、devcontainer-feature-development を作った時点で、roslyn-skills を統合するつもりだった。roslyn-skills という名前は、配るのがスキルだけでなくプラグインなので、もう合っていない。

スキルが呼ぶ補助ツールは、NuGet パッケージ（`Aetos.RoslynSkills.Tools`、`dotnet tool exec` で実行）から、プラグインに同梱する file-based app（`dotnet <file>.cs`）に戻す。ツールにしたのは roslyn-skills の 86adc71（2026-09-04）で、バージョンをスキルの文書の 3 か所に書いて `/release` で揃えること、NuGet.org への公開、公開までの間に未公開のバージョンを呼ぶことが、その手間として残っている。file-based app なら、スクリプトはプラグインと同じバージョンで届く。NuGet の公開が要らなくなるので、統合の障りも減る。

統合を止める強い理由はなかった。agent-plugins に .NET の CI と Renovate の nuget の対象が加わること、公開済みの NuGet パッケージは消せず非推奨にして残すことは、受け入れる。

移植の細部は、次のとおり決めた（2026-12-24）。

- プラグインの新しい名前は `roslyn-analyzer` とする。スキルの呼び出しは `/roslyn-analyzer:add-diagnostic` になる。
- agent-plugins の CLAUDE.md の「スクリプトは Bash」の決まりは、「プラグインが主に使われる環境に標準で入っていると見込める言語やツールなら使ってよい。そうした環境を特に想定できないときは、シェル スクリプトを既定とする」に改める。はじめは .NET SDK の例外だけを足すことにしていたが、個別の例外を並べるのをやめた。
- roslyn-skills の履歴は持ち込む。

file-based app は、プラグインが利用側のリポジトリの中に置かれると、そのリポジトリの Directory.Build.props、Directory.Build.targets、Directory.Packages.props、.editorconfig、.globalconfig を読み込む。スクリプトと同じディレクトリに自前の設定ファイルを置くと遮れることを、.NET SDK 11.0.101 で確かめた。遮れないのは NuGet.config で、これは受け入れる。NuGet.config を置いて遮ると、利用者自身が設定したフィードまで使えなくなるためである。global.json は作業用ディレクトリから探されるので、リポジトリの外で実行すれば影響しない。

### add-diagnostic は、理想の形のソリューションだけに対応する

2026-12-25 に決定。aetos382/agent-plugins の `roslyn-analyzer` プラグインの `add-diagnostic` スキルは、まっさらなソリューションに、このスキルだけを使って診断が追加されてきた、という前提で作る。前提から外れる状況に遭ったら、何も書かずに止まってエラーを報告し、直すのは人間の仕事とする。既存の多様なプロジェクトに後から適用することは考えない。多様な構成に合わせて推測するコードが増え、それでも誤る場合が残ったためである。

前提にする形は次のとおりである。スキルの側の仕様は `references/layout.md` にある。

- アナライザーのプロジェクトは、1 つのソリューションに複数あってよい。
- ID、カテゴリ、カスタム タグ（任意）の定義ファイルは、同じフォルダにあり、それぞれソリューションに高々 1 つ。ID はすべて定数で参照する。
- 既定の言語の resx は、プロジェクトに高々 1 つで、名前は `Resources.resx`、対応するクラスは `Resources` に固定する。文字列はすべてリソースに置き、リテラルで書かない。
- `DiagnosticDescriptor` は、専用のファイルに置いても、アナライザーのファイルに置いてもよい。
- 接頭辞はソリューションに 1 つ。抑制の ID は「接頭辞＋S＋連番」で、S は接頭辞に含まれない。
- 診断の番号の体系と接頭辞は、アナライザーのプロジェクトが複数あっても、ソリューションで 1 つを共有する（2026-12-28 に再確認）。1 つのソリューションで 1 つの製品を作ることを前提にするためである。BlueBlaze のように、別々の製品のジェネレーターが同居し、接頭辞も違うソリューションは対象にしない。
- カテゴリと番号の対応は、`DiagnosticIds.cs` の見出しコメントではなく、すべてのプロジェクトの AnalyzerReleases の `### New Rules` の行から決める（2026-12-28 に決定）。見出しは同じ情報の写しで、診断を廃止したときに消えると、番号が別のカテゴリに使い回されるためである。
- 一度出荷した診断のカテゴリは変えない（2026-12-28 に決定）。ID の番号がカテゴリを表すためである。変えたいときは、診断を削除して、新しいカテゴリの ID で足し直す。違反の検出は MetaAnalyzers の候補にする。
- `add-diagnostic` は、失敗したら途中の編集を残さない（2026-12-28 に決定）。失敗の種類ごとに対応を決めず、スキル自身の間違いなら直して続け、それ以外なら編集を git で元に戻して止まる。編集だけを戻せるように、未コミットの変更があれば始めず、コミットを勧める。診断を足し終えたときも、その場でコミットするかを尋ねる。stash は、自動でもしないし、診断や抑制の追加を含む変更には勧めない。コミット前の診断が隠れて、次の診断に同じ ID を割り当ててしまうためである。
- テスト プロジェクトは、ファイル名に `.Test.` か `.Tests.` を含むものとし、名前だけで見分ける（2026-12-28 に決定）。`IsTestProject` などの設定は、パッケージを復元していないと読めないことがあるためである。
- 足す行の改行は、いつも LF にする（2026-12-28 に決定）。リポジトリのテキスト ファイルは、特別な場合を除いて LF に統一し、統一はプラグインの外のツールで支援する。プラグインは、元のファイルの改行を調べず、LF と CRLF が混ざることになってもかまわない。そのツールが揃えるためである。
- プロジェクトのディレクトリの下に、別のプロジェクトは無いものとする。スキルでは検出しない（2026-12-28 に決定）。
- 診断には必ず規則のページを作る。場所は `docs/rules/<ID>.md`、索引は `docs/rules/README.md` に固定する。ヘルプ リンクは、github.com にある `origin` の `main` ブランチの URL に固定し、github.com でなければエラーにする。既定のブランチの名前は調べない。抑制にはページを作らない。
- ビルドの設定は、msbuild-sdks の Aetos.Build.Sdk の既定値（`LangVersion` は `latest` など）に従うものとする。スキルが書くコードと見本も、この設定で警告が出ない書き方にする。スキルでは、この設定になっているかを検出しない。
- 設定ファイルは持たない。決まりを増やして、設定できることを無くすほうを選ぶ。
- リソースのクラスは `Microsoft.CodeAnalysis.ResxSourceGenerator` で生成する。パッケージ参照があるかは、スキルでは検出しない。正式リリースされる気配が無いので、将来は自前の ResxSourceGenerator に移す。ただし、agent-plugins では当面、自前のものを使わない。

### 自前の ResxSourceGenerator は、Microsoft 版の仕様に合わせて新しく書く

2026-12-28 に決定。`Microsoft.CodeAnalysis.ResxSourceGenerator` を使っているリポジトリが、ほぼパッケージの差し替えだけで移れるように、メタデータの名前と動作を同じにする。パッケージ ID は `Aetos.ResxSourceGenerator`、診断 ID の接頭辞は `ARSG` とする。仕様は ResxSourceGenerator リポジトリの README に書く。

- BlueBlaze の `Generators/ResxSourceGenerator` は出発点にしない。フォルダーと `ClassName` を見ない、カルチャつきの resx を除かない、`{0}` を含む文字列のプロパティが `private` になる、という違いがあり、EventSourceToolkit と PSAsync2 ではそのまま使えない。直すと大半を書き換えることになる。
- Microsoft 版のソース（MIT ライセンス）も移さない。VB への対応と、Roslyn の内部のヘルパーへの依存が付いてくるためである。
- BlueBlaze の `Generators/ResxSourceGenerator` は、`Aetos.ResxSourceGenerator` に置き換えて消した（2026-12-28 に決定、aetos382/BlueBlaze#576）。役割の重なる 2 つを保守しないためである。`BlueBlaze.ResxSourceGenerator` のパッケージは、次のリリースから作られない。
- README では `Microsoft.CodeAnalysis.ResxSourceGenerator` に言及しない（2026-12-28 に決定）。
- 次の機能は、6 つの利用側のリポジトリで使われていないので入れない：VB、`AsConstants`、`IncludeDefaultValues`、`OmitGetResourceString`、`NoWarn`。
- `LocalizableResourceString` を返す `GetLocalizableResourceString` メソッドを、メタデータで指定したときに生成する。EventSourceToolkit と RoslynTesting が、同じものを手で書いているためである。

MetaAnalyzers とは互いに参照するが、どちらもビルド時にだけ使う公開済みのパッケージなので、循環しない。先に ResxSourceGenerator を MetaAnalyzers なしで公開し、それを使う MetaAnalyzers を公開してから、ResxSourceGenerator に MetaAnalyzers を入れる。開発用の参照を更新しただけでは公開しない。

ResxSourceGenerator 自身のリソースのクラスは手で書く。プロジェクトと同じ ID のパッケージを参照すると、restore が NU1108（循環の検出）で失敗するためである（.NET SDK 11.0.101 で確認）。

### MetaAnalyzers は、add-diagnostic の決まりと、標準で検査されない一般的なルールを検査する

2026-12-30 に決定。検査の対象は、次の 2 つである。

- `add-diagnostic` スキルが前提とする固定のレイアウトの決まり（agent-plugins の `plugins/roslyn-analyzer/skills/add-diagnostic/references/`）が守られているか。こちらが主な目的である。
- Roslyn アナライザーが一般に守るべきルールのうち、`Microsoft.CodeAnalysis.Analyzers` が検査しないもの。

決まりの検査と一般的な検査は、診断のカテゴリを分け、どちらも既定で有効にする。決まりに従わないリポジトリでは、`.globalconfig` の `dotnet_analyzer_diagnostic.category-<カテゴリ>.severity = none` で、決まりの検査をまとめて無効にする。独自の設定は設けない。

診断の ID の接頭辞は `AMA` とする。

ResxSourceGenerator にも MetaAnalyzers を入れるので、決まりに合わせる。公開済みの診断の ID も、`ARSG0001`〜`ARSG0003` から `ARSG1001`〜`ARSG1003` に変える。今の ID には、カテゴリの番号（1〜99）が無いためである。出荷した ID の番号を振り直さないという決まりの、一度だけの例外とする。

### MSBuild の設定は、msbuild-sdks の MSBuild SDK で配る

大文字のリポジトリで共通の MSBuild の設定（Directory.Build.props と Directory.Build.targets の共通部分、テスト用の props と targets、.globalconfig、CodeStyle などの `GlobalPackageReference`）を、msbuild-sdks の MSBuild SDK（NuGet パッケージ）にまとめて配る（2026-12-22 に決定）。各リポジトリは global.json の `msbuild-sdks` で SDK のバージョンを指定し、Renovate がそれを更新する。

- コピーにして skill で追従させる形だと、各リポジトリで skill を実行しない限り追従しない。[survey.md](survey.md) で見たバージョンのずれは、追従を人が起こす必要があったために生じている。
- SDK の中身はリポジトリにないので、あるリポジトリで書き換えて他に戻し忘れる、ということが起きない。survey で見た差の多くは、この種類のずれだった。
- 頻繁に変わるもの（パッケージのバージョン、アナライザーの設定、条件付きのプロパティ）ほど、SDK で配れる。コピーするしかないファイルは、小さく、めったに変わらない。

SDK は nuget.org に公開する（2026-12-22 に決定）。GitHub Packages にすると、public のリポジトリでも、restore のたびに認証が要り、CI、Codespace、ローカルのそれぞれでトークンを渡すことになるためである。公開には trusted publishing（OIDC）を使い、API キーを保存しない。nuget.org のパッケージは消せないので、安定するまでは 0.x のバージョンで公開する。

SDK の中身の作り方は、aetos382/agent-plugins#19 を閉じたときのコメント（2026-12-21）の方針に従う。SDK に入れる globalconfig の `global_level` は、リポジトリの `.globalconfig`（100）より小さい値を明示する。一部のリポジトリだけで使う設定は、別のパッケージにせず、SDK の中で MSBuild のプロパティで切り替える。フォルダー単位の例外は、そのフォルダーの `.editorconfig` に書く。

### SDK と skill は別々にバージョンを付ける

msbuild-sdks の SDK と、.NET 固有のプラグインの skill は、別々にバージョンを付けて、別々に上げる（2026-12-22 に決定）。

揃えても、利用側では揃わない。SDK は Renovate が global.json の 1 行を上げたときに新しくなり、skill が配るコピーは、そのリポジトリで skill を実行したときに新しくなる。そのため、SDK は新しく、コピーは古い、という組み合わせが普通に起きる。番号を揃えると、中身の変わらないリリースが片方に増えるだけである。

代わりに、2 つの間の取り決めを次のように扱う。

- SDK は、取り決めを公開 API として扱う。名前を変えたり消したりするのは破壊的変更とし、メジャー バージョン（0.x の間はマイナー バージョン）を上げる。取り決めは次のものである。
  - SDK が読むプロパティの名前（`CLSCompliant`、`IsRoslynComponent` など）。
  - SDK が前提にするファイルの場所（パッケージに同梱する直下の README.md など）。
  - .globalconfig の命名スタイルの名前。コピー側の .editorconfig で同じ名前を再定義すると、SDK 側の規則まで書き換わる（PSAsync2 の `Tests/.editorconfig` のコメント）。
  - `<Sdk Name="..." />` の 1 行で読み込むときは、`CustomAfterMicrosoftCommonTargets` を上書きせず追記すること（「MSBuild の SDK は、Directory.Build.props の `<Sdk Name="..." />` の 1 行で読み込ませる」）。
- skill は、前提にする SDK のバージョンの範囲を持つ。実行時に global.json の SDK のバージョンを確かめ、範囲の外なら、先に SDK を上げるよう伝える。

### .NET の CI は、aetos382/actions の composite action で共通にする

.NET のビルドとテストの CI は、aetos382/actions に composite action として置き、各リポジトリのワークフローから呼ぶ（2026-12-22 に決定）。

- CI を持つ BlueBlaze、Logora、PSAsync2 は、ビルドとテストを流すところは同じで、カバレッジの集計、テスト結果の表示、binlog の保存のやり方がばらばらである（[survey.md](survey.md) の「CI」）。意図した違いではなく、別々に書いた結果に見える。
- 再利用可能ワークフローではなく、ステップ単位の composite action にする。BlueBlaze の submodule と LexiconGenerator の CLI のビルド、PSAsync2 のパッケージの保存のように、リポジトリ固有の準備が CI の中に入り込むので、呼ぶ側が前後に自分のステップを置けるほうが合う。Dev Container Features の CI は再利用可能ワークフローだが、あれはプラグインが CI ワークフローを丸ごと持ち、リポジトリ固有のジョブを別のワークフローに置く前提である。
- action は `dotnet-test` の 1 つにする（2026-12-24 に決定）。ビルド、テスト、結果の表示、binlog の保存を受け持ち、checkout と setup-dotnet は呼ぶ側に置く。
- テスト結果とカバレッジは、Microsoft.Testing.Platform の拡張の `--report-gh` で、注釈とジョブ サマリーに表示する。BlueBlaze がプル リクエストに付けているテスト結果のコメントは無くし、ReportGenerator などの集計の道具も使わない。
- `--report-gh` は拡張のパッケージを参照しないと使えない。MSTest.Sdk 4.5.3 の `Default` プロファイルは、Microsoft Learn の記述と違って参照しない。そのため、Aetos.Build.Sdk で `EnableMicrosoftTestingExtensionsGitHubActionsReport` を `true` にする。
- binlog は、ビルドやテストの成否に関わらず、常に保存する。

ワークフローのファイルそのものは、`dotnet-repo` の `setup` スキルで配る（2026-12-30 に決定）。以前は配らないと決めていたが、MetaAnalyzers の立ち上げで、ResxSourceGenerator から 1 文字も変えずに写すことになったためである（[new-repository-trial.md](new-repository-trial.md)）。中身は composite action を呼ぶだけにし、別のやり方でビルドやテストをするワークフローがあるリポジトリには書かない。

### プロジェクトは、同梱の雛形をコピーするスキルで作る

2026-12-30 に決定した。`dotnet-repo` に、プラグインに同梱した雛形をコピーしてプロジェクトを作るスキルを足す。最初は、アナライザーとそのテストの 2 種類にする。`dotnet new` は使わず、`dotnet new` のテンプレートにもしない。`dotnet new` の標準のひな形は、この決まりに合わせるためにほぼすべて書き直すことになったためである。

新しいアナライザーが参照する `Microsoft.CodeAnalysis.CSharp` は、使っている .NET SDK のコンパイラーが対応する最新版にする（2026-12-31 に決定）。今は 5.12.0 である。.NET SDK 10 のコンパイラー（10.0.405 で 5.9.0）では読み込まれないが、使うのは主に自分のリポジトリで、.NET SDK 11 に揃えるためである。既存のリポジトリも、同じ日に 5.12.0 に揃えた。

### テストがまだ無いテスト プロジェクトには、ダミーのテストを置く

本来テストを書くべきプロジェクトに、たまたまテストがまだ無いために CI が失敗するときや、エラーの注釈が出るときは、必ず成功するダミーのテストを 1 件置く（2026-12-24 に決定）。

- CI を通すためだけに、プロパティやオプションで回避しない。たとえば、`IsTestApplication` を `false` にしてテストの実行から外すことや、`--ignore-exit-code 8` でテストが 0 件のときの終了コードを無視することはしない。ダミーのテストのほうが、本来のテストが書かれて要らなくなったときに気づきやすく、取り除きやすいためである。
- ダミーのテストには、本来のテストを書いたら消すことをコメントに書く。

EventSourceToolkit の `GeneratedEventSource.Tests` が最初の例である（aetos382/EventSourceToolkit#5）。

### MSBuild の SDK は、Directory.Build.props の `<Sdk Name="..." />` の 1 行で読み込ませる

MSBuild の設定を SDK で配るとき、利用側は Directory.Build.props に `<Sdk Name="..." />` を 1 行書くだけにする（2026-12-22 に決定）。csproj の `Sdk` 属性は変えない。`Microsoft.NET.Sdk`、`MSTest.Sdk`、`Microsoft.Build.NoTargets` のどのプロジェクトにも効かせるためである。

`<Sdk>` 要素は、Sdk.targets も Directory.Build.props の中で読み込む（「調査で分かった事実」の「自前の MSBuild SDK を Directory.Build.props と Directory.Build.targets から読み込むとき」）。そこで、csproj のプロパティを条件にする後半は、SDK が自分の Sdk.props で `CustomAfterMicrosoftCommonTargets` に追記して、評価の終わり近くで読み込ませる。

- 利用側との取り決め：`CustomAfterMicrosoftCommonTargets` は、上書きせず、`$(CustomAfterMicrosoftCommonTargets);<ファイル>` と追記する。値には複数のファイルが入っている前提で扱う。csproj から設定するのはまれなので、この制約は受け入れる。この取り決めは、SDK が読むプロパティの名前などと同じく、SDK の公開 API として SDK の文書に書く。
- SDK は、後半が読み込まれなかったことを、Sdk.props に置いた `Target` で検出してビルドのエラーにする。取り決めを破ったときに、黙って設定が効かなくなるのを防ぐためである。

SDK は、Sdk.props と Sdk.targets を Directory.Build.props と Directory.Build.targets から `<Import ... Sdk="..." />` で別々に読み込む形にも対応させる。この形で読み込まれたときは、後半がまだ読み込まれていなければ、Sdk.targets が読み込む。Sdk.targets は、`$(MicrosoftCommonPropsHasBeenImported)` が `true` であることで、Directory.Build.targets から読み込まれたことを見分ける。`$(DirectoryBuildTargetsPath)` は、利用側が Directory.Build.targets の場所を変えるために先に設定できるので、見分けるのに使わない。この形で読み込む利用側には、上の取り決めは要らない。既定の書き方を `<Sdk Name="..." />` の 1 行にするのは、利用側に書く行が少なく、dotnet/reproducible-builds などの既存の SDK の使い方とも揃うためである。

SDK は、.NET SDK 11 以降を前提にせず、.NET SDK 10 でも動くようにする（2026-12-22 に決定）。配布するライブラリで net10.0 のサポートを残すので（「テスト プロジェクトは net11.0 にし、配布するライブラリは net10.0 のサポートを残す」）、利用側には .NET SDK 10 でビルドするリポジトリがありうるためである。

どちらの書き方でも、SDK のバージョンは global.json の `msbuild-sdks` で決める。

### msbuild-sdks の SDK は `Aetos.Build.Sdk` という 1 つのパッケージにする

2026-12-22 に、次のことを決めた。仕様は、msbuild-sdks の `Sources/Aetos.Build.Sdk/README.md` にある。

- パッケージ ID は `Aetos.Build.Sdk` にする。
- メソッドとコンストラクターは、1 行に収まっても式本体にしない。プロパティ、インデクサー、演算子、アクセサーは、1 行なら式本体にしてよい。ただし、get だけが 1 行のときに、get だけを式本体にはしない。`IDE0027` はアクセサーを 1 つずつ見て、それを勧めるので、無効にする。
- PSAsync2 にある「非同期メソッドは `Async` で終わる」の命名規則は、SDK では配らない。

SDK を作る中で、上の決定を次のように補った。

- `CustomAfterMicrosoftCommonTargets` だけでなく、`CustomAfterMicrosoftCommonCrossTargetingTargets` にも追記する。複数の TFM を持つプロジェクトの外側のビルド（`dotnet pack` など）は、後者を使うためである。上書きしないという取り決めも、両方に及ぶ。
- リポジトリの直下は、`$(DirectoryBuildPropsPath)` ではなく、global.json のあるディレクトリから求める。`Tests/Directory.Build.props` のように下位のものが直下のものを読み込む構成では、`$(DirectoryBuildPropsPath)` が下位を指すためである。

### nuget.org には、ステージしてから公開する

nuget.org に公開したパッケージは消せないので、直接 push せず、staged publishing（2026-11-17 に発表）でステージし、内容を確かめてから nuget.org で Promote する（2026-12-22 に決定）。手順は msbuild-sdks の README の「公開」にある。

- ワークフローでは `dotnet package stage push` を使う。.NET SDK 11 が要る。まだ存在しないパッケージ ID も、最初からステージできた。
- ステージ中のパッケージは、所有者でも restore できない。公開前に試すときは、GitHub のリリースに添付した nupkg をローカルのフィードに置く。
- nuget.org のユーザー名は公開情報なので、シークレットにせず、ワークフローに直接書く。
- GitHub の environment は使わない。保護ルールを付けないなら守りは増えず、公開の承認は Promote で行うためである。

### コード スタイルのアナライザーは、.NET SDK に同梱のものを使う

`Microsoft.CodeAnalysis.CSharp.CodeStyle` のパッケージは、`Aetos.Build.Sdk` で配らない（2026-12-22 に決定）。

- パッケージが .NET SDK のコンパイラーより新しいと、CS9057 の警告だけを出してアナライザーが読み込まれず、`IDE****` の診断がすべて止まる。Renovate が 5.13.0 に上げようとして分かった。コンパイラーは、.NET SDK 11.0.101 で 5.12.0、10.0.405 で 5.9.0 である。
- .NET SDK に同梱のアナライザーは、`EnforceCodeStyleInBuild` で動く。パッケージの 5.9.0 と、出る診断の種類は同じだった。

`Aetos.Build.Sdk` で、コンパイラーに読み込ませるパッケージ（アナライザーやソース ジェネレーター）を配るときは、対応する最も古い .NET SDK のコンパイラーで動くバージョンにする必要がある。

### NuGet のロックファイルは、参照の起点になるプロジェクトだけで使う

2026-12-28 に決定した。`RestorePackagesWithLockFile` は、次のどれかに当てはまるプロジェクトで有効にする。csproj ごとに書かず、`Aetos.Build.Sdk` の既定値にする。

- 実行ファイル（`OutputType` が `Exe` か `WinExe`）。`MSTest.Sdk` を使うテストは、`MSTest.Sdk` が `OutputType` を `Exe` にするので、ここに入る（`UseVSTest` を `true` にしたものは入らない）。
- `IsPackable` が `true` のもの

ほかのプロジェクトから参照されるだけのライブラリやアナライザーでは、有効にしない。そのロックファイルは、参照する側の restore では使われないためである（[NuGet のドキュメント](https://learn.microsoft.com/nuget/consume-packages/package-references-in-project-files#locking-dependencies)）。サンプルの実行ファイルでは、csproj で `false` にする。

`RestoreLockedMode` が `true` でも、ロックファイルがまだ無いプロジェクトの restore は失敗せず、ロックファイルが作られる（.NET SDK 11.0.101 で確認）。そのため、利用側が SDK を上げただけで CI が止まることはないが、ロックファイルをコミットするまでは固定されない。

ロックファイルを使っても、global.json の `rollForward` は一律には `disable` にしない。`Microsoft.DotNet.ILCompiler` や `Microsoft.NET.ILLink.Tasks` のように、.NET SDK が暗黙に足し、バージョンも .NET SDK で決まるパッケージがロックファイルに入るリポジトリだけ `disable` にする（2026-12-28 に決定）。今は BlueBlaze と RoslynTesting である。`IsAotCompatible` が `true` で net8.0 以降のプロジェクトがロックファイルを持つと、`Microsoft.NET.ILLink.Tasks` が入る。`Aetos.Build.Sdk` 0.3.0 では、パッケージにするライブラリがこれに当てはまる。PSAsync2 は `IsAotCompatible` を `false` にし、LearnAsync のライブラリはロックファイルを持たないので、どちらも当てはまらない。`latestFeature` だと、Renovate が `version` の .NET SDK でロックファイルを作り、CI がそれより新しい .NET SDK で restore して、NU1004 で失敗する（aetos382/BlueBlaze#383 で起きた）。一律に `disable` にしないのは、この Codespace には .NET SDK が 1 つしか入っておらず、`global.json` のバージョンが少しでも違うリポジトリをビルドできなくなるためである。

### 暗黙の using は一律に無効にし、MSTest も例外にしない

2026-12-28 に決定した。`Aetos.Build.Sdk` は、どのプロジェクトでも `ImplicitUsings` を `disable` にする。`MSTest.Sdk` を使うプロジェクトに `Microsoft.VisualStudio.TestTools.UnitTesting` を暗黙の using として足すのをやめ、テストのファイルにも `using` を明示する。0.1.3 までは足している。

- 暗黙の using を無効にするのは、複数の TFM を持つプロジェクトで、TFM によって暗黙の using の組が違うのを避けるためである。
- ライブラリかどうかで切り替える案は採らない。テスト プロジェクトも複数の TFM を持つことがある（BlueBlaze の `LexiconGenerator.MSBuild.Tests` は `net481;net11.0`）。
- TFM が複数あるかで切り替える案も採らない。TFM を 1 つから 2 つに増やすと暗黙の using が消え、コンパイル エラーになる。

### SBOM は付けず、IsAotCompatible はライブラリだけで既定にする

- `Microsoft.Sbom.Targets` と `GenerateSBOM` は、SDK で配らず、各リポジトリからも外す（2026-12-23 に決定）。BlueBlaze と LearnAsync では、SDK を導入するときに外す。
- `Aetos.Build.Sdk` は、`OutputType` が `Library` で、TFM が net8.0 以降のプロジェクトだけで、`IsAotCompatible` を既定で `true` にする（2026-12-28 に決定。0.3.0 から）。トリミングと AOT のアナライザーが動き、対応していないコードの多くは警告で分かるので、対応できないプロジェクトが `false` を設定する。パッケージにしないライブラリも、パッケージから参照されることがあるので対象にする。2026-12-23 には、対応を確かめていないアセンブリにもトリミングできるという印が付くので既定値にしないと決めていたが、見直した。0.1.1 までは、実行ファイルとテストも含めて既定で `true` になる。
- PSAsync2 は、コマンドレットの型をリフレクションで調べていて IL2070 が出るので、csproj で `false` にする。EventSourceToolkit、BlueBlaze、Logora の Directory.Build.targets にあった同じ設定は、SDK を 0.3.0 に上げるときに消す。実行ファイルは対象から外れるが、BlueBlaze の CLI では `PublishAot` によって AOT とトリミングのアナライザーが動く。

### Roslyn の更新は automerge せず、Renovate の設定は共有 preset に揃える

2026-12-23 に決定した。きっかけは、aetos382/BlueBlaze#540 で `Microsoft.CodeAnalysis.CSharp` が 5.13.0 に上がり、`main` のビルドが壊れたことである。

- Roslyn のパッケージは、それを含む .NET SDK より先に公開される。コンパイラーより新しい Roslyn を参照するアナライザーやソース ジェネレーターは読み込まれない（CS9057）。このため、renovate-presets の `presets/dotnet` で、Roslyn を別のプル リクエストに分け、automerge しない。マージしてよいのは、CI が成功していて、Roslyn の版が .NET SDK の `CompilerApiVersion`（11.0.101 では 5.12）以下のときである。
- `allowedVersions` で上限を書く方法は採らない。.NET SDK を上げるときに、上限を外し忘れるおそれがあるためである。ビルドで検査する案は、aetos382/msbuild-sdks#10 に記録した。
- `presets/default` で `platformAutomerge` を `false` にする。GitHub の自動マージ機能は必須のステータス チェックしか待たないので、必須のチェックがないリポジトリでは、CI の結果を待たずにマージされる。#540 は、CI の開始から 6 秒後にマージされていた。
- BlueBlaze の `renovate.json` は、共有 preset（default、devcontainer、dotnet）を使う形に切り替えた。ほかの大文字のリポジトリには、まだ `renovate.json` がない。

### ロックファイルでの固定は、CI の検査ではなく Actions のポリシーで守る

2026-12-24 に決定した。ワークフローを `.github/workflows/actions.lock` に載せることは、GitHub の Actions のポリシーの「Require lockfile」で守る。aetos382/actions の `verify-actions-lock` action と、同じ名前の pre-commit hook、ハーネスのリポジトリの CI の `actions-lock` ジョブは使わず、消す。

- ロックファイルに載っているワークフローは、ポリシーが無くても、`uses` がロックファイルと食い違えば実行時に失敗する。載っていないワークフローは、ポリシーが無ければ、固定されないまま動く（[Workflow dependency lockfiles](https://docs.github.com/en/actions/concepts/security/workflow-dependency-lockfiles)）。どちらもドキュメントの記述で、実際にずらして確かめてはいない。
- `release.yml` のようにプル リクエストで動かないワークフローのずれは、実行するまで分からない。これは受け入れる。
- `gh-actions-lock` のバージョンが `renovate.json` と `.devcontainer/versions.sh` で一致していることの検査も、`actions-lock` ジョブと一緒になくなる。Renovate が 1 つのプル リクエストで両方を更新するので、これも受け入れる。
- ポリシーを Active にすると、ロックファイルに載っていないワークフローは止まる。BlueBlaze の `build-failure-analysis.lock.yml`（`gh aw` の生成物で、コミット ハッシュで固定している）は載せていないので、対象から外す。再利用可能ワークフローは、呼び出し先のリポジトリのロックファイルに載っている必要がある。
- Evaluate は、ドキュメントでは GitHub Enterprise Cloud だけの機能とされている。個人のリポジトリの設定画面でも選べるが、働くかは確かめていない。

## 調査で分かった事実

### 配下に clone しても、親ディレクトリの設定は C# のビルドに混ざらない

global.json を持つ 7 リポジトリはどれも、`.editorconfig` が `root = true` である。Directory.Build.props、Directory.Build.targets、Directory.Packages.props を自分の直下に持ち、親を import していない。`NuGet.config` では `<clear />` している。このリポジトリの直下に NuGet.config や Directory.Build.rsp を置かなければ、混ざらない。

### Claude Code が配下のリポジトリから読み込むもの

作業ディレクトリ配下の CLAUDE.md と `.claude/rules/` は、そのディレクトリのファイルを Read、Write、Edit したときに読み込まれる。配下のリポジトリの `.claude/settings.json` と agents は読み込まれない（[公式ドキュメント](https://code.claude.com/docs/en/memory)）。

### VS Code のソース管理ビュー

VS Code が Git リポジトリを探すのは、既定では深さ 1 までである。既定で除外されるのは `node_modules` だけなので、gitignore していても各リポジトリが表示される。`repos/<名前>` は深さ 2 なので、`.vscode/settings.json` で `git.repositoryScanMaxDepth` を 2 にしている。

### Codespaces のトークンが届く範囲

Codespaces の `GITHUB_TOKEN` が届くのは、既定ではそのリポジトリだけである。`customizations.codespaces.repositories` に書くと、作成時に承認を求められたうえで、他のリポジトリにも届く。public のリポジトリは、読むだけなら権限がなくても clone できる。prebuild 中のトークンで他のリポジトリを clone できるかは確かめていないので、clone は post-create で行っている。

### C# Dev Kit がロックファイルを書き換える

C# Dev Kit は、`repos/` の下のプロジェクトを `/tmp` の一時的なソリューションにまとめて、自動で restore する。その結果、`packages.lock.json` に意図しない差分が出る（2026-12-23 に確かめた）。そのため、この集約リポジトリでは、C# Dev Kit も C# の拡張機能（`ms-dotnettools.csharp`）も入れない（2026-12-23 に決定）。C# の拡張機能にも自動 restore があり、ビルドとテストは `dotnet` コマンドで行うので、なくても困らないためである。リポジトリを単独で開くときは、そのリポジトリの `.slnx` から restore されれば起きないので、どちらも使ってよい。

- global.json の `msbuild-sdks` は、ソリューションから restore するときは、ソリューションの場所から上に向かって探される。`/tmp` のソリューションからは、各リポジトリの global.json が見つからない。
- `Aetos.Build.Sdk` が見つからないと、restore はエラーにせず、読み込まないまま進む。中央管理が無効になり、NU1015 で失敗して、ロックファイルが空の内容で上書きされる。外側に置いたソリューションからの `dotnet restore` で再現した。リポジトリの中の `.slnx` から restore すれば起きない。
- `<Sdk Name="Aetos.Build.Sdk" Version="0.1.1" />` のようにバージョンを直接書けば、外側から restore しても起きない。ただし、各リポジトリの書き方は変えず、C# Dev Kit を外して避ける。

### 各リポジトリの Git hook

`.gitconfig` で Config-based hooks を定義しているリポジトリは、次のとおりである（2026-12-24 時点）。

- block-commit-to-main：Logora、actions、agent-plugins、devcontainer-features、dotfiles、msbuild-sdks、renovate-presets
- lint-staged：BlueBlaze（`npx lint-staged` なので、npm の依存パッケージが要る）

PSAsync2 と BlueBlaze には、`merge "ours"` の定義もある。EventSourceToolkit、LearnAsync、RoslynTesting、roslyn-skills には `.gitconfig` がない。

### 自前の MSBuild SDK を Directory.Build.props と Directory.Build.targets から読み込むとき

2026-12-22 に、ローカルのフィードに置いた試験用の SDK で確かめた（.NET SDK 11.0.101）。

- Directory.Build.props に `<Sdk Name="..." />` と書くと、Sdk.props だけでなく Sdk.targets も、Directory.Build.props の中で読み込まれる。Sdk.targets からは、csproj の本体で設定する `TargetFramework` などのプロパティが見えない。
- Directory.Build.props に `<Import Project="Sdk.props" Sdk="..." />`、Directory.Build.targets に `<Import Project="Sdk.targets" Sdk="..." />` と分けて書くと、Sdk.targets から csproj のプロパティが見える。バージョンは、どちらの書き方でも global.json の `msbuild-sdks` から決まる。
- SDK の Sdk.props で設定した `UseArtifactsOutput` と `ArtifactsPath` は、Directory.Build.props に直接書いたときと同じように効く。SDK の中の `$(MSBuildThisFileDirectory)` はパッケージの中を指すので、リポジトリの直下は `$(DirectoryBuildPropsPath)` から求める。

`<Sdk Name="..." />` の 1 行だけで、SDK の後半を csproj の本体より後に読み込ませることもできる。SDK の Sdk.props で、後半のファイルを `CustomAfterMicrosoftCommonTargets` に追記する（`$(CustomAfterMicrosoftCommonTargets);<後半のファイル>`）。これは dotnet/msbuild#4222 で MSBuild のメンテナーが勧めている方法である。2026-12-22 に、次のことを確かめた。

- `Microsoft.NET.Sdk`、`MSTest.Sdk`（4.5.2）、`Microsoft.Build.NoTargets`（3.7.134）のどのプロジェクトでも、後半のファイルから csproj のプロパティが見える。
- それより前に別の仕組みが `CustomAfterMicrosoftCommonTargets` に入れていた値も、読み込まれ続ける。セミコロン区切りの値に対する `Exists(...)` の条件も通る。元の値を退避して自前のファイルから読み込む書き方でも、同じ結果になる。
- SDK が値を設定すると、空のときだけ入る既定のパス（`$(MSBuildExtensionsPath)\v$(MSBuildToolsVersion)\Custom.After.Microsoft.Common.targets`）は入らなくなる。

`<Sdk>` 要素が、書いたファイルの先頭と末尾に読み込みを差し込むのは、設計どおりの挙動として扱われている。dotnet/msbuild#4249 で、MSBuild のメンテナーは `<Sdk>` 要素をプロジェクト ファイル本体でだけ使うよう勧めている。同じ issue に、Directory.Build.props と Directory.Build.targets で `<Import ... Sdk="..." />` を分けて書く回避策がある。

プロジェクト側でも `CustomAfterMicrosoftCommonTargets` を設定したときの結果は、次のとおりである（2026-12-22 に確かめた）。

- csproj で上書きすると、SDK の後半は読み込まれない。コマンド ラインの `-p:` で渡したときも同じである。Directory.Build.props で `<Sdk>` 要素より後に上書きしたときも、`<Sdk>` 要素が Sdk.props をファイルの先頭に差し込むので、同じになる。
- csproj で `$(CustomAfterMicrosoftCommonTargets);<ファイル>` と追記すれば、SDK の後半もプロジェクトのファイルも読み込まれる。
- Directory.Build.targets で設定した値は、`CustomAfterMicrosoftCommonTargets` を読み込む時点より後に評価されるので、効かない。SDK の有無に関わらない。
- 読み込まれなかったことは、SDK の Sdk.props に置いた `Target`（`BeforeTargets="PrepareForBuild"`）で、後半のファイルが設定する印のプロパティを確かめれば、ビルドのエラーにできる。`Target` は評価が終わってから動くためである。

Sdk.props と Sdk.targets を別々に読み込む形で、Sdk.targets に後半の予備の読み込みを持たせたときの結果は、次のとおりである。.NET SDK 11.0.101 と 10.0.405 の両方で確かめ、結果は同じだった（2026-12-22）。

- Microsoft.Common.targets は、Microsoft.Common.CurrentVersion.targets（末尾で `CustomAfterMicrosoftCommonTargets` を読み込む）を読み込んだあとで、Directory.Build.targets を読み込む。そのため、Directory.Build.targets から読み込まれた Sdk.targets は、その時点で後半が読み込まれたかどうかが分かる。`MicrosoftCommonPropsHasBeenImported` は、Microsoft.Common.props が Directory.Build.props を読み込んだ後で設定するので、Directory.Build.props の中で読み込まれた場合と見分けられる。
- この形では、利用側が csproj や `-p:` で `CustomAfterMicrosoftCommonTargets` を上書きしても、後半は Sdk.targets から読み込まれ、利用側のファイルも読み込まれる。後半はどの場合も 1 回だけ読み込まれ、MSB4011 の警告は出ない。`MSTest.Sdk` と `Microsoft.Build.NoTargets` のプロジェクトでも同じである。
- 同じ SDK を `<Sdk Name="..." />` の 1 行で読み込んだときは、上書きすると後半は読み込まれず、検査用の `Target` がビルドを止める。Sdk.targets は Directory.Build.props の中で読み込まれ、そのときは `MicrosoftCommonPropsHasBeenImported` が空なので、予備の読み込みは働かない。

SDK のバージョンは、どちらの書き方でも、global.json の `msbuild-sdks` に書いたものが使われる。2 つのバージョンを置いたフィードで、global.json を書き換えると、Sdk.props も Sdk.targets も書いたバージョンのものに切り替わった。`msbuild-sdks` に書かないと、SDK を解決できないエラーでビルドが止まる。.NET SDK 11.0.101 と 10.0.405 の両方で確かめた（2026-12-22）。

この節のうち、上の 2 つの段落より前の結果は、.NET SDK 11.0.101 でだけ確かめている。

試験用の SDK を同じ ID とバージョンで作り直すと、NuGet のキャッシュ（`~/.nuget/packages`）に残った前の中身が使われる。試すときは、ID を変えるか、キャッシュからそのパッケージを消す。

### MSBuild SDK から item を配るとき

2026-12-22 に確かめた（最初の 2 つは .NET SDK 11.0.101、最後の 1 つは 11.0.101 と 10.0.405）。

- `GlobalPackageReference` と `GlobalAnalyzerConfigFiles` は、`CustomAfterMicrosoftCommonTargets` で読み込むファイルに置くと、黙って無視される。Sdk.props に置けば効く。MSBuild はすべてのプロパティを決めてから item を評価するので、Sdk.props に置いた item でも、`TargetFrameworkIdentifier` のように後で決まるプロパティを条件にできる。
- SDK の `GlobalPackageReference` のバージョンは、リポジトリの Directory.Packages.props に `<GlobalPackageReference Update="..." Version="..." />` と書いて上書きできる。
- .NET SDK 10 で `Microsoft.CodeAnalysis.CSharp.CodeStyle` 5.9.0 を使っても、コンパイラーのバージョンの警告は出ない。
