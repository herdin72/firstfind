#!/usr/bin/env bash
# Deploy FirstFind to the Gno.land Onyx testnet.
# Usage: KEY=<your gnokey key name> ./scripts/deploy.sh
# The package path must live under your own address: edit gnomod.toml and the
# `self` / pkgPath constants if you deploy under another address.
set -euo pipefail
REMOTE=${REMOTE:-https://rpc.onyx.testnets.gno.land:443}
CHAINID=${CHAINID:-onyx-1}
PKG=$(sed -n 's/^module = "\(.*\)"/\1/p' r/firstfind/gnomod.toml)
gnokey maketx addpkg -pkgpath "$PKG" -pkgdir r/firstfind \
  -gas-fee 1000000ugnot -gas-wanted 40000000 -broadcast \
  -chainid "$CHAINID" -remote "$REMOTE" "$KEY"
echo "Deployed: https://onyx.testnets.gno.land/${PKG#gno.land/}"
