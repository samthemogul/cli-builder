# cli-builder

A Claude Code plugin for building small, dependency-free Node.js command-line tools. It gives Claude a consistent set of conventions to follow, a scaffold script to start from, and access to up-to-date documentation through Context7.

## What's included

- **`node-cli-conventions` skill**: conventions for folder layout, JSON-file storage, help output, coloured messages, validation and `node:test` tests. It comes with a scaffold script and a checklist Claude works through before finishing.
- **Context7 MCP server**: lets Claude look up current Node.js API documentation instead of guessing.

## Requirements

- Claude Code
- Node.js 20.12 or later (generated apps use `styleText` from `node:util`)
- Bash, to run the scaffold script
- Network access to `https://mcp.context7.com/mcp` for documentation lookups

## Usage

Load the plugin from a local copy:

```bash
claude --plugin-dir /path/to/cli-builder
```

Then run the skill with an app name:

```
/cli-builder:node-cli-conventions my-app
```

You can also just ask, for example "build me a Node.js CLI for tracking campus events".

A new app starts with `add`, `list` and `help` commands, a test file and its own `CLAUDE.md`. Data is stored in `data.json` in the directory you run the app from; set the `DATA_FILE` environment variable to use another path.

## External services

Documentation lookups are sent to Context7, a third-party service. The scaffold script and generated starter app make no network requests.

## License

MIT. See [LICENSE](LICENSE).
