#!/bin/bash
set -euo pipefail

NAME="Deck Local Signing"
KEYCHAIN="$HOME/Library/Keychains/login.keychain-db"

if security find-identity -p codesigning "$KEYCHAIN" | grep -q "$NAME"; then
  echo "\"$NAME\" already exists."
  exit 0
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

cat > cert.cnf <<CNF
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = $NAME
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
CNF

PASSWORD="$(openssl rand -hex 16)"
openssl req -x509 -newkey rsa:2048 -nodes -keyout key.pem -out cert.pem -days 3650 -config cert.cnf 2>/dev/null
openssl pkcs12 -export -legacy -inkey key.pem -in cert.pem -out deck.p12 -passout "pass:$PASSWORD" -name "$NAME" 2>/dev/null \
  || openssl pkcs12 -export -inkey key.pem -in cert.pem -out deck.p12 -passout "pass:$PASSWORD" -name "$NAME"
security import deck.p12 -k "$KEYCHAIN" -P "$PASSWORD" -T /usr/bin/codesign
security add-trusted-cert -r trustRoot -p codeSign -k "$KEYCHAIN" cert.pem || echo "Skipped trusting the certificate. Signing still works."

echo "Created \"$NAME\". Rebuild Deck, then grant its permissions one last time."
