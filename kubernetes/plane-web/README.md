# plane-web

[Plane](../plane.template.yaml) の web のイメージに次の変更を加えたもの。

- コメント欄の Enter を改行、Ctrl/⌘+Enter を確定にする
- 空の入力欄で日本語を入力すると 1 文字目が勝手に確定される不具合を直す
- Caddy のレート制限を緩和する

## コメント欄のキー操作

スマートフォンでは Shift+Enter を入力できず、コメントを改行できない。
[フォーク](https://github.com/kakkun61/plane)の `deploy` ブランチに公式の版とパッチを置き、`v1.5.1-custom.1` のようなタグを push すると、GitHub Actions が `ghcr.io/kakkun61/plane-frontend` に同名のタグのイメージを作る。
これを `Dockerfile` の `FROM` に使う。

[makeplane/plane#9081](https://github.com/makeplane/plane/pull/9081) を含む版が出たら、`FROM` を公式イメージ `docker.io/makeplane/plane-frontend` に戻し、Plane の設定で確定のキーを選ぶ。
ただし、1 文字目が確定される不具合は #9081 では直らないので、公式イメージで直っていることも確かめる。

## レート制限

Plane は 1 画面の表示で 300 を超えるファイルを読み込むことがあり、公式イメージの上限（クライアント IP ごとに 300 回/分）では HTTP 429 になる。
Helm チャートからは上限を変更できないため、3000 回/分に書き換えたイメージを使う。

## イメージの更新

`release-plane-web-` で始まるタグを push すると GitHub Actions がイメージを作る。
Helm チャートの都合でイメージのタグは `planeVersion` と同じでなければならないため、`Dockerfile` の `FROM` のタグから `-custom.*` を除いたものがイメージのタグになる。

Plane を更新するときは次の順に行う。

1. フォークの `deploy` ブランチを新しい版に載せ替え、`-custom.*` の付いたタグを push し、イメージができるのを待つ
2. `Dockerfile` の `FROM` のタグを書き換える
3. `release-plane-web-` で始まるタグを push し、イメージができるのを待つ
4. `plane.helm-values.yaml` の `planeVersion` を書き換えて適用する

`planeVersion` を変えずにイメージだけ作り直したときは、Pod を再起動すると反映される。

```console
kubectl -n plane rollout restart deployment/plane-web-wl
```
