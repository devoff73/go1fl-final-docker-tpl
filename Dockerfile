# Этап сборки
FROM golang:1.22-alpine AS builder

WORKDIR /app

# Сначала зависимости — для кэширования слоёв
COPY go.mod go.sum ./
RUN go mod download

COPY *.go ./

# modernc.org/sqlite написан на чистом Go, поэтому CGO не нужен
RUN CGO_ENABLED=0 GOOS=linux go build -o /tracker .

# Финальный образ
FROM alpine:3.20

WORKDIR /app

COPY --from=builder /tracker ./tracker
COPY tracker.db ./tracker.db

CMD ["/app/tracker"]
