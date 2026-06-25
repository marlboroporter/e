#!/usr/bin/env bash

CONFIG_FILE="$HOME/.ssh/cfgcfg/git_config.csv"
SSH_CONFIG="$HOME/.ssh/config"

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

echo "🚀 Starting macOS SSH Setup with Keychain integration..."

while IFS=, read -r raw_host raw_email raw_alias || [ -n "$raw_host" ]; do

    host=$(echo "$raw_host" | xargs)
    email=$(echo "$raw_email" | xargs)
    alias=$(echo "$raw_alias" | xargs)

    [[ "$host" == "Host" || -z "$host" ]] && continue

    KEY_PATH="$HOME/.ssh/cert/id_ed25519_${host}_${alias}"

    echo "------------------------------------------------"
    echo "Processing: $host ($alias)"

    # 1. Generate Ed25519 Key
    if [ ! -f "$KEY_PATH" ]; then
        ssh-keygen -t ed25519 -C "$email" -f "$KEY_PATH"
    else
        echo "✅ Key already exists at $KEY_PATH"
    fi

    # 2. Add to macOS Keychain
    # The -K flag (or --apple-use-keychain in newer versions) saves the passphrase
    ssh-add --apple-use-keychain "$KEY_PATH"

    # 3. Update ~/.ssh/config with macOS specific flags
    if ! grep -q "Host $alias" "$SSH_CONFIG" 2>/dev/null; then
        cat <<EOF >> "$SSH_CONFIG"

Host $host-$alias
    HostName $host
    User git
    IdentityFile $KEY_PATH
    AddKeysToAgent yes
    UseKeychain yes
    IdentitiesOnly yes
EOF
        echo "✅ Added $alias configuration to $SSH_CONFIG"
    fi

done < "$CONFIG_FILE"

echo "------------------------------------------------"
echo "All set! Your passphrases are now stored in the macOS Keychain."
