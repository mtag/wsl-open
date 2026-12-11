# open for WSL

[日本語](README.ja.md)

A macOS-like open command for Windows Subsystem for Linux (WSL). It allows you to open files, directories, and URLs directly in your active Windows GUI session from the WSL command line.

## Features

* macOS open-compatible workflow

   Open files with their default Windows applications and directories in Windows File Explorer.
	
* Direct SMB/CIFS drive mapping

   Automatically maps WSL CIFS mount points directly to existing Windows network drive letters (e.g., `Z:\`), avoiding double-hop overhead through `\\wsl.localhost\`.
	
* Safe execution from SSH / tmux / screen / cron

   Checks whether an active Windows GUI session (console or rdp-tcp) exists before launching, preventing orphaned background processes when no GUI session is active.

* URI scheme support

   Supports `http://`, `https://`, `mailto:`, and native Windows `file://` URIs (with automatic & escaping for cmd.exe).
	
* Editor shortcuts & explicit path modes

   Open files directly in Notepad (`-e`) or your default .txt application (`-t`), and explicitly specify path types (`-u`, `-w`, `-l`).

## Requirements

* Windows 10 / 11 with WSL (WSL 1 or WSL 2)
* Windows Interop enabled (default in WSL)
* Standard utilities
   *  `bash`, `awk`, `sed`, `grep`, `wslpath`, `cmd.exe`, `reg.exe`, `net.exe`, `query.exe`

## Installation

Download the open script into a directory in your `$PATH` (e.g., `~/.local/bin` or `~/bin`) and make it executable:

```bash
mkdir -p ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/mtag/wsl-open/refs/heads/main/open -o ~/.local/bin/open
chmod +x ~/.local/bin/open
```

(Note: Ensure `~/.local/bin` is included in your `$PATH`.)

## Usage

```text
Usage: open [-d] [-e] [-t] [-u|-w|-l] <file|directory|URL>...
```

# Examples

```bash
# Open the current directory in Windows File Explorer
open .

# Open a file with its default Windows application
open report.pdf

# Open a file in Notepad
open -e notes.md

# Open a file with the default application associated with *.txt
open -t config.yaml

# Open a URL in the default Windows browser
open https://example.com/

# Open a native Windows path directly
open -w 'C:\Windows\System32\drivers\etc\hosts'

# Open a native Windows file URI without WSL path conversion
open 'file:///C:/Users/Public/Desktop'
```

## Options


|Option|Description|
|------|-----------|
|-e    |Open the file with Notepad (notepad.exe).|
|-t    |Open the file with the default Windows application associated with *.txt.|
|-u    |Treat target arguments as URLs/URIs.|
|-w    |Treat target arguments as native Windows paths.|
|-l    |Treat target arguments as WSL/Linux paths.|
|-d    |Enable debug output to stderr.|
|-h,--help|Show help message and exit.|


## URI Schemes

* `http(s)://<url>` 

    Opens in the default Windows web browser.

* `mailto:<address>`

    Opens in the default Windows mail client.

* `file://<win-path>`

    Passes the native Windows file URI directly without WSL path conversion.
    To open a file inside WSL, pass its Linux path directly without `file://`.

## Exit Codes

If launching the target via `cmd.exe` fails with a non-zero exit code, `open` passes that exit code through directly.

Otherwise, the following codes are returned:

|Code   |Meaning|
|-------|-------|
|0      |Success|
|127    |cmd.exe not found (not running in WSL or Windows Interop disabled)|
|201    |No target specified, help shown, or failed to launch target|
|202    |Invalid command-line option|
|203    |Target file not found or unsupported URI|
|204    |Could not change directory to Windows directory.|
|205    |Could not get Registry value to open *.txt|
|209    |No active Windows GUI session found|


## Testing

An interactive test script is available in [`tests/`](tests/README.md):

```bash
./tests/open-test.sh ./open
```
