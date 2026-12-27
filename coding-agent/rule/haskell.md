# Haskell の書き方

> Claude Opus 5.6 による執筆

手続き型言語を翻訳したようなコードを書かない。
手順ではなく、型と、値の変換の合成として書く。

コード例では、本題に関係しない `import` や定義を省いている。

## 作業順序

1. **データ型を書く**: あり得ない状態を表現できない形にする
2. **関数の型を書く**: 純粋な関数と `MonadIO` の関数を、この時点で分ける
3. **変換の段階を言葉で書く**: 「累計の列を作る → 上限まで取る → 元の値に戻す」のように、手順ではなく、値がどう変わるかで表す
4. **既存の関数を探す**: 各段階に合うものを、型を手がかりに `base` や `containers` などから探す
5. **実装する**: 純粋な関数を合成し、最後に `IO` をつなぐ
6. **点検する**: 末尾の「点検」を行う

実装の途中で型に無理があると分かったら、分岐を足してしのがず、1 に戻る。

## あり得ない状態を型で排除する

「ここには来ないはず」の分岐を書きたくなったら、それは型の設計ミスの兆候である。
分岐を書かず、型の定義に戻って直す。

```haskell
-- 避ける: Done なのに result がない状態を作れてしまい、それを黙殺している
data Job = Job { status :: Status, result :: Maybe Result, err :: Maybe JobError }

summary job = case (status job, result job, err job) of
  (Done, Just r, _)   -> renderResult r
  (Failed, _, Just e) -> renderError e
  (Queued, _, _)      -> "queued"
  _                   -> ""

-- 望ましい: 状態ごとに、その状態で存在する値だけを持たせる
type Job :: Type
data Job = Queued | Done Result | Failed JobError

summary :: Job -> Text
summary Queued     = "queued"
summary (Done r)   = renderResult r
summary (Failed e) = renderError e
```

### 型を疑う兆候

- 同時に `Just` / `Nothing` になるはずの `Maybe` が複数ある
- `Bool` や種別フィールドの値によって、他のフィールドの有効性が変わる
- 同じ条件を複数の関数で検査している（境界で一度だけ解析し、結果を保証する型に変換する）

### 黙殺の禁止

- あり得ない場合を `_ -> ""`、`_ -> pure ()`、`fromMaybe 既定値`、`mapMaybe` などで埋めない
- 自作の直和型には原則 `_` を使わず、構築子を列挙する。構築子を追加したとき、網羅性検査で漏れを検出するためである

### 型の道具を使い分ける

GADTs、DataKinds、型族は通常の道具であり、使用に特別な理由は要らない。

- **直和型**: どの状態の値も同じ関数で受け取り、場合分けする
- **GADTs + DataKinds**: 特定の状態だけを受け付ける関数がある。状態を型の添字にし、誤った状態での呼び出しを型エラーにする
- **型族**: ある型や状態に応じて、対応する型が決まる

```haskell
{-# LANGUAGE DataKinds                #-}
{-# LANGUAGE GADTs                    #-}
{-# LANGUAGE StandaloneKindSignatures #-}

type Phase :: Type
data Phase = Queued | Finished

type Job :: Phase -> Type
data Job p where
  QueuedJob   :: JobSpec -> Job 'Queued
  FinishedJob :: JobSpec -> Result -> Job 'Finished

-- Queued の場合を書く必要がなく、Maybe も error も要らない
resultOf :: Job 'Finished -> Result
resultOf (FinishedJob _ r) = r
```

状態が実行時に決まる値は、境界で存在型に包み、パターンマッチで型の情報を取り戻す。

```haskell
type SomeJob :: Type
data SomeJob where
  SomeJob :: Job p -> SomeJob

finishedResult :: SomeJob -> Maybe Result
finishedResult (SomeJob job) = case job of
  QueuedJob _     -> Nothing
  FinishedJob _ r -> Just r
```

型検査を通すために `unsafeCoerce` や `error` を使わない。必要になったら、添字の設計を見直す。

### 型で排除しきれないように見えるとき

次の順に検討する。前の手段が使えない理由を言えないまま、次へ進まない。

