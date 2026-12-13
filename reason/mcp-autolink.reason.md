---
sources:
  S1:
    name: "Notion-flavored Markdown の仕様（`notion://docs/enhanced-markdown-spec`）"
    checked: "記録なし"
---

# MCPで本文を書くときのリンク化の理由

[判断ファイル](../references/mcp-autolink.md)

## 答え方の理由

### 0. 判断全体

なし

### 1. ファイル名・パス・ドメインはコード表記で書く

1. （原因）`notion-update-page`（`update_content` など）や `notion-create-pages` で本文をMarkdownとして書くと、ドメイン名に見える語が、頼んでいないリンクに変わる。エラーも警告も出ず、レスポンスは成功のまま。あるページへ節を書き足したときに起きた。`.md`（モルドバ）・`.ai`（アンギラ）は実在する国別ドメインなので、`CLAUDE.md`・`SKILL.md`・`claude.ai` がWebアドレスとして扱われる。日本語は語の間にスペースが無いので、直前の日本語までリンクに飲み込まれる。（発生日：2026-09-23）

| 書いたもの | 保存されたもの |
|---|---|
| 組織向けCLAUDE.md | `[組織向けCLAUDE.md](http://組織向けCLAUDE.md)` |
| 6〜8のCLAUDE.md同士 | `6〜[8のCLAUDE.md](http://8のCLAUDE.md)同士` |
| auto memory（MEMORY.md） | `auto memory（[MEMORY.md](http://MEMORY.md)）` |
| `` `CLAUDE.md` ``（コード表記） | そのまま。リンクにならない（同じ書き込みの中での対照） |

### 2. リンクにしたいドメインは明示して書く

1. （原因）明示したリンクは、書いたとおりに保存された。（発生日：2026-09-23）

### 3. 書いたら読み直して直す

1. （原因）既存のページにも、`またはclaude.ai` が丸ごと `http://またはclaude.ai` へのリンクになった例があった。（発生日：記録なし）

### 4. `.` をエスケープしない

1. （知見）Notion-flavored Markdownの仕様（`notion://docs/enhanced-markdown-spec`）にこの挙動の記載は無く、エスケープ対象の文字にも `.` は無い。防げると確かめたのはコード表記だけ。（出典：S1）

### 5. RESTの経路では当てはまらない見込み

1. （知見）RESTのrich textは `text.link` を明示したものだけがリンクになり、`notion_blocks.py` はリンクを付けない。（出典：なし）

## 判断定数の理由

なし
