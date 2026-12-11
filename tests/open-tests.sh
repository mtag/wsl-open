#!/bin/bash

# Target script to test (defaults to 'open' in PATH, or pass ./open as $1)
OPEN_CMD="${1:-$(command -v open)}"
if [ -z "$OPEN_CMD" ] || [ ! -x "$OPEN_CMD" ]; then
    echo "Error: Target 'open' command not found or not executable." 1>&2
    exit 1
fi

OK=0
NG=0

# Create an isolated temporary directory and clean it up automatically on exit
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

function EXPECT_SUCCESS
{
    echo "[TEST] Opening (expect success): $*"
    "$OPEN_CMD" "$@"
    local exit_code=$?
    if [ $exit_code -ne 0 ]; then
        echo "  -> NG: Command failed with exit code $exit_code"
        NG=$(( NG + 1 ))
        return 1
    fi

    read -r -p "  -> Opened properly in GUI? (Y/n): " yn
    case "$yn" in
        [nN]*)
            NG=$(( NG + 1 ))
            return 1 ;;
        *)
            OK=$(( OK + 1 )) ;;
    esac
}

function EXPECT_FAIL
{
    local expected=$1
    shift
    echo "[TEST] Opening (expect fail=$expected): $*"
    "$OPEN_CMD" "$@"
    local exit_code=$?
    if [ "$exit_code" -eq "$expected" ]; then
        echo "  -> OK: Failed as expected ($expected)"
        OK=$(( OK + 1 ))
    elif [ "$exit_code" -eq 0 ]; then
        echo "  -> NG: Succeeded unexpectedly (expected=$expected)"
        NG=$(( NG + 1 ))
        return 2
    else
        echo "  -> NG: Failed with unexpected code (expected=$expected, actual=$exit_code)"
        NG=$(( NG + 1 ))
        return 3
    fi
}

cd ~ || exit 1

echo "=== 1. Check Windows Interop ==="
OLD_PATH="$PATH"
PATH=$(echo ":$PATH:" | sed -e "s|[^:]*WINDOWS[^:]*:||gi" -e "s/^://" -e "s/:$//")
EXPECT_FAIL 127 "$TMP_DIR"
PATH="$OLD_PATH"

echo "=== 2. Network Drives ==="
CIFS=0
while IFS= read -r -u 3 line; do
    echo "Checking drive: $line"
    letter="${line%:*}"
    mount_point=$(mount | \
        grep -i "^${line#*:} on " | \
        sed -e "s|^${line#*:} on ||i" -e "s| type cifs.*$||")

    if [ -z "$mount_point" ]; then
        echo "  -> Skipped: $letter: (${line#*:}) is not mounted in WSL."
    else
        EXPECT_SUCCESS "$mount_point"

        test_file="$mount_point/open_test_$$.txt"
        if [ -e "$test_file" ]; then
            echo "  -> Skipped: $test_file already exists."
            continue
        fi
        if ! cp "$OPEN_CMD" "$test_file" 2>/dev/null; then
            echo "  -> Skipped: Cannot write to $test_file"
            continue
        fi
	CIFS=$(( CIFS + 1 ))
        EXPECT_SUCCESS -e "$test_file"
        rm -f "$test_file"
    fi
done 3< <(net.exe use 2>/dev/null | \
    tr -d '\r' | \
    awk '/^OK +[A-Z]: +\\\\/ {
        drive=$2
        sub(/^OK +[A-Z]: +/, "")
        sub(/ +Microsoft Windows Network.*$/, "")
        gsub(/\\/, "/")
        print drive $0
    }')

echo "=== 3. Windows Drive & Linux Folder ==="
CMD_PATH=$(command -v cmd.exe)
EXPECT_SUCCESS "${CMD_PATH%/*}"
EXPECT_SUCCESS "$TMP_DIR"

echo "=== 4. Non-existent File & Options ==="
EXPECT_FAIL 201
EXPECT_FAIL 201 -h
EXPECT_FAIL 202 --invalid-option
EXPECT_FAIL 203 "$TMP_DIR/non_existent_file"

echo "=== 5. File & App Options (-e, -t, -u, -w, -l) ==="
cp "$OPEN_CMD" "$TMP_DIR/open.txt"
EXPECT_SUCCESS "$TMP_DIR/open.txt"
EXPECT_SUCCESS -e "$TMP_DIR/open.txt"
EXPECT_SUCCESS -t "$TMP_DIR/open.txt"
EXPECT_SUCCESS -l "$TMP_DIR/open.txt"
EXPECT_SUCCESS -w "$(wslpath -w "$TMP_DIR/open.txt")"
EXPECT_SUCCESS -u "https://github.com/mtag/wsl-open/"

echo
echo "Summary: OK=$OK, NG=$NG"
if [ $CIFS -eq 0 ]; then
    echo "No network drives are tested."
else
    echo "$CIFS network drive(s) are tested."
fi
[ "$NG" -eq 0 ]
