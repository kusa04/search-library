# .githooks/

git の hook を置くディレクトリ。`make setup`(`git config core.hooksPath .githooks`)で有効になる。設定は worktree 全体で共有されるので、1 回やれば足りる。

- `post-checkout`: ブランチの切り替えと `git worktree add` のあとに `scripts/setup-worktree.sh` を呼ぶ
- hook には処理を書かず、`scripts/` のスクリプトを呼ぶだけにする(Orca の `orca.yaml` と同じ処理を共用するため)
- ファイル名は git が決めた hook の名前にし、実行権限を付けてコミットする
