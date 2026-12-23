# syntax=docker/dockerfile:1

FROM golang:1.27-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/diorama-server ./cmd/diorama-server

FROM alpine:3.22
# ffmpeg: chapter audio → 16 kHz WAV chunks (whisper) / AAC clips (Gemini).
RUN apk add --no-cache ffmpeg ca-certificates tzdata \
 && adduser -D -H -u 10001 diorama \
 && mkdir /data && chown diorama:diorama /data
COPY --from=build /out/diorama-server /usr/local/bin/diorama-server
USER diorama
ENV DIORAMA_DATA_DIR=/data \
    DIORAMA_LISTEN=:8484
VOLUME /data
EXPOSE 8484
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD wget -qO- http://127.0.0.1:8484/healthz >/dev/null || exit 1
ENTRYPOINT ["diorama-server"]
