# scripts/

開発用のシェルスクリプトを置くディレクトリ。アプリ本体(`src/`)からは使わない。

- `setup-worktree.sh`: worktree を使える状態にする。いまは `mise trust` だけ。worktree ごとに必要な準備が増えたら、ここに足す
  - 呼び出し元は `orca.yaml`(Orca が worktree を作ったとき)と `.githooks/post-checkout`(git でブランチを切り替えた / worktree を作ったとき)の 2 つ。処理はこのスクリプトにまとめ、呼び出し元には書かない
  - checkout や Orca の作成を巻き込んで失敗させないよう、常に 0 で終わらせる
  - Orca が worktree を作るときは git の `post-checkout` が効かなかった(2027-01-01 に実際に作って確認)。`orca.yaml` 側の呼び出しは消さない
  - Orca はシェルを開いてから setup を流すので、開いた直後のターミナルには mise の「not trusted」が 1 回出る。setup のあとは出ない
- POSIX sh で書く(`#!/bin/sh`)。実行権限を付けてコミットする
