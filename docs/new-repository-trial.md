# 新規リポジトリの立ち上げの試行

MetaAnalyzers を、ハーネスだけで新規の .NET リポジトリを立ち上げられるかを測る試験として使う。ハーネスで足りずに手作業になったことを、ここに記録する。直すのは MetaAnalyzers ではなく、ハーネスの側である。

評価の前提は、新規のリポジトリ 1 つだけをワークスペースとして開くことである（2026-12-30 に決定）。この集約リポジトリの設定や、別のリポジトリの clone に頼ってできたことは、できたことに数えない。

## 立ち上げ（2026-12-30）

### ハーネスだけでできたこと

- 直下の設定ファイル（`.editorconfig`、`.gitattributes`、`.gitignore`、`NuGet.config`、`global.json`、`renovate.json`、`Directory.Build.props`、`Directory.Packages.props`、`LICENSE`）は、`dotnet-repo` の `setup` スキルのテンプレートから作れた。
- ビルドの設定は、`Aetos.Build.Sdk` の既定値だけで足りた。`Directory.Build.props` に独自の設定は要らず、警告 0 でビルドできた。
- パッケージのメタデータ、README の同梱、ロックファイルは、SDK の設定だけで決まりどおりになった。
- CI のテストは、`aetos382/actions/dotnet-test` を呼ぶだけで済んだ。

### 手作業になったこと

| # | 手作業 | 関係するハーネス |
| --- | --- | --- |
| 1 | この集約リポジトリの Codespace には `dotnet-repo` プラグインが入っていないので、スキルを起動できず、手順書を読んで手で実行した | 下の「1 リポジトリだけを開くと足りないもの」 |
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

### 直している途中のもの（2026-12-30）

- 2、7、10：`dotnet-repo` の `setup` で、`global.json` に `MSTest.Sdk` を入れ、`ci.yml` を配り、`gh actions-lock` を実行するようにした（aetos382/agent-plugins#104）。雛形から作った `ci.yml` は、コメントの言語を除いて MetaAnalyzers のものと一致し、ロックファイルも一致した。
- 4：`Aetos.Build.Sdk` 0.4.0 で自動にした（aetos382/msbuild-sdks#20）。サテライト アセンブリも入る。手書きの `None` が残っていると NU5118 の警告が出るので、SDK を上げるときに消す。
- 8：`setup` で、フックの定義と、dev container の作成時の登録を配る（aetos382/agent-plugins#105）。
- 5：`PrivateAssets` と `ExcludeAssets` は、書かなくてもよいと分かった。消しても、パッケージに依存関係は出ず、警告も出ない。ハーネスで直すことは無い。

- 3、6、9：`dotnet-repo` に、雛形をコピーしてプロジェクトを作る `add-project` スキルを足した（aetos382/agent-plugins#106）。csproj とダミーのテストは雛形にあり、`Microsoft.CodeAnalysis.CSharp` のバージョンは、使う .NET SDK のコンパイラー以下で最も新しいものを選ぶ。空のリポジトリに手順どおり適用し、警告 0 でのビルド、テスト、パッケージの作成が成功した。
- 11：`add-project` は `dotnet package add` を使わず、`Directory.Packages.props` に直接書く。

### 1 リポジトリだけを開くと足りないもの

MetaAnalyzers の作業では、次のものをこの集約リポジトリの設定に頼っていた。MetaAnalyzers だけを開くと、どれも無い。dev container、`.claude/settings.json`、フックの登録は、`dotnet-repo` の `setup` で配ると決めた（2026-12-30、aetos382/agent-plugins#105）。

- dev container の定義。.NET SDK、`gh`、Claude Code などの導入と、Codespaces のトークンの権限が書いてある。
- `.claude/settings.json`。使うプラグインの有効化と、ロックファイルの手編集の禁止が書いてある。`dotnet-repo` と `roslyn-analyzer` は、この集約リポジトリでも有効にしていない。
- フックの登録（`include.path` の設定）。この集約リポジトリの `post-create.sh` が、`repos/` の下のリポジトリに対して行っている。
- 雛形の代わりにした ResxSourceGenerator の clone（7、8 番と、リリース用のワークフロー）。

最初の 1 回は、リポジトリに何も無い状態から `dotnet-repo` を起動する必要がある。そのために、dotfiles のユーザー スコープで有効にする（2026-12-30 に決定）。

この集約リポジトリの `docs/` にある決定のうち、解体した後も要るものは、担当するハーネスのリポジトリに移す必要がある。

### 1 リポジトリだけを開く試験（2026-12-30）

MetaAnalyzers だけの clone から、`setup` の雛形で作った dev container を手元の Docker で起動した。フックの登録、プラグインの導入、ビルド、テストが、手作業なしで成功した。`setup` の手順は、スキルとして起動せず、手順書を読んで適用した。

2026-12-31 に、MetaAnalyzers だけの Codespace でも確かめた。確かめたのは、その Codespace の Claude である。

- フックの登録、プラグインの導入、ビルド、テストは、手作業なしで成功した。
- `setup` はスキルとして起動でき、変更は無かった。
- 同じ Codespace の中の空のリポジトリで、`setup` と `add-project` をスキルとして起動し、パッケージの作成まで成功した。`setup` が配った環境の中で試したので、何も無い環境から始められることの確認にはならない。
- `add-diagnostic` で最初の診断を足せた。`Aetos.ResxSourceGenerator` のままで `Resources` クラスが生成された。

見つかった問題は、次のとおりである。

- `.devcontainer/devcontainer-lock.json` が、Codespace の作成でもリビルドでも作られなかった。`setup` スキルの説明と違う。
- テスト プロジェクトでも CA2007 が有効なので、非同期のテストの `await` すべてに `ConfigureAwait(false)` が要った。`Aetos.Build.Sdk` で、`MSTest.Sdk` のときに無効にするかを検討する。

### template repository を作る試験（2026-12-31）

aetos382/dotnet-repository-template に雛形のファイルを入れ、その Codespace で開けることを確かめた。確かめたのは、ユーザーと、その Codespace の Claude である。方針は [repository-template.md](repository-template.md) にある。

- 空の `devcontainer-lock.json` を入れておくと、Codespaces のビルドで中身が書き込まれた（CLI は 0.83.3）。7 個の feature がすべて入っている。
- フックの登録、プラグインの導入、.NET SDK、`gh actions-lock` は、手作業なしで揃った。
- CI は、`is_template` の条件で `dotnet-test` のステップだけが飛ばされ、成功した。
- Renovate と Dependabot は、template repository でも動いた。

見つかった問題は、次のとおりである。

- `devcontainer-lock.json` に `{}` と書くと、CLI が失敗する（0.83.3 での feature の解決と、0.93.0 の `outdated` で確認）。Dependabot の最初の実行も失敗した。ファイルは 0 バイトにする必要がある。

何も無い環境から `setup` を始められるかは、確かめられていない。最初に雛形を作ったときの記録が残っていないためである。今後は template repository から始めるので、改めて試すことはしない。

### まだ作っていないもの

リリース用のワークフロー（`release.yml`、`publish.yml`）は、まだ作っていない。これも、今は ResxSourceGenerator から写すしかない。

GitHub の設定（Renovate の App、Dependabot、ruleset、Actions のポリシー）は、ユーザーが手で行う。
