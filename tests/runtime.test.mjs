import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import init, { run_code, detect_mode } from '../pkg/calcit_wasm_play.js';

const stdout = [];
const stderr = [];
globalThis._calcit_log = (value) => stdout.push(value);
globalThis._calcit_error = (value) => stderr.push(value);

await init({
  module_or_path: readFileSync(new URL('../pkg/calcit_wasm_play_bg.wasm', import.meta.url)),
});

function unescapeCirruString(raw) {
  let out = '';
  for (let i = 0; i < raw.length; i += 1) {
    if (raw[i] === '\\' && i + 1 < raw.length) {
      const next = raw[i + 1];
      if (next === 'n') out += '\n';
      else if (next === 't') out += '\t';
      else if (next === 'r') out += '\r';
      else if (next === '"') out += '"';
      else if (next === '\\') out += '\\';
      else out += next;
      i += 1;
    } else {
      out += raw[i];
    }
  }
  return out;
}

function loadBuiltinExamplesFromSnapshot() {
  const src = readFileSync(new URL('../calcit.cirru', import.meta.url), 'utf8');
  const start = src.indexOf('def examples');
  const end = src.indexOf(':schema $ quote $ List ExampleItem', start);
  assert.ok(start >= 0 && end > start, 'Could not locate app.examples/examples in calcit.cirru');
  const block = src.slice(start, end);
  const results = [];
  const regex =
    /ExampleItem :key :([a-z0-9-]+) :label (?:"\|([^"]*)"|\|([^\s]+)) :category :(snippet|snapshot) :summary "\|((?:\\.|[^"\\])*)" :code "\|((?:\\.|[^"\\])*)"/g;
  for (const match of block.matchAll(regex)) {
    results.push({
      key: match[1],
      label: match[2] ?? match[3] ?? '',
      category: match[4],
      summary: unescapeCirruString(match[5]),
      code: unescapeCirruString(match[6]),
    });
  }
  return results;
}

test('WASM log procs work without Window global, return Unit, and allow repeated execution', () => {
  assert.equal('window' in globalThis, false);
  stdout.length = 0;
  stderr.length = 0;
  for (const name of ['println', 'echo', 'eprintln', 'println']) {
    assert.equal(run_code(`assert= &unit $ ${name} |${name}-contract`), '&unit');
  }
  assert.deepEqual(stdout, ['println-contract', 'echo-contract', 'println-contract']);
  assert.deepEqual(stderr, ['eprintln-contract']);
});

test('WASM log procs do not panic when host callbacks are missing', () => {
  const prevLog = globalThis._calcit_log;
  const prevErr = globalThis._calcit_error;
  delete globalThis._calcit_log;
  delete globalThis._calcit_error;
  try {
    assert.equal(run_code('println |silent-ok'), '&unit');
    assert.equal(run_code('eprintln |silent-err'), '&unit');
  } finally {
    globalThis._calcit_log = prevLog;
    globalThis._calcit_error = prevErr;
  }
});

test('detect_mode distinguishes Snippets and calcit.cirru Snapshots', () => {
  assert.equal(detect_mode('+ 1 2'), 'snippet');
  assert.equal(detect_mode(''), 'snippet');
  assert.equal(
    detect_mode(`{} (:package |demo)
  :entries $ {}
  :files $ {}`),
    'snapshot'
  );
  assert.equal(detect_mode('{} (:package |demo)'), 'snippet');
});

test('syntax errors and Snapshot type errors return messages and the WASM instance recovers', () => {
  assert.match(run_code(')'), /^Error: Bad snapshot:/);
  assert.equal(run_code('+ 2 3'), '5');

  const brokenSnapshot = `{} (:package |broken)
  :entries $ {}
    :default $ {} (:mode :native) (:init-fn |broken.main/main!) (:reload-fn |broken.main/main!)
      :modules $ []
  :files $ {}
    |broken.main $ %{} :FileEntry
      :defs $ {}
        |main! $ %{} :CodeEntry (:doc |)
          :schema $ quote $ Fn (-> Number)
          :code $ quote
            defn main! ()
              + |not-a-number 1
      :ns $ %{} :CodeEntry (:doc |)
        :code $ quote (ns broken.main)
`;
  assert.equal(detect_mode(brokenSnapshot), 'snapshot');
  assert.match(run_code(brokenSnapshot), /^Error:/);
  assert.equal(run_code('* 6 7'), '42');
});

test('all 14 built-in examples (10 Snippets + 4 Snapshots) execute cleanly in Calcit 0.84.1 WASM', () => {
  const examples = loadBuiltinExamplesFromSnapshot();
  assert.equal(examples.length, 14, `Expected 14 built-in examples, found ${examples.length}`);
  const snippets = examples.filter((e) => e.category === 'snippet');
  const snapshots = examples.filter((e) => e.category === 'snapshot');
  assert.equal(snippets.length, 10, `Expected 10 snippet examples, found ${snippets.length}`);
  assert.equal(snapshots.length, 4, `Expected 4 snapshot examples, found ${snapshots.length}`);

  for (const ex of examples) {
    assert.equal(detect_mode(ex.code), ex.category, `Mode mismatch for example :${ex.key}`);
    const out = run_code(ex.code);
    assert.equal(
      out.startsWith('Error:'),
      false,
      `Example :${ex.key} failed in Calcit 0.84.1 WASM:\n${out}`
    );
  }
});
