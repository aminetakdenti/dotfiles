#!/bin/sh
# Run the current project's tests through Bun. Usage: bun-test.sh [file]
# Uses the package.json "test" (or "test:local") script, else Bun's own runner.
# Scripts keep their own runtime: Vitest with jsdom fails under `bun --bun`.
bun="$(command -v bun || echo "$HOME/.bun/bin/bun")"
script=$("$bun" -e 'const s = require(process.cwd() + "/package.json").scripts || {}; console.log(s.test ? "test" : s["test:local"] ? "test:local" : "")' 2>/dev/null)
[ -n "$script" ] && exec "$bun" run "$script" "$@"
exec "$bun" test "$@"
