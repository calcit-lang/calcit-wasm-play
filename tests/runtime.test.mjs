import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import test from 'node:test';
import init, {run_code} from '../pkg/calcit_wasm_play.js';

// Simulate only the WASM logging host, not DOM or browser rendering semantics.
globalThis.Window = class { static [Symbol.hasInstance](value) { return value === globalThis; } };
globalThis.window = globalThis;
const stdout = [];
const stderr = [];
globalThis._calcit_log = value => stdout.push(value);
globalThis._calcit_error = value => stderr.push(value);
await init({module_or_path:readFileSync(new URL('../pkg/calcit_wasm_play_bg.wasm',import.meta.url))});

test('WASM log procs return Unit and allow repeated execution', () => {
  for (const name of ['println', 'echo', 'eprintln', 'println']) {
    assert.equal(run_code(`assert= &unit $ ${name} |${name}-contract`), '&unit');
  }
  assert.deepEqual(stdout, ['println-contract', 'echo-contract', 'println-contract']);
  assert.deepEqual(stderr, ['eprintln-contract']);
});

test('syntax errors return a message and the same WASM instance can recover', () => {
  assert.match(run_code(')'), /^Error: Bad snapshot:/);
  assert.equal(run_code('+ 2 3'), '5');
});

test('Calcit 0.80.6 nominal structs, enums, traits, Result/let?, and JSON work in WASM', () => {
  const structRes = run_code(`defstruct Point
  :x Number
  :y Number

defn dist-sq (p)
  fn-type $ Fn Point (-> Number)
  + (* (:x p) (:x p)) (* (:y p) (:y p))

dist-sq $ Point :x 3 :y 4
`);
  assert.equal(structRes, '25');

  const enumRes = run_code(`defenum Shape
  :circle Number
  :rect Number Number

defn area (s)
  fn-type $ Fn Shape (-> Number)
  match s
    (:circle r) (* 3 r)
    (:rect w h) (* w h)

area $ Shape :rect 4 6
`);
  assert.equal(enumRes, '24');

  const traitRes = run_code(`deftrait Describable
  .describe $ Fn Self (-> String)

defstruct User
  :name String
  :impls Describable

defimpl User Describable
  .describe $ fn (self)
    str "|user:" (:name self)

.describe $ User :name |Ada
`);
  assert.equal(traitRes, '"|user:Ada"');

  const resultRes = run_code(`defn safe-div (a b)
  fn-type $ Fn Number Number (-> (Result Number String))
  if (= b 0)
    Result :err "|div0"
    Result :ok (/ a b)

let?
    x $ safe-div 40 2
    y $ safe-div x 4
  Result :ok (+ y 1)
`);
  assert.equal(resultRes, "(%:: 'Result :ok 6)");

  const jsonRes = run_code(`.to-json $ JsonValue :object $ {} (|ok (JsonValue :bool true))`);
  assert.equal(jsonRes, '"|{\\"ok\\":true}"');
});
