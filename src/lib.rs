extern crate console_error_panic_hook;
extern crate wasm_bindgen;
extern crate web_sys;

use std::cell::RefCell;
use std::panic;
use std::sync::{Arc, Once};

use cirru_edn::Edn;
use wasm_bindgen::prelude::*;

use calcit::{
  Calcit, CalcitErr, CalcitTypeAnnotation, ProcTypeSignature,
  builtins::{RegisteredProcDescriptor, proc_tags},
  calcit::LocatedWarning,
  call_stack::CallStackList,
  load_core_snapshot, program, runner,
  snapshot::{self, Snapshot},
};

pub fn is_snapshot_edn(raw: &str) -> Option<Edn> {
  let trimmed = raw.trim();
  if trimmed.is_empty() {
    return None;
  }
  let edn = cirru_edn::parse(trimmed).ok()?;
  if let Edn::Map(ref map) = edn {
    let has_package = map.0.contains_key(&Edn::tag("package"));
    let has_files = map.0.contains_key(&Edn::tag("files"));
    if has_package && has_files {
      return Some(edn);
    }
  }
  None
}

#[wasm_bindgen]
pub fn detect_mode(input: String) -> String {
  if is_snapshot_edn(&input).is_some() {
    "snapshot".to_owned()
  } else {
    "snippet".to_owned()
  }
}

fn resolve_entry_init(snapshot: &Snapshot) -> (String, String) {
  let entry_opt = snapshot
    .entries
    .get(&snapshot.active_entry)
    .or_else(|| snapshot.entries.get("default"))
    .or_else(|| snapshot.entries.values().next());

  let init_fn = entry_opt
    .map(|e| e.init_fn.as_str())
    .filter(|s| !s.is_empty())
    .unwrap_or("app.main/main!");

  match init_fn.split_once('/') {
    Some((ns, def)) if !ns.is_empty() && !def.is_empty() => (ns.to_owned(), def.to_owned()),
    _ => ("app.main".to_owned(), "main!".to_owned()),
  }
}

pub fn eval_code(input: String) -> Result<Calcit, String> {
  panic::set_hook(Box::new(console_error_panic_hook::hook));

  let core_snapshot = load_core_snapshot()?;
  let (snapshot, init_ns, init_def) = if let Some(edn) = is_snapshot_edn(&input) {
    let mut snapshot = snapshot::load_snapshot_data(&edn, "calcit.cirru")?;
    let (init_ns, init_def) = resolve_entry_init(&snapshot);
    for (k, v) in core_snapshot.files {
      snapshot.files.entry(k).or_insert(v);
    }
    (snapshot, init_ns, init_def)
  } else {
    let mut snapshot = Snapshot::default();
    let main_file = snapshot::create_file_from_snippet(&input).map_err(|error| format!("Bad snapshot: {error}"))?;
    snapshot.files.insert("app.main".into(), main_file);
    for (k, v) in core_snapshot.files {
      snapshot.files.insert(k.to_owned(), v.to_owned());
    }
    (snapshot, "app.main".to_owned(), "main!".to_owned())
  };

  // overwrite global states
  {
    let mut prgm = program::PROGRAM_CODE_DATA.write().unwrap();
    *prgm = program::extract_program_data(&snapshot)?;
  }
  program::clear_runtime_caches_for_reload(init_ns.clone().into(), init_ns.clone().into(), true)?;

  let check_warnings: &RefCell<Vec<LocatedWarning>> = &RefCell::new(vec![]);

  // make sure builtin classes are touched
  runner::preprocess::ensure_ns_def_compiled(
    calcit::calcit::CORE_NS,
    calcit::calcit::BUILTIN_IMPLS_ENTRY,
    check_warnings,
    &CallStackList::default(),
  )
  .map_err(|e| detailed_error(&e))?;

  let v = calcit::run_program(init_ns.into(), init_def.into(), &[]).map_err(|e| detailed_error(&e))?;
  Ok(v)
}

fn detailed_error(e: &CalcitErr) -> String {
  e.msg.trim().to_owned() + "\n" + &e.warnings.iter().map(|w| format!("{}", w)).collect::<Vec<_>>().join("")
}

fn invoke_host_logger(global_key: &str, message: &str) {
  let global = js_sys::global();
  if let Ok(val) = js_sys::Reflect::get(&global, &JsValue::from_str(global_key)) {
    if let Some(f) = val.dyn_ref::<js_sys::Function>() {
      let _ = f.call1(&JsValue::null(), &JsValue::from_str(message));
    }
  }
}

pub fn console_log(xs: Vec<Calcit>, _call_stack: &CallStackList) -> Result<Calcit, CalcitErr> {
  let mut buffer = String::from("");
  for (idx, x) in xs.iter().enumerate() {
    if idx > 0 {
      buffer.push(' ');
    }
    buffer.push_str(&x.turn_string());
  }
  web_sys::console::log_1(&JsValue::from_str(&buffer));
  invoke_host_logger("_calcit_log", &buffer);

  Ok(Calcit::Unit)
}

pub fn console_error(xs: Vec<Calcit>, _call_stack: &CallStackList) -> Result<Calcit, CalcitErr> {
  let mut buffer = String::from("");
  for (idx, x) in xs.iter().enumerate() {
    if idx > 0 {
      buffer.push(' ');
    }
    buffer.push_str(&x.turn_string());
  }
  web_sys::console::error_1(&JsValue::from_str(&buffer));
  invoke_host_logger("_calcit_error", &buffer);

  Ok(Calcit::Unit)
}

#[wasm_bindgen]
pub fn run_code(snippet: String) -> String {
  static REGISTER_LOG_PROCS: Once = Once::new();
  REGISTER_LOG_PROCS.call_once(|| {
    let descriptor = RegisteredProcDescriptor {
      type_signature: Some(ProcTypeSignature {
        arg_types: vec![Arc::new(CalcitTypeAnnotation::Variadic(calcit::calcit::DYNAMIC_TYPE.clone()))],
        return_type: Arc::new(CalcitTypeAnnotation::Unit),
      }),
      tags: proc_tags(["log", "io"]),
      ..Default::default()
    };
    calcit::builtins::register_import_proc_with_descriptor("println", console_log, descriptor.clone());
    calcit::builtins::register_import_proc_with_descriptor("eprintln", console_error, descriptor.clone());
    calcit::builtins::register_import_proc_with_descriptor("echo", console_log, descriptor);
  });

  match eval_code(snippet) {
    Ok(v) => format!("{}", v),
    Err(e) => format!("Error: {}", e),
  }
}
