# 蔵書・書店の横断チェック アプリ案

## 概要

本のISBNを入力(将来的にはバーコード読み取り)すると、近隣の複数図書館の蔵書状況と通販の価格を同時に調べ、結果を届いた順に表示するモバイルアプリ。

- **解決したいこと**: 「借りられるなら買わない」を数秒で判断できるようにする
- **技術的なねらい**: Goのgoroutineとchannelを、並行処理が自然に必要になる題材で使う
- **対象**: 個人開発、まずは自分用

## データ元

| 用途 | サービス | 登録 | メモ |
| --- | --- | --- | --- |
| 図書館の蔵書 | カーリル図書館API | アプリケーションキーの申請が必要 | 個人でも無償。複数館をまとめて照会でき、貸出中・貸出可などの状況も取得できる |
| 本の基本情報 | openBD | 不要 | タイトル、著者、出版社など。用途は本の販促・紹介目的に限られる |
| 価格と在庫 | 楽天ブックスAPI | アプリIDの登録が必要 | ISBN/JANコードで検索できる |
| 書影(任意) | 国立国会図書館サーチ 書影API | 要確認 | openBDに書影がない本の補完用 |

### カーリルの補足

- 検索キーは「ISBN」と図書館の「システムID」の組み合わせ
- システムIDは図書館データベースAPIから取得する(緯度経度や地名で近くの図書館を引ける)
- 蔵書検索は、結果が揃うまで数秒おきに再問い合わせする方式(要確認:間隔や上限は仕様書を参照)
- リクエスト数に上限があるため、連打や短すぎる間隔の再問い合わせは避ける

## 画面構成

1. **入力画面**
   - ISBNを手入力(第1段階)
   - バーコード読み取り(第2段階)
2. **結果画面**
   - 本の情報カード(タイトル、著者、出版社、書影)
   - 図書館ごとの状況(検索中 → 貸出可 / 貸出中 / 蔵書なし)
   - 通販の価格と在庫
   - 各欄は届いた順に埋まる。取得できなかった欄は「未取得」と表示
3. **設定画面**
   - よく使う図書館の登録(現在地から候補を表示)
   - タイムアウト秒数

## 並行処理の設計

### 基本方針

- データ元ごとにgoroutineを1つ立てる(fan-out)
- 結果は1本のchannelに集約する(fan-in)
- 画面側はchannelを読み、該当する欄だけ更新する
- 全体にタイムアウトをかけ、遅いデータ元は切り捨てる
- 次の検索が始まったら、前の検索はcontextでキャンセルする

### コアのイメージ

```go
type Result struct {
    Source string // "openbd" / "calil" / "rakuten"
    Data   any
    Err    error
    Done   bool   // このデータ元の最終結果かどうか
}

type Source interface {
    Fetch(ctx context.Context, isbn string, out chan<- Result)
}

func Search(ctx context.Context, isbn string, sources []Source) <-chan Result {
    out := make(chan Result)
    ctx, cancel := context.WithTimeout(ctx, 15*time.Second)

    var wg sync.WaitGroup
    for _, src := range sources {
        wg.Add(1)
        go func(s Source) {
            defer wg.Done()
            s.Fetch(ctx, isbn, out) // 途中経過も送る
        }(src)
    }

    go func() {
        wg.Wait()
        cancel()
        close(out)
    }()
    return out
}
```

### カーリルのポーリング

```go
func (c *Calil) Fetch(ctx context.Context, isbn string, out chan<- Result) {
    tick := time.NewTicker(2 * time.Second)
    defer tick.Stop()

    session := ""
    for {
        res, cont, err := c.check(ctx, isbn, session)
        select {
        case out <- Result{Source: "calil", Data: res, Err: err, Done: !cont}:
        case <-ctx.Done():
            return
        }
        if err != nil || !cont {
            return
        }
        session = res.Session

        select {
        case <-tick.C:
        case <-ctx.Done():
            return
        }
    }
}
```

### 学べること

- `select` とtickerによるポーリング
- `context` でのタイムアウトとキャンセル
- `sync.WaitGroup` とchannelのクローズ
- 送信側がブロックしたまま残らない設計(goroutineリークの防止)

## 技術スタック

- **言語**: Go
- **コア**: 標準ライブラリ中心(`net/http`、`context`、`encoding/json`)
- **UI**: Fyne(PC上でモバイル表示を試しながら開発できる)
- **保存**: 登録図書館と検索履歴をローカルに保存(JSONファイルまたはSQLite)

## 開発ステップ

1. **CLI版**: `Search` を完成させ、ターミナルに結果を届いた順に表示
2. **PC版GUI**: Fyneで3画面を作成
3. **モバイルビルド**: Android / iOS向けにビルドして実機確認
4. **バーコード読み取り**: カメラ部分を追加
5. **仕上げ**: 履歴、お気に入り、エラー表示の改善

## 課題と注意点

- **バーコード読み取り**: Goだけで作るUIではカメラの扱いが難所。まず手入力で完成させ、必要になったらカメラ部分だけネイティブで書く
- **iOSビルド**: Macが必要
- **APIキーの扱い**: アプリに埋め込むと取り出される可能性がある。自分用なら設定画面で入力する形が安全
- **利用規約**: 各APIの利用条件(クレジット表記、用途の制限、リクエスト上限)を公開前に確認する
- **バックグラウンド動作**: スマホでは裏で動き続けられないため、検索は画面を開いている間に完結させる

## 拡張アイデア

- 連続スキャン(読み取りを待たせず、裏のワーカーが順に検索)
- 「読みたい本リスト」を定期チェックし、貸出可になったら通知
- 電子書籍や古書の価格も横断
- 図書館までの距離で並び替え

## 参考リンク

- カーリル図書館API: https://calil.jp/doc/api.html
- カーリル図書館API仕様書: https://calil.jp/doc/api_ref.html
- openBD: https://openbd.jp/
- 楽天ブックス系API一覧: https://webservice.rakuten.co.jp/document
- 国立国会図書館サーチ 書影API: https://ndlsearch.ndl.go.jp/help/api/thumbnail
- Go Wiki: Mobile: https://go.dev/wiki/Mobile
