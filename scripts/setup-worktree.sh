#!/bin/sh
# worktree(チェックアウト先のディレクトリ)を使える状態にする。
# いまやることは 1 つ: その worktree の mise.toml を mise に信頼させる(mise trust)。
# mise は信頼をファイルのパスごとに覚えるので、worktree を新しく作るたびに必要になる。
#
# 呼び出し元は 2 つあり、どちらもこのスクリプトを呼ぶだけにしている。
#   - orca.yaml の scripts.setup      … Orca が worktree を作ったとき
#   - .githooks/post-checkout         … git worktree add / git switch / git checkout のとき
#
# 引数: 対象の worktree のパス(省略したら、いまいるリポジトリの最上位)
# 準備が足りなくても checkout や Orca の作成を失敗させないよう、常に 0 で終わる。

root="${1:-$(git rev-parse --show-toplevel 2>/dev/null)}"
if [ -z "$root" ] || [ ! -f "$root/mise.toml" ]; then
	exit 0
fi

if ! command -v mise >/dev/null 2>&1; then
	echo "setup-worktree: mise が見つからないので、mise trust を飛ばします" >&2
	exit 0
fi

if mise trust --quiet "$root/mise.toml"; then
	echo "setup-worktree: $root/mise.toml を mise trust しました"
else
	echo "setup-worktree: mise trust に失敗しました。手で mise trust を実行してください" >&2
fi
exit 0
