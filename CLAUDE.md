# dotnet-mega-repo

aetos382 の C# 関係のリポジトリを、1 つの Codespace でまとめて作業できるようにする集約リポジトリです。aetos382/mega-repo（非 C# のハーネス群を束ねたもの）の C# 版です。リポジトリを束ねるだけで、このリポジトリ自体には成果物も CI も Renovate も置きません。

## 言語

私に対しては日本語で応答してください。

## 目的

大きな目標は、次の 3 つである。

1. 新規の .NET リポジトリの標準的な雛形を確立する。
2. それを簡単に導入できるようにする。
3. 導入した後の維持と更新をできるようにする。

人が手を出さずに、どこまで理想の形に近づけられるかを試す。私が指摘したり手で直したりしたことは、その場で直すだけで終わりにせず、次から同じことが起きないように、ルール、スキル、SDK などのどれを直せばよいかを考えて提案する。1 回きりの見落としまで、ルールにはしない。

将来は、この集約リポジトリのようなものを解体し、新規の .NET リポジトリ 1 つだけをワークスペースとして開く形にする。目標は、その形を前提に実行し、評価する。この集約リポジトリの設定や、`repos/` の下の別のリポジトリがあるからできることは、できたことに数えない。

MetaAnalyzers は新規の .NET のリポジトリなので、この目標がうまくいっているかを測る指標にする。ハーネスだけで足りずに手作業になったことは、[docs/new-repository-trial.md](docs/new-repository-trial.md) に記録し、ハーネスの側で直す。

複数の C# リポジトリで共有できるベスト プラクティス（csproj の共通設定、アナライザー設定など）を、ハーネス系のリポジトリで一元管理する。

