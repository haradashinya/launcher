BINARY_NAME  := AppLauncher
LABEL        := com.furodrive.applauncher
UID          := $(shell id -u)

INSTALL_DIR  := $(HOME)/Library/Application Support/AppLauncher
INSTALL_PATH := $(INSTALL_DIR)/$(BINARY_NAME)
PLIST_PATH   := $(HOME)/Library/LaunchAgents/$(LABEL).plist

.DEFAULT_GOAL := deploy
.PHONY: build install restart deploy start stop uninstall logs

## ビルドのみ
build:
	swift build -c release

## ビルド + インストール先へ上書きコピー
install: build
	mkdir -p "$(INSTALL_DIR)"
	cp .build/release/$(BINARY_NAME) "$(INSTALL_PATH)"

## 実行中のLaunchAgentを再起動(新しいバイナリを反映)
restart:
	launchctl kickstart -k gui/$(UID)/$(LABEL)

## ビルド → コピー → 再起動 まで一括実行(make だけでもこれが走る)
deploy: install restart
	@echo "Deployed and restarted $(LABEL)"

## LaunchAgentを初回登録して起動
start:
	launchctl bootstrap gui/$(UID) "$(PLIST_PATH)"

## LaunchAgentを停止(次回ログインでは再度起動する)
stop:
	launchctl bootout gui/$(UID)/$(LABEL)

## LaunchAgentの登録解除 + インストールしたファイルを削除
uninstall: stop
	rm -f "$(PLIST_PATH)"
	rm -rf "$(INSTALL_DIR)"

## ログを追跡表示
logs:
	tail -f "$(INSTALL_DIR)/stdout.log" "$(INSTALL_DIR)/stderr.log"
