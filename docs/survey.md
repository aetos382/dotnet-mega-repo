# 大文字のリポジトリの設定の見比べ

[tasks.md](tasks.md) の「情報収集」の結果をまとめる。2026-12-22 時点の各リポジトリの `main` を見た。共通化の候補を見定める材料であり、何を共通化するかはまだ決めていない。

対象は BlueBlaze、EventSourceToolkit、LearnAsync、Logora、PSAsync2、RoslynTesting の 6 つである。以下では、いちばん素直な形をしている EventSourceToolkit を基準にして、違いを挙げる。

## 全体の傾向

6 つとも同じ雛形から作られていて、ファイルの構成が揃っている。直下に `.editorconfig`、`.globalconfig`、`Directory.Build.props`、`Directory.Build.targets`、`Directory.Packages.props`、`NuGet.config`、`global.json`、`.gitattributes`、`.gitignore` を持ち、テスト プロジェクトの置き場（`Tests/`、Logora だけ `tests/`）に `Directory.Build.props` と `Directory.Build.targets` を持つ。

雛形を写したあと、リポジトリごとに手が入っている。直した箇所が他のリポジトリに戻っていないものと、バージョンがずれたまま止まっているものがある。共通化すると、この 2 つが片付く。

## Directory.Build.props（直下）

### 6 つで同じもの

`LangVersion`（LearnAsync だけ `preview`、他は `14`）を除いて、次の設定は 6 つとも同じである。

- `Nullable` を `enable`、`ImplicitUsings` を `disable`
- `UseArtifactsOutput` を `true`、`ArtifactsPath` を直下の `artifacts`
- `DebugType` を `portable`、`CheckForOverflowUnderflow` を `true`
- `GenerateDocumentationFile` を `true`
- `AnalysisLevel` を `latest-all`、`WarningLevel` を `9999`、`EnforceCodeStyleInBuild` を `true`、`TreatWarningsAsErrors` を `false`
- `DefaultItemExcludesInProjectFolder` に `packages.lock.json`、`TestResults/**`、`*.lscache`、`DefaultItemExcludes` に `*.log`、`*.binlog`
- `IsPackable` を `false`（パッケージにするプロジェクトだけで `true` にする）
- `NuGetAuditMode` を `all`
- `DisableImplicitNuGetFallbackFolder` と `DisableImplicitLibraryPacksFolder` を `true`
- `CI` が `true` のとき `ContinuousIntegrationBuild` を `true`

### リポジトリごとに違うもの

- `Company` を `aetos` にしているのは BlueBlaze、LearnAsync、PSAsync2 だけである。
- `AutomaticallyUseReferenceAssemblyPackages` を `false` にしているのは、Logora 以外の 5 つである。BlueBlaze と PSAsync2 は、代わりに `Microsoft.NETFramework.ReferenceAssemblies` を `GlobalPackageReference` で入れている（後述）。
- `RestorePackagesWithLockFile` を直下で `true` にしているのは Logora だけである。他は、csproj ごとに書いている（書いていないプロジェクトもある）。
- `JetBrains.Annotations` を `PackageReference`（`PrivateAssets="all"`）で入れているのは Logora、PSAsync2、RoslynTesting の直下と、LearnAsync の `Sources/` である。PSAsync2 のコメントに、`GlobalPackageReference` では `IncludeAssets` に `compile` が入らず属性を参照できないため、と理由がある。
- BlueBlaze だけが、`AssemblyName` と `RootNamespace` に `BlueBlaze.` を前置きし、`RuntimeIdentifiers` を並べ、`BeforeMicrosoftNETSdkTargets` で自前の targets（NativeAOT のツール パッケージ用）を差し込んでいる。

## Directory.Build.targets（直下）

### 6 つで同じもの

- `CLSCompliant` プロパティを `System.CLSCompliantAttribute` にする。
- `RestorePackagesWithLockFile` と `ContinuousIntegrationBuild` がどちらも `true` のとき、`RestoreLockedMode` を `true` にする。
- `IsPackable` が `true` のとき、`Copyright`、`PackageReadmeFile`（直下の README.md を同梱）、`PackageLicenseExpression`（`BSD-2-Clause-Patent`）、`PublishRepositoryUrl`、`PackageProjectUrl`、`IncludeSymbols` を設定する。`IncludeSymbols` が `true` なら `snupkg` と `EmbedUntrackedSources`。

