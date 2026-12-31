# 案：template repository を雛形の正本にする

この案で進めている（2026-12-31 に決定）。「進める順番」の 3 がうまくいったら [decisions.md](decisions.md) の「パッケージで配れないファイルは、.NET 固有のプラグインの skill で配り、テンプレートは使わない」を書き換え、この文書は消す。

## 案の内容

新規の .NET リポジトリは、GitHub の template repository から作る。既存のリポジトリに雛形の変更を取り込むのは、これまでどおり `dotnet-repo` の `setup` スキルで行う。

雛形のファイルは template repository だけに置く。`setup` は、同梱の雛形をやめて、template repository の `main` のファイルを読む。

| すること | 担当 |
| --- | --- |
| 新規のリポジトリを作る | template repository |
| 既存のリポジトリに雛形の変更を取り込む | `setup` スキル |
| プロジェクトを足す | `add-project` スキル。アナライザーを足すときに、`roslyn-analyzer` プラグインも有効にするように直す |
| 雛形の中のバージョンを上げる | template repository に入れた Renovate と Dependabot |

## 理由

- 新規のリポジトリに配る 18 ファイルのうち、作るときに判断が要るのは `LICENSE` と、`.claude/settings.json` の 1 行だけである。残りは、AI エージェントに作らせる必要が無い。
- `devcontainer-lock.json` と `actions.lock` を、中身が入った状態で配れる。今は、`devcontainer-lock.json` を空のファイルから始めて、リビルドの後にもう一度コミットする必要がある。Claude には編集禁止のルールがあるので、空のファイルを作るのも人に頼むことになりそうである。
- 最初の Codespace から、dev container、プラグイン、Git フックが揃う。今は、`setup` を実行する環境が先に要る。
- 雛形のバージョンを Renovate と Dependabot が更新する。今は、`setup` が実行のたびに調べている。

以前にテンプレートを使わないと決めた理由のうち、「同じ正本から 2 通りの形で配ることになる」は、`setup` も template repository を読むことで避ける。

## リポジトリごとに変わる値

| 値 | 扱い |
| --- | --- |
| `devcontainer.json` の `name` | `${localWorkspaceFolderBasename}` と書く。フォルダー名に置き換わる（CLI の `read-configuration` で確認） |
| 既定のブランチ名 | `main` に固定する |
| .NET SDK、MSBuild SDK、action などのバージョン | template repository にある値をそのまま使う |
| `LICENSE` の年 | 書かない。`Copyright (c) aetos` とする |
| `roslyn-analyzer` プラグインの有効化 | `add-project` でアナライザーを足すときに、`.claude/settings.json` に書く |

## template repository に入れるもの

- `setup` が今配っている 18 ファイル。
- `.github/workflows/actions.lock` と `.devcontainer/devcontainer-lock.json`。

`README.md` は入れない。新規のリポジトリにもコピーされるうえに、`add-project` は、無いときにだけ作るためである。template repository 自体の説明は、GitHub の説明欄に書く。

ソリューションとプロジェクトは入れない。リポジトリごとに名前が違い、`add-project` が作るためである。

プロジェクトが無いと CI の `test` ジョブは失敗する。ソリューションが無ければビルドが、空のソリューションだけならテストが失敗する（どちらも手元で確認）。template repository でだけ `test` ジョブを飛ばす条件を、`ci.yml` に書く。`github.event.repository.is_template` で判別できる見込みである。新規のリポジトリの CI は、今と同じく、`add-project` を実行するまで失敗する。

## 人がすること

template repository を使っても、次のことは人が行う。

- リポジトリを作る。
- Renovate の App を入れる。
- Dependabot、ruleset、Actions のポリシーを設定する。

## 進める順番

1. 人が、template repository を作る。aetos382/dotnet-repository-template として作った（2026-12-31、公開、sha256）。
2. その Codespace で `setup` を実行して雛形のファイルを入れ、CI を通す。依頼文と結果は、artifact `72858bf9-aaf3-416f-9912-02762f5f147e` にある。Renovate と Dependabot を有効にする。
3. 人が、template repository から試験用のリポジトリを作り、Codespace で開く。`add-project` でプロジェクトを足し、CI が通るまでを試す。
4. `setup` を、template repository を読む形に作り直す。新規のリポジトリを作る手順は消す。`add-project` に、`roslyn-analyzer` プラグインの有効化を足す。
5. 既存のリポジトリで `setup` を実行し、雛形の変更を取り込めることを確かめる。

3 がうまくいかなければ、4 に進まずに今の形に戻す。

「ほぼ空のリポジトリの Codespace で立ち上げを試す」という作業は、2 と 3 に置き換える。

## まだ確かめていないこと

- template repository から作ったリポジトリに、GitHub の設定（Dependabot、ruleset など）がコピーされないこと。GitHub のドキュメントには、ディレクトリの構成、ブランチ、ファイルがコピーされるとだけ書かれている。
- template repository が sha256 のとき、作ったリポジトリも sha256 になるか。
- `is_template` で CI のジョブを飛ばせるか。
- Dependabot と Renovate が、template repository でも普通のリポジトリと同じように動くか。
