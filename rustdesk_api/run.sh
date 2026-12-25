#!/bin/sh
set -e

CONFIG_PATH=/data/options.json

# Ensure persistent directory exists on HA's /data volume
mkdir -p /data/api /app/data

# 1. Restore any existing files from /data/api into /app/data as symlinks
for f in /data/api/*; do
    [ -e "$f" ] || continue
    fname=$(basename "$f")
    rm -rf "/app/data/$fname"
    ln -s "$f" "/app/data/$fname"
done

# 2. Pre-create and symlink the exact SQLite database file (rustdeskapi.db)
if [ ! -e /data/api/rustdeskapi.db ]; then
    touch /data/api/rustdeskapi.db
    rm -f /app/data/rustdeskapi.db
    ln -s /data/api/rustdeskapi.db /app/data/rustdeskapi.db
fi

export RUSTDESK_API_LANG=en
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
