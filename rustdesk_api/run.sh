#!/bin/sh
set -e

CONFIG_PATH=/data/options.json

# Ensure persistent directory exists on HA's /data volume
mkdir -p /data/api /app/data

# 1. Restore all previously saved database/runtime files from /data/api into /app/data as symlinks
for f in /data/api/*; do
    [ -e "$f" ] || continue
    fname=$(basename "$f")
    rm -rf "/app/data/$fname"
    ln -s "$f" "/app/data/$fname"
done

# 2. Pre-create and symlink the default SQLite database file (db.sqlite3) if it doesn't exist yet
if [ ! -e /data/api/db.sqlite3 ]; then
    touch /data/api/db.sqlite3
    rm -f /app/data/db.sqlite3
    ln -s /data/api/db.sqlite3 /app/data/db.sqlite3
fi

export RUSTDESK_API_RUSTDESK_ID_SERVER=$(jq -r '.id_server' $CONFIG_PATH)
export RUSTDESK_API_RUSTDESK_RELAY_SERVER=$(jq -r '.relay_server' $CONFIG_PATH)
export RUSTDESK_API_RUSTDESK_API_SERVER=$(jq -r '.api_server' $CONFIG_PATH)
export RELAY=$(jq -r '.relay_server' $CONFIG_PATH)

ENCRYPTED=$(jq -r '.encrypted_only' $CONFIG_PATH)
if [ "$ENCRYPTED" = "true" ]; then
    export ENCRYPTED_ONLY=1
else
    export ENCRYPTED_ONLY=0
fi

MUST_LOGIN_VAL=$(jq -r '.must_login' $CONFIG_PATH)
if [ "$MUST_LOGIN_VAL" = "true" ]; then
    export MUST_LOGIN=Y
else
    export MUST_LOGIN=N
fi

JWT=$(jq -r '.jwt_key // empty' $CONFIG_PATH)
if [ -n "$JWT" ]; then
    export RUSTDESK_API_JWT_KEY="$JWT"
fi

# Point API to the auto-generated public key in /data
export RUSTDESK_API_KEY_FILE=/data/id_ed25519.pub

# Hand over process supervision to s6-overlay
exec /init
