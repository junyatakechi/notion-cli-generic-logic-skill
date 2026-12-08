# 列の説明と改名

## 扱うこと

列の説明を書く・列を改名する（括弧付きの名前を含む）とき、どの経路で何を送るか

## 答え方と理由

### 0. 判断全体

なし

### 1. 列の説明は、RESTの `PATCH` で書く

列の説明は、REST の `PATCH /data_sources/{id}` で書く。公式MCPのDDLで列を足すときは、`ADD COLUMN` に `COMMENT` を付けて、列と一緒に書く。すでにある列の説明を、DDLの `ALTER COLUMN ... SET` に `description` を渡して書かない。データソース自体の説明になる。

1. （原因）`notion-update-data-source` の `ALTER COLUMN ... SET` に `description` を渡すと、列ではなくデータソース自体の説明になった。3列へ書き込んで確認した。（発生日：2026-09-03）
2. （知見）`notion-update-data-source` の `ADD COLUMN ... COMMENT '<説明>'` で、足した数値の列に説明が付いた。数値のほかの型と、すでにある列への `COMMENT` は確かめていない。（実測：2026-12-08〜2026-12-08・2件）

### 2. その列の型オブジェクトを同送する

その列の型オブジェクトを同送する。 書き換えるつもりが無くても、`get_data_source` で現在値を読んでそのまま返す。

1. （根拠）手で書くと `number_format` などを取りこぼし、気づかないまま表示形式が変わる。（決定日：記録なし）

   | 症状 | 原因 |
   |---|---|
   | `body.properties.X.number should be defined` | その列の型オブジェクトを同送していない |
   | `description should be a string` | rich text配列で渡した |
   | `description.length should be ≤ 280` | 280字の上限を超えた |

### 3. 説明はプレーンな文字列で、280字以内にする

説明はプレーンな文字列で渡し、280字以内に収める。 長い設計メモは入らないので、要点だけ書いてスキル側へ逃がす。

1. （知見）答え方2の理由1の表の `description should be a string` と `description.length should be ≤ 280` の行。（出典：なし）

### 4. 括弧付きの名前への改名は、`PATCH` の `name` で行う

括弧付きの名前への改名は、この `PATCH` の `name` で行う。 プロパティIDは変わらないので、全行の値は保持される。

1. （原因）DDLの `RENAME COLUMN` は、括弧付きの名前へは黙って効かない（[スキーマの変更](schema-change.md)）。（発生日：記録なし）

### 5. 改名でも、残したい属性はすべて同送する

改名でも、残したい属性（`description` など）は毎回すべて同送する。 `PATCH` は列定義の差分更新ではなく、指定した列の再定義として効く。

1. （原因）`name` だけ渡すと、その列の `description` が空になった。実際に消して書き直した。（発生日：2026-09-03）

### 6. リレーション列の説明は、画面で書く

リレーション列の説明は、Notionの画面で書く。 REST の `PATCH` では書けない。DDLの `COMMENT` で書けるかは、確かめていない。

1. （原因）`description` を付ける `PATCH` は、rich_text・title・number・selectでは効くが、リレーション列では黙って無視される（型オブジェクトを同送しても成功レスポンスが返り、読み直すと `None` のまま）。`description` だけを送ると、型オブジェクトが無いので400になる。2つのリレーション列で確認した。（発生日：2026-09-07）

## 判断定数

なし

## 未決

なし

## 求める材料

| 材料 | 種類 | 必須 | 形 | 無いとき |
|---|---|---|---|---|
| 対象の列と、書きたい説明・新しい名前 | 対象の値 | ○ | 文章 | 判断できない |

## 計算

なし

## 道具

`get_data_source`（現在の型オブジェクトの読み出し）・`notion_request("PATCH", f"/data_sources/{id}", ...)`。

答え方1：公式MCPで列を足すときは、`notion-update-data-source` の `statements` に `ADD COLUMN "値段" NUMBER FORMAT 'yen' COMMENT '1点あたりの値段'` の形で渡す。

答え方1・2・5：

```python
from notion_client import notion_request, get_data_source
body = {"properties": {"訪問件数": {
    "number": {"format": "number"},          # ← 型オブジェクトの同送が必須
    "description": "その週に…",              # ← 文字列。rich text配列だと400
}}}
notion_request("PATCH", f"/data_sources/{ds_id}", body)

# 改名
{"properties": {"平均滞在時間(h)": {"name": "平均滞在時間(h/回)",
                                   "number": {"format": "number"},
                                   "description": "…"}}}   # ← 省くと説明が消える
```
