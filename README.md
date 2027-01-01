# Calcit WASM Playground

在线体验：https://repo.calcit-lang.org/calcit-wasm-play/

在线浏览源码：<a href="https://viewer.calcit-lang.org/?repo=calcit-lang/calcit-wasm-play" target="_blank" rel="noopener noreferrer">Calcit Viewer</a>

Calcit WASM Playground 将正式 **Calcit 0.85.0** 解释器编译进 WebAssembly，在浏览器本地直接执行 Calcit 代码片段与完整的 `calcit.cirru` Snapshot 项目，无需后端往返。应用界面基于 **Respo 0.25.0**、**Reel 0.12.5**、**Respo UI 0.24.0**、**JS-FFI 0.2.59** 与 **Respo WebMCP 0.2.2** 构建。

## 核心能力

- **双模式自动识别（Snippet / Snapshot）**：Rust/WASM 侧通过 `detect_mode` 与 `is_snapshot_edn` 自动识别普通 Calcit 代码片段或包含 `:package` 与 `:files` 的完整 `calcit.cirru` Snapshot 项目，编辑器顶栏实时显示当前模式。
- **15 个 Calcit 0.85.0 内置示例**：
  - **11 个 Snippets**：`Basics`、`Literals & Data`、`Pipelines & Paths`、`Structs & Fields`、`Enums & Match`、`Traits & Dyn`、`Result & Option`、`JSON & EDN`、`Macros & Quote`、`Algorithms`、`0.85 Expressiveness`（涵盖 `for-fold`/`for-list`、`let`/`fn` `[]` & `{}` 解构、泛型 `(the (Fn ... (:generics ...)) $ fn ...)`、嵌套 `match` 与 `:when` 守卫，以及 `the`、名义类型、`let?`/`let-some?`、`assoc-path`/`update-path`、`dyn:box`、`JsonValue` 与 `try-parse-cirru-edn-as` 等现代 0.85.0 写法）。
  - **4 个完整 `calcit.cirru` Snapshots**：`Snapshot · Minimal`、`Snapshot · Multi-NS`、`Snapshot · Trait & Macro`、`Snapshot · Workflow`。
- **弹性 WASM 加载桥接（`script/wasm-bridge.mjs`）**：单例初始化、加载中排队等待执行（避免在 WASM 就绪前点击 Run 触发未初始化错误），并在跨域 CDN 加载失败时自动回退到同源 `./assets/` 路径。
- **WebMCP 集成（6 个工具）**：通过 `respo-webmcp 0.2.2` 注册 5 个同步工具与 1 个异步执行工具，支持浏览器内 AI Agent 枚举示例、读写代码、运行并获取结构化错误/输出。

## WebMCP 工具一览

| 工具名 | 类型 | 说明 |
| --- | --- | --- |
| `list_examples` | 同步 | 列出全部 15 个内置示例（支持可选 `category`: `snippet` / `snapshot` 过滤） |
| `get_playground_state` | 同步 | 读取当前选中示例、检测模式、WASM 状态、编辑器代码与最近输出 |
| `load_example` | 同步 | 按 `key`（如 `basics`、`traits`、`snap-minimal`）加载内置示例 |
| `set_editor_code` | 同步 | 用自定义 Calcit 代码片段或 `calcit.cirru` Snapshot 替换编辑器内容 |
| `clear_output` | 同步 | 清空控制台输出区域 |
| `run_calcit` | 异步 | 等待 WASM 就绪后执行当前编辑器代码（或可选 `code` 参数），更新界面并返回结构化 JSON 结果 |

## 本地开发与验证

安装 Calcit 模块并校验工具链：

```bash
caps --ci --strict --locked
caps verify --toolchain
```

构建内嵌 0.85.0 WASM 运行时并运行 Node 回归测试（含全部 15 个内置示例的真实 WASM 执行）：

```bash
cargo fmt --check
wasm-pack build -t web -- --locked
yarn test
```

执行完整 Calcit 严格门禁与测试：

```bash
calcit edit format
calcit calcit.cirru --check-only --all-defs --include-tests
calcit fix --workflow strict --verify --format json
calcit analyze weak-types --summary-only --format json
calcit analyze weak-types --only coverage --coverage-level none,partial --summary-only --format json
calcit analyze weak-types --only deprecated-call --summary-only --format json
calcit calcit.cirru test --require-match
```

编译前端并启动本地开发或构建发布产物：

```bash
yarn compile
yarn dev      # 本地预览
yarn build    # 生产构建（输出至 dist/）
```

## 限制

- 内嵌 WASM 解释器仅运行纯 Calcit 与内置核心库，不包含文件系统、网络或宿主 FFI 动态库扩展。
- Release 构建开启 `opt-level = "s"`、`lto = true`、`codegen-units = 1`、`strip = "symbols"` 与 `wasm-opt -Os`（启用 `--enable-bulk-memory` 与 `--enable-nontrapping-float-to-int`），产物大小随 Rust 与 `wasm-pack` 版本环境略有差异。
- `yarn test` 在 Node 环境中直接测试真实编译的 `.wasm` 与全部 15 个示例，不替代真实浏览器中的 DOM 渲染与交互验收。

## License

MIT
