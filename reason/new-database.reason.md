# 新しいデータベースの理由

[判断ファイル](../references/new-database.md)

## 答え方の理由

### 0. 判断全体

なし

### 1. 頼まれていなくても、3列を必ず付ける

1. （根拠）どのDBでも同じ名前で辿れるようにするための決めごと。既存のDBとそろう。（決定日：記録なし）

### 2. 3列は、RESTでもMCPでも作れる

1. （原因）公式ドキュメントはこの3つを "read-only" と書くが、それは「ページの値を書き換えられない」という意味で、列を作ること自体は通る。（発生日：2026-09-18）
2. （根拠）ドキュメントの文言だけ見て諦めない。（決定日：記録なし）

### 3. date型の書式は、作ったあとに画面で変える

1. （原因）書けそうな経路を全部試して全滅を確認した。黙って無視されるのではなく400で弾かれる。`GET /data_sources/{id}` が返すdate列も常に `{"date": {}}` で読み取りもできないので、設定済みかどうかをAPIから確かめる術が無い。（発生日：2026-09-18）

   | 試したこと | 結果 |
   |---|---|
   | REST `PATCH /data_sources/{id}` に `date.date_format` / `date.time_format` | 400 `date_format should be not present` |
   | 同 `date.dateFormat` / `date.timeFormat` | 400 同上 |
   | 同 `date.format` | 400 同上 |
   | MCP DDL `ALTER COLUMN "Date" SET DATE FORMAT 'YYYY/MM/DD'` | 400 `Expected ADD, DROP, RENAME, or ALTER keyword, got "FORMAT"` |

### 4. 置き場所を指定されたら、作ったあとに後ろのブロックを末尾へ送り直す

1. （原因）Logの直後を指定してDeliverableのDBを作ったら、指定が黙って無視されて親ページの末尾に置かれ、並びを読み直すまで気づかなかった。（発生日：2026-12-03）

## 判断定数の理由

なし
