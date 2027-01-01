# 蔵書・書店の横断チェック アプリ案

## 概要

本のISBNを入力(将来的にはバーコード読み取り)すると、近隣の複数図書館の蔵書状況と通販の価格を同時に調べ、結果を届いた順に表示するモバイルアプリ。

- **解決したいこと**: 「借りられるなら買わない」を数秒で判断できるようにする
- **技術的なねらい**: Zigの並行処理(`std.Io`)と手動のメモリ管理を、並行処理が自然に必要になる題材で使う(当初はGoのgoroutineとchannelを学ぶ案だったが、実装に入る前にZigへ切り替えた)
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

- データ元ごとにtaskを1つ立てる(fan-out)
- 結果は1本のキューに集約する(fan-in)
- 画面側はキューを読み、該当する欄だけ更新する
- 全体にタイムアウトをかけ、遅いデータ元は切り捨てる
- 次の検索が始まったら、前の検索はキャンセルする

### Goの部品とZigの部品の対応

下の「コアのイメージ」と「カーリルのポーリング」は、Goで書く予定だったころのスケッチ。設計の考え方はそのまま使い、Zig(0.17、`std.Io`)では次の部品に置き換えて自分で書く。

| Goのスケッチ | Zigで当たるもの | 違い |
| --- | --- | --- |
| `go func()` | `io.async` / `io.concurrent` | 戻り値の `Future` を必ず `await` か `cancel` する。`async` は並行に動く保証がなく、`concurrent` は保証する代わりに失敗しうる |
| `sync.WaitGroup` | `Io.Group` | まとめて `await` / `cancel` できる |
| `chan Result` | `Io.Queue(Result)` | バッファは呼ぶ側が渡す。`close` すると受信側に `error.Closed` が返る |
| `select` | `Io.Select` | 複数のtaskのうち先に終わったものを受け取る。Goの `select` と同じ形ではない |
| `context` のキャンセル | `Future.cancel` / `Group.cancel` | 値を引き回さない。taskは次のIo呼び出しで `error.Canceled` を受け取るので、握りつぶさず上に返す |
| `context.WithTimeout` | `Io.Timeout`、期限で `cancel` するtask | 決まった書き方を探すところから |
| `time.NewTicker` | `io.sleep` | 待っている間もキャンセルが届く |
| `any` の `Data` | tagged union | データ元ごとの型をコンパイル時に決める |
| `Source` インターフェース | 関数ポインタを持つ構造体、tagged union、`anytype` など | interfaceがないので表現方法を選ぶ |
| GCに任せる | allocatorを引数で受け取り、`defer` / `errdefer` で解放 | キューに入れた結果を誰が解放するかを決める必要がある |

Zigは1.0前で標準ライブラリが変わるので、使う前に手元のソース(`zig env` の `std_dir` にある `Io.zig`)で確かめる。

### コアのイメージ(Go版のスケッチ)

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

### カーリルのポーリング(Go版のスケッチ)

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

- 間隔を空けたポーリングと、待っている間に届くキャンセル
- タイムアウトとキャンセルの伝え方(`error.Canceled`)
- `Io.Group` での待ち合わせと `Io.Queue` のクローズ
- 送信側がブロックしたまま残らない設計(taskのリークの防止)
- 並行処理をまたぐメモリの所有(誰が確保し、誰が解放するか)

## 技術スタック

- **言語**: Zig(バージョンは `mise.toml`)
- **コア**: 標準ライブラリ中心(`std.http.Client`、`std.Io`、`std.json`)
- **UI**: 未定。Goでは Fyne を使う予定だったが、Zigには同等のものがない。Zigのコアを C ABI のライブラリにして UI を Swift / Kotlin で書く案、ZigのGUIライブラリを使う案などを、CLI版のあとで比べて決める
- **保存**: 登録図書館と検索履歴をローカルに保存(JSONファイルまたはSQLite)

## 開発ステップ

1. **CLI版**: `Search` を完成させ、ターミナルに結果を届いた順に表示
2. **PC版GUI**: UIの方針を決めて3画面を作成
3. **モバイルビルド**: Android / iOS向けにビルドして実機確認
4. **バーコード読み取り**: カメラ部分を追加
5. **仕上げ**: 履歴、お気に入り、エラー表示の改善

## 課題と注意点

- **バーコード読み取り**: カメラの扱いが難所。まず手入力で完成させ、UIの方針に合わせてカメラ部分をネイティブで書く
- **Zigのバージョン**: 1.0前で、バージョンを上げると標準ライブラリの書き方が変わることがある。上げるときはリリースノートを読む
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
- Zig の言語リファレンスと標準ライブラリ: https://ziglang.org/documentation/0.17.1/
