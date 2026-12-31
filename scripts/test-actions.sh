#!/usr/bin/env bash

set -euo pipefail

assert_contains() {
  local file="$1"
  local expected="$2"

  if ! grep -Fq -- "$expected" "$file"; then
    printf '期待する記述がありません: %s: %s\n' "$file" "$expected" >&2
    return 1
  fi
}

assert_count() {
  local file="$1"
  local expected="$2"
  local count="$3"
  local actual

  actual="$(grep -Fc -- "$expected" "$file" || true)"
  if [ "$actual" -ne "$count" ]; then
    printf '記述の数が期待と違います（期待: %s、実際: %s）: %s: %s\n' "$count" "$actual" "$file" "$expected" >&2
    return 1
  fi
}

# 1回きりの実行で、メインの会話が終わるとバックグラウンドの作業も止まるため、
# Claudeを呼び出すすべてのstepでバックグラウンド実行を無効にする
assert_count actions/implement-issue/action.yml '"CLAUDE_CODE_DISABLE_BACKGROUND_TASKS":"1"' 1
assert_count actions/design-issue/action.yml '"CLAUDE_CODE_DISABLE_BACKGROUND_TASKS":"1"' 2

for action in actions/design-issue/action.yml actions/respond-mention/action.yml; do
  assert_contains "$action" 'Bash(gh issue create:*)'
  assert_contains "$action" '別のIssueへのコメント'
  assert_contains "$action" '新しいIssueの作成'
  assert_contains "$action" '明示的に依頼された場合'
  assert_contains "$action" '@claude'
done

printf 'Actionの振る舞いに関するテストが成功しました。\n'
