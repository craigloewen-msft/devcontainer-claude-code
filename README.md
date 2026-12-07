# devcontainer-claude-code

A [dev container feature](https://containers.dev/implementors/features/) that installs
[Claude Code](https://docs.anthropic.com/en/docs/claude-code), published to
`ghcr.io/craigloewen-msft/devcontainer-claude-code/claude-code`.

```jsonc
"features": {
  "ghcr.io/craigloewen-msft/devcontainer-claude-code/claude-code:1": {}
}
```

Options and details: [src/claude-code](src/claude-code).

## Developing

* `devcontainer features test -f claude-code` ([devcontainers/cli](https://github.com/devcontainers/cli))
  runs [test/claude-code](test/claude-code); CI runs it on pull requests
  ([test.yaml](.github/workflows/test.yaml)).
* Pushing `src/` changes to `main` publishes them
  ([release.yaml](.github/workflows/release.yaml)). Bump the feature's `version` first.

## License

[MIT](LICENSE)