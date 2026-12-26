BIN := bin/companion-server
IMAGE ?= companion-server:latest

.PHONY: build test vet run docker clean

build:
	CGO_ENABLED=0 go build -trimpath -o $(BIN) ./cmd/companion-server

test:
	go test ./...

vet:
	go vet ./...

# Needs COMPANION_ABS_URL, COMPANION_ABS_API_KEY and COMPANION_WHISPER_URL (or
# COMPANION_TRANSCRIBER=gemini + COMPANION_GEMINI_API_KEY) in the environment.
run: build
	COMPANION_DATA_DIR=$${COMPANION_DATA_DIR:-./data} ./$(BIN)

docker:
	docker build -t $(IMAGE) .

clean:
	rm -rf bin
