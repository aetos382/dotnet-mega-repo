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

情報収集の準備として、この Codespace で各リポジトリをビルドし、プロパティを評価できるようにする。global.json を持つ 7 リポジトリで、`"version": "11.0.100"` と `"rollForward": "latestFeature"` に揃える。各リポジトリでビルドとテストを通し、リポジトリごとにブランチとプル リクエストで入れる。

| リポジトリ | 移行前の固定 | 注意点 |
| --- | --- | --- |
| BlueBlaze | 10.0.302 disable | `release.yml` が `dotnet-version: 10.0.x` を直接書いている。Renovate のプル リクエスト #400（`renovate/net-sdk-version`、10.0.405 への更新）が open のまま残っている。Renovate のブランチにはコミットを足さない。 |
| EventSourceToolkit | 10.0.400 disable | — |
| LearnAsync | 11.0.100-preview.7.26381.103 disable | — |
| Logora | 10.0.100 latestFeature | CLAUDE.md で、コードの修正とコミットは明示的な指示があるときだけ、と決めている。検証のための一時的な変更にも許諾が要る。ビルドとテストは `bash eng/*.sh` を通す。プル リクエストの前に implementation-reviewer に渡す。 |
| PSAsync2 | 10.0.302 disable | — |
| RoslynTesting | 10.0.400 disable | — |
| roslyn-skills | 10.0.100 latestFeature | CI が global.json に頼らず、ワークフロー（`ci.yml`、`draft-release.yml`、`publish.yml`）で `dotnet-version: '10.0.400'` と正確なパッチに固定している。CLAUDE.md の「SDK は `global.json` で `rollForward: disable` 固定」は、今の global.json と食い違っている。 |

SDK 11.0 では同梱のアナライザーが変わるので、新しい警告が出るかもしれない。global.json を持つ 7 リポジトリはどれも、Directory.Build.props で `TreatWarningsAsErrors` を false にしている（2026-12-22 に確認）。新しい警告でビルドは落ちない。出た警告をどう扱うかは、各リポジトリでビルドしてから決める。

### 進み具合（2026-12-22）

Logora 以外の 6 リポジトリでは、`chore/sdk-11` ブランチからプル リクエストを作った（BlueBlaze #537、EventSourceToolkit #1、LearnAsync #1、PSAsync2 #2、RoslynTesting #1、roslyn-skills #13）。マージされたら、この節から消す。テスト プロジェクトは net11.0 にした（[decisions.md](decisions.md) の「テスト プロジェクトは net11.0 にし、配布するライブラリは net10.0 のサポートを残す」）。Logora は、リポジトリの外に写してビルドだけを試した。

- ビルドは 7 リポジトリとも通る。テストも通る。EventSourceToolkit の `Test1.TestMethod1`（GeneratedEventListener.Tests）は、`EventListenerEmitter` が未実装で SDK に関係なく失敗するので、`[Ignore]` で一時的に無効にした。
- SDK に連動するパッケージ（`Microsoft.NET.ILLink.Tasks` など）のバージョンと、テストの TFM が変わるので、`packages.lock.json` も変わる。CI はロックファイルを固定して復元するので、ロックファイルも一緒にコミットする。
- Logora にはまだテスト プロジェクトがない。`dotnet test` は直接呼ばず、`eng/test.sh` を使う。Logora の global.json はまだ変えていない。Logora の CLAUDE.md は、コードの修正とコミットに明示的な指示を求めている。
- BlueBlaze のビルドには、submodule（`submodules/atproto`）と LexiconGenerator の CLI が要る。submodule は `.devcontainer/post-create.sh` が取得する。CLI は、CI と同じく `dotnet publish` してから `-p:BlueBlazeGeneratorCliExe=<パス>` で渡す。テストは、.NET Framework のテスト プロジェクトを含むので、`--framework net11.0` で流す。
- BlueBlaze の Renovate のプル リクエスト #400 は、SDK 11 に上げると不要になる。

## 3. 情報収集（CLAUDE.md の「目的」の 1）

大文字のリポジトリの Directory.Build.props、.editorconfig、.globalconfig、Directory.Packages.props などを見比べ、共通化や再利用ができそうなものを見定める。見定めたものは、小文字のリポジトリ（csproj の設定などは msbuild-sdks の MSBuild SDK）に実装する。

各リポジトリの CLAUDE.md の記述も、絶対視せずに見比べる。複数のリポジトリで共有できる記述は、次のように分けて置く案がある（2026-12-22 時点の案で、未決定）。

- ユーザー個人の作業の好み：dotfiles のユーザー スコープ。
- C# のビルドの約束事：msbuild-sdks の文書を正本にし、agent-plugins のプラグインで配る。Copilot にも効かせたいもの（Logora の AGENTS.md など）は、写す方式にする。
- そのリポジトリ固有のこと：各リポジトリの CLAUDE.md。

情報収集が終わったら、大文字のリポジトリを `repositories.txt` と `customizations.codespaces.repositories` から外す。
