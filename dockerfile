# Node.js 18のAlpine Linuxベースイメージを使用
FROM node:18-alpine

# メンテナ情報を設定
LABEL maintainer="your-email@example.com"
LABEL description="Node.js Task Manager Application"

# 作業ディレクトリを設定
WORKDIR /app

# package.jsonとpackage-lock.jsonをコピー
# 先にpackage.jsonをコピーして、依存関係のインストールを最適化
COPY package*.json ./

# 依存関係をインストール
# package-lock.jsonが存在しない場合はnpm installを使用
RUN if [ -f package-lock.json ]; then \
      npm ci --only=production; \
    else \
      npm install --only=production; \
    fi && \
    npm cache clean --force

# アプリケーションファイルをコピー
COPY . .

# 非特権ユーザーを作成して使用（セキュリティのため）
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodeuser -u 1001 -G nodejs

# ファイルの所有権を変更
RUN chown -R nodeuser:nodejs /app
USER nodeuser

# アプリケーションが使用するポートを公開
EXPOSE 3000

# ヘルスチェックを設定
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node healthcheck.js

# アプリケーションを起動
CMD ["npm", "start"]
