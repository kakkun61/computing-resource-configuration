# plane-web

[Plane](../plane.template.yaml) の web の公式イメージに対し、Caddy のレート制限だけを緩和したイメージ。

Plane は 1 画面の表示で 300 を超えるファイルを読み込むことがあり、公式イメージの上限（クライアント IP ごとに 300 回/分）では HTTP 429 になる。
Helm チャートからは上限を変更できないため、3000 回/分に書き換えたイメージを使う。

## イメージの更新

`release-plane-web-` で始まるタグを push すると GitHub Actions がイメージを作る。
Helm チャートの都合でイメージのタグは `planeVersion` と同じでなければならないため、`Dockerfile` の `FROM` のタグがそのままイメージのタグになる。

Plane を更新するときは次の順に行う。

1. `Dockerfile` の `FROM` のタグを書き換える
2. `release-plane-web-` で始まるタグを push し、イメージができるのを待つ
3. `plane.helm-values.yaml` の `planeVersion` を書き換えて適用する

`planeVersion` を変えずにイメージだけ作り直したときは、Pod を再起動すると反映される。

```console
kubectl -n plane rollout restart deployment/plane-web-wl
```
