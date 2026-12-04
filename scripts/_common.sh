#!/bin/sh
# notion-cli-generic-logic-skill: bashスクリプト共通処理(トークン読み込み・curl呼び出し)
set -eu

# 秘密情報は起動フォルダ(作業ディレクトリ)の .env に置く規約。プロジェクトのスキルはこの1つを共有する。
# トークンはワークスペースごとに1つ。NOTION_TOKEN が既定のワークスペース、NOTION_TOKEN_<名前> がほかのワークスペース。
# 同じキーの環境変数があればそれを使う。.env からはトークンの行だけを読む
# (.env には他のスキルの値も入るので、丸ごと source しない)。
# 最初に試すワークスペースは、環境変数 NOTION_WORKSPACE で選ぶ(.env からは読まない)。
# 順と名前の作り方は notion_client.py の load_tokens・token_key と同じにする。
NOTION_VERSION="2025-09-03"
NOTION_API_BASE="https://api.notion.com/v1"

# トークンを、試す順に「キー トークン」の行で出す。選んだワークスペースのキーが無ければ「ERR キー」を出す。
notion_tokens() {
  {
    if [ -f .env ]; then tr -d '\r' < .env | sed 's/^/F /'; fi
    env | sed 's/^/E /'
  } | awk '
    {
      src = substr($0, 1, 1); line = substr($0, 3)
      if (line ~ /^[ \t]*#/) next
      i = index(line, "="); if (!i) next
      k = substr(line, 1, i - 1); v = substr(line, i + 1)
      gsub(/^[ \t]+|[ \t]+$/, "", k); gsub(/^[ \t]+|[ \t]+$/, "", v)
      sub(/^["\047]/, "", v); sub(/["\047]$/, "", v)
      if (k == "NOTION_WORKSPACE") { if (src == "E") ws = v; next }
      if (k !~ /^NOTION_TOKEN(_[0-9A-Za-z_]+)?$/) next
      if (!(k in tok)) keys[++n] = k
      tok[k] = v
    }
    END {
      first = "NOTION_TOKEN"
      gsub(/^[ \t]+|[ \t]+$/, "", ws)
      if (ws != "") { w = toupper(ws); gsub(/[^0-9A-Z]/, "_", w); first = "NOTION_TOKEN_" w }
      if (ws != "" && tok[first] == "") { print "ERR " first " " ws; exit }
      # 残りのキーを名前の順に並べる(挿入ソート)
      m = 0
      for (j = 1; j <= n; j++) {
        k = keys[j]
        if (k == first || k == "NOTION_TOKEN" || tok[k] == "") continue
        m++; rest[m] = k
        for (p = m; p > 1 && rest[p - 1] > rest[p]; p--) { t = rest[p]; rest[p] = rest[p - 1]; rest[p - 1] = t }
      }
      if (tok[first] != "") print first " " tok[first]
      if (first != "NOTION_TOKEN" && tok["NOTION_TOKEN"] != "") print "NOTION_TOKEN " tok["NOTION_TOKEN"]
      for (j = 1; j <= m; j++) print rest[j] " " tok[rest[j]]
    }'
}

NOTION_TOKENS="$(notion_tokens)"
case "$NOTION_TOKENS" in
  "")
    echo "Error: No Notion token is set (NOTION_TOKEN or NOTION_TOKEN_<WORKSPACE>, neither in the environment nor in $(pwd)/.env)" >&2
    echo "See the セットアップ section of ../README.md." >&2
    exit 1
    ;;
  "ERR "*)
    set -- $NOTION_TOKENS
    echo "Error: $2 is not set for workspace '$3' (neither in the environment nor in $(pwd)/.env)" >&2
    echo "See the セットアップ section of ../README.md." >&2
    exit 1
    ;;
esac

# notion_curl <method> <path> [body_file]
# 標準出力にレスポンスJSON、失敗時はstderrにエラーを出し非zero終了する。
# 404 なら、ほかのワークスペースのトークンで順に試す(同じトークンでは再試行しない)。
# すべて 404 なら、試したキーを添えて失敗する。404 以外の失敗は、その場で失敗する。
notion_curl() {
  method="$1"
  path="$2"
  body_file="${3:-}"
  tmp_body="$(mktemp)"
  trap 'rm -f "$tmp_body"' EXIT
  tried=""
  count=0

  while read -r key token; do
    [ -n "$key" ] || continue
    tried="${tried:+$tried, }$key"
    count=$((count + 1))
    if [ -n "$body_file" ]; then
      http_status=$(curl -sS -o "$tmp_body" -w '%{http_code}' -X "$method" "$NOTION_API_BASE$path" \
        -H "Authorization: Bearer $token" \
        -H "Notion-Version: $NOTION_VERSION" \
        -H "Content-Type: application/json" \
        --data @"$body_file")
    else
      http_status=$(curl -sS -o "$tmp_body" -w '%{http_code}' -X "$method" "$NOTION_API_BASE$path" \
        -H "Authorization: Bearer $token" \
        -H "Notion-Version: $NOTION_VERSION")
    fi
    if [ "$http_status" -ge 200 ] && [ "$http_status" -lt 300 ]; then
      cat "$tmp_body"
      return 0
    fi
    [ "$http_status" = "404" ] || break
  done <<EOF
$NOTION_TOKENS
EOF

  echo "Error: Notion API returned HTTP $http_status" >&2
  cat "$tmp_body" >&2
  if [ "$http_status" = "404" ] && [ "$count" -gt 1 ]; then
    echo "" >&2
    echo "Tried tokens: $tried" >&2
  fi
  rm -f "$tmp_body"
  exit 1
}
