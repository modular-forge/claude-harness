// Argument parsing and command dispatch. Pure apart from the output functions it receives, so
// tests call it directly.
import { parseArgs } from 'node:util';

export interface Output {
  out: (text: string) => void;
  err: (text: string) => void;
}

/** Exit codes: 0 success, 1 the command failed, 2 the arguments were wrong. */
export function run(argv: string[], io: Output): number {
  let parsed;
  try {
    parsed = parseArgs({
      args: argv,
      options: { help: { type: 'boolean', short: 'h' } },
      allowPositionals: true,
    });
  } catch (error) {
    io.err(error instanceof Error ? error.message : String(error));
    return 2;
  }
  if (parsed.values.help || parsed.positionals.length === 0) {
    io.out('Usage: <tool-name> <command> [options]');
    return 0;
  }
  io.err(`Unknown command: ${parsed.positionals[0]}`);
  return 2;
}
