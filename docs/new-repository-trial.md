# 新規リポジトリの立ち上げの試行

MetaAnalyzers を、ハーネスだけで新規の .NET リポジトリを立ち上げられるかを測る試験として使う。ハーネスで足りずに手作業になったことを、ここに記録する。直すのは MetaAnalyzers ではなく、ハーネスの側である。

## 立ち上げ（2026-12-30）

### ハーネスだけでできたこと

- 直下の設定ファイル（`.editorconfig`、`.gitattributes`、`.gitignore`、`NuGet.config`、`global.json`、`renovate.json`、`Directory.Build.props`、`Directory.Packages.props`、`LICENSE`）は、`dotnet-repo` の `setup` スキルのテンプレートから作れた。
- ビルドの設定は、`Aetos.Build.Sdk` の既定値だけで足りた。`Directory.Build.props` に独自の設定は要らず、警告 0 でビルドできた。
- パッケージのメタデータ、README の同梱、ロックファイルは、SDK の設定だけで決まりどおりになった。
- CI のテストは、`aetos382/actions/dotnet-test` を呼ぶだけで済んだ。

### 手作業になったこと

| # | 手作業 | 関係するハーネス |
| --- | --- | --- |
| 1 | この Codespace には `dotnet-repo` プラグインが入っていないので、スキルを起動できず、手順書を読んで手で実行した | このリポジトリの `.claude/settings.json` |
| 2 | `global.json` の `msbuild-sdks` に `MSTest.Sdk` を足し、バージョンを調べて書いた | `setup` のテンプレート |
| 3 | `dotnet new` で作った csproj とテストのひな形を、ほぼすべて書き直した。`ImplicitUsings` が有効、`Version` が CPM と食い違う、MSTest が `MSTest.Sdk` でない、BOM が付く、不要なサンプルのファイルができる、という違いがある | 担当するものが無い |
| 4 | アナライザーの DLL を `analyzers/dotnet/cs/` に入れる `None` の項目を、csproj に手で書いた | `Aetos.Build.Sdk`（`IsRoslynComponent` の設定） |
| 5 | `Microsoft.CodeAnalysis.CSharp` の参照に、`PrivateAssets` と `ExcludeAssets` を手で書いた | 同上 |
| 6 | `Microsoft.CodeAnalysis.CSharp` のバージョンに、最新でない 5.9.0 を手で選んだ。使う .NET SDK の Roslyn より新しくできないためである | 担当するものが無い |
| 7 | CI のワークフロー（`ci.yml`）を ResxSourceGenerator から写した。中身は 1 文字も変えていない | 担当するものが無い（`dotnet-repo` は配らないと決めている） |
| 8 | `main` へのコミットを止めるフック（`.gitconfig`、`.githooks/`）を ResxSourceGenerator から写し、`include.path` を手で設定した | 担当するものが無い（.NET に固有でないので、`dotnet-repo` は配らないと決めている） |
| 9 | 必ず成功するダミーのテストを手で書いた | 担当するものが無い |
| 10 | `renovate.json` の `ghActionsLock` は `actions.lock` があるときだけ書く決まりだが、新規のリポジトリでは CI より先に `setup` を実行するので、まだ無い。後で要ると分かっていたので、先に書いた | `setup` の手順 |
| 11 | `dotnet package add` が、`Directory.Packages.props` の末尾の改行を消した | .NET SDK |

リリース用のワークフロー（`release.yml`、`publish.yml`）は、まだ作っていない。これも、今は ResxSourceGenerator から写すしかない。

GitHub の設定（Renovate の App、Dependabot、ruleset、Actions のポリシー）は、ユーザーが手で行う。まだ確かめていない。