`PackageProjectUrl` はリポジトリ名だけが違う。SDK にするなら、リポジトリの URL から組み立てるか、各リポジトリで指定してもらう形になる。

### リポジトリごとに違うもの

- `IsAotCompatible` を net8.0 以降で既定 `true` にするのは、PSAsync2 以外の 5 つである。
- `IsRoslynComponent` が `true` のときに `EnforceExtendedAnalyzerRules`、`DevelopmentDependency`、`IncludeBuildOutput` を `false`、`SuppressDependenciesWhenPacking` を設定するのは、Logora 以外の 5 つである（Logora にはまだプロジェクトがない）。
- `Authors` を `aetos` にしているのは EventSourceToolkit、Logora、RoslynTesting だけである。
- `GeneratePackageOnBuild`（Release で既定 `true`）は BlueBlaze と LearnAsync、`GenerateSBOM`（Release で既定 `true`）は BlueBlaze、LearnAsync、PSAsync2 にある。
- `UsePolyfills` が `true` のとき直下の `Polyfills/**/*.cs` をリンクで取り込む仕組みが、BlueBlaze と LearnAsync にある。LearnAsync には `Polyfills/` が無く、使われていない。EventSourceToolkit と PSAsync2 は、代わりに `Aetos.CSharpPolyfills` パッケージを参照している（バージョンは 0.2.1 と 0.1.2）。このパッケージは csharp-polyfills（ハーネス）のもので、BlueBlaze の `Polyfills/` にあるファイルをすべて含み、さらに `CollectionBuilderAttribute`、`EnumerableExtensions`、`MaybeNullWhenAttribute`、`NotNullWhenAttribute` を持つ（2026-12-22 時点の 0.2.1）。C# 14 未満と SDK 10 未満ではエラーを出す targets も同梱している。
- PSAsync2 だけが `*.resx` の `ClassName` を `$(RootNamespace).<ファイル名>` にしている（ResxSourceGenerator 用）。
- Logora だけが、`RootNamespace` を空なら `AssemblyName` にしている。

## テスト プロジェクト

- 6 つとも、テスト プロジェクトは `MSTest.Sdk` で、`global.json` の `test.runner` を `Microsoft.Testing.Platform` にしている。`MSTest.Sdk` のバージョンは 4.3.2、4.3.3、4.4.0、4.5.2 とばらばらである。
- テストの `Directory.Build.targets` は 6 つとも同じで、`MSTest.Sdk` を使い `MSTestImplicitUsings` が `false` でなければ `Microsoft.VisualStudio.TestTools.UnitTesting` を `Using` に足す。
- テストの `Directory.Build.props` の `NoWarn` は、基準が `CS1591;CA1515;CA1707` である。BlueBlaze と PSAsync2 は `CS1591` を外している。PSAsync2 の `Tests/.editorconfig` には、`.globalconfig` で `CS1591` を `suggestion` にしているので `NoWarn` に書いても効かない、とあり、`Tests/.editorconfig` で `none` にしている。
- PSAsync2 は、テストの `.editorconfig` で、非同期メソッドの `Async` サフィックスを求める命名規則を無効にしている（テスト メソッドに日本語の名前を付けるため）。IDE で効かせるための書き方の注意も、コメントに残っている。
- PSAsync2 は `EnableMicrosoftTestingExtensionsGitHubActionsReport` を `true` にし、`TPEXP` を `NoWarn` に足している。

## Directory.Packages.props

- 6 つとも `ManagePackageVersionsCentrally` を `true` にしている。`CentralPackageTransitivePinningEnabled` も `true` である。
- 6 つとも、`Microsoft.CodeAnalysis.CSharp.CodeStyle` を `GlobalPackageReference` で入れている。バージョンは 5.6.0（LearnAsync、PSAsync2）と 5.9.0 に分かれている。
- `Microsoft.Sbom.Targets` を `GlobalPackageReference` で入れているのは BlueBlaze（4.1.13）、LearnAsync（4.1.5）、PSAsync2（4.1.5）である。
- `Microsoft.NETFramework.ReferenceAssemblies` を `.NETFramework` のときだけ `GlobalPackageReference` で入れているのは BlueBlaze、LearnAsync、PSAsync2 である。
- `Microsoft.CodeAnalysis.ResxSourceGenerator`（5.0.0-1.25277.114）を `GlobalPackageReference` で入れているのは EventSourceToolkit と RoslynTesting である。
- Renovate の設定（`renovate.json`）を持つのは BlueBlaze だけである。他の 5 つでバージョンがずれているのは、これが理由と見られる。

