.PHONY: run build test vet fmt lint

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

lint:
	golangci-lint run
