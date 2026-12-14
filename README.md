# スタンプラリーアプリ

このリポジトリには、複数の Flutter アプリが含まれています。作業するアプリのディレクトリ内で開発・テストしてください。

## 開発の進め方

1. 最新の `develop` ブランチから、作業ごとに `feature/作業内容` ブランチを作成します。
2. feature ブランチで実装し、対象アプリのテストを実行します。
3. feature ブランチを GitHub に push し、**マージ先を `develop`** にした Pull Request を作成します。
4. 変更内容とテスト結果を Pull Request に記載し、レビュー後に `develop` へマージします。
5. リリース時に、`develop` から `main` へマージします。

例：

```sh
git switch develop
git pull origin develop
git switch -c feature/add-stamp-screen
# 実装とテスト
git add <変更したファイル>
git commit -m "Add stamp screen"
git push -u origin feature/add-stamp-screen
```

GitHub 上で Pull Request の **base を `develop`**、compare を作成した feature ブランチに設定してください。`main` や `develop` への直接の変更は避け、作業ごとに Pull Request を作成します。

## CI

`develop` または `main` 宛ての Pull Request と、両ブランチへの push で GitHub Actions が実行されます。変更されたアプリのみを検出し、それぞれ Android のデバッグビルド、iOS シミュレーター向けの署名なしビルド、自動テストを実行します。CI 自体の変更時や Actions 画面からの手動実行時は全アプリを確認します。

ビルドには CI 専用の仮設定を使います。成功しても、本番設定、署名、実機上の動作、配信の確認にはなりません。各アプリの既存テストが失敗した場合は、そのテストを修正するまで CI は失敗します。

CI が失敗した Pull Request をマージできないようにするには、GitHub のブランチ保護ルールで `develop` に対しステータスチェック `CI result` を必須に設定してください。

API キーや `.env`、署名情報などの機密情報はコミットしないでください。各アプリに個別の開発手順がある場合は、対象ディレクトリの README や `AGENTS.md` も確認してください。

Android アプリは [GitHub Actions でのテスト配信と本番ビルドの手順](docs/android-distribution.md) を参照してください。
