# Android アプリのテスト配信と本番リリース

対象は `stamp_rally_v2_company`、`stamp_rally_v2_new`、`stamp_rally_v2_jinguu`、`stamp_rally_v2_member`、`stamp_rally_v2_fvm` です。

GitHub Actions の **Android build and distribution** は、PR やマージで変更されたアプリを選びます。各アプリの依存関係の取得、静的解析、テスト、署名付きビルドは GitHub のランナーで実行します。PR では解析とテストが動きます。配信設定だけを変更した場合や再ビルドしたい場合は、ワークフローが既定ブランチに入った後、Actions の **Run workflow** で `develop` または `main` と対象アプリを指定できます。

## company テスト配信で使う GitHub 設定キー

GitHub リポジトリの **Settings → Environments** で、ジョブごとに次のキーを登録します。表にはキー名と用途を記載しています。

| Environment | 種類 | キー | 用途・取得先 |
| --- | --- | --- | --- |
| `company-test-build` | Secret | `COMPANY_TEST_DART_DEFINES` | company の開発用ビルド設定 JSON。開発用 Android パッケージ名などを指定する |
| `company-test-build` | Secret | `COMPANY_TEST_KEYSTORE_BASE64` | Android テスト APK 署名用のキーストアファイルを Base64 に変換した内容 |
| `company-test-build` | Secret | `COMPANY_TEST_KEY_PROPERTIES` | 同じ署名鍵に対応する `storePassword`、`keyPassword`、`keyAlias`。ワークフローが `storeFile` を追加する |
| `company-test-build` | Variable | `COMPANY_TEST_ANDROID_PACKAGE` | Firebase に登録した company テスト版の Android パッケージ名 |
| `android-test-distribution` | Secret | `FIREBASE_SERVICE_ACCOUNT` | 配信先 Firebase プロジェクトで App Distribution の権限を持つ Google Cloud サービスアカウントの鍵 JSON |
| `android-test-distribution` | Variable | `COMPANY_FIREBASE_APP_ID_ANDROID` | Firebase のプロジェクト設定に表示される company 開発版の Android App ID |
| `android-test-distribution` | Variable | `COMPANY_FIREBASE_TESTER_GROUPS` | Firebase App Distribution の「テスターとグループ」に表示される配信先のグループエイリアス |
| `supabase-develop` | Secret | `SUPABASE_ACCESS_TOKEN` | Supabase の Access Tokens で発行する個人アクセストークン。CLI が開発用プロジェクトに接続するために使う |
| `supabase-develop` | Secret | `SUPABASE_DB_PASSWORD` | 開発用 Supabase プロジェクトの Postgres パスワード。CLI がマイグレーションを適用するために使う |

