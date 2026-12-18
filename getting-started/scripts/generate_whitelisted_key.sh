#! /bin/bash
# Generate whitelisted key for SystemLink Enterprise

if ! command -v openssl &> /dev/null
then
  echo "This script requires the openssl command." >&2
  exit 1
fi

# SHA-512 of the empty string, used to validate openssl's hashing output format.
readonly EMPTY_SHA512="cf83e1357eefb8bdf1542850d66d8007d620e4050b5715dc83f4a921d36ce9ce47d0d13c5d85f2b0ff8318d2877eec2f63b931bd47417a81a538327af927da3e"

sha512_hex() {
  # Hashes stdin with openssl and prints just the hex digest.
  openssl dgst -sha512 -r | awk '{print $1}'
}

actual=$(printf '' | sha512_hex)
if [ "$actual" != "$EMPTY_SHA512" ]
then
  echo "openssl did not produce the expected SHA-512 known-answer result; aborting." >&2
  exit 1
fi

KEY=$(openssl rand -base64 42)
echo "key: \"$KEY\""

HASH=$(printf '%s' "$KEY" | sha512_hex)
echo "hash: \"$HASH\""
