# Tests

[日本語](README.ja.md)

This directory contains a semi-automated interactive test suite (open-test.sh) for verifying the behavior of open.

## Overview

Because open launches GUI applications on the Windows side (such as File Explorer, Notepad, and web browsers), verifying successful execution requires visual confirmation. The test script automates exit-code assertions for error cases while prompting the user to confirm GUI behavior for success cases.

## Prerequisites

* Must be executed inside WSL with an active Windows GUI session (console or rdp-tcp).
* If you want to test SMB/CIFS network drive mapping, mount at least one Windows-mapped network drive via cifs in WSL beforehand.

## Usage

Run the test script from the repository root, optionally passing the path to the open executable you want to test (defaults to open found in $PATH):

```bash
chmod +x tests/open-test.sh
./tests/open-test.sh ./open
```

During the test run:

* Failure cases (EXPECT_FAIL) verify exit codes automatically (2, 3, 127, etc.).

* Success cases (EXPECT_SUCCESS) launch the target in Windows and ask Opened properly in GUI? (Y/n):. Press Enter (or y) if it opened as expected, or n if it failed.

## Test Coverage

1. Windows Interop check: Simulates missing Windows paths in $PATH and verifies exit code 127.
2. Network drive mapping: Detects active Windows network drives (net.exe use), checks matching WSL cifs mounts, and tests opening both the mount directory and a temporary file with -e.
3. Windows & Linux directories: Opens a native Windows system directory and a temporary WSL directory in File Explorer.
4. Error handling: Verifies exit code 3 for non-existent paths and exit code 2 for invalid options.
5. File & option modes: Tests default association, -e (Notepad), -t (default *.txt app), -l (Linux path), -w (Windows path), -u (URL with & query parameters), -h (usage) and no argumets(usage).

# Limitations

* **No-GUI session check (exit code 209)**

    Because an active Windows GUI session is required to run the interactive tests, testing the behavior when no GUI session exists must be performed manually (e.g., via SSH or tmux while logged out of Windows).

* Could not change directory to Windows directory (exit code 204) and Could not get Registry value to open *.txt (exit code 205)

    This has been included because it is a scenario that could theoretically arise based on the program logic; however, as it is highly unlikely to occur in practice—and I cannot conceive of a way to trigger it for testing purposes—it has been excluded.
