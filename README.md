# search-library

本の ISBN から、近隣の図書館の蔵書状況と通販の価格を同時に調べるアプリ。
Go の goroutine と channel を学ぶための個人開発。

アプリの構想は [docs/plan.md](docs/plan.md) を参照。

## 必要なもの

- Go と golangci-lint。バージョンは `mise.toml` にあり、[mise](https://mise.jdx.dev/) を使っていれば `mise install` で揃う

## 使い方

```sh
make check  # 整形・vet・lint・テストをまとめて(CI と同じ)
make run    # 実行
make build  # bin/search-library にビルド
make test   # テスト(-race 付き)
make vet    # go vet
make fmt    # gofmt
make lint   # golangci-lint
```

## 構成

```
cmd/search-library/  CLI のエントリポイント
docs/plan.md         アプリ案
PROGRESS.md          全体のロードマップ(チェックリスト)
```

## API キー

API キーはリポジトリに含めない。`.env` は `.gitignore` で除外している。
