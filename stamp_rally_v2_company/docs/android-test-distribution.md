# 企業向け Android アプリの配信確認

署名設定、Firebase への配信、Google Play リリースは [共通の Android 配信手順](../../docs/android-distribution.md) を参照してください。企業向けアプリの設定名は `COMPANY` で始まります。

1. テスト用 Supabase に [参加・取得人数の SQL](participation-setup.md) を適用します。
2. Android 端末で Firebase の招待を開いてアプリをインストールし、ログインします。
3. イベント一覧の「未参加」「参加中」「完了済み」で、各イベントの参加人数を確認します。
4. 「スタンプラリー開始する」を押して一覧に戻り、対象イベントの人数が1人増えることを確認します。
5. 本番リリース前に、本番用 Supabase に [参加・取得人数の SQL](participation-setup.md) が適用済みであることを確認します。
