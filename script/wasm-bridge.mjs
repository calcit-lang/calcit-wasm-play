import init, { run_code, detect_mode } from "../pkg/calcit_wasm_play.js";

const primaryWasmUrl = new URL("../pkg/calcit_wasm_play_bg.wasm", import.meta.url).href;

let initPromise = null;
let status = "loading";
let lastError = "";
const statusListeners = new Set();

function notifyStatus(nextStatus, errorMsg = "") {
  status = nextStatus;
  lastError = errorMsg;
  for (const listener of statusListeners) {
    try {
      listener(status, lastError);
    } catch (_) {
      // ignore listener errors
    }
  }
}

function getFallbackWasmUrl() {
  try {
    const loc = globalThis.location;
    if (!loc || !loc.href) {
      return null;
    }
    const primaryOrigin = new URL(primaryWasmUrl).origin;
    if (primaryOrigin === loc.origin) {
      return null;
    }
    const parts = primaryWasmUrl.split("/");
    const filename = parts[parts.length - 1] || "calcit_wasm_play_bg.wasm";
    return new URL(`./assets/${filename}`, new URL(".", loc.href)).href;
  } catch (_) {
    return null;
  }
}

async function initWasmWithFallback() {
  try {
    await init({ module_or_path: primaryWasmUrl });
    return;
  } catch (primaryErr) {
    const fallbackUrl = getFallbackWasmUrl();
    if (!fallbackUrl) {
      throw primaryErr;
    }
    try {
      await init({ module_or_path: fallbackUrl });
      return;
    } catch (fallbackErr) {
      throw new Error(
        `Primary WASM load failed (${primaryErr?.message || primaryErr}); fallback (${fallbackUrl}) failed (${fallbackErr?.message || fallbackErr})`
      );
    }
  }
}

export function ensureWasmReady(onStatus) {
  if (typeof onStatus === "function") {
    statusListeners.add(onStatus);
    onStatus(status, lastError);
  }
  if (status === "ready") {
    return Promise.resolve();
  }
  if (!initPromise) {
    notifyStatus("loading", "");
    initPromise = initWasmWithFallback()
      .then(() => {
        notifyStatus("ready", "");
      })
      .catch((err) => {
        const msg = err instanceof Error ? err.message : String(err);
        initPromise = null;
        notifyStatus("error", msg);
        throw err;
      });
  }
  return initPromise;
}

export function boot_wasm(on_status) {
  return ensureWasmReady(on_status).catch(() => {
    // status listener already notified
  });
}

export function get_wasm_status() {
  return status;
}

export function detect_input_mode(code) {
  const raw = typeof code === "string" ? code : "";
  if (status === "ready") {
    try {
      return detect_mode(raw);
    } catch (_) {
      // fall through to heuristic
    }
  }
  const trimmed = raw.trim();
  if (trimmed.startsWith("{}") && trimmed.includes(":package") && trimmed.includes(":files")) {
    return "snapshot";
  }
  return "snippet";
}

export function execute_calcit(code, on_chunk, on_finish) {
  const source = typeof code === "string" ? code : "";
  const emitChunk = typeof on_chunk === "function" ? on_chunk : () => {};
  const finish = typeof on_finish === "function" ? on_finish : () => {};

  const runNow = () => {
    const mode = detect_input_mode(source);
    const lines = [];
    const prevLog = globalThis._calcit_log;
    const prevError = globalThis._calcit_error;

    globalThis._calcit_log = (line) => {
      const text = String(line);
      lines.push(text);
      emitChunk(text);
    };
    globalThis._calcit_error = (line) => {
      const text = `[err] ${String(line)}`;
      lines.push(text);
      emitChunk(text);
    };

    const start = typeof performance !== "undefined" && performance.now ? performance.now() : Date.now();
    let returnVal = "";
    try {
      returnVal = String(run_code(source));
    } catch (err) {
      returnVal = `Error: ${err instanceof Error ? err.message : String(err)}`;
    } finally {
      globalThis._calcit_log = prevLog;
      globalThis._calcit_error = prevError;
    }
    const end = typeof performance !== "undefined" && performance.now ? performance.now() : Date.now();
    const durationMs = Math.max(0, Math.round(end - start));
    const isError = returnVal.startsWith("Error:");
    const transcript = lines.join("\n");
    finish(isError ? "error" : "ok", mode, transcript, returnVal, durationMs);
  };

  if (status !== "ready") {
    emitChunk(";; ⏳ Waiting for Calcit 0.85.0 WASM runtime...");
  }

  return ensureWasmReady()
    .then(() => {
      runNow();
    })
    .catch((err) => {
      const msg = `Error: WASM runtime failed to load: ${err instanceof Error ? err.message : String(err)}`;
      emitChunk(msg);
      finish("error", detect_input_mode(source), msg, msg, 0);
    });
}
