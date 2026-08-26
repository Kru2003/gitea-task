#!/bin/bash

set -e

# Minimum required versions
REQUIRED_GO="1.27.0"
REQUIRED_NODE="22.18.0"
REQUIRED_PNPM="11.0.0"

# Run from the repo root so make build, ./gitea
cd "$(dirname "$0")"
[ -f package.json ] || { echo "gitea.sh must be run from the Gitea repo root"; exit 1; }

# Helper: check whether $1 >= $2
version_ge() {
    [ "$(printf '%s\n' "$1" "$2" | sort -V | head -n1)" = "$2" ]
}

# 1. Go missing or < 1.27.0 -> install Go 1.27.0
echo "1. Checking Go version"

GO_VER=$(go version 2>/dev/null | sed -E 's/.*go([0-9]+\.[0-9]+\.[0-9]+).*/\1/' || true)

if ! command -v go >/dev/null 2>&1 || ! version_ge "$GO_VER" "$REQUIRED_GO"; then
    echo "Installing Go $REQUIRED_GO"

    wget -q "https://go.dev/dl/go${REQUIRED_GO}.linux-amd64.tar.gz"
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "go${REQUIRED_GO}.linux-amd64.tar.gz"
    rm -f "go${REQUIRED_GO}.linux-amd64.tar.gz"

    echo "Go $(go version) installed"
else
    echo "Go $GO_VER already satisfies requirement >= $REQUIRED_GO"
fi


# 2. Node missing or < 22.18.0 -> install Node via nvm
echo "2. Checking Node version"

NODE_VER=$(node -v 2>/dev/null | sed 's/^v//' || true)

if ! command -v node >/dev/null 2>&1 || ! version_ge "$NODE_VER" "$REQUIRED_NODE"; then
    echo "Installing Node 24 via nvm"

    # Install nvm if it doesn't already exist
    if [ ! -s "$HOME/.nvm/nvm.sh" ]; then
        curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.7/install.sh | bash
    fi

    \. "$HOME/.nvm/nvm.sh"
    nvm install "$REQUIRED_NODE"
    nvm alias default "$REQUIRED_NODE"

    echo "Node $(node -v) installed"
else
    echo "Node $NODE_VER already satisfies requirement >= $REQUIRED_NODE"
fi


# 3. make missing -> install via apt
echo "3. Checking make"
if ! command -v make >/dev/null 2>&1; then
    echo "Installing make"
    sudo apt update
    sudo apt install -y make
else
    echo "make is already installed"
fi


# 4. pnpm missing or < 11.0.0 -> enable/install via Corepack
echo "4. Checking pnpm"

PNPM_VER=$(pnpm -v 2>/dev/null || true)

if ! command -v pnpm >/dev/null 2>&1 || ! version_ge "$PNPM_VER" "$REQUIRED_PNPM"; then
    echo "Installing pnpm >= $REQUIRED_PNPM"
    corepack enable pnpm
    echo "pnpm $(pnpm -v) installed"
else
    echo "pnpm $PNPM_VER already satisfies requirement >= $REQUIRED_PNPM"
fi


# 5. Build Gitea using make
echo "5. Building Gitea"
make build


# 6. Check whether port 3000 is available
echo "6. Checking port 3000"
if ss -tln 2>/dev/null | grep -qE ':3000([[:space:]]|$)'; then
    echo "Port 3000 is already in use."
    echo "Gitea will not be started."
    exit 1
fi


# 7. Start Gitea web server
echo "7. Starting Gitea web server"
./gitea web