1. **データ型を直す**: 直和型や GADT で、その状態を表現できなくする
2. **引数の型を強める**: `NonEmpty`、スマートコンストラクタ付きの newtype、状態の添字が付いた型を受け取り、検査の責任を境界へ移す
3. **検査の結果を捨てない**: `Bool` で確かめてから取り出すのではなく、検査と同時に値を得る
4. **失敗を戻り値の型に出す**: `Maybe` / `Either` で返し、呼び出し側に判断させる
5. **`error`**: 1〜4 がすべて不適切な場合だけの最終手段

```haskell
-- 避ける
if Map.member k m then use (m Map.! k) else fallback

-- 望ましい（3 の例）
maybe fallback use (Map.lookup k m)
```

`error` を使う場合は、次をすべて満たすこと。

- 成り立つはずの不変条件と、1〜4 では駄目な理由をコメントに書く
- メッセージに、関数名と破れた不変条件を含める
- 作業報告で、`error` を使ったことと場所を伝える

`undefined`、`head`、`fromJust`、`Map.!`、`read` などの部分関数も `error` と同じ扱いとする。
`error` を避けるために黙殺へ戻ってはならない。

## 繰り返し

次の順に検討する。

1. **名前の付いた関数の合成**: `map`、`filter`、`takeWhile`、`scanl`、`zip`、`traverse` など
2. **単純な畳み込み**
3. **明示的な再帰**

`foldr` で関数を組み立てて状態を運ぶなど、畳み込みに細工が要るなら、再帰を選ぶ。

```haskell
takeWithin :: Int -> [Int] -> [Int]

-- 避ける: 累計、打ち切り、取り出しが 1 つのループに混ざっている
takeWithin limit = go 0
  where
    go _ [] = []
    go total (x:xs)
      | total' > limit = []
      | otherwise      = x : go total' xs
      where
        total' = total + x

-- 望ましい: 変換の段階が、そのまま式に現れる
takeWithin limit xs =
  map fst . takeWhile ((<= limit) . snd) $ zip xs (scanl1 (+) xs)
```

## 状態

可変変数の代わりとして `State` や `IORef` を使わない。状態の広がりに応じて選ぶ。

- **引数と戻り値、または `scanl` / `mapAccumL` など**: 状態が 1 つの走査で閉じる
- **`State`**: 状態を使う小さな処理が複数あり、それらを組み合わせる（名前の生成、パーサーなど）
- **`ST`**: 破壊的更新が計算量や性能に効く。外から見れば純粋な関数にする
- **`IORef` / `MVar` / `TVar`**: コールバックやスレッドの間で、実行中に状態を共有する必要がある

```haskell
label :: Traversable t => t a -> t (Int, a)

-- 避ける: get / put が変数の読み書きをなぞっているだけ
label = flip evalState 0 . traverse step
  where
    step x = do
      n <- get
      put (n + 1)
      pure (n, x)

-- 望ましい
label = snd . mapAccumL (\n x -> (n + 1, (n, x))) 0
```

## IO

判断は純粋な関数に出し、`IO` は入力の取得と結果の実行だけにする。

```haskell
-- 避ける: 判断が IO のループに埋もれている
expireAll :: IO ()
expireAll = do
  now <- getCurrentTime
  sessions <- loadSessions
  forM_ sessions $ \s ->
    when (expiresAt s < now) $
      deleteSession (sessionId s)

-- 望ましい: 判断は純粋で、IO はつなぐだけ
expired :: UTCTime -> [Session] -> [SessionId]
expired now = map sessionId . filter ((< now) . expiresAt)

expireAll :: MonadIO m => m ()
expireAll = do
  now <- liftIO getCurrentTime
  sessions <- loadSessions
  traverse_ deleteSession (expired now sessions)
```

