# ---- 1. ビルドする ----
FROM golang:1.24-alpine AS build
WORKDIR /src

# 依存の取得。go.mod が変わらなければキャッシュが使われる
COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 go build -o /out/app .

# ---- 2. 動かす (ビルド道具は含めない) ----
FROM alpine:3
WORKDIR /app
COPY --from=build /out/app ./app
# main.go は作業フォルダの statics を配信する
COPY statics ./statics

# Launchs の HTTP ポートには 1323 を指定する
EXPOSE 1323
CMD ["./app"]