- 命名規則: kebab-case（小文字始まり）はハーネス系、PascalCase（大文字始まり）はハーネスを使う側のプロダクション コード。例外は `ResxSourceGenerator` と `MetaAnalyzers` で、大文字始まりだがハーネスである。
- 共有する csproj の設定などは、`msbuild-sdks` に MSBuild SDK として置く。手本は [microsoft/MSBuildSdks](https://github.com/microsoft/MSBuildSdks)。

次の順に進める。今は 2 の段階である。

1. 大文字のリポジトリから情報を集め、共通化や再利用ができそうなものを見定める。
2. 見定めたものを、小文字のリポジトリ（ハーネス）に実装する。
3. 実装したものを、大文字のリポジトリに 1 つずつ導入する。導入で見つかった問題は、ハーネスの側で直す。
4. 導入が終わったら、大文字のリポジトリをこのワークスペースから外す。

「ワークスペースから外す」は、`repositories.txt` と `customizations.codespaces.repositories` から外すことで、リポジトリそのものは消さない。

## 道具のリポジトリの扱い

`dotfiles`、`devcontainer-features`、`agent-plugins`、`renovate-presets`、`actions` は道具である。本題に必要な改善はするが、道具の改善だけを続けることはしない。

- 道具の改善を自分から提案するのは、本題に要るときだけにする。作業の途中で気づいたことは、作業の報告の中で 1 行で触れるだけにする。

## 大文字のリポジトリの扱い

大文字のリポジトリ（BlueBlaze、EventSourceToolkit、LearnAsync、Logora、PSAsync2、RoslynTesting）は、情報収集と、ハーネスを導入して使い方を確かめるために、このワークスペースに入れている。プロダクション コードを仕上げる場所ではない。

- 大文字のリポジトリの実装のブラッシュアップや、機能の向上はしない。
- 大文字のリポジトリへの変更は、次のものだけにする。
  - ハーネスの導入と、それに伴って要る修正。
  - 情報収集のノイズになる余計な要素を取り除くもの。たとえば、リポジトリごとに違う SDK のバージョンを揃えること、この Codespace でビルドやプロパティの評価ができるようにすること（global.json の更新など）、作りかけの機能によるテストの失敗を一時的に外すことである。
- 大文字のリポジトリの中身（未実装の機能、失敗するテスト、文書の誤りなど）に作業の途中で気づいたときは、直さず、作業の報告の中で 1 行で触れるだけにする。
- 導入は 1 リポジトリずつ行い、前後でプロパティの評価結果とビルドの警告を比べる。順番は [docs/tasks.md](docs/tasks.md) にある。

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
| `repos/csharp-polyfills` | C# のポリフィルのソース パッケージ（`Aetos.CSharpPolyfills`）。 | ハーネス |
| `repos/ResxSourceGenerator` | resx からリソースのクラスを生成するソース ジェネレーター。`Microsoft.CodeAnalysis.ResxSourceGenerator` の置き換えにする。 | ハーネス |
| `repos/MetaAnalyzers` | Roslyn アナライザーの実装を検査するアナライザー。`Microsoft.CodeAnalysis.Analyzers` を補助する。検査はまだない。 | ハーネス |
| `repos/dotnet-repository-template` | 新規の .NET リポジトリの元にする template repository。 | ハーネス |
| `repos/actions` | 共通の GitHub Actions の action。 | ハーネス |
| `repos/agent-plugins` | Claude Code プラグインの marketplace（`aetos382`）。 | ハーネス |
| `repos/devcontainer-features` | Dev Container Features。このリポジトリの `devcontainer.json` もここの feature を使う。 | ハーネス |
| `repos/dotfiles` | dotfiles。private。 | ハーネス（書き込みは下の制約あり） |
| `repos/renovate-presets` | Renovate の共有 preset。 | ハーネス |
| `repos/BlueBlaze` | 情報収集とハーネスの導入の対象。 | 利用側 |
| `repos/EventSourceToolkit` | 情報収集とハーネスの導入の対象。 | 利用側 |
| `repos/LearnAsync` | 情報収集とハーネスの導入の対象。`Task` を模倣して C# の非同期メソッドを理解するための Toy-code。 | 利用側 |
| `repos/Logora` | 情報収集とハーネスの導入の対象。実装のルールは `AGENTS.md` にある。 | 利用側 |
| `repos/PSAsync2` | 情報収集とハーネスの導入の対象。 | 利用側 |
| `repos/RoslynTesting` | 情報収集とハーネスの導入の対象。 | 利用側 |

Codespaces のトークンの権限は `.devcontainer/devcontainer.json` の `customizations.codespaces.repositories` に書いてある。どのリポジトリも同じで、contents、workflows、issues、pull_requests、actions が write、statuses と checks が read である。

リポジトリを足すときは、`repositories.txt` と `customizations.codespaces.repositories` の両方に足す。権限の変更は、Codespace を作り直さないと効かない。

## `repos/` の下での作業

- 各リポジトリは独立したリポジトリである。git の操作は `git -C repos/<名前>` か、そのディレクトリに移動して行う。コミット、ブランチ、プル リクエストは、そのリポジトリのものとして作る。
- そのリポジトリの `CLAUDE.md`、`.claude/rules/*.md`、`.claude/skills/` は、そのリポジトリのファイルを Read・Edit・Write したときに自動で読み込まれる。rules の `paths` は、そのリポジトリのルートからの相対パスとして照合される。Bash での書き込み（`sed -i`、ヒアドキュメントなど）では読み込まれず、Write で新しいファイルを作るときは書いた後に読み込まれる。作業を始める前に、そのリポジトリのファイルを 1 つ Read で読み、ファイルの変更には Edit と Write を使う。
- そのリポジトリの `.claude/settings.json` は自動では読み込まれない。権限、プラグイン、MCP サーバー、フックのうち、ここから作業するのに要るものは、このリポジトリの `.claude/settings.json` と `.mcp.json` に写してある。そのリポジトリ側を変えたら、こちらにも反映する。BlueBlaze の `.cs` の変更でビルドするフックは、`$CLAUDE_PROJECT_DIR` やカレント ディレクトリを基準にしているので写していない。
- そのリポジトリの `.claude/agents/*.md` も自動では読み込まれない。スキルがそのエージェントを指定しているときは、定義ファイルを読んで、その内容をプロンプトにして汎用のサブエージェントを起動する。
- 変更を私に見せるときは、未コミットのままにするか、push まで済ませる。コミットだけして push していない状態は差分を一番見づらいので、その状態で確認を求めない。push してよいか分からないときは、コミットせずに見せる。
- 多くのリポジトリが `main` への直接コミットを pre-commit hook で止めている。どのリポジトリでも、トピック ブランチを作ってからコミットする。hook の定義（各リポジトリの `.gitconfig`）は、post-create.sh が `include.path` で取り込んである。
- 複数のリポジトリにまたがる変更は、リポジトリごとに別のブランチとプル リクエストにする。依存される側（SDK、preset、feature、プラグイン）を先に発行しないと、依存する側では使えない。
- `repos/BlueBlaze` の pre-commit hook は `npx lint-staged` なので、`node_modules` が要る。post-create.sh が、なければ `npm ci` で入れる。依存関係が変わったら、そのディレクトリで `npm ci` を実行する。
- 各リポジトリは自分の直下に `.editorconfig`（`root = true`）、Directory.Build.props などを持ち、親を参照しない。このリポジトリの直下には、MSBuild と NuGet の設定ファイル（Directory.Build.*、Directory.Packages.props、NuGet.config、Directory.Build.rsp、global.json）を置かない。

## .NET SDK

devcontainer には .NET SDK 11.0 だけを入れる。global.json で 10.x や 11.0 の preview に固定しているリポジトリは、11.0 に上げるまでビルドできない。上げるときは、`"version": "11.0.100"` と `"rollForward": "latestFeature"` に揃え、そのリポジトリでビルドとテストを通してから、ブランチとプル リクエストで入れる。

## `dotfiles` への書き込み

`aetos382/dotfiles` は Codespaces の個人用 dotfiles にも指定しているため、Codespace からは push も API での書き込み（`gh pr merge` など）もできない（[community discussion #209613](https://github.com/orgs/community/discussions/209613)）。`customizations.codespaces.repositories` に write の権限を書いてあっても、実際には書き込めない。設定の誤りではないので、`devcontainer.json` や credential helper を調べ直さない。`gh auth login` で credential helper を差し替える方法も、GitHub MCP サーバーなど別の経路で書き込む方法も使わない。

`dotfiles` へのプル リクエストは、この Codespace ではなく、`dotfiles` から作った別の Codespace で作る。コミットは、パッチにして claude artifacts で渡す。aetos382/mega-repo の `send-transfer` のように、リポジトリの一時ブランチを中継にはしない。このリポジトリは sha256 で、sha1 の `dotfiles` のコミットを置けないためである。中継のためだけに mega-repo を使うこともしない。

1. `repos/dotfiles` でトピック ブランチにコミットする。
2. `git -C repos/dotfiles format-patch --stdout origin/main..HEAD` でパッチを作業用ディレクトリに書き出す。
3. パッチを `changes.patch` として、新しい artifact に置く。`index.html` には、ブランチ名と、渡すコミットの一覧を書く。artifact は私だけが見られる状態のままにする。
4. 別の Codespace の Claude に頼む文を、私に示す。artifact の slug、ブランチ名、次の手順を含める。
   - `read_file` に `paths: ["changes.patch"]` を渡して、パッチをファイルとして取り出す。
   - `origin/main` から同じ名前のブランチを作り、`git am` で当てる。
   - push して、プル リクエストを作る。
5. 受け取りが済んだと知らされたら、artifact を消してよいかを私に確かめてから消す。

パッチを当てると新しいコミットになるので、ハッシュは変わり、署名は受け取る側でし直される。作成者、日時、メッセージは残る（2026-12-22 に、タブ、行末の空白、日本語を含むパッチで往復を確かめた）。
