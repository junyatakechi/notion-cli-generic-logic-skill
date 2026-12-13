# 改名の副作用の理由

[判断ファイル](../references/rename-side-effects.md)

## 答え方の理由

### 0. 判断全体

なし

### 1. データソースの改名で、アイコンが戻る

1. （原因）`notion-update-data-source` に `title` を渡して改名したところ、アップロード画像のアイコンが灰色の既定アイコンにリセットされた。`properties` を省くと `requires a "properties" parameter` で400になる。`notion-update-data-source` のレスポンスとデータソースの `fetch` 結果は、復元後も `/icons/emoji-neutral_gray.svg` を返し続ける。（発生日：2026-09-13）

### 2. リンクドDBの別名は、APIでは変えられない

1. （原因）`update_content` は別名への置換を受け付けて成功レスポンス（page_id）を返すが、実際には何も変わらない。2度試して2度とも無変更だった。（発生日：2026-09-13）

### 3. dual relation の相手側の列名は、`RENAME COLUMN` で直す

1. （原因）`ADD COLUMN "X" RELATION('<ds>', DUAL)` で作ると、相手側に `Related to <DB名> (<列名>)` という名前の列ができる。試した結果は次のとおり。（発生日：2026-09-07）

   | 経路 | 結果 |
   |---|---|
   | 相手側DSへ `PATCH {"<旧名>": {"name": "<新名>", ...}}` | 400 `<新名> is not a valid property schema` |
   | 自DSの `dual_property.synced_property_name` を書き換えて `PATCH` | 無反応（成功レスポンス・値は変わらない） |
   | 相手側DSへ DDL `RENAME COLUMN "Related to A (B)" TO "A"` | 通る |

## 判断定数の理由

なし
