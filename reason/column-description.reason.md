# 列の説明と改名の理由

[判断ファイル](../references/column-description.md)

## 答え方の理由

### 0. 判断全体

なし

### 1. 列の説明は、RESTの `PATCH` で書く

1. （原因）`notion-update-data-source` の `ALTER COLUMN ... SET` に `description` を渡すと、列ではなくデータソース自体の説明になった。3列へ書き込んで確認した。（発生日：2026-09-03）
2. （知見）`notion-update-data-source` の `ADD COLUMN ... COMMENT '<説明>'` で、足した数値の列に説明が付いた。数値のほかの型と、すでにある列への `COMMENT` は確かめていない。（実測：2026-12-08〜2026-12-08・2件）

### 2. その列の型オブジェクトを同送する

1. （根拠）手で書くと `number_format` などを取りこぼし、気づかないまま表示形式が変わる。（決定日：記録なし）

   | 症状 | 原因 |
   |---|---|
   | `body.properties.X.number should be defined` | その列の型オブジェクトを同送していない |
   | `description should be a string` | rich text配列で渡した |
   | `description.length should be ≤ 280` | 280字の上限を超えた |

### 3. 説明はプレーンな文字列で、280字以内にする

1. （知見）答え方2の理由1の表の `description should be a string` と `description.length should be ≤ 280` の行。（出典：なし）

### 4. 括弧付きの名前への改名は、`PATCH` の `name` で行う

1. （原因）DDLの `RENAME COLUMN` は、括弧付きの名前へは黙って効かない（[スキーマの変更](../references/schema-change.md)）。（発生日：記録なし）

### 5. 改名でも、残したい属性はすべて同送する

1. （原因）`name` だけ渡すと、その列の `description` が空になった。実際に消して書き直した。（発生日：2026-09-03）

### 6. リレーション列の説明は、画面で書く

1. （原因）`description` を付ける `PATCH` は、rich_text・title・number・selectでは効くが、リレーション列では黙って無視される（型オブジェクトを同送しても成功レスポンスが返り、読み直すと `None` のまま）。`description` だけを送ると、型オブジェクトが無いので400になる。2つのリレーション列で確認した。（発生日：2026-09-07）

## 判断定数の理由

なし
