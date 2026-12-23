BIN := bin/diorama-server
IMAGE ?= diorama-server:latest

.PHONY: build test vet run docker clean

build:
	CGO_ENABLED=0 go build -trimpath -o $(BIN) ./cmd/diorama-server

test:
	go test ./...

vet:
	go vet ./...

# Needs DIORAMA_ABS_URL, DIORAMA_ABS_API_KEY and DIORAMA_WHISPER_URL (or
# DIORAMA_TRANSCRIBER=gemini + DIORAMA_GEMINI_API_KEY) in the environment.
run: build
	DIORAMA_DATA_DIR=$${DIORAMA_DATA_DIR:-./data} ./$(BIN)

docker:
	docker build -t $(IMAGE) .

clean:
	rm -rf bin
