#! /bin/bash
# Generate whitelisted key for SystemLink Enterprise

if ! command -v openssl &> /dev/null
then
  echo "This script requires the openssl command." >&2
  exit 1
fi

sha512_hex() {
  # Hashes stdin with openssl and prints just the hex digest.
  openssl dgst -sha512 -r | awk '{print $1}'
}

KEY=$(openssl rand -base64 42)
echo "key: \"$KEY\""

HASH=$(printf '%s' "$KEY" | sha512_hex)
echo "hash: \"$HASH\""
