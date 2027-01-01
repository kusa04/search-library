.PHONY: run build test fmt fmt-check check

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
