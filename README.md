# Zoom Phone コールログ管理システム

Zoom Phone APIを使用した社内向けコールログ管理Webアプリケーションです。通話履歴の一覧表示、詳細情報の閲覧、AI要約、文字起こしへのアクセスが可能です。

## 機能

- **コールログ一覧表示**: Zoom Phoneの通話履歴を一覧で表示
- **詳細情報表示**: 個別の通話の詳細情報を表示
- **文字起こし**: 通話の音声を文字起こししたテキストを表示
- **AI要約**: 通話内容のAI生成要約を表示
- **レスポンシブデザイン**: モバイルからデスクトップまで対応

## 技術スタック

- **Next.js 14** (App Router)
- **TypeScript**
- **Tailwind CSS**
- **Zoom Phone API**

## 前提条件

- Node.js 18.x 以上
- npm または yarn
- Zoomアカウント（Server-to-Server OAuth対応）
- Zoom Phone ライセンス

## Zoom API設定

### 1. Zoom Server-to-Server OAuth アプリの作成

1. [Zoom App Marketplace](https://marketplace.zoom.us/)にアクセス
2. 「Develop」→「Build App」をクリック
3. 「Server-to-Server OAuth」を選択
4. アプリ名を入力して作成

### 2. 必要なスコープの設定

以下のスコープを有効にしてください：

- `phone:read:call_history:admin` - コールログの読み取り
- `phone:read:recording:admin` - 録音の読み取り
- `phone:read:recording_transcript:admin` - 文字起こしの読み取り

### 3. 認証情報の取得

アプリの設定画面から以下の情報を取得：

- Account ID
- Client ID
- Client Secret

## インストール

```bash
# リポジトリのクローン
git clone <repository-url>
cd Repo1

# 依存パッケージのインストール
npm install
```

## 環境変数の設定

プロジェクトのルートディレクトリに `.env.local` ファイルを作成し、以下の環境変数を設定してください：

```bash
ZOOM_ACCOUNT_ID=your_account_id_here
ZOOM_CLIENT_ID=your_client_id_here
ZOOM_CLIENT_SECRET=your_client_secret_here
```

`.env.example` ファイルをコピーして使用することもできます：

```bash
cp .env.example .env.local
```

その後、`.env.local` ファイルを編集して実際の認証情報を入力してください。

## 開発環境での実行

```bash
npm run dev
```

ブラウザで [http://localhost:3000](http://localhost:3000) を開いてアプリケーションにアクセスします。

## 本番環境へのビルド

```bash
# ビルド
npm run build

# 本番サーバーの起動
npm start
```

## プロジェクト構造

```
.
├── app/
│   ├── api/                      # API Routes
│   │   ├── call-logs/           # コールログAPI
│   │   │   ├── route.ts         # コールログ一覧取得
│   │   │   └── [id]/route.ts    # コールログ詳細取得
│   │   └── recordings/          # 録音関連API
│   │       └── [id]/
│   │           ├── transcript/  # 文字起こし取得
│   │           └── summary/     # 要約取得
│   ├── call-logs/               # コールログ詳細ページ
│   │   └── [id]/page.tsx
│   ├── layout.tsx               # ルートレイアウト
│   ├── page.tsx                 # トップページ（一覧）
│   └── globals.css              # グローバルスタイル
├── lib/
│   └── zoom-api.ts              # Zoom Phone APIクライアント
├── .env.example                 # 環境変数のサンプル
├── package.json
└── README.md
```

## 使い方

### コールログ一覧の表示

トップページ（`/`）にアクセスすると、最新のコールログが一覧表示されます。

- 発信者/受信者の名前と電話番号
- 通話方向（着信/発信）
- 通話時間
- 日時
- ステータス

### コールログ詳細の表示

一覧から「詳細を見る」をクリックすると、以下の情報が表示されます：

1. **詳細情報タブ**: 通話の基本情報
2. **文字起こしタブ**: 音声の文字起こし（利用可能な場合）
3. **要約タブ**: AIによる通話内容の要約（利用可能な場合）

## 注意事項

- Zoom Phone APIには利用制限があります。詳細は[Zoom API Documentation](https://developers.zoom.us/docs/api/)を参照してください
- 文字起こしと要約機能は、Zoom Phoneの設定で有効になっている必要があります
- 録音が存在しない通話では、文字起こしと要約は表示されません

## トラブルシューティング

### APIエラーが発生する場合

1. 環境変数が正しく設定されているか確認
2. Zoom APIのスコープが正しく設定されているか確認
3. Zoom Phoneライセンスが有効か確認

### 文字起こし/要約が表示されない場合

1. 録音が有効になっているか確認
2. 文字起こし機能がZoom Phone設定で有効になっているか確認
3. AI要約機能が利用可能なプランか確認

## ライセンス

このプロジェクトは社内利用を目的としています。

## サポート

問題が発生した場合は、プロジェクトの管理者に連絡してください。