- 判断の結果が複数種類になるなら、`Renew Session | Delete SessionId` のような直和型で返す
- `IO` と判断が交互に並ぶ処理は、素直に `do` で書き、判断の部分だけを純粋な関数に切り出す
- 型は、なるべく `IO a` ではなく `MonadIO m => m a` とする。`liftIO` は `IO` を直接呼ぶ末端に寄せる
- `bracket` や `forkIO` のように処理を引数に取る関数は、`MonadUnliftIO` を使う
- 作用を制限したい場合や実装を差し替えたい場合は、`MonadSessionStore m => m ()` のような型クラス制約を使う
- `effectful` などの作用ライブラリは、プロジェクトがすでに採用している場合だけ使う

## Maybe と Either の処理

- **`maybe` / `either`**: 両方の分岐が、値や関数名、短い合成で書ける
- **`case`**: 分岐の中に複数行のラムダが要る、または 3 通り以上に分かれる
- **`do` / `traverse` / `<|>`**: 失敗し得る処理が続く。`case` を入れ子にしない

```haskell
greeting :: Map UserId User -> UserId -> Text
greeting users uid =
  "ようこそ、" <> maybe "ゲスト" userName (Map.lookup uid users) <> "さん"
```

## 抽象

`mconcat` や `traverse` など、既存の構造に当てはまらないかを確かめてから書く。

- **標準の型クラス**: 法則を満たし、演算に自然な意味があれば、積極的にインスタンスを定義する。合わせ方が複数考えられるなら、newtype で区別する
- **自作のコンテナ型**: `Functor` / `Foldable` / `Traversable` を導出し、専用の走査関数を書かない
- **自作の型クラス**: 複数のインスタンスが実際に必要で、共通の法則か明確な契約を書ける場合だけ定義する。それ以外は関数を引数で渡す
- **関数の型**: 実装がリスト固有の性質を使わないなら、`Foldable t` や `Traversable t` に一般化する

```haskell
-- 1 件分の集計と、集計同士の合わせ方を分ける
type Summary :: Type
data Summary = Summary { requests :: !Int, failures :: !Int }

instance Semigroup Summary where
  Summary r1 f1 <> Summary r2 f2 = Summary (r1 + r2) (f1 + f2)

instance Monoid Summary where
  mempty = Summary 0 0

summarize :: Foldable t => t Response -> Summary
summarize = foldMap' (Summary 1 . failureCount)
```

## 言語拡張

- 使う拡張は、各ファイルの冒頭に `LANGUAGE` プラグマで書く
- 1 つのプラグマに 1 つの拡張だけを書き、アルファベット順に並べる
- そのファイルで使う拡張だけを書き、不要になったら消す
- cabal の `default-extensions` や `ghc-options` の `-X` で有効にしない
- `default-language` は `Haskell2010` とする。`GHC2021` や `GHC2024` は多数の拡張を暗黙に有効にするので使わない

## 警告

警告の設定は <https://github.com/kakkun61/haskell-project-template/> に従う。
`haskell-project-template.cabal` の `common common` と `common release` を、GHC のバージョンによる条件分岐ごと使う。

- ライブラリと実行ファイルは `release`、テストは `common` を `import` する
- 手元では `cabal.project.local` で `-Werror` を付ける。このファイルはコミットしない
- 警告は原因を直して消す。`-Wno-…` や `OPTIONS_GHC` による抑制が必要なときは、対象の警告と理由を示し、承認を得てから行う

この設定では、特に次のことが必要になる。

- 型の宣言に、単独の種注釈を付ける（`type Job :: Type`。`StandaloneKindSignatures` を使う）
- `deriving` に戦略を書く（`deriving stock (Eq, Show)`。`DerivingStrategies` を使う）
- モジュールの公開リストを書く
- `import` は、取り込む名前を列挙するか、`qualified` にする
- 複数の構築子を持つ型で、一部の構築子にしかないフィールドを定義しない
- 使っていない制約とパッケージを残さない

## 点検

`Makefile` があれば `make build`、`make test`、`make lint`、`make format` を実行し、警告が残っていないことを確かめる。

次の兆候が残っていれば、該当する節に戻って直す。

- 黙殺の分岐、`error`、部分関数
- 名前の付いた関数で置き換えられる `go`
- 変数の読み書きをなぞるだけの `get` / `put` や `IORef`
- `IO` の中に埋もれた判断
- 入れ子の `case`
