# 書き込んだあとの確かめ方と直し方

## 扱うこと

ページを作った・本文を書いたあと、何を確かめ、崩れていたらどう直すか

## 答え方

### 0. 判断全体

表の中身が正しいかは、この判断では答えない。呼び出し側が確かめる。

### 1. 作成したら、親とプロパティを確かめる

ページを作成したら、ページを取り直して、親とプロパティを確かめる。親の指定漏れはエラーにならず、ワークスペースの直下に作られる。

### 2. 本文を書いたら、子ブロックの種類を数える

本文を書いたら、子ブロックの種類を数えて、書いたとおりに入ったかを別に確かめる。 例えば、`table` の数が本文に書いた表の数と合うか。

### 3. 崩れていたら、同じページのブロックを差し替える

崩れていたら、ページを作り直さず、同じページのブロックを差し替える。

### 4. 本文を書いたら、Markdownの記号が文字として残っていないかを確かめる

本文を書いたら、子ブロックと表の行の rich_text を平文にして、`](`・`` ` ``・`**` などのMarkdownの記号が残っていないかを確かめる。ブロックの種類と数が合っていても、リンク・コード・強調が記号のまま入っていることがある。

## 判断定数

なし

## 未決

なし

## 求める材料

| 材料 | 種類 | 必須 | 形 | 無いとき |
|---|---|---|---|---|
| 書き込んだもの | 対象の値 | ○ | ページの作成か、本文の追記か。本文なら、書いた表などの数 | 判断できない |

## 計算

なし

## 道具

- 答え方1：`notion_client.get_page(page_id)` で取り直す。
- 答え方2：`notion_client.get_block_children(page_id, recursive=False)` で子ブロックを取り、種類を数える。

```python
from collections import Counter
import notion_client as nc
kids = nc.get_block_children(page_id, recursive=False)
print(Counter(k["type"] for k in kids))
```

- 答え方3：`notion_client.notion_request("DELETE", f"/blocks/{block_id}")` で子ブロックを消してから、`append_block_children` で入れ直す。`notion_request` のパスは先頭のスラッシュが要る。
- 答え方4：`notion_blocks.rich_text_to_plain` で平文にして探す。表の行は、`table` ブロックの子を `get_block_children` で取って、セルごとに見る。
- 道具の呼び方は、[APIの呼び方](client-usage.md)に従う。
