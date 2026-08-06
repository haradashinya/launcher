# App Launcher

Option+数字キー(Option+1〜9)を押すと、macOSのDockに左から数えてN番目に固定されているアプリを、アニメーションなしで即座に起動するmacOS用の常駐アプリ。

- 独自のドックUIは持たない。実際のDockの並び順(`com.apple.dock`の`persistent-apps`)をホットキーが押されるたびに直接読み取るため、Dockにアプリをドラッグして並べ替えるだけで対応関係も自動的に変わる。
- ホットキーはCarbonの`RegisterEventHotKey`で登録している。`NSEvent`のグローバル監視と違い、Input Monitoring/アクセシビリティ権限のプロンプトが出ない。
- Dockアイコンやウィンドウは表示されない(`.accessory`として起動)。メニューバーに終了用の小さいアイコンのみ表示される。

## 必要環境

- macOS 12以降
- Swift(Xcode Command Line Tools)

## ビルドと手動実行(LaunchAgent登録なしで試す場合)

```sh
cd /Users/furodrive/projects/launcher
swift build -c release
.build/release/AppLauncher &
```

終了はメニューバーアイコンの「Quit App Launcher」、またはターミナルから:

```sh
pkill -f "AppLauncher"
```

## ログイン時の自動起動(LaunchAgent)

初回セットアップ済み。リリースビルドを`.build`の外にコピーし、LaunchAgentとして登録している。

- 実行ファイル: `~/Library/Application Support/AppLauncher/AppLauncher`
- 設定: `~/Library/LaunchAgents/com.furodrive.applauncher.plist`
- ログ: `~/Library/Application Support/AppLauncher/stdout.log` / `stderr.log`

ビルド・インストール・再起動は`Makefile`にまとまっている。コードを変更した場合は:

```sh
cd /Users/furodrive/projects/launcher
make            # = make deploy: ビルド → インストール先へ上書きコピー → LaunchAgent再起動
```

その他のターゲット:

| コマンド | 内容 |
| --- | --- |
| `make build` | ビルドのみ |
| `make install` | ビルド + インストール先へ上書きコピー(再起動なし) |
| `make deploy` | build → install → restart を一括実行(`make`のデフォルト) |
| `make start` | LaunchAgentを初回登録して起動 |
| `make stop` | LaunchAgentを停止(次回ログインでは再度起動する) |
| `make uninstall` | LaunchAgentの登録解除 + インストールしたファイルを削除 |
| `make logs` | stdout/stderrログをtail -f で追跡 |

## ホットキーの変更

`Sources/AppLauncher/HotKeyManager.swift`の`optionModifier`を変更すると修飾キーを変えられる(Carbonの`optionKey` / `shiftKey` / `cmdKey` / `controlKey`を`|`で組み合わせ可能)。数字キー以外に割り当てたい場合は`keyCodes`配列の`kVK_ANSI_*`定数を差し替える。

## 既知の制限

- Option+数字キーはターミナルアプリ(タブ切り替えなど)や一部のIDEが既に使っていることがあり、システム全体のホットキーとして横取りしてしまう。競合する場合は上記の方法で修飾キーを変更する。
- 起動対象はDockに**固定(ピン留め)**されているアプリのみ。一時的に起動中だがDockに固定していないアプリは対象外。
- 数字キーは1〜9のみ対応(0番目/10番目は未対応)。
