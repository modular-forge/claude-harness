#!/usr/bin/env node
// Entry point: hands the arguments to src/cli.ts and sets the exit code. No logic here.
import { run } from '../src/cli.ts';

process.exitCode = run(process.argv.slice(2), {
  out: (text) => process.stdout.write(`${text}\n`),
  err: (text) => process.stderr.write(`${text}\n`),
});
