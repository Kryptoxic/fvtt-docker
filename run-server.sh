#!/bin/sh
#
# Installs Foundry VTT from the Node.js zip in /host (only when it has changed)
# and starts the server. Extra arguments are passed through to Foundry.

set -eu

INSTALL_DIR=/opt/foundryvtt
APP_DIR="$INSTALL_DIR/resources/app"
STAGING_DIR="$INSTALL_DIR/.staging"
DATA_DIR=/data/foundryvtt
ZIP_DIR=/host
MARKER="$APP_DIR/.installed-zip"

log() {
    echo "[run-server] $*"
}

# Prints the entry point of the Foundry install in the given directory.
# V13+ Node.js builds use main.js at the root, some builds ship main.mjs and
# older builds keep the app under resources/app.
find_entry() {
    for entry in main.js main.mjs resources/app/main.js resources/app/main.mjs; do
        if [ -f "$1/$entry" ]; then
            echo "$entry"
            return 0
        fi
    done
    return 1
}

# Prints the most recently modified Foundry zip in ZIP_DIR, if any.
find_zip() {
    [ -d "$ZIP_DIR" ] || return 0
    zips=$(find "$ZIP_DIR" -type f -iname 'foundry*.zip' -printf '%T@ %p\n' | sort -n)
    [ -n "$zips" ] || return 0

    count=$(echo "$zips" | wc -l)
    newest=$(echo "$zips" | tail -n 1 | cut -d' ' -f2-)
    if [ "$count" -gt 1 ]; then
        log "Found $count Foundry zip files, using the newest: $newest" >&2
        echo "$zips" | head -n -1 | cut -d' ' -f2- | sed 's/^/[run-server]   ignoring: /' >&2
    fi
    echo "$newest"
}

install_zip() {
    zip="$1"
    checksum="$2"

    log "Extracting $zip..."
    rm -rf "$STAGING_DIR"
    trap 'rm -rf "$STAGING_DIR"' EXIT
    unzip -q "$zip" -d "$STAGING_DIR"

    # Check the zip before touching the current install, so a bad download
    # (or the Windows/Linux build instead of Node.js) leaves it intact.
    if ! find_entry "$STAGING_DIR" >/dev/null; then
        log "ERROR: $zip does not look like a Foundry VTT Node.js build (no main.js or main.mjs found)."
        log "Download the Node.js version from your Foundry VTT license page."
        exit 1
    fi

    log "Replacing the contents of $APP_DIR..."
    find "$APP_DIR" -mindepth 1 -delete
    find "$STAGING_DIR" -mindepth 1 -maxdepth 1 -exec mv -t "$APP_DIR" {} +
    echo "$checksum $(basename "$zip")" > "$MARKER"

    rm -rf "$STAGING_DIR"
    trap - EXIT
    log "Installed $(basename "$zip")."
}

mkdir -p "$APP_DIR"

zip=$(find_zip)
if [ -n "$zip" ]; then
    checksum=$(sha256sum "$zip" | cut -d' ' -f1)
    installed=$(cut -d' ' -f1 "$MARKER" 2>/dev/null || true)

    if [ "$checksum" = "$installed" ] && find_entry "$APP_DIR" >/dev/null; then
        log "$(basename "$zip") is already installed, skipping extraction."
    else
        install_zip "$zip" "$checksum"
    fi
elif find_entry "$APP_DIR" >/dev/null; then
    log "No Foundry zip found in $ZIP_DIR, starting the existing install."
else
    log "ERROR: No Foundry zip found in $ZIP_DIR and nothing is installed in $APP_DIR."
    log "Download the Node.js version of Foundry VTT and place the zip in the directory mounted at $ZIP_DIR."
    exit 1
fi

entry=$(find_entry "$APP_DIR")
cd "$APP_DIR"
log "Starting Foundry VTT ($entry)..."
exec node "$entry" --dataPath="$DATA_DIR" "$@"
