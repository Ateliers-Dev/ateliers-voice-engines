# Ateliers Voice Engines

> 作成日: 2026-12-15 JST
> 更新日: 2026-12-15 JST
> 作成者: Codex

[共通ライブラリ](src/Ateliers.Voice.Engines/README.md) と、それを利用する [VOICEVOX](src/Ateliers.Voice.Engines.VoicevoxTools/README.md)・[VOICEPEAK](src/Ateliers.Voice.Engines.VoicePeakTools/README.md) 向けの .NET 10 ライブラリです。

## 開発環境

Ateliers.* は公開 R2 feed、外部依存は nuget.org から復元します。公開 feed URL は NuGet.Config に設定済みのため、clone 後に環境変数や認証情報を用意せず復元できます。Visual Studio の起動前に環境変数を設定する必要もありません。

```powershell
dotnet restore --configfile NuGet.Config
dotnet build -c Release --no-restore
dotnet test -c Release --no-build --filter "Category!=Integration"
dotnet pack -c Release --no-build -o packages
./scripts/test-packages.ps1
```

検証には空の packages ディレクトリと PowerShell 7 を使用します。統合テストは各エンジンを準備した環境で個別に実行してください。フォークからの PR には組織のシークレットが渡らないため、保守担当が変更を確認の上で検証します。

## 配布

- main に取り込んだコミットに v<版> タグを付けると、各 csproj の Version が一致する全パッケージを本体から順に R2 に公開します。事前に `./scripts/select-packages.ps1 v0.1.0-alpha.1` のように対象を確認できます。既存の版は再利用しません。
- R2 への公開と復元に成功した後、GitHub Release を作成します。一部失敗時は公開済みの ID と版を照合し、失敗ジョブのみ再実行してください。
- nuget.org への公開は Actions の Voice CI and release で main から既存のタグを指定して手動実行します。対象外の依存が nuget.org だけで復元できなければ停止します。Core の参照版が R2 にしかない間は公開できません。
- ローカルでの復元に資格情報は不要です。GitHub Actions から R2 に公開する際は `NUGET_FEED_R2_ACCOUNT_ID`、`NUGET_FEED_R2_ACCESS_KEY_ID`、`NUGET_FEED_R2_SECRET_ACCESS_KEY`、`NUGET_FEED_R2_PUBLIC_BASE_URI` を使用します。nuget.org への公開には `NUGET_API_KEY` を使用します。
