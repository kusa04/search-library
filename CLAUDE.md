# search-library

ISBN から近隣の図書館の蔵書状況と通販の価格を横断チェックするアプリ。Zig 製(当初は Go で始め、実装に入る前に Zig へ切り替えた)。
構想は [docs/plan.md](docs/plan.md)、進み具合は [PROGRESS.md](PROGRESS.md) を参照。

## このプロジェクトの目的

個人開発を通じて、リポジトリの持ち主自身が学習すること。主な学習対象は Zig の並行処理(`std.Io` の `async` / `Group` / `Queue` / `Select`、キャンセル、タイムアウト)と、手動のメモリ管理。

- 実装は持ち主が書く。Claude は頼まれない限りコードを代わりに書かない
- Claude の役割は、ヒント・説明・レビュー・調査の補助。基本は `/mentor` で進める
- 環境構築やドキュメント整備など、学習対象でない作業は頼まれれば Claude が行う

## コマンド

```sh
make setup  # clone 後に 1 回だけ。git の hook を有効にし、mise.toml を trust する
make run    # 実行
make build  # zig-out/bin/search-library にビルド
make test   # テスト(ThreadSanitizer 付き)
make fmt    # zig fmt
make check  # 整形・ビルド・テストをまとめて(CI と同じ)
```

Zig のバージョンは `mise.toml` で決めている(`build.zig.zon` の `minimum_zig_version` も同じ値にする)。

Zig は 1.0 前で、バージョンごとに標準ライブラリが変わる。API を説明・レビューするときは記憶に頼らず、手元の標準ライブラリのソース(`zig env` の `std_dir`)で確かめる。

## 構成

```
src/                 Zig のソース(起点は main.zig)
build.zig            ビルドの定義(run / test のステップ)
build.zig.zon        パッケージの定義(名前、Zig の最低バージョン、依存)
docs/                アプリ案などのドキュメント
scripts/             開発用のシェルスクリプト(worktree の準備)
.githooks/           git の hook(`make setup` で有効になる)
orca.yaml            Orca が worktree を作ったときに実行する setup の定義
.claude/skills/      このリポジトリ用の skill(create-pr、code-reviewer)
.github/workflows/   CI
mise.toml            ツールのバージョン
PROGRESS.md          全体のロードマップ(チェックリスト)
```

## PR

PR の作成は create-pr skill(`/create-pr`)で行う。手元レビュー、push、PR 作成、CI の見張り、マージまでを一続きで進める。Zig の実装に対する指摘は Claude が直さず、持ち主に渡す。

## ルール

- ディレクトリを新しく作ったら、その役割を書いた `CLAUDE.md` を必ず置く。役割が変わったら更新する(skill のディレクトリは `SKILL.md` が兼ねる)
- ロードマップの項目が終わったら `PROGRESS.md` のチェックを更新する。項目の追加・変更もここに反映する
- 公開リポジトリなので、API キーなどの秘密情報はコミットしない(`.env` は `.gitignore` 済み)
- 説明・コメント・コミットメッセージは日本語、識別子と技術用語は英語
- 外部 API は利用条件(リクエスト上限、ポーリング間隔、クレジットやリンクの表示義務)を守る
