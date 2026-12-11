# open for WSL

[English](README.md)

WSL（Windows Subsystem for Linux）のコマンドラインから、ファイル・ディレクトリ・URLをアクティブな Windows GUI セッション上で開くための、macOS open 互換コマンドです。

## 主な特徴

* macOS open ライクな操作感

    *  ファイルは Windows 側の関連付けアプリで、ディレクトリはエクスプローラーで開きます。
	
* SMB/CIFS ネットワークドライブの直接マッピング

    *  WSL 側で cifs マウントしている共有フォルダが Windows 側でネットワークドライブ（`Z:`など）に割り当てられている場合、`\\wsl.localhost\` 経由の二重共有を避けてドライブレターへ直接変換して開きます。
	
* SSH / tmux / screen / cron からの安全な実行

    *  Windows 側にアクティブな GUI セッション（console または rdp-tcp）が存在するかを事前チェックし、非ログイン状態でバックグラウンドに孤立プロセスが溜まるのを防ぎます。
	
* URI スキーム対応

    * `http://`、`https://`、`mailto:`、および Windows パス形式の `file://` に対応しています（`cmd.exe` での & 誤解釈も自動でエスケープします）。
	
* エディタ指定・パス形式の明示オプション

    * メモ帳（`-e`）や *.txt の既定アプリ（`-t`）での起動や、パス種別の明示指定（`-u`、`-w`、`-l`）が可能です。

## 動作要件

* Windows 10 / 11 および WSL（WSL 1 / WSL 2）
* WSL の Windows Interop 機能が有効であること（デフォルトで有効）
* 標準コマンド群

    * `bash`, `awk`, `sed`, `grep`, `wslpath`, `cmd.exe`, `reg.exe`, `net.exe`, `query.exe`

## インストール

`$PATH` の通ったディレクトリ（`~/.local/bin` や `~/bin` など）に `open` を配置し、実行権限を付与します。

```bash
mkdir -p ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/mtag/wsl-open/refs/heads/main/open -o ~/.local/bin/open
chmod +x ~/.local/bin/open
```

（※ `~/.local/bin` にパスが通っていることを確認してください。）

## 使い方

```text
Usage: open [-d] [-e] [-t] [-u|-w|-l] <file|directory|URL>...
```

## 使用例

```bash
# カレントディレクトリをエクスプローラーで開く
open .

# Windows の既定アプリケーションでファイルを開く
open report.pdf

# メモ帳（notepad.exe）で開く
open -e notes.md

# *.txt に紐づけられた既定のテキストエディタで開く
open -t config.yaml

# Windows の既定ブラウザで URL を開く
open https://example.com/

# Windows 形式のパスを直接指定して開く
open -w 'C:\Windows\System32\drivers\etc\hosts'

# Windows 側の file:// URI をパス変換なしでそのまま開く
open 'file:///C:/Users/Public/Desktop'
```

## オプション


|オプション|説明|
|---------|----|
|`-e`    |メモ帳（`notepad.exe`）で開きます。|
|`-t`    |`*.txt` に紐づけられた既定のアプリケーションで開きます。|
|`-u`    |引数を URL / URI として扱います。|
|`-w`    |引数を Windows 側のパスとして扱います。|
|`-l`    |引数を WSL（Linux）側のパスとして扱います。|
|`-d`    |標準エラー出力にデバッグログを表示します。|
|`-h`, `--help`|ヘルプを表示して終了します。|


## URI スキームの扱い

* `http(s)://<url>`

    * Windows の既定ブラウザで開きます。
	
* `mailto:<address>`

    * Windows の既定メーラーで開きます。
	
* `file://<win-path>`

    * Windows 側のファイル URI として扱い、パス変換を行わずそのまま渡します
	（WSL 側のファイルを開きたい場合は `file://` を付けず Linux パスを直接指定してください）。

## 終了ステータス

`cmd.exe`を経由して実行した結果が0意外だった場合、`open`はそのexit codeをそのまま返します。

|コード  |意味|
|-------|----|
|0|正常終了|
|127|	cmd.exe が見つからない（WSL 外での実行、または Windows Interop が無効）|
|201|	引数未指定・ヘルプ表示、または起動失敗|
|202|	不正なオプション指定|
|203|	対象ファイルが存在しない、または未対応の URI|
|204|	Windowsフォルダに移動できなかった|
|205|   txtファイルを開くアプリケーションが取得できない|
|209|	アクティブな Windows GUI セッションが見つからない|

## テスト

対話型のテストスクリプトが[`tests/`](tests/README.ja.md)にあります。

```bash
./tests/open-test.sh ./open
```
