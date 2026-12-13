# 列の説明と改名

## 扱うこと

列の説明を書く・列を改名する（括弧付きの名前を含む）とき、どの経路で何を送るか

## 答え方

### 0. 判断全体

なし

### 1. 列の説明は、RESTの `PATCH` で書く

列の説明は、REST の `PATCH /data_sources/{id}` で書く。公式MCPのDDLで列を足すときは、`ADD COLUMN` に `COMMENT` を付けて、列と一緒に書く。すでにある列の説明を、DDLの `ALTER COLUMN ... SET` に `description` を渡して書かない。データソース自体の説明になる。

### 2. その列の型オブジェクトを同送する

その列の型オブジェクトを同送する。 書き換えるつもりが無くても、`get_data_source` で現在値を読んでそのまま返す。

### 3. 説明はプレーンな文字列で、280字以内にする

説明はプレーンな文字列で渡し、280字以内に収める。 長い設計メモは入らないので、要点だけ書いてスキル側へ逃がす。

### 4. 括弧付きの名前への改名は、`PATCH` の `name` で行う

括弧付きの名前への改名は、この `PATCH` の `name` で行う。 プロパティIDは変わらないので、全行の値は保持される。

### 5. 改名でも、残したい属性はすべて同送する

改名でも、残したい属性（`description` など）は毎回すべて同送する。 `PATCH` は列定義の差分更新ではなく、指定した列の再定義として効く。

### 6. リレーション列の説明は、画面で書く

リレーション列の説明は、Notionの画面で書く。 REST の `PATCH` では書けない。DDLの `COMMENT` で書けるかは、確かめていない。REST の `PATCH` は、成功の応答が返っても、黙って無視される。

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
