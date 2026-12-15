# search-library

ISBN から近隣の図書館の蔵書状況と通販の価格を横断チェックするアプリ。Go 製。
構想は [docs/plan.md](docs/plan.md)、進み具合は [PROGRESS.md](PROGRESS.md) を参照。

## このプロジェクトの目的

個人開発を通じて、リポジトリの持ち主自身が学習すること。主な学習対象は goroutine / channel / `context` などの Go の並行処理。

- 実装は持ち主が書く。Claude は頼まれない限りコードを代わりに書かない
- Claude の役割は、ヒント・説明・レビュー・調査の補助。基本は `/mentor` で進める
- 環境構築やドキュメント整備など、学習対象でない作業は頼まれれば Claude が行う

## コマンド

```sh
make run    # 実行
make build  # bin/search-library にビルド
make test   # テスト(-race 付き)
make vet    # go vet
make fmt    # gofmt
make lint   # golangci-lint
make check  # 整形・vet・lint・テストをまとめて(CI と同じ)
```

Go と golangci-lint のバージョンは `mise.toml` で決めている。

## 構成

```
cmd/search-library/  CLI のエントリポイント
docs/                アプリ案などのドキュメント
.claude/skills/      このリポジトリ用の skill(create-pr、code-reviewer)
.github/workflows/   CI
mise.toml            ツールのバージョン
PROGRESS.md          全体のロードマップ(チェックリスト)
```

## PR

PR の作成は create-pr skill(`/create-pr`)で行う。手元レビュー、push、PR 作成、CI の見張り、マージまでを一続きで進める。Go の実装に対する指摘は Claude が直さず、持ち主に渡す。

## ルール

- ディレクトリを新しく作ったら、その役割を書いた `CLAUDE.md` を必ず置く。役割が変わったら更新する(skill のディレクトリは `SKILL.md` が兼ねる)
- ロードマップの項目が終わったら `PROGRESS.md` のチェックを更新する。項目の追加・変更もここに反映する
- 公開リポジトリなので、API キーなどの秘密情報はコミットしない(`.env` は `.gitignore` 済み)
- 説明・コメント・コミットメッセージは日本語、識別子と技術用語は英語
- 外部 API は利用条件(リクエスト上限、ポーリング間隔、クレジットやリンクの表示義務)を守る