## NuGet.config

6 つとも同じで、`packageSources` と `packageSourceMapping` と `fallbackPackageFolders` を `clear` し、nuget.org だけを使う。BlueBlaze だけが dnceng の `dotnet-tools` フィードを足している。

## .editorconfig

基準は `root = true`、全ファイルで UTF-8、LF、インデント 2、末尾の改行あり、行末の空白を除く、`*.cs` だけインデント 4、ロックファイル（`**/*{.-}lock.json`）を `generated_code` にして書式の指定を外す、である。

- BlueBlaze と PSAsync2 は、`*.cs` にスペル チェック（`spelling_*`、除外辞書は `exclude.dic`）を足し、ロックファイルの `generated_code` を外している。
- Logora は、PowerShell のスクリプトをインデント 4 に、`*.md` で行末の空白を残すように、ロックファイルのパターンを `*-lock.json` にし、インデントの指定も外している。

## .globalconfig

基準の内容は次のとおりである。

- `var` を常に使う。`this.` の修飾を求める。ファイル スコープの名前空間。`using` のグループを空行で分ける。式本体は 1 行に収まるときだけ（演算子、プロパティ、インデクサー、アクセサー）。
- `dotnet_analyzer_diagnostic.severity = warning` で全体を警告にし、`CS1591`、`CA1852`、IDE の 20 ほどの規則を個別に `suggestion`、`silent`、`none` に下げる。
- 命名規則：型と名前空間、プライベートでないメンバー、static readonly フィールド、定数は PascalCase。インターフェイスは `I`、型パラメーターは `T` で始める。パラメーターとローカル変数は camelCase。プライベートなフィールドは `_` で始まる camelCase。

違いは次のとおりである。

- Logora と RoslynTesting は基準と同じである。LearnAsync は `IDE0047` の行が無いだけである。
- BlueBlaze と PSAsync2 は、式本体の指定が無く、`IDE0022`〜`IDE0027` と `IDE0047`、`IDE0200` の扱いが違う（`IDE0025`〜`IDE0027` を `none` にしている）。
- PSAsync2 は、`CA1062` の null 検証メソッドに `ArgumentNullException.ThrowIfNull` を登録している。`PSA1012`（自前のアナライザー）を `silent` にしている。命名規則に「非同期メソッドは `Async` で終わる」を足している。
- 基準の「プライベートでないメンバーは PascalCase」の規則は、`symbols` に未定義の `non_private_members` を指しているので、効いていない。PSAsync2 だけが、定義済みの `members` を指すように直している。ただし、Roslyn の既定の命名規則がメソッドなどに PascalCase を求め、`dotnet_analyzer_diagnostic.severity = warning` で警告に上がるので、基準のままでも public なメソッドの名前が小文字で始まれば `IDE1006` の警告が出る（2026-12-22 に使い捨てのプロジェクトで確認）。

## .gitattributes と .gitignore

- `.gitattributes` の基準は、`* text=auto eol=lf`、`.editorconfig` と `.globalconfig` を `diff=ini`、`*.md` と `*.cs` に diff ドライバー、ロックファイルを `linguist-generated=true merge=ours` である。BlueBlaze と PSAsync2 は `*.sh` と `.github/workflows/*.lock.yml` を足している。Logora はロックファイルを `-text` にしていて、`merge=ours` を使っていない。
- `.gitignore` の基準は、`/artifacts/`、`bin/`、`obj/`、`TestResults/`、`launchSettings.json`、`*.user`、`*.local.*`、`*.log`、`*.binlog`、`.vs/`、`[Tt]emp/` である。違いは、BlueBlaze の `node_modules/`、Logora の `.claude-home/`、PSAsync2 の `.idea/` だけである。

## CI（GitHub Actions）

CI を持つのは BlueBlaze（`test.yml` ほか）、Logora（`ci.yml`）、PSAsync2（`ci.yml`、`release.yml`）の 3 つで、EventSourceToolkit、LearnAsync、RoslynTesting には無い。

