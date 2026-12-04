#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# ///
"""notion-cli-generic-logic-skill: トークンごとのワークスペース名 (GET /v1/users/me)

Usage: uv run list_workspaces.py

標準出力に、`.env` と環境変数にあるトークンごとに、キー・APIが返すワークスペース名・
その名前から作るキー・Integrationの名前を、JSON配列で出力する。トークンの値は出さない。
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from notion_client import NotionError, list_workspaces  # noqa: E402


def main():
    if len(sys.argv) != 1:
        sys.exit("Usage: list_workspaces.py")
    try:
        result = list_workspaces()
    except NotionError as e:
        sys.exit(f"Error: {e}")
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
