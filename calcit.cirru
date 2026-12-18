
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'append-result! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn append-result! (content)
            let
                element $ .unwrap $ browser/query-selector |#result
                previous $ contract/expect-string |result.innerText $ js/Reflect.get element |innerText
              js/Reflect.set element |innerText $ str previous &newline content
            , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'comp-codearea $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-codearea (s)
            [] (effect-codearea s)
              textarea $ {}
                :class-name $ str-spaced css/font-code css/flex style-code
                :spellcheck false
                :inner-text "|code here..."
                :id |code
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
                    when
                      and (= 13 keycode) meta?
                      run-calcit!
                      .prevent-default! $ :event e
                    , &unit
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Component) (:features :js-ffi)
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ :store reel
                state $ .unwrap-or (:snippet-state store) (schema/SnippetState :content | :snippet :range)
              div
                {} $ :class-name $ str-spaced css/preset css/fullscreen css/global css/column
                comp-nav
                div
                  {} $ :class-name $ str-spaced css/expand css/row style-body
                  comp-tabs
                    respo-ui.schema/TabsOptions :selected
                      Some $ :snippet state
                      , :vertical? $ Some true
                    , snippet-tabs $ fn (info d!)
                      fn-type $ Fn (respo-ui.schema/TabRoute Tag)
                        Fn schema/Op $ -> Unit
                        -> Unit
                      match info $
                        :tab selected label
                        d! $ schema/Op :select-snippet $ schema/SnippetState :content (:content state) :snippet selected
                  comp-codearea $ :snippet state
                  pre
                    {}
                      :class-name $ str-spaced css/expand css/font-code style-result
                      :id |result
                    <> "|;; logs in Console, open Console to read"
                if dev?
                  Some $ comp-controlled-reel reel ({}) on-control
                  , None
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :state
        'comp-nav $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-nav ()
            div
              {} $ :class-name $ str-spaced css/row-parted style-header
              div
                {} $ :class-name $ str-spaced css/row-middle
                <> "|Playground of"
                space-x 4
                a $ {} (:href |http://calcit-lang.org) (:class-name style-logo) (:target |_blank) (:inner-text |Calcit)
                space-x 16
                a $ {}
                  :href |https://github.com/calcit-lang/calcit/discussions/79#discussioncomment-1653493
                  :target |_blank
                  :inner-text |Examples
                space-x 16
                button $ {} (:class-name css/button) (:inner-text |Run)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn schema/Op $ -> Unit
                      -> Unit
                    run-calcit!
              div ({})
                a $ {} (:href |https://github.com/calcit-lang/calcit-wasm-play) (:target |_blank) (:inner-text "|Git Repo")
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'effect-codearea $ %{} 'CodeEntry (:doc |)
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
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Effect) (:features :js-ffi)
        'initial-code-sample $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def initial-code-sample "|\nprintln (range 100)\n\nprintln $ str \"|hello world\"\n\nlet\n    fact $ fn (acc x)\n      if (>= x 1)\n        recur (* x acc) (dec x)\n        , acc\n  println $ fact 1 10\n"
          :examples $ []
          :schema $ quote String
        'run-calcit! $ %{} 'CodeEntry (:doc |)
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
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'snippet-tabs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def snippet-tabs
            [] (respo-ui.schema/TabRoute :tab :range |Range) (respo-ui.schema/TabRoute :tab :literals |Literals) (respo-ui.schema/TabRoute :tab :list-ops "|List Ops") (respo-ui.schema/TabRoute :tab :structures |Structures) (respo-ui.schema/TabRoute :tab :threads |Threads)
          :examples $ []
          :schema $ quote $ List (respo-ui.schema/TabRoute Tag)
        'snippets $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def snippets
            {} (:range initial-code-sample)
              :literals "|println 1\n\nprintln true false\n\nprintln \"|this is a string\"\n\nprintln :keyword-a\n"
              :structures "|println $ [] 1 2 3 4\n\nprintln $ {}\n  :a 10\n  :b $ [] 20\n  :c $ {}\n    :d true\n\nprintln $ #{} :a :b :c\n\nlet\n    Demo $ defstruct Demo (:name 'String) (:data 'Number)\n  println \"|special structure a Struct\"\n    %{} Demo\n      :name |demo\n      :data 1\n"
              :list-ops "|println $ [] 1 2 3 4\n\nprintln $ range 100\n\nprintln $ .foldl (range 20) 0 &+\n\nprintln $ .append (range 10) 11\n\nprintln $ .slice (range 10) 4 $ Option :some 6\n"
              :threads "|-> (range 10)\n  map $ fn (x) $ * x x\n  .foldl 0 &+\n  println\n\n->\n  {}\n    :a 1\n    :b 20\n  filter-map-kv $ fn (k v)\n    MapEntryDecision :keep v k\n  println\n"
          :examples $ []
          :schema $ quote $ Map Tag String
        'style-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-body
            {} $ |& $ {} (:overscroll-behavior-y :none) (:overscroll-behavior-x :none) (:padding-left 4)
          :examples $ []
          :schema $ quote String
        'style-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-code
            {} $ |& $ {} (:height |100%) (:padding |8px)
              :border-color $ hsl 200 80 80
              :border-radius |6px
              ; :outline $ str "|1px solid " $ hsl 200 80 60
          :examples $ []
          :schema $ quote String
        'style-header $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-header
            {} $ |& $ {} (:padding "|0 8px")
          :examples $ []
          :schema $ quote String
        'style-logo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-logo ({})
          :examples $ []
          :schema $ quote String
        'style-result $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-result
            {} $ |& $ {} (:background-color |#eee) (:padding "|24px 8px 200px 8px") (:line-height |1.4) (:font-size 13)
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require (respo-ui.css :as css)
            respo.util.format :refer $ hsl
            respo.css :refer $ defstyle
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input a pre
            respo.comp.space :refer $ space-x
            reel.comp.reel :refer $ comp-controlled-reel
            app.config :refer $ dev?
            |@mvc-works/codearea :refer $ codearea
            respo-ui.comp :refer $ comp-tabs
            app.schema :as schema
            js-ffi.browser :as browser
            js-ffi.shared :as shared
            js-ffi.contract :as contract
            |../pkg/calcit_wasm_play :refer $ run_code
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def Site
            defstruct Site $ :storage-key String
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site (Site :storage-key |workflow)
          :examples $ []
          :schema $ quote Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            typed/State :base schema/store :store schema/store :records schema/empty-records :pointer None :stopped? false :display? false :merged? false
          :examples $ []
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ js/console.log |Dispatch: op
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (now-ms)
            render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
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
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            .unwrap $ respo-dom/query-selector |.app
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-reel-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-reel-control! (control) (dispatch! control)
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            println "|Saved at" $ :iso $ date-now-snapshot
            browser/storage-set! (:storage-key config/site)
              write-saved-store $ :store @*reel
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'read-saved-store $ %{} 'CodeEntry (:doc |)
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
                                    Result :ok $ schema/Store :snippet-state $ Some state
                                  (List _) (Result :err |Invalid-playground-snippet)
                              (:none) (Result :ok schema/store)
                            Result :err |Unsupported-playground-state-tree
                      (:none) (Result :err |Missing-playground-states)
                  (:err error) (Result :err error)
              (:err error) (Result :err error)
          :examples $ []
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
                      assert= :range $ :snippet $ .unwrap (:snippet-state saved)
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
        'register-log! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn register-log! ()
            calcit.js/js-set js/window |_calcit_log $ fn (content)
              fn-type $ Fn JsValue $ -> Unit
              append-result! $ contract/expect-string |WASM-log content
            calcit.js/js-set js/window |_calcit_error $ fn (content)
              fn-type $ Fn JsValue $ -> Unit
              append-result! $ contract/expect-string |WASM-error content
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry (:doc |)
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
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn ()
                fn-type $ Fn $ -> respo.schema/Component
                comp-container @*reel on-reel-control!
              fn (op)
                fn-type $ Fn schema/Op $ -> Unit
                dispatch! op
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'restore-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn restore-storage! (raw)
            match (read-saved-store raw)
              (:ok store)
                do
                  dispatch! $ schema/Op :hydrate-storage store
                  Result :ok &unit
              (:err error) (Result :err error)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result Unit String
            :features :io :js-ffi :state
        'write-saved-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn write-saved-store (store)
            let
                empty-cursor $ EdnValue :list $ []
                states $ match (:snippet-state store)
                  (:none)
                    EdnValue :map $ {} $
                      EdnValue :tag |cursor
                      , empty-cursor
                  (:some state)
                    EdnValue :map $ {}
                        EdnValue :tag |cursor
                        , empty-cursor
                      (EdnValue :tag |data)
                        EdnValue :map $ {}
                            EdnValue :tag |content
                            EdnValue :string $ :content state
                          (EdnValue :tag |snippet)
                            EdnValue :tag $ to-string $ :snippet state
              edn:format $ EdnValue :map $ {}
                  EdnValue :tag |states
                  , states
          :examples $ []
          :schema $ quote $ Fn schema/Store (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render-with! clear-cache!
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
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op (:select-snippet app.schema/SnippetState) (:hydrate-storage app.schema/Store)
          :examples $ []
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ResolvedOp Op reel.typed/Control
          :examples $ []
          :schema $ quote UnionDef
        'SavedStateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion SavedStateValue (List Tag) app.schema/SnippetState
          :examples $ []
          :schema $ quote UnionDef
        'SnippetState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SnippetState (:content String) (:snippet Tag)
          :examples $ []
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :snippet-state $ Option app.schema/SnippetState
          :examples $ []
          :schema $ quote StructDef
        'empty-records $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def empty-records ([])
          :examples $ []
          :schema $ quote $ List (reel.typed/Record Op)
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store (Store :snippet-state None)
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:select-snippet state)
                struct-with store $ :snippet-state $ Some state
              (:hydrate-storage data) data
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
