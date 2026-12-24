# Terraform 設定

- Cloudflare
  - DNS
  - トンネル
- AWS
  - S3
  - IAM

## AWS

Region は `ap-northeast-3` を使う。

`terraform` IAM ユーザーを使うため `aws login --profile terraform` で開いたブラウザーで `terraform` IAM ユーザーとしてサインインする。`make plan` や `make apply` で `terraform` ユーザーが使われるように設定されている。

Windows では `make plan.pwsh` / `make apply.pwsh` を使う。

| ユーザー | 用途 |
|---|---|
| `terraform` | 普段の `plan` / `apply` 用で、IAM は読み取りだけで、バケット内のファイルには触れない |
| `kazuki` | IAM の変更とバケットの新規作成を含む `apply` |

IAM を変更するときは `kazuki` でログインし、プロファイルを指定して実行する。

```console
$ aws login --profile kazuki
$ AWS_PROFILE=kazuki terraform plan
$ AWS_PROFILE=kazuki terraform apply
```

`aws login` はブラウザーでサインイン中のユーザーを使うので、ログイン後に意図したユーザーか確認する。

```console
$ aws sts get-caller-identity --profile kazuki
```

グループやポリシーを Terraform を通さずに追加しても `plan` には出ないので、IAM の変更は必ず Terraform で行う。
