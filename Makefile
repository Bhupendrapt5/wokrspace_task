.DEFAULT_GOAL := help

.PHONY: help get gen gen-watch gen-clean analyze test format clean run run-dev run-prod build-dev build-prod ci

help: ## Show this help
	@echo "Available targets:"
	@echo "  get          Install dependencies (flutter pub get)"
	@echo "  gen          Run build_runner once (freezed/json_serializable/injectable codegen)"
	@echo "  gen-watch    Run build_runner in watch mode (regenerates on save)"
	@echo "  gen-clean    Wipe stale generated output, then regenerate from scratch"
	@echo "  analyze      Run flutter analyze"
	@echo "  test         Run flutter test"
	@echo "  format       Run dart format on lib/ and test/"
	@echo "  clean        Run flutter clean"
	@echo "  run          Run the app without flavor (flutter run)"
	@echo "  run-dev      Run with dev flavor (.env.dev.json)"
	@echo "  run-prod     Run with prod flavor (.env.prod.json)"
	@echo "  build-dev    Build debug APK with dev flavor"
	@echo "  build-prod   Build release APK with prod flavor"
	@echo "  ci           Run get -> analyze -> test (mirrors the GitHub Actions workflow)"

get: ## flutter pub get
	flutter pub get

gen: ## Run build_runner once
	dart run build_runner build --delete-conflicting-outputs

gen-watch: ## Run build_runner in watch mode
	dart run build_runner watch --delete-conflicting-outputs

gen-clean: ## Nuke stale generated files, then rebuild
	dart run build_runner clean
	dart run build_runner build --delete-conflicting-outputs

analyze: ## flutter analyze
	flutter analyze

test: ## flutter test
	flutter test

format: ## dart format
	dart format lib test

clean: ## flutter clean
	flutter clean

run: ## flutter run (no flavor)
	flutter run

run-dev: ## Run with dev flavor
	flutter run --dart-define-from-file=.env.dev.json

run-prod: ## Run with prod flavor
	flutter run --dart-define-from-file=.env.prod.json

build-dev: ## Build debug APK with dev flavor
	flutter build apk --debug --dart-define-from-file=.env.dev.json

build-prod: ## Build release APK with prod flavor
	flutter build apk --release --dart-define-from-file=.env.prod.json

ci: get analyze test
