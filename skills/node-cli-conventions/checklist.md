# Done checklist — Node.js CLI

- [ ] `node bin/cli.js` with no arguments prints usage (exit 0)
- [ ] `node bin/cli.js nonsense` prints an error + usage (exit 1)
- [ ] Every command appears in the help text with an example
- [ ] Data survives a restart (add, quit, list again)
- [ ] Missing `data.json` is created automatically, no crash
- [ ] Bad input (missing field, invalid date) gives a red, human-readable error
- [ ] `npm test` passes and uses a temp `DATA_FILE`
- [ ] No packages in `dependencies` unless the user asked for them
- [ ] `bin/cli.js` contains no `fs` calls
- [ ] `CLAUDE.md` exists and its Commands list matches the real commands
- [ ] Node APIs used were checked with context7 (or you said it was unavailable)