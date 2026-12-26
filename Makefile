# Audiobook Companion — development tasks (Flutter app in app/, Go server in server/)
#
# `make help` lists everything. DEVICE and START are overridable:
#   make run DEVICE=<flutter device id>
#   make run-signed-in START=/player

.DEFAULT_GOAL := help

-include local.mk # personal settings, e.g. IPHONE_UDID := <xcrun devicectl list devices>

APP    := app
DEVICE ?=
START  ?= /library
DEVICE_FLAG = $(if $(DEVICE),-d $(DEVICE),)

.PHONY: help setup gen watch run run-signed-in analyze test check sim clean emu brand fonts doctor android-whisper sample-book phone tablet \
	server-build server-test server-vet server-run server-docker server-whisper check-all

help: ## Show this help
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  \033[1m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# --- App (Flutter) -------------------------------------------------------------

setup: ## Install dependencies and run code generation
	cd $(APP) && flutter pub get
	cd $(APP) && dart run build_runner build --delete-conflicting-outputs

gen: ## Run code generation (after touching @riverpod / @freezed / Drift files)
	cd $(APP) && dart run build_runner build --delete-conflicting-outputs

watch: ## Run code generation in watch mode
	cd $(APP) && dart run build_runner watch --delete-conflicting-outputs

run: ## Run the app (DEVICE=<id> to pick a device)
	cd $(APP) && flutter run $(DEVICE_FLAG)

run-signed-in: ## Run signed-in past onboarding (START=/player to jump to a route)
	cd $(APP) && flutter run $(DEVICE_FLAG) \
		--dart-define=MOCK_SIGNED_IN=true \
		--dart-define=MOCK_START=$(START)

analyze: ## Static analysis (app)
	cd $(APP) && flutter analyze

test: ## Run all app tests
	cd $(APP) && flutter test

check: analyze test ## Analyze + test the app (what CI runs)

check-all: check server-vet server-test ## App + server checks

sim: ## Signing-free iOS compile check
	cd $(APP) && flutter build ios --debug --no-codesign

clean: ## Remove build artifacts and generated files, then re-setup
	cd $(APP) && flutter clean
	find $(APP)/lib -name '*.g.dart' -delete
	find $(APP)/lib -name '*.freezed.dart' -delete
	$(MAKE) setup

emu: ## Launch the Android emulator with host-clipboard sharing (paste support)
	@EMU=$$(ls ~/Library/Android/sdk/emulator/emulator 2>/dev/null || which emulator); \
	$$EMU -avd pixel_7_api36 -feature ClipboardSharing >/dev/null 2>&1 & \
	echo "Emulator starting (clipboard sharing on) — waiting for boot…"; \
	adb wait-for-device; echo "Ready."

android-whisper: ## Rebuild libcompanion_whisper.so (whisper.cpp CPU+Vulkan, arm64-v8a)
	$(APP)/tool/android_whisper/build.sh

sample-book: ## Download a public-domain LibriVox audiobook for a test server
	mkdir -p sample-books/orlandoinamorato_2610_librivox
	cd sample-books/orlandoinamorato_2610_librivox && for n in 01 02; do \
		curl -fLO "https://archive.org/download/orlandoinamorato_2610_librivox/orlandoinamorato_$${n}_boiardo_64kb.mp3" || exit 1; \
	done

phone: ## Build + install + launch on the iPhone (IPHONE_UDID=<device id>, or set it in local.mk)
	@test -n "$(IPHONE_UDID)" || { echo "Set IPHONE_UDID (see: xcrun devicectl list devices)"; exit 1; }
	cd $(APP) && flutter build ios --profile
	xcrun devicectl device install app --device $(IPHONE_UDID) $(APP)/build/ios/iphoneos/Runner.app
	xcrun devicectl device process launch --terminate-existing --device $(IPHONE_UDID) dev.essandoh.audiobookcompanion

tablet: ## Build + install + launch on the Android tablet (first adb device)
	cd $(APP) && flutter build apk --profile
	adb install -r $(APP)/build/app/outputs/flutter-apk/app-profile.apk
	adb shell am start -n dev.essandoh.audiobookcompanion/.MainActivity

brand: ## Regenerate app icons + splash screens from the brand mark
	cd $(APP) && flutter test tool/generate_brand_assets.dart
	cd $(APP) && dart run flutter_launcher_icons
	cd $(APP) && dart run flutter_native_splash:create

fonts: ## Re-download bundled fonts from Google Fonts (static TTFs)
	@mkdir -p $(APP)/assets/fonts
	@fetch() { url=$$(curl -s "https://fonts.googleapis.com/css2?family=$$1" -A "" \
		| grep -o 'https://[^)]*\.ttf' | head -1); \
		curl -s -o "$(APP)/assets/fonts/$$2" "$$url"; echo "$(APP)/assets/fonts/$$2"; }; \
	fetch "Fredoka:wght@500" Fredoka-Medium.ttf; \
	fetch "Fredoka:wght@600" Fredoka-SemiBold.ttf; \
	fetch "Fredoka:wght@700" Fredoka-Bold.ttf; \
	fetch "Geist:wght@400" Geist-Regular.ttf; \
	fetch "Geist:wght@500" Geist-Medium.ttf; \
	fetch "Geist:wght@600" Geist-SemiBold.ttf; \
	fetch "IBM+Plex+Mono:wght@500" IBMPlexMono-Medium.ttf

doctor: ## Flutter environment check
	flutter doctor

# --- Server (Go) ---------------------------------------------------------------

server-build: ## Build the Go server binary
	$(MAKE) -C server build

server-test: ## Run the Go server tests
	$(MAKE) -C server test

server-vet: ## go vet the server
	$(MAKE) -C server vet

server-run: ## Run the server locally (configure via COMPANION_* env vars)
	$(MAKE) -C server run

server-docker: ## Build the server Docker image
	$(MAKE) -C server docker

server-whisper: ## Build whisper.cpp's whisper-server (Metal on macOS) for local server runs
	cmake -B build/whisper-server -S third_party/whisper.cpp \
		-DCMAKE_BUILD_TYPE=Release -DWHISPER_BUILD_SERVER=ON \
		-DWHISPER_BUILD_TESTS=OFF -DWHISPER_BUILD_EXAMPLES=ON
	cmake --build build/whisper-server -j --target whisper-server
	@echo "→ build/whisper-server/bin/whisper-server -m <ggml-model.bin> --port 8178"
