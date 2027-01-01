# search-library

本の ISBN から、近隣の図書館の蔵書状況と通販の価格を同時に調べるアプリ。
Zig の並行処理(`std.Io`)とメモリ管理を学ぶための個人開発。

アプリの構想は [docs/plan.md](docs/plan.md) を参照。

## 必要なもの

- Zig。バージョンは `mise.toml` にあり、[mise](https://mise.jdx.dev/) を使っていれば `mise install` で揃う

## 使い方

```sh
make setup  # clone 後に 1 回だけ。git の hook を有効にし、mise.toml を trust する
make check  # 整形・ビルド・テストをまとめて(CI と同じ)
make run    # 実行
make build  # zig-out/bin/search-library にビルド
make test   # テスト(ThreadSanitizer 付き)
make fmt    # zig fmt
```

## 構成

```
src/                 Zig のソース(起点は main.zig)
build.zig            ビルドの定義
docs/plan.md         アプリ案
PROGRESS.md          全体のロードマップ(チェックリスト)
LEARNED.md           Zig の学習ログ
```

## API キー

API キーはリポジトリに含めない。`.env` は `.gitignore` で除外している。
