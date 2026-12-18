#! /bin/bash
# Generate whitelisted key for SystemLink Enterprise


# SHA-512 of the empty string, used to validate the resolved hashing command.
readonly EMPTY_SHA512="cf83e1357eefb8bdf1542850d66d8007d620e4050b5715dc83f4a921d36ce9ce47d0d13c5d85f2b0ff8318d2877eec2f63b931bd47417a81a538327af927da3e"

# Candidate commands for computing a SHA-512 hex digest of stdin, in order of preference.
# Each must read raw bytes from stdin and print the hex digest as its first field.
SHA512_CANDIDATES=(
  "sha512sum"
  "shasum -a 512"
  "openssl dgst -sha512 -r"
)

sha512_hex() {
  # Hashes stdin using the resolved $SHA512_CMD and prints the hex digest.
  # shellcheck disable=SC2086
  $SHA512_CMD | awk '{print $1}'
}

SHA512_CMD=""
for candidate in "${SHA512_CANDIDATES[@]}"
do
  if ! command -v "${candidate%% *}" &> /dev/null
  then
    continue
  fi

  SHA512_CMD="$candidate"
  actual=$(printf '' | sha512_hex)
  if [ "$actual" = "$EMPTY_SHA512" ]
  then
    break
  fi

  echo "Warning: '$candidate' did not produce the expected SHA-512 known-answer result; trying next candidate." >&2
  SHA512_CMD=""
done

if [ -z "$SHA512_CMD" ]
then
  echo "This script requires a working SHA-512 command (tried: ${SHA512_CANDIDATES[*]})." >&2
  exit 1
fi

KEY=$(head -c42 < /dev/urandom | base64)
echo "key: \"$KEY\""

HASH=$(printf '%s' "$KEY" | sha512_hex)
echo "hash: \"$HASH\""
