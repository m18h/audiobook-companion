# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS build
ARG TARGETOS TARGETARCH
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags="-s -w" -o /out/companion-server ./cmd/companion-server

FROM alpine:3.22
# ffmpeg: chapter audio → 16 kHz WAV chunks (whisper) / AAC clips (Gemini).
RUN apk add --no-cache ffmpeg ca-certificates tzdata \
 && adduser -D -H -u 10001 companion \
 && mkdir /data && chown companion:companion /data
COPY --from=build /out/companion-server /usr/local/bin/companion-server
USER companion
ENV COMPANION_DATA_DIR=/data \
    COMPANION_LISTEN=:8484
VOLUME /data
EXPOSE 8484
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD wget -qO- http://127.0.0.1:8484/healthz >/dev/null || exit 1
ENTRYPOINT ["companion-server"]
