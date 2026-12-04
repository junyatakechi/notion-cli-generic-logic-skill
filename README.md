# notion-cli-generic-logic-skill

Notion をAIエージェントから読み書きするときの、一般的な判断を持つロジックスキル。
Notion が黙って値を壊す落とし穴とその避け方、コメントの扱いを答え、Notion REST API を呼ぶ道具を部品として渡す。

## 必要なもの

- [Claude Code](https://docs.claude.com/en/docs/claude-code/overview) か [Codex](https://developers.openai.com/codex)
- Python 3.11以上と [uv](https://docs.astral.sh/uv/)
- `sh` と `curl`（WindowsではGit Bash）
- Notion の Internal Integration
- AIエージェントに接続した公式の [Notion MCP](https://developers.notion.com/docs/mcp)（コメントに答えてもらうときだけ）

## インストール

Claude Code では、次のようにクローンする。

```bash
git clone https://github.com/junyatakechi/notion-cli-generic-logic-skill.git ~/.claude/skills/notion-cli-generic-logic-skill
```

Codex では、`~/.claude/skills/` を `~/.agents/skills/` に替えてクローンする。

特定のプロジェクトだけで使うなら、`<プロジェクト>/.claude/skills/`（Codex は `<プロジェクト>/.agents/skills/`）の中でクローンする。

## セットアップ

### Pythonとuvを入れる

Windowsでは、[winget](https://learn.microsoft.com/windows/package-manager/winget/)で入れる。

```bash
winget install --id Python.Python.3.14 --exact
```

```bash
winget install --id astral-sh.uv --exact
```

macOS・Linuxでは、[uvの公式インストーラー](https://docs.astral.sh/uv/getting-started/installation/)でuvを入れ、uvでPythonを入れる。

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

```bash
uv python install 3.14
```

入れたらターミナルを開き直し、`uv --version` でバージョンが表示されるのを確かめる。

### Notionの準備

1. [Notionのインテグレーション画面](https://www.notion.so/profile/integrations)で Internal Integration を作り、トークン（`ntn_` で始まる。2024-09-25より前に発行したものは `secret_` で始まる）を控える。
2. 読み書きしたいページやデータベースを開き、右上の「接続」からこのIntegrationを追加する。追加していないページはAPIから見えず、404になる。
3. `.env.example` のキーを、プロジェクトのフォルダ直下（AIエージェントを起動するフォルダ）の `.env` に足し、控えたトークンを書く。キーの中身は `.env.example` のコメントにある。`.env` はプロジェクトのスキルで共有する。

### 別のワークスペースも使うとき

Integrationとトークンはワークスペースごとに要る。既定のワークスペースのほかにも使うときは、ワークスペースごとに次をする。

1. そのワークスペースで Internal Integration を作り、トークンを控える。
2. 読み書きしたいページやデータベースに、そのIntegrationを接続する。
3. プロジェクトのフォルダ直下の `.env` に `NOTION_TOKEN_<ワークスペース名>` のキーを足し、控えたトークンを書く。ワークスペース名は、Notionのワークスペースの名前を大文字にし、英数字以外を `_` にしたもの（例：`Acme-Inc` なら `NOTION_TOKEN_ACME_INC`）。ページのURLの `/p/` の後ろの部分とは違うことがある。
4. プロジェクトのフォルダで `uv run <skill-dir>/scripts/list_workspaces.py` を実行し、`キー` と `名前から作るキー` がそろっているかを確かめる。既定の `NOTION_TOKEN` はそろっていなくてよい。

どのトークンで読むかは選ばなくてよい。既定のトークンで見つからなければ、道具がほかのワークスペースのトークンで試す。

### コメントに答えてもらうときの準備

コメントを拾う・返信するときだけ要る。

1. [Notionのインテグレーション画面](https://www.notion.so/profile/integrations)で、Integrationの「Read comments」と「Insert comments」を有効にする。既定はオフで、オフのままだと403になるか、中身の無い結果が返る。
2. 公式の [Notion MCP](https://developers.notion.com/docs/mcp) をAIエージェントに接続する。

## 使い方

主に、アプリケーションスキルから呼ばれる。
直接頼むときも、`/notion-cli-generic-logic-skill` で名前を指名する。指名しないと、このスキルは読み込まれない。Codex では、例の `/` を `$` に替えて指名する。

- 「/notion-cli-generic-logic-skill このDBの列名を変えて <URL>」
- 「/notion-cli-generic-logic-skill このページのコメントを拾って <URL>」
- 「/notion-cli-generic-logic-skill このページのコメントに返信して <URL>」
