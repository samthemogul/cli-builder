#!/usr/bin/env bash
# Scaffold a dependency-free Node.js CLI that follows node-cli-conventions.
set -euo pipefail

APP="${1:-}"
if [[ -z "$APP" ]]; then
  echo "usage: scaffold.sh <app-name>" >&2
  exit 1
fi
if [[ -e "$APP" ]]; then
  echo "error: '$APP' already exists" >&2
  exit 1
fi

mkdir -p "$APP/bin" "$APP/src" "$APP/test"

cat > "$APP/package.json" <<EOF
{
  "name": "$APP",
  "version": "0.1.0",
  "type": "module",
  "bin": { "$APP": "./bin/cli.js" },
  "scripts": { "start": "node bin/cli.js", "test": "node --test" }
}
EOF

cat > "$APP/src/store.js" <<'EOF'
import { readFileSync, writeFileSync, renameSync, existsSync } from 'node:fs';
import { resolve } from 'node:path';

const file = () => resolve(process.env.DATA_FILE ?? 'data.json');

export function load() {
  if (!existsSync(file())) save([]);
  return JSON.parse(readFileSync(file(), 'utf8'));
}

export function save(items) {
  const tmp = file() + '.tmp';
  writeFileSync(tmp, JSON.stringify(items, null, 2));
  renameSync(tmp, file());
}
EOF

cat > "$APP/src/commands.js" <<'EOF'
// One exported function per command. Take data in, return data out.
export function add(items, item) {
  if (!item?.name) throw new Error('name is required');
  return [...items, item];
}

export function list(items) {
  return [...items];
}
EOF

cat > "$APP/bin/cli.js" <<'EOF'
#!/usr/bin/env node
import { styleText } from 'node:util';
import * as store from '../src/store.js';
import * as commands from '../src/commands.js';

const USAGE = `Usage: node bin/cli.js <command> [options]

Commands:
  add <name>   Add an item        e.g. node bin/cli.js add "Hack night"
  list         List all items     e.g. node bin/cli.js list
  help         Show this help`;

const [cmd, ...args] = process.argv.slice(2);

try {
  switch (cmd) {
    case undefined: case 'help': case '--help': case '-h':
      console.log(USAGE); break;
    case 'add': {
      store.save(commands.add(store.load(), { name: args[0] }));
      console.log(styleText('green', `Added "${args[0]}"`)); break;
    }
    case 'list': {
      const items = commands.list(store.load());
      if (!items.length) console.log(styleText('dim', 'Nothing yet.'));
      items.forEach((i) => console.log(`• ${i.name}`)); break;
    }
    default:
      console.error(styleText('red', `Unknown command: ${cmd}`));
      console.log(USAGE);
      process.exit(1);
  }
} catch (err) {
  console.error(styleText('red', `Error: ${err.message}`));
  process.exit(1);
}
EOF
chmod +x "$APP/bin/cli.js"

cat > "$APP/test/commands.test.js" <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { add, list } from '../src/commands.js';

test('add appends an item', () => {
  assert.deepEqual(add([], { name: 'a' }), [{ name: 'a' }]);
});

test('add rejects a missing name', () => {
  assert.throws(() => add([], {}), /name is required/);
});

test('list returns a copy', () => {
  const items = [{ name: 'a' }];
  assert.notEqual(list(items), items);
});
EOF

cat > "$APP/CLAUDE.md" <<MD
# $APP

Node.js command-line tool with no npm dependencies.
Follow the node-cli-conventions skill for any change.

## Commands
- \`npm test\`: run all tests (node:test)
- \`node bin/cli.js help\`: show usage
- \`node bin/cli.js add "<name>"\`: add an item
- \`node bin/cli.js list\`: list items

## Structure
- \`bin/cli.js\`: argument parsing and dispatch only, no fs calls
- \`src/commands.js\`: one exported function per command
- \`src/store.js\`: all reads and writes of data.json (override with DATA_FILE)
- \`test/\`: tests; never touch the real data.json

## Rules
- Update the Commands list above whenever a command is added or changed.
- Run \`npm test\` before saying a task is done.
MD

echo "Scaffolded $APP — next: cd $APP && npm test"