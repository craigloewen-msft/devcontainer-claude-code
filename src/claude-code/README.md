# claude-code

Installs [Claude Code](https://docs.anthropic.com/en/docs/claude-code) with npm, plus
Node.js if the image has none. The remote user owns the install, so Claude Code updates
itself in place.

```jsonc
"features": {
  "ghcr.io/craigloewen-msft/devcontainer-claude-code/claude-code:1": {}
}
```

| Option | Default | |
|---|---|---|
| `version` | `latest` | Claude Code version or npm dist-tag (`stable`) |
| `registry` | `https://registry.npmjs.org/` | Set as the container's global npm registry |
| `nodeVersion` | `22` | Node.js major version, when the image has no Node.js |
| `nodeMirror` | `https://nodejs.org/dist` | Node.js tarball mirror (glibc images) |

* **Node.js:** an existing Node.js 22+ (e.g. from `ghcr.io/devcontainers/features/node`) is
  used. Without one, the latest `nodeVersion` release is installed in `/usr/local` (checked
  against `SHASUMS256.txt`), or the distribution's `nodejs` on musl (Alpine 3.21+). An older
  Node.js fails the build.
* **Updates:** the remote user owns the install (`/usr/local/share/npm-global`, or nvm's
  folder with the Node feature), so `claude update` and Claude's auto-updater work in the
  container. Rebuilding gets the latest version.
  If the container's user gets a different UID after the build (`updateRemoteUserUID` on
  Linux hosts whose UID isn't 1000), Claude Code runs but can't update itself.
* **Private registries:** set `registry` to a mirror or proxy if `registry.npmjs.org` is
  blocked. With the Node feature, also set its `"pnpmVersion": "none"`, since it installs
  pnpm from npmjs.

Compared with [Anthropic's feature](https://github.com/anthropics/devcontainer-features/tree/main/src/claude-code),
it can pin a version and change the registry, installs a Node.js recent enough for Claude
Code, and lets Claude Code update itself as the remote user.