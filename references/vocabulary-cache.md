# 語彙DBのキャッシュ

## 扱うこと

語彙DBを処理の中で引くとき、どう読むか

## 答え方

### 0. 判断全体

なし

### 1. 語彙DBを引く関数は、セッション内でキャッシュする

語彙DBを引く関数は、必ずセッション内でキャッシュする。 モジュール変数に1つ持ち、`force_reload=True` のときだけ引き直す。

```python
_cache = None

def load(force_reload=False):
    global _cache
    if not force_reload and _cache is not None:
        return _cache
    _cache = _fetch()      # ← Notionを引くのはここだけ
    return _cache
```

### 2. 書き込みの直後は `force_reload=True`

書き込みの直後は `force_reload=True`。 足した行を読み直さないと、同じセッションの次の判定が古い語彙で動く。

### 3. キャッシュはセッション内だけ

キャッシュはセッション内だけ。 ファイルに落とさない。

### 4. `import` 時には引かない

import時には引かない。

## 判断定数

なし

## 未決

なし

## 求める材料

| 材料 | 種類 | 必須 | 形 | 無いとき |
|---|---|---|---|---|
| 引く語彙DBと、処理の件数 | 対象の値 | ○ | 文章 | 判断できない |

## 計算

なし

## 道具

`query_data_source`。
