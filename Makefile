# Homebrew's rustup is keg-only, so its cargo/rustc proxies aren't on PATH by default.
export PATH := /opt/homebrew/opt/rustup/bin:$(HOME)/.cargo/bin:$(PATH)
# macOS make 3.81 ignores the exported PATH when exec'ing commands, so resolve cargo up front.
CARGO ?= $(shell PATH="$(PATH)" command -v cargo)

.PHONY: app build install run

# Release binary + GoodTerminal.app bundle.
app: build
	script/build-goodterminal-app.sh

build:
	$(CARGO) build --release --bin goodterminal

# Replace /Applications/GoodTerminal.app with the fresh build.
install: app
	rm -rf /Applications/GoodTerminal.app
	cp -R GoodTerminal.app /Applications/

run: app
	open GoodTerminal.app
