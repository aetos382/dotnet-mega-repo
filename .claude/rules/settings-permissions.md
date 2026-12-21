---
paths:
  - .claude/settings*.json
  - "**/.claude/settings*.json"
---

# settings.json の permissions

`repos/` の下のリポジトリの `.claude/settings.json` から `permissions` をコピーするときは、次の点に注意する。

- `Edit(...)` のようにパスを取るルールは、`repos/<リポジトリ名>/` を前に付ける。BlueBlaze の `Edit(src/**)` は、ここでは `Edit(repos/BlueBlaze/src/**)` になる。
- `**/` で始まるパターンは、そのままコピーすると全リポジトリに効く。他のリポジトリで編集が要るファイルを巻き込まないことを確かめる。
- `Bash(...)` のルールはディレクトリで絞れないので、コピーすると全リポジトリに効く。
