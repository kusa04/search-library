.PHONY: setup run build test fmt fmt-check check

# clone したあとに 1 回だけ実行する。git の hook(.githooks/)を有効にし、いまの worktree を準備する
setup:
	git config core.hooksPath .githooks
	./scripts/setup-worktree.sh

run:
	zig build run

# zig-out/bin/search-library にビルドする
build:
	zig build

# ThreadSanitizer 付きで回し、スレッド間のデータ競合を検出する(build.zig で有効にしている)
test:
	zig build test --summary all

fmt:
	zig fmt .

# 整形されていないファイルがあれば、その一覧を出して失敗する
fmt-check:
	zig fmt --check .

# push の前にまとめて確認する。CI も同じ 3 つを回す
check: fmt-check build test
