import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { describe, it } from 'node:test';
import { run } from '../src/cli.ts';

function capture(argv: string[]): { code: number; out: string[]; err: string[] } {
  const out: string[] = [];
  const err: string[] = [];
  const code = run(argv, { out: (t) => out.push(t), err: (t) => err.push(t) });
  return { code, out, err };
}

describe('cli', () => {
  it('prints the usage with --help', () => {
    const result = capture(['--help']);
    assert.equal(result.code, 0);
    assert.match(result.out.join('\n'), /^Usage:/);
  });

  it('rejects an unknown command with exit code 2', () => {
    const result = capture(['nope']);
    assert.equal(result.code, 2);
    assert.match(result.err.join('\n'), /Unknown command: nope/);
  });

  it('runs from the entry point as a child process', () => {
    const result = spawnSync(process.execPath, ['bin/tool.ts', '--help'], { encoding: 'utf8' });
    assert.equal(result.status, 0);
    assert.match(result.stdout, /^Usage:/);
  });
});
