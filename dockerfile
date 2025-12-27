FROM golang:alpine3.23 as builder

WORKDIR /app

COPY ./ ./
RUN go mod tidy
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o goapp .

# == Run Stage ==

FROM alpine:3.23 as run

RUN addgroup -S app && adduser -S -G app -u 10001 app
RUN apk update && apk add --no-cache \
  ca-certificates \
  tzdata 

ENV TZ=Asia/Bangkok

WORKDIR /app

COPY --from=builder /app/goapp ./goapp

# Permissions
RUN chown -R app:app /app && chmod 0755 /app/goapp

# Drop root
USER app:app

EXPOSE 2000

CMD ["./goapp"]
