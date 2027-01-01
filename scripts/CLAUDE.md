# scripts/

開発用のシェルスクリプトを置くディレクトリ。アプリ本体(`src/`)からは使わない。

- `setup-worktree.sh`: worktree を使える状態にする。いまは `mise trust` だけ。worktree ごとに必要な準備が増えたら、ここに足す
  - 呼び出し元は `orca.yaml`(Orca が worktree を作ったとき)と `.githooks/post-checkout`(git でブランチを切り替えた / worktree を作ったとき)の 2 つ。処理はこのスクリプトにまとめ、呼び出し元には書かない
  - checkout や Orca の作成を巻き込んで失敗させないよう、常に 0 で終わらせる
- POSIX sh で書く(`#!/bin/sh`)。実行権限を付けてコミットする
