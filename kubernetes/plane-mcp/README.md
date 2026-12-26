# plane-mcp

[Plane](../plane.template.yaml) を Claude などから操作するための MCP サーバー。
[plane-mcp-server](https://github.com/makeplane/plane-mcp-server) を [mcp-auth-proxy](https://github.com/sigbit/mcp-auth-proxy) で OAuth 付きの HTTP にして公開する。

MCP の URL は `https://plane-mcp.kakkun61.com/mcp`。

## 認証情報

- GitHub の [OAuth App](https://github.com/settings/applications/new)
  - Homepage URL: `https://plane-mcp.kakkun61.com`
  - Authorization callback URL: `https://plane-mcp.kakkun61.com/.auth/github/callback`
- Plane の API キー

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: env
  namespace: plane-mcp
stringData:
  GITHUB_CLIENT_ID: ""
  GITHUB_CLIENT_SECRET: ""
  PLANE_API_KEY: ""
```

## イメージの更新

`release-plane-mcp-` で始まるタグを push すると GitHub Actions がイメージを作る。
その後 `deployment.yaml` のイメージのタグを書き換える。
