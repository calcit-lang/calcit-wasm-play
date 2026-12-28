
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'append-result! $ %{} 'CodeEntry
          :code $ quote $ defn append-result! (content)
            let
                element $ .unwrap $ browser/query-selector |#result
                previous $ contract/expect-string |result.innerText $ js/Reflect.get element |innerText
              js/Reflect.set element |innerText $ str previous &newline content
            , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'clear-result! $ %{} 'CodeEntry
          :code $ quote $ defn clear-result! ()
            let
                result-el $ .unwrap $ browser/query-selector |#result
                _v $ js/Reflect.set result-el |innerText "|;; Output cleared — press Run (⌘↵)"
              , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'comp-codearea $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-codearea (s)
            [] (effect-codearea s)
              textarea $ {} (:class-name |pg-editor) (:spellcheck false) (:inner-text "|;; loading...") (:id |code)
                :on-keydown $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn schema/Op $ -> Unit
                    -> Unit
                    :features :js-ffi
                  let
                      keycode $ .unwrap-or
                        js-nullish->option $ :keycode e
                        , 0
                      meta? $ .unwrap-or
                        js-nullish->option $ :meta? e
                        , false
                      ctrl? $ .unwrap-or
                        js-nullish->option $ :ctrl? e
                        , false
                    when
                      and (= 13 keycode) (or meta? ctrl?)
                      run-calcit!
                      .prevent-default! $ :event e
                    , &unit
          :schema $ quote $ Fn Tag (-> respo.schema/Component) (:features :js-ffi)
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                states $ bind-reel-states reel $ fn (cursor next-state)
                  fn-type $ Fn (List respo.schema/CoordKey) respo.schema/StateValue $ -> schema/Op
                  schema/Op :states cursor next-state
                snippet-slot $ use-state (>> states :snippet) Tag :basics
                selected-tab $ .get snippet-slot
              div
                {} $ :class-name |pg-shell
                comp-nav
                div
                  {} $ :class-name |pg-body
                  div
                    {} $ :class-name |pg-sidebar
                    div $ {} (:class-name |pg-sidebar-title) (:inner-text |Examples)
                    keyed->
                      {} $ :class-name |pg-demo-list
                      .map snippet-tabs $ fn (info)
                        match info $
                          :tab tab-key label
                          respo.core/keyed-element (str tab-key)
                            button $ {}
                              :class-name $ if (= tab-key selected-tab) "|pg-demo-item pg-demo-item-active" |pg-demo-item
                              :inner-text label
                              :on-click $ fn (e d!)
                                fn-type $ Fn respo.schema/RespoEvent
                                  Fn schema/Op (-> Unit) (:features :io :state)
                                  -> Unit
                                  :features :io :state
                                .set! snippet-slot tab-key d!
                  div
                    {} $ :class-name |pg-panes
                    div
                      {} $ :class-name |pg-pane
                      div
                        {} $ :class-name |pg-pane-head
                        span $ {} $ :inner-text |Editor
                        span $ {} (:class-name |pg-hint) (:inner-text "|⌘↵ / Ctrl↵ to run")
                      comp-codearea selected-tab
                    div
                      {} $ :class-name "|pg-pane pg-pane-console"
                      div
                        {} $ :class-name |pg-pane-head
                        span $ {} $ :inner-text |Output
                        button $ {} (:class-name |pg-clear-btn) (:inner-text |Clear)
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn schema/Op $ -> Unit
                              -> Unit
                              :features :js-ffi
                            clear-result!
                      pre
                        {} (:class-name |pg-result) (:id |result)
                        <> "|;; Press Run (⌘↵ / Ctrl↵) to execute in Calcit 0.80.6 WASM"
                if dev?
                  Some $ comp-controlled-reel reel ({}) on-control
                  , None
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :state
        'comp-nav $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-nav ()
            div
              {} $ :class-name |pg-header
              div
                {} $ :class-name |pg-brand
                a
                  {} (:href |https://calcit-lang.org) (:class-name |pg-logo-link) (:target |_blank)
                  span $ {} $ :class-name |pg-logo-dot
                  span $ {} $ :inner-text "|Calcit Playground"
                span $ {} (:class-name |pg-badge) (:inner-text "|WASM v0.80.6")
              div
                {} $ :class-name |pg-actions
                button $ {} (:class-name "|pg-btn pg-btn-run") (:inner-text "|▶ Run")
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn schema/Op $ -> Unit
                      -> Unit
                      :features :js-ffi
                    run-calcit!
                div
                  {} $ :class-name |pg-nav-links
                  a $ {}
                    :href |https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit-wasm-play
                    :class-name |pg-link
                    :target |_blank
                    :inner-text |Viewer
                  a $ {} (:href |https://github.com/calcit-lang/calcit) (:class-name |pg-link) (:target |_blank) (:inner-text |Calcit)
                  a $ {} (:href |https://github.com/calcit-lang/calcit-wasm-play) (:class-name |pg-link) (:target |_blank) (:inner-text |GitHub)
          :schema $ quote $ Fn (-> respo.schema/Component)
        'effect-codearea $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-codearea (ss) (action el at?)
            when (= action :mount)
              browser/element-set-value! (browser/element-host el)
                .unwrap-or
                  get snippets $ decode-map-as ss 'Tag
                  , initial-code-sample
              browser/set-timeout!
                fn ()
                  (js-cast codearea (Fn respo.dom/DomElement (-> JsValue) (:features :js-ffi)))
                    , el
                  , &unit
                , 0
            when (= action :update)
              browser/element-set-value! (browser/element-host el)
                .unwrap-or
                  get snippets $ decode-map-as ss 'Tag
                  , initial-code-sample
          :schema $ quote $ Fn Tag (-> respo.schema/Effect) (:features :js-ffi)
        'initial-code-sample $ %{} 'CodeEntry
          :code $ quote $ def initial-code-sample "|defn fact (acc n)\n  fn-type $ Fn Number Number (-> Number)\n  if (<= n 1) acc\n    recur (* acc n) (dec n)\n\nprintln \"|Hello, Calcit 0.80.6 in WebAssembly!\"\nprintln \"|10! =\" (fact 1 10)\nprintln \"|Squares:\" $ .map (range 1 8) $ fn (x) (* x x)\n"
          :schema $ quote String
        'run-calcit! $ %{} 'CodeEntry
          :code $ quote $ defn run-calcit! ()
            let
                code-el $ .unwrap $ browser/query-selector |#code
                result-el $ .unwrap $ browser/query-selector |#result
                code $ browser/element-value code-el
                _v $ js/Reflect.set result-el |innerText |
                start $ shared/performance-now
                result $ contract/expect-string |run-code $
                  js-cast run_code $ Fn String (-> JsValue) (:features :js-ffi)
                  , code
                cost $ - (shared/performance-now) start
              append-result! $ str &newline result &newline &newline cost |ms
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'snippet-tabs $ %{} 'CodeEntry
          :code $ quote $ def snippet-tabs
            [] (TabRoute :tab :basics "|Quick Start") (TabRoute :tab :literals |Literals) (TabRoute :tab :pipelines |Pipelines) (TabRoute :tab :structs |Structs) (TabRoute :tab :enums "|Enums & Match") (TabRoute :tab :traits |Traits) (TabRoute :tab :result "|Option & Result") (TabRoute :tab :json "|JSON & EDN") (TabRoute :tab :macros "|Macros & AST") (TabRoute :tab :algorithms |Algorithms)
          :schema $ quote $ List (TabRoute Tag)
        'snippets $ %{} 'CodeEntry
          :code $ quote $ def snippets
            {} (:basics initial-code-sample)
              :literals "|println \"|Numbers:\" 42 3.14 -7\nprintln \"|Booleans:\" true false\nprintln \"|Strings & Tags:\" \"|hello calcit\" :ok :in-progress\nprintln \"|List:\" $ [] 1 2 3 4\nprintln \"|Map:\" $ {} (:lang |Calcit) (:target :wasm) (:typed? true)\nprintln \"|Set:\" $ #{} :native :js :wasm\n"
              :pipelines "|let\n    sum-even-squares $ -> (range 1 11)\n      .filter $ fn (x) (= 0 (.rem x 2))\n      .map $ fn (x) (* x x)\n      .foldl 0 &+\n  println \"|Sum of even squares (1..10):\" sum-even-squares\n\nprintln \"|Slice 3..7:\" $ .slice (range 10) 3 (Some 7)\n\nlet\n    doubled $ -> ({} (:a 1) (:b 20) (:c 300))\n      filter-map-kv $ fn (k v)\n        if (> v 10)\n          MapEntryDecision :keep k (* v 2)\n          MapEntryDecision :drop\n  println \"|Filtered map:\" doubled\n"
              :structs "|defstruct Point\n  :x Number\n  :y Number\n\ndefn dist-sq (p)\n  fn-type $ Fn Point (-> Number)\n  + (* (:x p) (:x p)) (* (:y p) (:y p))\n\nlet\n    p1 $ Point :x 3 :y 4\n    p2 $ .assoc p1 :x 6\n  println \"|p1:\" p1 \"|dist^2:\" (dist-sq p1)\n  println \"|p2:\" p2 \"|dist^2:\" (dist-sq p2)\n"
              :enums "|defenum Shape\n  :circle Number\n  :rect Number Number\n\ndefn area (s)\n  fn-type $ Fn Shape (-> Number)\n  match s\n    (:circle r) (* 3.14159 (* r r))\n    (:rect w h) (* w h)\n\nlet\n    shapes $ [] (Shape :circle 5) (Shape :rect 4 6)\n  .each shapes $ fn (s)\n    println s \"|=> area =\" (area s)\n"
              :traits "|deftrait Describable\n  .describe $ Fn Self (-> String)\n\ndefstruct User\n  :name String\n  :role Tag\n  :impls Describable\n\ndefimpl User Describable\n  .describe $ fn (self)\n    str (:name self) \"| (\" (:role self) \"|)\"\n\nlet\n    u $ User :name |Ada :role :admin\n  println \"|Describe:\" (.describe u)\n"
              :result "|defn safe-div (a b)\n  fn-type $ Fn Number Number (-> (Result Number String))\n  if (= b 0)\n    Result :err \"|division by zero\"\n    Result :ok (/ a b)\n\ndefn compute (x y z)\n  fn-type $ Fn Number Number Number (-> (Result Number String))\n  let?\n      r1 $ safe-div x y\n      r2 $ safe-div r1 z\n    Result :ok (+ r2 1)\n\nprintln \"|100 / 5 / 2 + 1 =\" (compute 100 5 2)\nprintln \"|100 / 0 / 2 + 1 =\" (compute 100 0 2)\nprintln \"|let-some?:\" $ let-some?\n    a (Some 10)\n    b (Some 32)\n  Some (+ a b)\n"
              :json "|let\n    raw \"|{\\\"project\\\":\\\"Calcit\\\",\\\"targets\\\":[\\\"native\\\",\\\"js\\\",\\\"wasi\\\"],\\\"fast\\\":true}\"\n    parsed $ json:parse raw\n  println \"|Parsed JsonValue:\" parsed\n\nlet\n    doc $ JsonValue :object $ {}\n      |greeting $ JsonValue :string \"|Hello from WASM\"\n      |items $ JsonValue :array $ [] (JsonValue :number 1) (JsonValue :number 2)\n  println \"|Encoded JSON:\" (.to-json doc)\n\nprintln \"|Cirru EDN:\" $ format-cirru-edn ({} (:ok true) (:nums ([] 1 2 3)))\n"
              :macros "|println \"|1) Expand threading macro ->:\"\nprintln $ macroexpand $ quote\n  -> x (inc) (* 2) (str \"|val=\")\n\nprintln \"|2) Expand when macro:\"\nprintln $ macroexpand $ quote\n  when (> n 0) (println n)\n\nlet\n    op $ quote +\n    args $ [] (quote 10) (quote 20) (quote 12)\n  println \"|3) Quasiquote AST:\" $ quasiquote (~op ~@args)\n"
              :algorithms "|defn fib (n a b)\n  fn-type $ Fn Number Number Number (-> Number)\n  if (<= n 0) a\n    recur (dec n) b (+ a b)\n\ndefn qsort (xs)\n  fn-type $ Fn (List Number) (-> (List Number))\n  if (<= (.len xs) 1) xs\n    let\n        pivot $ .unwrap (.first xs)\n        rest-xs $ .slice xs 1 None\n        smaller $ .filter rest-xs $ fn (x) (< x pivot)\n        larger $ .filter rest-xs $ fn (x) (>= x pivot)\n      concat (qsort smaller) ([] pivot) (qsort larger)\n\nprintln \"|fib(30) =\" (fib 30 0 1)\nprintln \"|qsort:\" $ qsort ([] 38 27 43 3 9 82 10 1)\n"
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require
          respo.core :refer $ defcomp defeffect <> div button textarea span a pre keyed-> >>
          reel.comp.reel :refer $ comp-controlled-reel
          app.config :refer $ dev?
          |@mvc-works/codearea :refer $ codearea
          respo-ui.schema :refer $ TabRoute
          app.schema :as schema
          js-ffi.browser :as browser
          js-ffi.shared :as shared
          js-ffi.contract :as contract
          |../pkg/calcit_wasm_play :refer $ run_code
          reel.typed :refer $ bind-reel-states
          respo.hooks :refer $ use-state
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry
          :code $ quote $ def Site
            defstruct Site $ :storage-key String
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site (Site :storage-key |workflow)
          :schema $ quote Site
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel
            typed/State :base schema/store :store schema/store :records schema/empty-records :pointer None :stopped? false :display? false :merged? false
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ js/console.log |Dispatch: op
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            let
                restored $ match
                  browser/storage-get $ :storage-key config/site
                  (:some raw) (restore-storage! raw)
                  (:none) (Result :ok &unit)
              render-app!
              listen-devtools! |k on-reel-control!
              match restored
                (:ok _)
                  do
                    browser/add-event-listener! |beforeunload $ fn (event) (persist-storage!)
                    browser/document-add-event-listener! |visibilitychange $ fn (event)
                      match (browser/visibility-state)
                        (:hidden) (persist-storage!)
                        _ &unit
                    browser/set-interval! persist-storage! 60000
                    , &unit
                (:err error)
                  do
                      js-cast hud! $ Fn String String (-> Unit) (:features :js-ffi)
                      , |error $ str "|Could not restore saved state. Automatic saving is paused: " error
                    , &unit
            ->
                js-cast init $ Fn (-> js-ffi.shared/PromiseHost) (:features :js-ffi)
              .!then $ fn (w)
                fn-type $ Fn JsValue $ -> Unit
                js/console.log "|loaded wasm" w
                , &unit
            register-log!
            println "|App started."
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            .unwrap $ respo-dom/query-selector |.app
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-reel-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-reel-control! (control) (dispatch! control)
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            println "|Saved at" $ :iso $ date-now-snapshot
            browser/storage-set! (:storage-key config/site)
              write-saved-store $ :store @*reel
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'read-saved-store $ %{} 'CodeEntry
          :code $ quote $ defn read-saved-store (raw)
            match (edn:parse raw)
              (:ok data)
                match
                  try-decode-map-as data $ Map Tag $ Map Tag app.schema/SavedStateValue
                  (:ok root)
                    match (get root :states)
                      (:some states)
                        let
                            empty-cursor? $ .unwrap-or
                              .map (get states :cursor)
                                fn (cursor)
                                  match cursor
                                    (List path) (.empty? path)
                                    (app.schema/SnippetState _) false
                              , true
                          if
                            and empty-cursor? $ .empty? $ .dissoc (.dissoc states :cursor) :data
                            match (get states :data)
                              (:some value)
                                match value
                                  (app.schema/SnippetState state)
                                    Result :ok $ schema/Store :states $ update-state-map
                                      update-state-map ({}) ([] :snippet) (:snippet state)
                                      [] :content
                                      :content state
                                  (List _) (Result :err |Invalid-playground-snippet)
                              (:none) (Result :ok schema/store)
                            Result :err |Unsupported-playground-state-tree
                      (:none) (Result :err |Missing-playground-states)
                  (:err error) (Result :err error)
              (:err error) (Result :err error)
          :schema $ quote $ Fn String
            -> $ Result schema/Store String
          :tests $ []
            %{} 'TestEntry (:name |validates-saved-store)
              :code $ quote $ do
                assert= true $ .ok? $ read-saved-store "|{} (:states ({} (:cursor ([]))))"
                assert= false $ .ok? $ read-saved-store "|{} (:states false)"
                assert= false $ .ok? $ read-saved-store "|{} (:states ({} (:data false)))"
                assert= false $ .ok? $ read-saved-store "|{} (:states ({} (:cursor ([] :branch))))"
                assert= (Result :ok schema/store)
                  read-saved-store $ write-saved-store schema/store
                match
                  read-saved-store "|{} (:states ({} (:cursor ([])) (:data ({} (:content |sample) (:snippet :range)))))"
                  (:ok saved)
                    do
                      assert= :range $ pick-state
                        >> (:states saved) :snippet
                        , Tag :basics
                      assert= |sample $ pick-state
                        >> (:states saved) :content
                        , String |
                      assert= (Result :ok saved)
                        read-saved-store $ write-saved-store saved
                  (:err error) (raise error)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |rejects-misplaced-state-variants)
              :code $ quote $ do
                assert= (Result :err |Unsupported-playground-state-tree)
                  read-saved-store "|{} (:states ({} (:cursor ({} (:content |sample) (:snippet :range)))))"
                assert= (Result :err |Invalid-playground-snippet) (read-saved-store "|{} (:states ({} (:cursor ([])) (:data ([]))))")
              :tags $ #{} :unit
        'register-log! $ %{} 'CodeEntry
          :code $ quote $ defn register-log! ()
            calcit.js/js-set js/window |_calcit_log $ fn (content)
              fn-type $ Fn JsValue $ -> Unit
              append-result! $ contract/expect-string |WASM-log content
            calcit.js/js-set js/window |_calcit_error $ fn (content)
              fn-type $ Fn JsValue $ -> Unit
              append-result! $ contract/expect-string |WASM-error content
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                (js-cast hud! (Fn String String (-> Unit) (:features :js-ffi)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit) (:features :js-ffi)))
                , |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn ()
                fn-type $ Fn $ -> respo.schema/Component
                comp-container @*reel on-reel-control!
              fn (op)
                fn-type $ Fn schema/Op (-> Unit) (:features :io :state)
                dispatch! op
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'restore-storage! $ %{} 'CodeEntry
          :code $ quote $ defn restore-storage! (raw)
            match (read-saved-store raw)
              (:ok store)
                do
                  dispatch! $ schema/Op :hydrate-storage store
                  Result :ok &unit
              (:err error) (Result :err error)
          :schema $ quote $ Fn String
            -> $ Result Unit String
            :features :io :js-ffi :state
        'write-saved-store $ %{} 'CodeEntry
          :code $ quote $ defn write-saved-store (store)
            let
                empty-cursor $ EdnValue :list $ []
                states-map $ :states store
                has-snippet? $ .some? $ get states-map :snippet
                has-content? $ .some? $ get states-map :content
                states $ if (or has-snippet? has-content?)
                  let
                      snippet $ pick-state (>> states-map :snippet) Tag :basics
                      content $ pick-state (>> states-map :content) String |
                    EdnValue :map $ {}
                        EdnValue :tag |cursor
                        , empty-cursor
                      (EdnValue :tag |data)
                        EdnValue :map $ {}
                            EdnValue :tag |content
                            EdnValue :string content
                          (EdnValue :tag |snippet)
                            EdnValue :tag $ to-string snippet
                  EdnValue :map $ {} $
                    EdnValue :tag |cursor
                    , empty-cursor
              edn:format $ EdnValue :map $ {}
                  EdnValue :tag |states
                  , states
          :schema $ quote $ Fn schema/Store (-> String)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache! >> pick-state
          app.comp.container :refer $ comp-container append-result!
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools!
          app.config :as config
          |./calcit.build-errors :default build-errors
          |bottom-tip :default hud!
          |../pkg/calcit_wasm_play :default init
          js-ffi.shared :refer $ date-now-snapshot now-ms
          reel.typed :as typed
          js-ffi.contract :as contract
          js-ffi.browser :as browser
          respo.ffi.browser :as respo-dom
          respo.cursor :refer $ update-state-map
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.schema/StateValue
            :hydrate-storage app.schema/Store
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp Op reel.typed/Control
          :schema $ quote UnionDef
        'SavedStateValue $ %{} 'CodeEntry
          :code $ quote $ defunion SavedStateValue (List Tag) app.schema/SnippetState
          :schema $ quote UnionDef
        'SnippetState $ %{} 'CodeEntry
          :code $ quote $ defstruct SnippetState (:content String) (:snippet Tag)
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey respo.schema/StateValue
          :schema $ quote StructDef
        'empty-records $ %{} 'CodeEntry
          :code $ quote $ def empty-records ([])
          :schema $ quote $ List (reel.typed/Record Op)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states $ {}
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor new-state)
                struct-with store $ :states $ update-state-map (:states store) cursor new-state
              (:hydrate-storage data) data
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |hooks-state-roundtrip)
            :code $ quote $ let
                *reel-ref $ ref $ assert-type (reel.typed/new-reel app.schema/store) (reel.typed/State app.schema/Op app.schema/Store)
                d! $ fn (op)
                  fn-type $ Fn app.schema/Op (-> Unit) (:features :io :state)
                  reset! *reel-ref $ reel.typed/record-op updater @*reel-ref op |op-1 100
                  , &unit
                state-op $ fn (cursor next-state)
                  fn-type $ Fn (List respo.schema/CoordKey) respo.schema/StateValue $ -> app.schema/Op
                  app.schema/Op :states cursor next-state
                states0 $ reel.typed/bind-reel-states @*reel-ref state-op
                slot0 $ respo.hooks/use-state (respo.core/>> states0 :snippet) Tag :basics
              assert= :basics $ .get slot0
              .set! slot0 :traits d!
              let
                  states1 $ reel.typed/bind-reel-states @*reel-ref state-op
                  slot1 $ respo.hooks/use-state (respo.core/>> states1 :snippet) Tag :basics
                assert= :traits $ .get slot1
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require
          respo.cursor :refer $ update-state-map
