# Markdownからブロックへ変換するときの書き方

## 扱うこと

`markdown_to_blocks` に本文を渡すとき、表と強調をどう書くか

## 答え方

### 0. 判断全体

公式MCPで本文を書くときの落とし穴は、この判断では答えない（→ [MCPで本文を書くときのリンク化](mcp-autolink.md)・[MCPで本文を書くときの崩れ](mcp-write-pitfalls.md)）。

### 1. 表は、パイプ形式で書く

`notion_blocks.markdown_to_blocks` に渡す本文の表は、パイプ形式のMarkdownで書く。 `| … |` のヘッダー行と `|---|---|` の区切り行を持つ形。HTMLの `<table>` は使わない。エラーにならず、段落として流し込まれる。

### 2. セルの中では `|` を使えない

セルの中では `|` をそのまま使えない。`\|` とエスケープしても、そこでセルが区切られる。区切られて見出しの行より多くなったセルは、エラーにならずに捨てられる。

### 3. 強調は `**太字**` だけを使う

強調は `**太字**` を使う。 `<b>` などのHTMLのタグは効かない。

## 判断定数

なし

## 未決

なし

## 求める材料

| 材料 | 種類 | 必須 | 形 | 無いとき |
|---|---|---|---|---|
| 書く本文 | 対象の値 | ○ | Markdown | 判断できない |

## 計算

なし

## 道具

`scripts/notion_blocks.py` の `markdown_to_blocks(markdown_text)`。返ったブロックを `notion_client.append_block_children` か `create_page` の `children` に渡す。書いたあとの確かめ方は、[書き込んだあとの確かめ方と直し方](write-verification.md)に従う。