3 つとも `actions/setup-dotnet` に `global-json-file: global.json` を渡し、`dotnet build` と `dotnet test` を流す点は同じである。その先はばらばらである。

- カバレッジの集計：BlueBlaze は `dotnet-coverage merge` と irongut/CodeCoverageSummary、PSAsync2 は ReportGenerator、Logora は集計していない。
- テスト結果の表示：BlueBlaze は TRX と EnricoMi/publish-unit-test-result-action、PSAsync2 は `--report-gh`（GitHubActionsReport 拡張）。
- 警告の扱い：Logora は警告を数えてジョブのサマリーに書く（`eng/summarize-warnings.sh`）。
- binlog を artifact に上げるのは 3 つとも同じだが、条件（失敗時だけか、常にか）が違う。

共通の action（`actions` リポジトリ）にまとめる候補になる。

## エージェント向けの文書

- CLAUDE.md を持つのは BlueBlaze（`.claude/CLAUDE.md` と `Generators/CLAUDE.md`、`.claude/rules/` に 2 つ）と Logora（`CLAUDE.md`、`AGENTS.md`、`.github/copilot-instructions.md`、`.github/instructions/` に 3 つ）である。EventSourceToolkit はスキルを 1 つ持つだけで、LearnAsync、PSAsync2、RoslynTesting は何も持たない。
- C# のビルドの約束事として複数のリポジトリで共有できそうな記述は、次のとおりである。
  - BlueBlaze の `.claude/rules/dotnet.md`：プロジェクトやパッケージ参照の操作は `dotnet` コマンドで行い、csproj や Directory.Packages.props を直接書き換えない。
  - Logora の `AGENTS.md` の「ビルドとテスト」「エラーと警告」「コーディング規約」「テスト」と、`.github/instructions/csharp.instructions.md`、`tests.instructions.md`：中央管理のパッケージ バージョン、ロックファイルと `RestoreLockedMode`、警告を放置しないこと、抑制には理由を書くこと、`ImplicitUsings` が無効なこと、`this.` の修飾、XML ドキュメント コメント、テストの `CancellationToken` の扱いなど。この多くは、上で見た共通の設定を前提にしている。
- ユーザー個人の作業の好みに当たる記述（Renovate の issue を閉じるキーワードで参照しない、「投げる」と書かない、テストの `CancellationToken` の扱いなど）は、すでに dotfiles のユーザー スコープの CLAUDE.md と重なっている。
- Logora の `CLAUDE.md` の役割、レビューとテストの分担、ADR の書き方、環境の節は、Logora 固有である。

## 共通化の候補

上の結果から、共通化の候補を挙げる。どれを、どの形で実装するかは未決定である。

1. msbuild-sdks の MSBuild SDK にする候補
   - 直下の Directory.Build.props の「6 つで同じもの」と、Directory.Build.targets の「6 つで同じもの」。
   - `IsAotCompatible`、`IsRoslynComponent` のときの設定、パッケージのメタデータ（`Authors`、`Company` を含む）、`GenerateSBOM`。リポジトリごとの差は、直したものが戻っていないだけに見えるので、揃える方向で決められる。
   - テストの props と targets（`MSTest.Sdk` の `Using`、`NoWarn`）。
   - `.globalconfig`。MSBuild SDK から `GlobalAnalyzerConfigFiles` で配れる。PSAsync2 で直した命名規則を基にできる。
   - `CodeStyle` などの `GlobalPackageReference` とそのバージョン。中央管理のパッケージ バージョンと SDK の組み合わせ方は、調べる必要がある。
2. SDK にしにくいもの
   - `.editorconfig`、`.gitattributes`、`.gitignore`、`NuGet.config`、`global.json`。リポジトリの直下にファイルとして要るので、テンプレート（`dotnet new` のテンプレートなど）で配るか、写す方式になる。
3. actions の候補
   - .NET のビルド、テスト、カバレッジの集計、binlog の保存をまとめた composite action。
4. agent-plugins の候補
   - BlueBlaze の `.claude/rules/dotnet.md` と、Logora の `AGENTS.md` の C# のビルドとテストの約束事。共通の設定と対になる記述なので、正本を msbuild-sdks の文書に置く案（[tasks.md](tasks.md)）と合う。
