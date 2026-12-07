#!/bin/sh
# Installs Claude Code with npm from $REGISTRY, and Node.js first if the image has none.
set -eu

VERSION="${VERSION:-latest}"
REGISTRY="${REGISTRY:-https://registry.npmjs.org/}"
NODE_MAJOR="${NODEVERSION:-22}"
NODE_MIRROR="${NODEMIRROR:-https://nodejs.org/dist}"
USERNAME="${_REMOTE_USER:-root}"
NPM_GLOBAL=/usr/local/share/npm-global

log() { echo "claude-code: $*"; }
fail() { echo "claude-code: error: $*" >&2; exit 1; }

install_packages() {
    if command -v apt-get >/dev/null; then
        apt-get update -y && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$@"
        rm -rf /var/lib/apt/lists/*
    elif command -v apk >/dev/null; then
        apk add --no-cache "$@"
    elif command -v dnf >/dev/null; then
        dnf install -y "$@"
    elif command -v microdnf >/dev/null; then
        microdnf install -y "$@"
    elif command -v yum >/dev/null; then
        yum install -y "$@"
    else
        fail "no supported package manager to install $*"
    fi
}

is_musl() { ls /lib/ld-musl-* >/dev/null 2>&1; }

node_major() { node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0; }

install_node() {
    if is_musl; then
        log "installing Node.js from the distribution (musl)"
        install_packages nodejs npm
        return
    fi
    command -v curl >/dev/null || install_packages curl ca-certificates
    command -v tar >/dev/null || install_packages tar
    command -v gzip >/dev/null || install_packages gzip
    case "$(uname -m)" in
        x86_64) arch=x64 ;;
        aarch64 | arm64) arch=arm64 ;;
        *) fail "unsupported architecture $(uname -m)" ;;
    esac
    base="$NODE_MIRROR/latest-v$NODE_MAJOR.x"
    sums="$(curl -fsSL "$base/SHASUMS256.txt")" || fail "cannot reach $base"
    line="$(echo "$sums" | grep " node-v[0-9.]*-linux-$arch.tar.gz\$")" || fail "no linux-$arch tarball in $base"
    file="${line##* }"
    log "installing Node.js from $base/$file"
    tmp="$(mktemp -d)"
    curl -fsSL "$base/$file" -o "$tmp/$file"
    (cd "$tmp" && echo "$line" | sha256sum -c - >/dev/null) || fail "checksum mismatch for $file"
    tar -xzf "$tmp/$file" -C /usr/local --strip-components=1 --no-same-owner \
        --exclude CHANGELOG.md --exclude LICENSE --exclude README.md
    rm -rf "$tmp"
}

if ! command -v node >/dev/null || ! command -v npm >/dev/null; then
    install_node
fi
[ "$(node_major)" -ge 22 ] || fail "Claude Code needs Node.js 22 or later, but the image has $(node --version). Use a newer image or Node feature."
log "using Node.js $(node --version), npm $(npm --version)"

npm config set registry "$REGISTRY" --location=global
case "$(command -v node)" in
    "${NVM_DIR:-/nonexistent}"/*)
        # nvm-managed Node (e.g. the Node feature): nvm rejects a custom prefix, and its
        # global folder is already writable by the nvm group.
        prefix="$(npm prefix -g)"
        ;;
    *)
        mkdir -p "$NPM_GLOBAL"
        npm config set prefix "$NPM_GLOBAL" --location=global
        prefix="$NPM_GLOBAL"
        ;;
esac

log "installing @anthropic-ai/claude-code@$VERSION from $REGISTRY"
npm install -g "@anthropic-ai/claude-code@$VERSION"
npm cache clean --force >/dev/null 2>&1 || true

# The remote user owns the install, so `claude update` and the auto-updater work.
if [ "$prefix" = "$NPM_GLOBAL" ]; then
    chown -R "$USERNAME" "$NPM_GLOBAL"
else
    chown -R "$USERNAME" "$(npm root -g)/@anthropic-ai" "$prefix/bin/claude"
fi

PATH="$prefix/bin:$PATH" claude --version
