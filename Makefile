.PHONY: run build test vet fmt fmt-check lint check

run:
	go run ./cmd/search-library

build:
	go build -o bin/search-library ./cmd/search-library

# -race で goroutine 間のデータ競合を検出する
test:
	go test -race ./...

vet:
	go vet ./...

fmt:
	gofmt -l -w .

# 整形されていないファイルがあれば、その一覧を出して失敗する
fmt-check:
	@out=$$(gofmt -l .); if [ -n "$$out" ]; then echo "gofmt が必要なファイル:"; echo "$$out"; exit 1; fi

lint:
	golangci-lint run

# push の前にまとめて確認する。CI も同じ 4 つを回す
check: fmt-check vet lint test