Supabase のトークンは `stamp-rally-develop` に絞り、`Project settings`、`API keys`、`API key secrets` を **Read only** に設定します。DB パスワードの設定場所は、対象プロジェクトの **Database → Settings** です。 [Supabase のトークン権限](https://supabase.com/docs/guides/platform/personal-access-tokens)

## Firebase App Distribution の初回設定

テスト配信用 Firebase プロジェクトを1つ用意し、配信する Android アプリをそれぞれのテスト用パッケージ名で登録します。アプリごとの Firebase App ID とテスターグループのエイリアスを控えます。同じテスターに配信するアプリは1つのグループを共用できます。アプリの更新時も同じテスト用署名鍵を使います。 [Firebase の Android 配信手順](https://firebase.google.com/docs/app-distribution/android/distribute-cli)

GitHub の Settings → Environments に `android-test-distribution` を作り、Deployment branches は `develop` に設定します。Required reviewers を設定してから、配信用の資格情報を登録します。Required reviewers を使えない場合は、Actions の署名済み APK を取得し、Firebase コンソールで配信先を確認して配信します。 [GitHub Environments の設定](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)

| 種類 | 名前 | 値 |
| --- | --- | --- |
| Secret | `FIREBASE_SERVICE_ACCOUNT` | 共通の Firebase プロジェクトで App Distribution の配信権限を持つサービスアカウントの JSON |
| Variable | `<APP>_FIREBASE_APP_ID_ANDROID` | 各アプリの Firebase Android App ID |
| Variable | `<APP>_FIREBASE_TESTER_GROUPS` | 各アプリのテスターグループのエイリアス |

`<APP>` は `COMPANY`、`NEW`、`JINGUU`、`MEMBER`、`FVM` のいずれかです。たとえば `NEW_FIREBASE_APP_ID_ANDROID` と `NEW_FIREBASE_TESTER_GROUPS` を登録します。

## 署名付きビルドの初回設定

配信対象のアプリごとに、`<app>-test-build` と `<app>-production-build` を作成します。例として `new-test-build` は `develop`、`new-production-build` は `main` からのみ実行できるよう Deployment branches を設定します。

| 種類 | 名前 | 値 |
| --- | --- | --- |
| Variable | `<APP>_<STAGE>_ANDROID_PACKAGE` | テストでは Firebase に登録したテスト用パッケージ名。本番では Google Play に登録したパッケージ名 |
| Secret | `<APP>_<STAGE>_DART_DEFINES` | JSON。テストの `flavor` は `develop`、本番は `production`。上記パッケージ名を `appId` に指定し、`appNameAndroid`、対象環境の `supabaseUrl`、クライアント用 `anonKey` を含める |
| Secret | `<APP>_<STAGE>_KEYSTORE_BASE64` | キーストアの Base64。テスト用の鍵、または Google Play に登録した本番のアップロード鍵 |
| Secret | `<APP>_<STAGE>_KEY_PROPERTIES` | `storePassword`、`keyPassword`、`keyAlias` を含む Java properties |

`<STAGE>` は `TEST` または `PRODUCTION` です。たとえば `jinguu-test-build` には `JINGUU_TEST_ANDROID_PACKAGE` と、それに対応するテスト用 Secrets を登録します。 [Flutter の署名と AAB ビルド](https://docs.flutter.dev/deployment/android)

## テストから本番まで

1. 次回 Google Play に提出するなら、対象アプリの `pubspec.yaml` の `version` の `+` 以降を、登録済みより大きいビルド番号にします。
2. `develop` にマージします。Actions で対象アプリのテスト結果と `<app>-android-test-apk` を確認し、Firebase のアプリとグループを確認します。配信するときは Actions の **Run workflow** で `develop` と対象アプリを選択し、`distribute` を有効にして起動してから配信ジョブを承認します。
3. Firebase の招待から Android 端末にインストールして、対象アプリの変更を実機で確認します。確認したアプリ、`develop` のコミット、結果を `develop` → `main` の PR に記録します。その後に対象アプリの変更が入った場合は新しいビルドを確認します。
4. `main` へマージすると Actions が `<app>-android-production-aab` を作ります。AAB をダウンロードし、Google Play Console の対象アプリで本番リリースを作成します。 [Flutter の Android リリース手順](https://docs.flutter.dev/deployment/android)

## 開発用 Supabase

Android の `develop` ビルドは company の開発設定から `stamp-rally-develop` の URL と公開クライアントキーを読み込みます。アプリごとのパッケージ名などは既存のビルド設定から取得します。

Firebase へのアップロードが成功した後、Actions が開発用 Supabase のマイグレーションを適用します。GitHub の `supabase-develop` 環境で Deployment branches を `develop` に絞り、Environment secrets に `SUPABASE_ACCESS_TOKEN`（Supabase の個人アクセストークン）と `SUPABASE_DB_PASSWORD`（開発用 DB パスワード）を登録してください。

マイグレーションジョブだけが失敗した場合は **Re-run failed jobs** で再試行できます。適用済みのマイグレーションは再適用されません。
