
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |lilac-parser
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'lilac-parser.test/main!) (:mode :native) (:reload-fn 'lilac-parser.test/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ []
      :type-slots $ {}
    :demo $ {} (:description |) (:init-fn 'lilac-parser.main/main!) (:mode :js) (:reload-fn 'lilac-parser.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |alerts.calcit/ |respo-feather.calcit/
      :type-slots $ {} $ :dispatch-op 'lilac-parser.schema/Op
    :test $ {} (:description |) (:init-fn 'lilac-parser.test/main!) (:mode :native) (:reload-fn 'lilac-parser.test/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ []
      :type-slots $ {}
  :files $ {}
    'lilac-parser.comp.container $ %{} 'FileEntry
      :defs $ {}
        'ContainerState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ContainerState (:code String)
            :result $ Option Any
            :gui? Bool
          :examples $ []
          :schema $ quote StructDef
        'NodeState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct NodeState (:folded? Bool)
          :examples $ []
          :schema $ quote StructDef
        'child-view $ %{} 'CodeEntry
          :doc "|The nested view of a :result or :peek-result node, or an empty span when there is none."
          :code $ quote $ defn child-view (states node field)
            let
                child-option $ lilac-parser.util/get-field node field
              match child-option
                (:some child-val)
                  if (map? child-val)
                    div
                      {} $ :style $ {} (:padding-left 16) (:margin-top 8)
                      comp-node
                        >> (lilac-parser.updater/checked-state-tree states) field
                        read-node child-val
                    span $ {}
                (:none)
                  span $ {}
          :examples $ []
          :schema $ quote $ Fn T lilac-parser.core/ParseResult Tag (-> respo.schema/Element) (:generics T) (:features :js-ffi) (:open :decode)
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control on-op)
            let
                store $ :store reel
                states $ :states store
                cursor $ []
                state $ read-container-state $ lilac-parser.util/get-field states :data
                load-plugin $ use-prompt (>> states :load)
                  {} (:text "|Load EDN") (:multiline? true) (:placeholder "|lilac-parser parsing rule...")
                    :input-style $ {} (:font-family ui/font-code) (:height 400) (:white-space :pre) (:font-size 12) (:line-height |18px)
                    :initial $ format-cirru-edn $ :result state
                    :validator $ fn (text)
                      fn-type $ Fn String $ -> String
                      match (edn:parse text)
                        (:ok _) |
                        (:err _) "|Invalid Cirru EDN"
              div
                {} $ :class-name $ str-spaced css/global css/fullscreen css/column
                div
                  {} (:class-name css/row-middle)
                    :style $ {} $ :padding 8
                  button $ {} (:class-name css/button) (:inner-text |Parse)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn lilac-parser.schema/Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      let
                          result $ parse-lilac
                            split (:code state) |
                            s-expr-parser+
                        d! $ lilac-parser.schema/Op :states cursor $ respo.schema/state-value
                          struct-with state $ :result $ Some result
                  space-x 16
                  span $ {} (:inner-text |GUI) (:class-name css-gui-toggler)
                    :style $ {} $ :color
                      if (:gui? state) (hsl 200 80 40) (hsl 200 80 80)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn lilac-parser.schema/Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ lilac-parser.schema/Op :states cursor $ respo.schema/state-value
                        struct-with state $ :gui? $ not (:gui? state)
                  space-x 16
                  a $ {} (:inner-text "|Load EDN") (:class-name css/link)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      .show load-plugin d! $ fn (text)
                        fn-type $ Fn String $ -> Unit
                        match (edn:parse text)
                          (:ok snapshot)
                            on-op $ lilac-parser.schema/Op :states cursor $ respo.schema/state-value
                              struct-with state $ :result $ Some (lilac-parser.util/to-any snapshot)
                          (:err _) &unit
                        , &unit
                      , &unit
                  space-x 16
                  a $ {} (:inner-text |Replacer) (:class-name css/link)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn lilac-parser.schema/Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      let
                          result $ replace-lilac
                            split (:code state) |
                            s-expr-parser+
                            fn (r)
                              fn-type $ Fn Any (-> String) (:features :io)
                              println |replacing r
                              str |<<< (to-lispy-string r) |>>>
                          find-result $ find-lilac
                            split (:code state) |
                            s-expr-parser+
                        println $ .unwrap $ lilac-parser.util/get-field result :result
                        d! $ lilac-parser.schema/Op :states cursor $ respo.schema/state-value
                          struct-with state $ :result $ Some
                            lilac-parser.util/to-any $ .unwrap $ lilac-parser.util/get-field result :attempts
                        println "|Find results:" $ to-lispy-string $ .unwrap (get find-result :result)
                div
                  {} $ :class-name $ str-spaced css/expand css/row
                  textarea $ {} (:class-name |codearea) (:placeholder |Content)
                    :value $ :code state
                    :class-name $ str-spaced css/textarea css/font-code
                    :style $ {} $ :width 300
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn lilac-parser.schema/Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ lilac-parser.schema/Op :states cursor $ respo.schema/state-value
                        struct-with state $ :code $ input-text e
                  if (:gui? state)
                    div
                      {} (:class-name css/expand)
                        :style $ {} $ :padding-bottom 400
                      match (:result state)
                        (:none)
                          span $ {}
                        (:some r)
                          if
                            = :list $ result-kind r
                            list-> ({})
                              -> (require-list r)
                                map-indexed $ fn (idx value)
                                  [] idx $ comp-node
                                    >> states $ str :tree-viewer idx
                                    read-node value
                            div ({})
                              comp-node (>> states :tree-viewer) (read-node r)
                    textarea $ {}
                      :class-name $ str-spaced css/expand css/textarea css/font-code
                      :style $ {} (:font-size 12) (:white-space :pre) (:font-family ui/font-code)
                      :disabled true
                      :spellcheck false
                      :value $ format-cirru-edn $ :result state
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control
                  , None
                .render load-plugin
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State lilac-parser.schema/Op lilac-parser.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            Fn lilac-parser.schema/Op $ -> Unit
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-node $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-node (states node)
            let
                states $ lilac-parser.updater/checked-state-tree states
                cursor-option $ lilac-parser.util/get-field states :cursor
                state $ read-node-state $ lilac-parser.util/get-field states :data
                children $ let
                    previous-children $ match (lilac-parser.util/get-field node :previous-results)
                      (:some results)
                        if (lilac-parser.util/legacy-truthy? results) (require-list results) ([])
                      (:none) ([])
                  match (lilac-parser.util/get-field node :results)
                    (:some results)
                      if (lilac-parser.util/legacy-truthy? results) (require-list results) previous-children
                    (:none) previous-children
                has-children? $ or
                  match (lilac-parser.util/get-field node :result)
                    (:some present-child) (map? present-child)
                    (:none) false
                  match (lilac-parser.util/get-field node :peek-result)
                    (:some present-child) (map? present-child)
                    (:none) false
                  not $ empty? children
              div
                {} $ :class-name css-node
                div
                  {} $ :class-name css/row-middle
                  if has-children?
                    comp-icon
                      if (:folded? state) :play :chevron-down
                      {} (:font-size 14)
                        :color $ if (:folded? state) (hsl 200 80 40) (hsl 200 80 80)
                        :margin 8
                        :cursor :pointer
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn lilac-parser.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ lilac-parser.schema/Op :states
                          decode-map-as (.unwrap cursor-option) (List respo.schema/CoordKey)
                          respo.schema/state-value $ struct-with state $ :folded?
                            not $ :folded? state
                    comp-icon :minus
                      {} (:font-size 14)
                        :color $ hsl 200 80 90
                        :margin 8
                        :cursor :pointer
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn lilac-parser.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        , &unit
                  if (lilac-parser.util/ok? node)
                    span $ {}
                      :class-name $ str-spaced css-label css/font-fancy
                      :inner-text |Ok
                      :style $ {} $ :background-color (hsl 200 80 70)
                    span $ {}
                      :class-name $ str-spaced css-label css/font-fancy
                      :inner-text |Fail
                      :style $ {} $ :background-color (hsl 20 80 50)
                  span $ {}
                    :class-name $ str-spaced css-label css/font-fancy
                    :inner-text $ lilac-parser.util/get-str node :parser-node |
                    :style $ {} $ :background-color (hsl 200 80 76)
                  if
                    or
                      match (lilac-parser.util/get-field node :parser-node)
                        (:some kind) (&= :label kind)
                        (:none) false
                      match (lilac-parser.util/get-field node :parser-node)
                        (:some kind) (&= :component kind)
                        (:none) false
                    Some $ span $ {} (:class-name css-label)
                      :inner-text $ lilac-parser.util/get-str node :label |
                      :style $ {} $ :background-color (hsl 200 90 60)
                    , None
                  if
                    not $ lilac-parser.util/ok? node
                    Some $ span $ {} (:class-name css-label)
                      :inner-text $ lilac-parser.util/get-str node :message |
                      :style $ {} $ :background-color (hsl 0 80 60)
                    , None
                  if
                    and (lilac-parser.util/ok? node)
                      match (lilac-parser.util/get-field node :parser-node)
                        (:some kind) (&= :is kind)
                        (:none) false
                    Some $ span $ {} (:class-name css-label)
                      :inner-text $ lilac-parser.util/get-str node :value |
                      :style $ {} $ :background-color (hsl 200 80 70)
                    , None
                  if (lilac-parser.util/ok? node)
                    Some $ span $ {} (:class-name css-label)
                      :inner-text $ display-lispy $ lilac-parser.util/get-field node :value
                      :style $ {}
                        :background-color $ hsl 200 80 80
                        :font-size 10
                    , None
                  span $ {} (:class-name css-label)
                    :inner-text $ join-string
                      take
                        require-list $ .unwrap $ lilac-parser.util/get-field node :rest
                        , 10
                      , |
                    :style $ {}
                      :background-color $ hsl 100 10 70
                      :font-size 10
                      :min-height 16
                if
                  and has-children? $ not $ :folded? state
                  Some $ div ({})
                    list->
                      {} $ :style $ {} (:padding-left 16) (:margin-top 8)
                      -> children $ map-indexed $ fn (idx child)
                        [] idx $ comp-node (>> states idx) (read-node child)
                    child-view states node :result
                    child-view states node :peek-result
                  , None
          :examples $ []
          :schema $ quote $ Fn T lilac-parser.core/ParseResult (-> respo.schema/Component) (:generics T) (:features :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |preserves-lazy-child-rendering)
              :code $ quote $ let
                  states $ assert-type
                    {} $ :cursor $ respo.schema/state-value ([])
                    , respo.schema/States
                  folded $ assert-type
                    {}
                      :cursor $ respo.schema/state-value $ []
                      :data $ respo.schema/state-value $ NodeState :folded? true
                    , respo.schema/States
                  node $ lilac-parser.util/to-any-map $ {} (:ok? false) (:parser-node :custom)
                    :rest $ []
                  render $ fn (s n)
                    fn-type $ Fn respo.schema/States lilac-parser.core/ParseResult (-> String) (:features :js-ffi)
                    respo.render.html/make-string $ comp-node s n
                  empty-html $ render states node
                  good $ assoc node :result $ lilac-parser.util/to-any
                    lilac-parser.util/to-any-map $ {} (:ok? true) (:parser-node :is) (:value |child)
                      :rest $ []
                assert= empty-html $ render states $ assoc node :result (lilac-parser.util/to-any None)
                assert= empty-html $ render states $ assoc node :peek-result (lilac-parser.util/to-any None)
                assert |unfolded-child-is-rendered $ includes? (render states good) |child
                assert |folded-child-is-not-rendered $ not $ includes? (render folded good) |child
                assert |false-results-fall-back $ includes?
                  render states $ assoc
                    assoc node :results $ lilac-parser.util/to-any false
                    , :previous-results $ lilac-parser.util/to-any ([])
                  , |Fail
                , &unit
              :tags $ #{} :js-host :parser-gui :unit
            %{} 'TestEntry (:name |preserves-host-text-boundaries)
              :code $ quote $ let
                  states $ assert-type
                    {} $ :cursor $ respo.schema/state-value ([])
                    , respo.schema/States
                  render $ fn (n)
                    fn-type $ Fn lilac-parser.core/ParseResult (-> String) (:features :js-ffi)
                    respo.render.html/make-string $ comp-node states n
                  value-node $ lilac-parser.util/to-any-map $ {} (:ok? true) (:parser-node :is)
                    :rest $ []
                  label-node $ lilac-parser.util/to-any-map $ {} (:ok? false) (:parser-node :component)
                    :rest $ []
                  unknown-node $ lilac-parser.util/to-any-map $ {} (:ok? false)
                    :rest $ []
                assert |false-value-is-visible $ includes?
                  render $ assoc value-node :value $ lilac-parser.util/to-any false
                  , |>false</span>
                assert |zero-value-is-visible $ includes?
                  render $ assoc value-node :value $ lilac-parser.util/to-any 0
                  , |>0</span>
                assert |label-is-visible $ includes?
                  render $ assoc label-node :label $ lilac-parser.util/to-any |label-marker
                  , |label-marker
                assert |zero-label-is-visible $ includes?
                  render $ assoc label-node :label $ lilac-parser.util/to-any 0
                  , |>0</span>
                assert |message-is-visible $ includes?
                  render $ assoc unknown-node :message $ lilac-parser.util/to-any |error-marker
                  , |error-marker
                , &unit
              :tags $ #{} :js-host :parser-gui :unit
        'css-gui-toggler $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-gui-toggler
            {} $ |& $ {} (:font-family ui/font-fancy) (:font-weight 300) (:font-size 20) (:cursor :pointer) (:line-height |24px)
          :examples $ []
          :schema $ quote String
        'css-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-label
            {} $ |& $ {} (:font-family ui/font-code)
              :color $ hsl 0 0 100
              :display :inline-block
              :line-height |22px
              :padding "|0 4px"
              :border-radius |4px
              :margin-right 8
              :white-space :pre
              :min-height 14
              :font-size 13
          :examples $ []
          :schema $ quote String
        'css-node $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-node
            {} $ |& $ .merge ui/expand
              {} (:padding |4px)
                :border-left $ str "|1px solid " $ hsl 0 0 90
                :border-top $ str "|1px solid " $ hsl 0 0 90
          :examples $ []
          :schema $ quote String
        'display-lispy $ %{} 'CodeEntry
          :doc "|A node's :value as Lisp-style text; a node without one shows nil, like an explicit nil value."
          :code $ quote $ defn display-lispy (value-option)
            match value-option
              (:some value) (to-lispy-string value)
              (:none) |nil
          :examples $ []
          :schema $ quote $ Fn (Option T) (-> String) (:generics T)
          :tests $ [] $ %{} 'TestEntry (:name |optional-value-display)
            :code $ quote $ do
              assert= |nil $ display-lispy $ get
                {} $ :x 0
                , :absent
              assert= |0 $ display-lispy $ get
                {} $ :x 0
                , :x
        'input-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn input-text (event)
            match
              match (try-struct->map event)
                (:some m) (get m :value)
                (:none)
                  get (lilac-parser.util/require-map event) :value
              (:some value)
                match (try-decode-map-as value 'String)
                  (:ok text) text
                  (:err message) (raise message)
              (:none)
                raise "|decode-map-as failed at $: expected string, got nil"
          :examples $ []
          :schema $ quote $ Fn T (-> String) (:generics T) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |rejects-missing-and-invalid-event-values)
              :code $ quote $ do
                assert= | $ input-text $ {} (:value |)
                assert= |text $ input-text $ {} (:value |text)
                , &unit
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:name |reads-respo-event-text)
              :code $ quote $ let
                  check $ fn ()
                    fn-type $ Fn (-> Unit) (:features :js-ffi)
                    let
                        native $ calcit.js/new js/Event |input
                        target-obj $ js-object (:value "|中文事件🐈") (:checked false)
                      js/Object.defineProperty native |target $ js-object $ :value target-obj
                      assert= "|中文事件🐈" $ input-text $ respo.util.format/event->edn (unsafe-coerce native respo.dom/DomEvent)
                      , &unit
                check
              :tags $ #{} :js-host :parser-gui :unit
        'read-container-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-container-state (value-option)
            match value-option
              (:none) (ContainerState :code "|(def a (add 1 2))" :result None :gui? false)
              (:some value)
                if (nil? value) (ContainerState :code "|(def a (add 1 2))" :result None :gui? false)
                  let
                      fields $ match (try-struct->map value)
                        (:some m) (Some m)
                        (:none)
                          if (map? value) (Some value) None
                    match fields
                      (:some m)
                        let
                            code-val $ match (get m :code)
                              (:some c)
                                if (string? c) c "|(def a (add 1 2))"
                              (:none) "|(def a (add 1 2))"
                            result-val $ match (get m :result)
                              (:some r)
                                if (nil? r) None $ if (enum? r)
                                  match r
                                    (:none) None
                                    (:some inner)
                                      Some $ lilac-parser.util/to-any inner
                                    _ $ Some $ lilac-parser.util/to-any r
                                  Some $ lilac-parser.util/to-any r
                              (:none) None
                            gui-val $ match (get m :gui?)
                              (:some g)
                                if (bool? g) g false
                              (:none) false
                          ContainerState :code code-val :result result-val :gui? gui-val
                      (:none) (raise "|Expected ContainerState")
          :examples $ []
          :schema $ quote $ Fn (Option T) (-> ContainerState) (:generics T) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-option-state-initialization)
            :code $ quote $ let
                initial $ ContainerState :code "|(def a (add 1 2))" :result None :gui? false
                saved $ ContainerState :code |custom :result
                  Some $ lilac-parser.util/to-any false
                  , :gui? true
              assert= initial $ read-container-state None
              assert= saved $ read-container-state $ Some saved
              assert= saved $ read-container-state $ Some
                {} (:code |custom) (:result false) (:gui? true)
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'read-node $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-node (value) (lilac-parser.util/require-map value)
          :examples $ []
          :schema $ quote $ Fn T (-> lilac-parser.core/ParseResult) (:generics T)
        'read-node-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-node-state (value-option)
            match value-option
              (:none) (NodeState :folded? false)
              (:some value)
                if (nil? value) (NodeState :folded? false)
                  let
                      fields $ match (try-struct->map value)
                        (:some m) (Some m)
                        (:none)
                          if (map? value) (Some value) None
                    match fields
                      (:some m)
                        match (try-decode-map-as m 'lilac-parser.comp.container/NodeState)
                          (:ok state) state
                          (:err message) (raise message)
                      (:none) (raise "|Expected NodeState")
          :examples $ []
          :schema $ quote $ Fn (Option T) (-> NodeState) (:generics T) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-option-state-initialization)
            :code $ quote $ let
                initial $ NodeState :folded? false
                saved $ NodeState :folded? true
              assert= initial $ read-node-state None
              assert= saved $ read-node-state $ Some saved
              assert= saved $ read-node-state $ Some
                {} $ :folded? true
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'result-kind $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn result-kind (value)
            cond
                list? value
                , :list
              (nil? value) :nil
              (enum? value)
                match
                  lilac-parser.util/as-option $ lilac-parser.util/to-any value
                  (:none) :nil
                  (:some inner)
                    if (list? inner) :list :node
              true :node
          :examples $ []
          :schema $ quote $ Fn Input (-> Tag) (:generics Input) (:open :reflect)
          :tests $ [] $ %{} 'TestEntry (:name |classification)
            :code $ quote $ do
              assert= :nil $ result-kind None
              assert= :list $ result-kind $ []
              assert= :node $ result-kind false
              assert= :node $ result-kind $ {}
              , &unit
            :tags $ #{} :parser-gui
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.comp.container
          :require (respo-ui.core :as ui)
            respo-ui.core :refer $ hsl
            respo.core :refer $ defcomp >> list-> div button textarea span a
            respo.comp.space :refer $ space-x
            reel.comp.reel :refer $ comp-typed-reel
            lilac-parser.config :refer $ dev?
            lilac-parser.core :refer $ parse-lilac replace-lilac find-lilac
            lilac-parser.util :refer $ require-list
            feather.core :refer $ comp-icon
            lilac-parser.demo.s-expr :refer $ s-expr-parser+
            respo-alerts.core :refer $ use-prompt
            respo-ui.css :as css
            respo.css :refer $ defstyle
    'lilac-parser.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Site (:storage-key String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site (Site :storage-key |lilac-parser)
          :examples $ []
          :schema $ quote Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.config
    'lilac-parser.core $ %{} 'FileEntry
      :defs $ {}
        '*custom-methods $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *custom-methods ({})
          :examples $ []
          :schema $ quote $ Ref
            Map Tag $ Fn (List Any) Rule $ -> Any
        'CharSet $ %{} 'CodeEntry
          :doc "|Candidates of `one-of+` / `other-than+`: a String (each character is a candidate) or a Set of String tokens."
          :code $ quote $ defunion CharSet String (Set String)
          :examples $ []
          :schema $ quote UnionDef
        'ParseResult $ %{} 'CodeEntry
          :doc "|Schema alias for what a built-in rule returns: a Tag-keyed map with :ok?, :parser-node, :rest (remaining tokens) and, depending on the kind, :value, :message, :label, :result, :results, :peek-result or :previous-results. Fields may be present with nil; see docs/types.md."
          :code $ quote $ deftype ParseResult (Map Tag Any)
          :examples $ []
        'ReplaceResultValue $ %{} 'CodeEntry
          :doc "|Value of :result (replacement text) or :attempts (parser results) in the legacy replacement Map."
          :code $ quote $ defunion ReplaceResultValue String (List lilac-parser.core/ParseResult)
          :examples $ []
          :schema $ quote UnionDef
        'Rule $ %{} 'CodeEntry
          :doc "|Schema alias for a parser rule: a Tag-keyed map whose :parser-node names the rule kind (:is, :one-of, :other-than, :optional, :many, :some, :or, :combine, :interleave, :label, :unicode-range, :component, or a tag registered with register-custom-rule!). Other fields depend on the kind; see docs/types.md."
          :code $ quote $ deftype Rule (Map Tag Any)
          :examples $ []
        'char-set-includes? $ %{} 'CodeEntry
          :doc "|Whether token `x` is one of the candidates in a CharSet."
          :code $ quote $ defn char-set-includes? (items x)
            match items
              (String text)
                includes? text $ decode-map-as x 'String
              (Set xs)
                match (try-decode-map-as x 'String)
                  (:ok token) (includes? xs token)
                  (:err _) false
          :examples $ []
          :schema $ quote $ Fn CharSet T (-> Bool) (:generics T)
          :tests $ []
            %{} 'TestEntry (:name |string-and-set)
              :code $ quote $ do
                assert= true $ char-set-includes? |abc |b
                assert= false $ char-set-includes? |abc |d
                assert= true $ char-set-includes? (#{} |ab |c) |ab
                assert= false $ char-set-includes? (#{} |ab |c) |a
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:name |non-string-set-token)
              :code $ quote $ assert= false
                char-set-includes? (#{} |abc) 42
        'char-set-text $ %{} 'CodeEntry
          :doc "|Candidates of a CharSet as one String, for error messages."
          :code $ quote $ defn char-set-text (items)
            match items
              (String text) text
              (Set xs)
                join-string (.to-list xs) |
          :examples $ []
          :schema $ quote $ Fn CharSet (-> String)
        'combine+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn combine+ (xs transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :combine
                :items $ lilac-parser.util/to-any xs
                :transform transform
          :examples $ []
          :schema $ quote $ Fn (List Item) (Option Arg) (-> Rule) (:generics Item Arg) (:open :decode)
        'core-methods $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def core-methods
            {} (:is parse-is) (:or parse-or) (:many parse-many) (:some parse-some) (:optional parse-optional) (:component parse-component) (:combine parse-combine) (:one-of parse-one-of) (:interleave parse-interleave) (:other-than parse-other-than) (:label parse-label) (:unicode-range parse-unicode-range)
          :examples $ []
          :schema $ quote $ Map Tag
            Fn (List Any) Rule (-> ParseResult) (:features :io :state)
        'default-transform $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn default-transform (arg)
            if (nil? arg) (lilac-parser.util/to-any identity) (lilac-parser.util/to-any arg)
          :examples $ []
          :schema $ quote $ Fn T (-> Any) (:generics T) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-nil-default)
            :code $ quote $ do
              assert= (lilac-parser.util/to-any false) (default-transform false)
              assert= (lilac-parser.util/to-any |value)
                lilac-parser.util/call-fn-1 (default-transform identity) |value
              , &unit
        'defparser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro defparser (comp-name args value-fn body)
            quasiquote $ defn (~ comp-name) (~ args)
              assert "|a function for parser" $ fn? $ ~ value-fn
              lilac-parser.util/to-any-map $ {} (:parser-node :component)
                :name $ to-tag $ str
                  quote $ ~ comp-name
                :blackbox? false
                :value-fn $ ~ value-fn
                :args $ [] $ ~@ args
                :fn $ fn (~ args) (~ body)
          :examples $ []
          :schema $ quote $ Macro Syntax SyntaxList Syntax Syntax
            -> $ Definition Dynamic
        'defparser- $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro defparser- (comp-name args value-fn body)
            quasiquote $ defn (~ comp-name) (~ args)
              assert "|a function for parser" $ fn? $ ~ value-fn
              lilac-parser.util/to-any-map $ {} (:parser-node :component)
                :name $ to-tag $ str
                  quote $ ~ comp-name
                :blackbox? true
                :value-fn $ ~ value-fn
                :args $ [] $ ~@ args
                :fn $ fn (~ args) (~ body)
          :examples $ []
          :schema $ quote $ Macro Syntax SyntaxList Syntax Syntax
            -> $ Definition Dynamic
        'dev-check $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro dev-check (& xs) |TODO
          :examples $ []
          :schema $ quote $ Macro (& Syntax)
            -> $ Definition Dynamic
        'find-lilac $ %{} 'CodeEntry
          :doc "|Scans content for every non-overlapping match of rule. Returns {:result (List {:content String, :value v}), :attempts (List ParseResult)}."
          :code $ quote $ defn find-lilac (content rule)
            find-lilac-iter ([]) ([]) (lilac-parser.util/input-list content) rule
          :examples $ []
          :schema $ quote $ Fn Input Rule
            -> $ Map Tag $ List (Map Tag Any)
            :generics Input
            :features :io :state
        'find-lilac-iter $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-lilac-iter (acc attempts content rule)
            if (empty? content)
              {} (:result acc) (:attempts attempts)
              let
                  attempt $ lilac-parser.util/require-map $ parse-lilac content rule
                if (lilac-parser.util/ok? attempt)
                  recur
                    &list:append acc $ lilac-parser.util/to-any-map $ {}
                      :content $ join-string
                        &list:slice content 0 $ - (.len content)
                          .len $ lilac-parser.util/require-list $ .unwrap (lilac-parser.util/get-field attempt :rest)
                        , |
                      :value $ lilac-parser.util/require-key attempt :value
                    &list:append attempts attempt
                    require-progress content $ lilac-parser.util/require-list $ .unwrap (lilac-parser.util/get-field attempt :rest)
                    , rule
                  recur acc (&list:append attempts attempt) (&list:rest content) rule
          :examples $ []
          :schema $ quote $ Fn
            List $ Map Tag Any
            List ParseResult
            List Any
            , Rule
              -> $ Map Tag $ List (Map Tag Any)
              :features :io :state
        'interleave+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn interleave+ (x y transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :interleave
                :x $ lilac-parser.util/to-any x
                :y $ lilac-parser.util/to-any y
                :transform transform
          :examples $ []
          :schema $ quote $ Fn Rule Rule (Option Arg) (-> Rule) (:generics Arg) (:open :decode)
        'is+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn is+ (x transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :is
                :item $ lilac-parser.util/to-any x
                :transform transform
          :examples $ []
          :schema $ quote $ Fn String (Option Arg) (-> Rule) (:generics Arg) (:open :decode)
        'label+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn label+ (label item)
            {}
              :parser-node $ lilac-parser.util/to-any :label
              :label $ lilac-parser.util/to-any label
              :item $ lilac-parser.util/to-any item
          :examples $ []
          :schema $ quote $ Fn Label Rule (-> Rule) (:generics Label)
        'many+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn many+ (item transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :many
                :item $ lilac-parser.util/to-any item
                :transform transform
          :examples $ []
          :schema $ quote $ Fn Rule (Option Arg) (-> Rule) (:generics Arg) (:open :decode)
        'one-of+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn one-of+ (xs transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :one-of
                :items $ lilac-parser.util/to-any xs
                :transform transform
          :examples $ []
          :schema $ quote $ Fn CharSet (Option Arg) (-> Rule) (:generics Arg) (:open :decode)
        'optional+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn optional+ (x transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :optional
                :item $ lilac-parser.util/to-any x
                :transform transform
          :examples $ []
          :schema $ quote $ Fn Rule (Option Arg) (-> Rule) (:generics Arg) (:open :decode)
        'or+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn or+ (xs transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :or
                :items $ lilac-parser.util/to-any xs
                :transform transform
          :examples $ []
          :schema $ quote $ Fn (List Item) (Option Arg) (-> Rule) (:generics Item Arg) (:features :io) (:open :decode)
        'other-than+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn other-than+ (items transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :other-than
                :items $ lilac-parser.util/to-any items
                :transform transform
          :examples $ []
          :schema $ quote $ Fn CharSet (Option Arg) (-> Rule) (:generics Arg) (:open :decode)
        'parse-combine $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-combine (xs0 rule)
            let
                items $ lilac-parser.util/require-list $ .unwrap (lilac-parser.util/get-field rule :items)
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  acc $ assert-type ([]) (List ParseResult)
                  xs xs0
                  ys items
                cond
                    empty? ys
                    lilac-parser.util/to-any-map $ {} (:ok? true)
                      :value $ let
                          v $ map acc $ fn (x)
                            fn-type $ Fn ParseResult $ -> Any
                            lilac-parser.util/require-key x :value
                        match transform
                          (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                          (:none) (lilac-parser.util/to-any v)
                      :rest xs
                      :parser-node :combine
                      :results acc
                  true $ let
                      result $ lilac-parser.util/require-map $ parse-lilac xs
                        .unwrap $ first ys
                    if (lilac-parser.util/ok? result)
                      recur (&list:append acc result)
                        lilac-parser.util/require-list $ .unwrap $ lilac-parser.util/get-field result :rest
                        &list:rest ys
                      lilac-parser.util/to-any-map $ {} (:ok? false) (:parser-node :combine) (:message "|failed to combine") (:result result) (:previous-results acc) (:rest xs)
          :examples $ []
          :schema $ quote $ Fn (List Any) Rule (-> ParseResult) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-empty-and-invalid-rule-lists)
            :code $ quote $ let
                combined $ lilac-parser.util/require-map $ parse-lilac |x
                  combine+ $ []
                alternated $ lilac-parser.util/require-map $ parse-lilac |x
                  or+ $ []
              assert= true $ lilac-parser.util/ok? combined
              assert= ([] |x)
                lilac-parser.util/require-list $ .unwrap $ get combined :rest
              assert= false $ lilac-parser.util/ok? alternated
              assert= ([] |x)
                lilac-parser.util/require-list $ .unwrap $ get alternated :rest
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'parse-component $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-component (xs rule)
            let
                item $ match (lilac-parser.util/get-field rule :fn)
                  (:some maker)
                    if (lilac-parser.util/is-fn? maker)
                      match (lilac-parser.util/get-field rule :args)
                        (:some raw-args)
                          if (list? raw-args)
                            let
                                args $ lilac-parser.util/require-list raw-args
                                n $ count args
                              cond
                                  = n 0
                                  lilac-parser.util/call-fn-0 maker
                                (= n 1)
                                  lilac-parser.util/call-fn-1 maker $ &list:nth args 0
                                (= n 2)
                                  lilac-parser.util/call-fn-2 maker (&list:nth args 0) (&list:nth args 1)
                                (= n 3)
                                  lilac-parser.util/call-fn-3 maker (&list:nth args 0) (&list:nth args 1) (&list:nth args 2)
                                (= n 4)
                                  lilac-parser.util/call-fn-4 maker (&list:nth args 0) (&list:nth args 1) (&list:nth args 2) (&list:nth args 3)
                                true $ raise "|component rule supports at most 4 arguments"
                            raise "|decode-map-as failed at $: expected list"
                        (:none)
                          raise "|decode-map-as failed at $: expected list, got nil"
                      raise "|component rule expects a parser function"
                  (:none) (raise "|component rule expects a parser function")
                result $ lilac-parser.util/require-map $ parse-lilac xs item
                value-fn $ .unwrap $ lilac-parser.util/get-field rule :value-fn
                blackbox? $ match (lilac-parser.util/get-field rule :blackbox?)
                  (:some flag)
                    if (lilac-parser.util/legacy-truthy? flag) true false
                  (:none) false
                rule-name $ lilac-parser.util/require-key rule :name
                node $ if (lilac-parser.util/ok? result)
                  lilac-parser.util/to-any-map $ {} (:ok? true)
                    :value $ let
                        v $ lilac-parser.util/require-key result :value
                      if (lilac-parser.util/is-fn? value-fn) (lilac-parser.util/call-fn-1 value-fn v)
                        raise "|component rule expects :value-fn to be a function"
                    :rest $ lilac-parser.util/require-key result :rest
                    :parser-node :component
                    :label rule-name
                  lilac-parser.util/to-any-map $ {} (:ok? false) (:message "|failed branch") (:parser-node :component) (:label rule-name) (:rest xs)
              if blackbox?
                assoc node :result $ lilac-parser.util/to-any None
                assoc node :result $ lilac-parser.util/to-any result
          :examples $ []
          :schema $ quote $ Fn (List Token) Rule (-> ParseResult) (:generics Token) (:features :io :state) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |preserves-maker-validation-order)
              :code $ quote $ let
                  calls $ ref 0
                  maker $ fn ()
                    fn-type $ Fn (-> Rule) (:features :state)
                    swap! calls inc
                    is+ |x
                  base $ lilac-parser.util/to-any-map $ {} (:parser-node :component) (:name :probe) (:fn maker) (:value-fn identity)
                    :args $ []
                  res $ lilac-parser.util/require-map $ parse-lilac |x base
                assert= |x $ lilac-parser.util/get-str res :value |
                assert= 1 $ deref calls
                , &unit
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:name |preserves-blackbox-truthiness)
              :code $ quote $ let
                  maker $ fn ()
                    fn-type $ Fn $ -> Rule
                    is+ |x
                  rule $ lilac-parser.util/to-any-map $ {} (:parser-node :component) (:name :probe) (:fn maker) (:value-fn identity)
                    :args $ []
                  result $ lilac-parser.util/require-map $ parse-lilac |x rule
                  child $ lilac-parser.util/get-field result :result
                  none-val $ lilac-parser.util/to-any None
                assert= child $ get
                  lilac-parser.util/require-map $ parse-lilac |x $ assoc rule :blackbox? (lilac-parser.util/to-any false)
                  , :result
                assert= (Some none-val)
                  get
                    lilac-parser.util/require-map $ parse-lilac |x $ assoc rule :blackbox? (lilac-parser.util/to-any true)
                    , :result
                , &unit
              :tags $ #{} :parser-dispatch :unit
        'parse-interleave $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-interleave (xs0 rule)
            let
                x0 $ .unwrap $ lilac-parser.util/get-field rule :x
                y0 $ .unwrap $ lilac-parser.util/get-field rule :y
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  acc $ assert-type ([]) (List ParseResult)
                  xs xs0
                  x x0
                  y y0
                  stalled? false
                let
                    result $ lilac-parser.util/require-map $ parse-lilac xs x
                  if (lilac-parser.util/ok? result)
                    let
                        next-xs $ lilac-parser.util/require-list $ .unwrap (lilac-parser.util/get-field result :rest)
                      let
                          next-stalled? $ = (.len next-xs) (.len xs)
                        if
                          or
                            > (.len next-xs) (.len xs)
                            and stalled? next-stalled?
                          raise "|Interleaved parser succeeded without consuming input"
                          recur (&list:append acc result) next-xs y x next-stalled?
                    if (empty? acc)
                      lilac-parser.util/to-any-map $ {} (:ok? false) (:message "|no match") (:parser-node :interleave) (:peek-result result) (:rest xs)
                      lilac-parser.util/to-any-map $ {} (:ok? true)
                        :value $ let
                            v $ map acc $ fn (x)
                              fn-type $ Fn ParseResult $ -> Any
                              lilac-parser.util/require-key x :value
                          match transform
                            (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                            (:none) (lilac-parser.util/to-any v)
                        :rest xs
                        :parser-node :interleave
                        :results acc
                        :peek-result result
          :examples $ []
          :schema $ quote $ Fn (List Any) Rule (-> ParseResult) (:features :io :state)
        'parse-is $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-is (xs rule)
            if (empty? xs)
              {}
                :ok? $ lilac-parser.util/to-any false
                :message $ lilac-parser.util/to-any $ str "|expects "
                  to-lispy-string $ .unwrap $ lilac-parser.util/get-field rule :item
                  , "| but got EOF"
                :parser-node $ lilac-parser.util/to-any :is
                :rest $ lilac-parser.util/to-any xs
              let
                  item $ match
                    try-decode-map-as
                      .unwrap $ lilac-parser.util/get-field rule :item
                      , 'String
                    (:ok text) text
                    (:err _) (raise "|is rule expects a string")
                  transform $ lilac-parser.util/get-field rule :transform
                match
                  seq-strip-beginning xs $ split item |
                  (:some rest-xs)
                    {}
                      :ok? $ lilac-parser.util/to-any true
                      :value $ match transform
                        (:some present-transform) (lilac-parser.util/apply-transform present-transform item)
                        (:none) (lilac-parser.util/to-any item)
                      :rest $ lilac-parser.util/to-any rest-xs
                      :parser-node $ lilac-parser.util/to-any :is
                  (:none)
                    {}
                      :ok? $ lilac-parser.util/to-any false
                      :message $ lilac-parser.util/to-any $ str "|expects " (to-lispy-string item) "| but got "
                        to-lispy-string $ join-string
                          &list:slice xs 0 $ &min (.len item) (.len xs)
                          , |
                      :parser-node $ lilac-parser.util/to-any :is
                      :rest $ lilac-parser.util/to-any xs
          :examples $ []
          :schema $ quote $ Fn (List Any) Rule (-> ParseResult) (:open :decode)
        'parse-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-label (xs rule)
            let
                result $ lilac-parser.util/require-map $ parse-lilac xs
                  .unwrap $ lilac-parser.util/get-field rule :item
              if (lilac-parser.util/ok? result)
                lilac-parser.util/to-any-map $ {} (:ok? true) (:parser-node :label)
                  :label $ lilac-parser.util/require-key rule :label
                  :value $ lilac-parser.util/require-key result :value
                  :rest $ lilac-parser.util/require-key result :rest
                  :result result
                lilac-parser.util/to-any-map $ {} (:ok? false) (:message None) (:parser-node :label)
                  :label $ lilac-parser.util/require-key rule :label
                  :result result
                  :rest $ lilac-parser.util/require-key result :rest
          :examples $ []
          :schema $ quote $ Fn (List Token) Rule (-> ParseResult) (:generics Token) (:features :io :state)
        'parse-lilac $ %{} 'CodeEntry
          :doc "|Runs rule on x (a String, split into characters, or a List of tokens). Returns the rule's result map, nil for an unknown node, or whatever a registered custom method returns; raises when rule is not a map."
          :code $ quote $ defn parse-lilac (x rule)
            assert "|expects content in list or string" $ or (list? x) (string? x)
            if (map? rule)
              let
                  tag-rule $ if (lilac-parser.util/all-tag-keys? rule)
                    Some $ lilac-parser.util/require-map rule
                    , None
                match tag-rule
                  (:some checked-rule)
                    let
                        node-option $ get checked-rule :parser-node
                        xs $ lilac-parser.util/input-list x
                      match node-option
                        (:some node)
                          match (lilac-parser.util/as-tag node)
                            (:some tag-node)
                              match (get core-methods tag-node)
                                (:some method)
                                  lilac-parser.util/to-any $ method xs checked-rule
                                (:none)
                                  match
                                    get (deref *custom-methods) tag-node
                                    (:some user-method)
                                      lilac-parser.util/to-any $ user-method xs checked-rule
                                    (:none)
                                      lilac-parser.util/to-any $ unknown-node rule
                            (:none)
                              lilac-parser.util/to-any $ unknown-node rule
                        (:none)
                          lilac-parser.util/to-any $ unknown-node rule
                  (:none)
                    lilac-parser.util/to-any $ unknown-node rule
              raise "|parser expects a rule map"
          :examples $ []
          :schema $ quote $ Fn Input RuleInput (-> Any) (:generics Input RuleInput) (:features :io :state) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |preserves-missing-and-invalid-node)
              :code $ quote $ do
                assert= (lilac-parser.util/to-any None)
                  parse-lilac |x $ {}
                assert= (lilac-parser.util/to-any None)
                  parse-lilac |x $ {} $ :parser-node false
                assert= (lilac-parser.util/to-any None)
                  parse-lilac |x $ {} $ :parser-node 0
                assert= (lilac-parser.util/to-any None)
                  parse-lilac |x $ {} $ :parser-node |
                assert= (lilac-parser.util/to-any None)
                  parse-lilac |x $ {} $ :parser-node :unregistered-option-test
                , &unit
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:expect-trap "|parser expects a rule map") (:name |preserves-input-and-rule-errors)
              :code $ quote $ parse-lilac |x 0
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:name |preserves-core-and-custom-dispatch)
              :code $ quote $ let
                  original $ deref *custom-methods
                  custom-rule $ lilac-parser.util/to-any-map $ {} (:parser-node :option-test-custom) (:extra 7)
                  custom $ fn (xs rule)
                    fn-type $ Fn (List Any) Rule $ -> Any
                    assert= (lilac-parser.util/input-list |x) xs
                    assert= custom-rule rule
                    lilac-parser.util/to-any |custom-result
                  shadow $ fn (xs rule)
                    fn-type $ Fn (List Any) Rule $ -> Any
                    raise "|custom shadow must not replace core"
                reset! *custom-methods $ -> original (.assoc :option-test-custom custom) (.assoc :is shadow)
                assert= (lilac-parser.util/to-any |custom-result) (parse-lilac |x custom-rule)
                assert= true $ lilac-parser.util/ok? $ lilac-parser.util/require-map
                  parse-lilac |x $ is+ |x
                reset! *custom-methods original
                , &unit
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:name |preserves-omitted-transform)
              :code $ quote $ do
                assert=
                  parse-lilac |x $ is+ |x
                  parse-lilac |x $ {} (:parser-node :is) (:item |x)
                assert=
                  parse-lilac |x $ optional+ $ is+ |x
                  parse-lilac |x $ {} (:parser-node :optional)
                    :item $ is+ |x
                assert=
                  parse-lilac |x $ unicode-range+ 120 120
                  parse-lilac |x $ {} (:parser-node :unicode-range) (:min-code 120) (:max-code 120)
                , &unit
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:expect-trap "|missing key :value") (:name |requires-custom-value)
              :code $ quote $ let
                  original $ deref *custom-methods
                  rule $ {} $ :parser-node :option-test-missing-value
                  custom $ fn (xs rule)
                    fn-type $ Fn (List Any) Rule $ -> Any
                    lilac-parser.util/to-any $ lilac-parser.util/to-any-map $ {} (:ok? true)
                      :rest $ []
                reset! *custom-methods $ .assoc original :option-test-missing-value custom
                parse-lilac |x $ optional+ $ lilac-parser.util/require-map rule
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:name |preserves-transform-family)
              :code $ quote $ let
                  rules $ [] (is+ |x) (one-of+ |x) (other-than+ |y) (unicode-range+ 120 120)
                    optional+ $ is+ |x
                    many+ $ is+ |x
                    some+ $ is+ |x
                    combine+ $ [] $ is+ |x
                    or+ $ [] $ is+ |x
                    interleave+ (is+ |x) (is+ |y)
                loop
                    remaining rules
                  match (destruct-list remaining)
                    (:none) &unit
                    (:some rule tail)
                      let
                          expected $ parse-lilac |x rule
                        assert= expected $ parse-lilac |x $ .dissoc rule :transform
                        recur tail
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:name |preserves-transform-effects)
              :code $ quote $ let
                  calls $ ref 0
                  transform $ fn (value)
                    fn-type $ Fn Any (-> Bool) (:features :state)
                    swap! calls inc
                    , false
                assert=
                  Some $ lilac-parser.util/to-any false
                  get
                    lilac-parser.util/require-map $ parse-lilac |x $ is+ |x (Some transform)
                    , :value
                assert= 1 $ deref calls
                assert= false $ lilac-parser.util/ok? $ lilac-parser.util/require-map
                  parse-lilac |y $ is+ |x $ Some transform
                assert= 1 $ deref calls
                , &unit
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:name |preserves-custom-payload-family)
              :code $ quote $ let
                  original $ deref *custom-methods
                  rule $ lilac-parser.util/to-any-map $ {} (:parser-node :option-test-payload)
                  variants $ [] (lilac-parser.util/to-any false) (lilac-parser.util/to-any 0) (lilac-parser.util/to-any |)
                loop
                    remaining variants
                  match (destruct-list remaining)
                    (:none) &unit
                    (:some v tail)
                      do
                        reset! *custom-methods $ .assoc original :option-test-payload $ fn (xs r)
                          fn-type $ Fn (List Any) Rule $ -> Any
                          lilac-parser.util/to-any $ lilac-parser.util/to-any-map $ {} (:ok? true) (:value v)
                            :rest $ []
                        assert= (Some v)
                          get
                            lilac-parser.util/require-map $ parse-lilac |x rule
                            , :value
                        recur tail
                reset! *custom-methods original
                , &unit
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:expect-trap "|missing key :rest") (:name |wrappers-require-value-and-rest)
              :code $ quote $ let
                  original $ deref *custom-methods
                  rule $ lilac-parser.util/to-any-map $ {} (:parser-node :option-test-missing-rest)
                reset! *custom-methods $ .assoc original :option-test-missing-rest $ fn (xs r)
                  fn-type $ Fn (List Any) Rule $ -> Any
                  lilac-parser.util/to-any $ lilac-parser.util/to-any-map $ {} (:ok? true) (:value |x)
                parse-lilac |x $ optional+ rule
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:expect-trap "|expects a function, got false") (:name |preserves-false-constructor-transform)
              :code $ quote $ let
                  rules $ []
                    is+ |x $ Some false
                    one-of+ |x $ Some false
                    other-than+ |y $ Some false
                    unicode-range+ 120 120 $ Some false
                    optional+ (is+ |x) (Some false)
                    many+ (is+ |x) (Some false)
                    some+ (is+ |x) (Some false)
                    combine+
                      [] $ is+ |x
                      Some false
                    or+
                      [] $ is+ |x
                      Some false
                    interleave+ (is+ |x) (is+ |y) (Some false)
                each rules $ fn (rule)
                  assert=
                    Some $ lilac-parser.util/to-any false
                    get rule :transform
                parse-lilac |x $ is+ |x $ Some false
              :tags $ #{} :parser-dispatch :unit
            %{} 'TestEntry (:expect-trap "|without consuming input") (:name |zero-width-repetition)
              :code $ quote $ let
                  empty-rule $ optional+ $ is+ |b
                assert= true $ lilac-parser.util/ok? $ lilac-parser.util/require-map
                  parse-lilac |aaa $ interleave+ empty-rule $ is+ |a
                parse-lilac |a $ many+ empty-rule
              :tags $ #{} :parser-dispatch
        'parse-many $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-many (xs0 rule)
            let
                item $ .unwrap $ lilac-parser.util/get-field rule :item
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  acc $ assert-type ([]) (List ParseResult)
                  xs xs0
                let
                    result $ parse-lilac xs item
                  if (map? result)
                    let
                        result-map $ lilac-parser.util/require-map result
                      if (lilac-parser.util/ok? result-map)
                        recur (&list:append acc result-map)
                          require-progress xs $ lilac-parser.util/require-list $ .unwrap (lilac-parser.util/get-field result-map :rest)
                        if (empty? acc)
                          lilac-parser.util/to-any-map $ {} (:ok? false) (:message "|no match") (:parser-node :many) (:peek-result result-map) (:rest xs)
                          lilac-parser.util/to-any-map $ {} (:ok? true)
                            :value $ let
                                v $ map acc $ fn (x)
                                  fn-type $ Fn ParseResult $ -> Any
                                  lilac-parser.util/require-key x :value
                              match transform
                                (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                                (:none) (lilac-parser.util/to-any v)
                            :rest xs
                            :parser-node :many
                            :results acc
                            :peek-result result-map
                    raise "|parser result expects a map"
          :examples $ []
          :schema $ quote $ Fn (List Any) Rule (-> ParseResult) (:features :io :state) (:open :decode)
        'parse-one-of $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-one-of (xs rule)
            match (destruct-list xs)
              (:none)
                {}
                  :ok? $ lilac-parser.util/to-any false
                  :message $ lilac-parser.util/to-any "|unexpected EOF"
                  :parser-node $ lilac-parser.util/to-any :one-of
                  :rest $ lilac-parser.util/to-any xs
              (:some x0 xss)
                let
                    items $ read-char-set rule
                    transform $ lilac-parser.util/get-field rule :transform
                  if (char-set-includes? items x0)
                    {}
                      :ok? $ lilac-parser.util/to-any true
                      :value $ match transform
                        (:some present-transform) (lilac-parser.util/apply-transform present-transform x0)
                        (:none) x0
                      :rest $ lilac-parser.util/to-any xss
                      :parser-node $ lilac-parser.util/to-any :one-of
                    {}
                      :ok? $ lilac-parser.util/to-any false
                      :message $ lilac-parser.util/to-any $ str (to-lispy-string x0) "| is not in "
                        to-lispy-string $ char-set-text items
                      :parser-node $ lilac-parser.util/to-any :one-of
                      :rest $ lilac-parser.util/to-any xs
          :examples $ []
          :schema $ quote $ Fn (List Any) Rule (-> ParseResult) (:open :decode)
        'parse-optional $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-optional (xs rule)
            let
                item $ .unwrap $ lilac-parser.util/get-field rule :item
                transform $ lilac-parser.util/get-field rule :transform
                result $ lilac-parser.util/require-map $ parse-lilac xs item
              if (lilac-parser.util/ok? result)
                lilac-parser.util/to-any-map $ {} (:ok? true)
                  :value $ Some $ let
                      v $ lilac-parser.util/require-key result :value
                    match transform
                      (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                      (:none) v
                  :rest $ lilac-parser.util/require-key result :rest
                  :parser-node :optional
                  :result result
                lilac-parser.util/to-any-map $ {} (:ok? true) (:value None) (:result result) (:parser-node :optional) (:rest xs)
          :examples $ []
          :schema $ quote $ Fn (List Token) Rule (-> ParseResult) (:generics Token) (:features :io :state) (:open :decode)
        'parse-or $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-or (xs rule)
            let
                items $ lilac-parser.util/require-list $ .unwrap (lilac-parser.util/get-field rule :items)
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  rules items
                  failures $ assert-type ([]) (List ParseResult)
                if (empty? rules)
                  lilac-parser.util/to-any-map $ {} (:ok? false)
                    :message $ str "|all " (.len items) "| rules missed"
                    :parser-node :or
                    :results failures
                    :rest xs
                  let
                      result $ parse-lilac xs $ .unwrap (first rules)
                    if (map? result)
                      let
                          result-map $ lilac-parser.util/require-map result
                        if (lilac-parser.util/ok? result-map)
                          lilac-parser.util/to-any-map $ {} (:ok? true)
                            :value $ let
                                v $ lilac-parser.util/require-key result-map :value
                              match transform
                                (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                                (:none) v
                            :rest $ lilac-parser.util/require-list $ .unwrap (lilac-parser.util/get-field result-map :rest)
                            :parser-node :or
                            :results failures
                            :result result-map
                          recur (&list:rest rules) (&list:append failures result-map)
                      raise "|parser result expects a map"
          :examples $ []
          :schema $ quote $ Fn (List Token) Rule (-> ParseResult) (:generics Token) (:features :io :state) (:open :decode)
        'parse-other-than $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-other-than (xs rule)
            match (destruct-list xs)
              (:none)
                {}
                  :ok? $ lilac-parser.util/to-any false
                  :message $ lilac-parser.util/to-any "|Unexpected EOF"
                  :parser-node $ lilac-parser.util/to-any :other-than
                  :rest $ lilac-parser.util/to-any xs
              (:some x0 xss)
                let
                    items $ read-char-set rule
                    transform $ lilac-parser.util/get-field rule :transform
                  if (char-set-includes? items x0)
                    {}
                      :ok? $ lilac-parser.util/to-any false
                      :message $ lilac-parser.util/to-any $ str (to-lispy-string x0) "| among "
                        to-lispy-string $ char-set-text items
                        , "| is invalid"
                      :parser-node $ lilac-parser.util/to-any :other-than
                      :rest $ lilac-parser.util/to-any xs
                    {}
                      :ok? $ lilac-parser.util/to-any true
                      :value $ match transform
                        (:some present-transform) (lilac-parser.util/apply-transform present-transform x0)
                        (:none) x0
                      :rest $ lilac-parser.util/to-any xss
                      :parser-node $ lilac-parser.util/to-any :other-than
          :examples $ []
          :schema $ quote $ Fn (List Any) Rule (-> ParseResult) (:open :decode)
        'parse-some $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-some (xs0 rule)
            let
                item $ .unwrap $ lilac-parser.util/get-field rule :item
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  acc $ assert-type ([]) (List ParseResult)
                  xs xs0
                let
                    result $ parse-lilac xs item
                    result-map $ if (map? result) (lilac-parser.util/require-map result)
                      assert-type ({}) ParseResult
                  if (lilac-parser.util/ok? result-map)
                    recur (&list:append acc result-map)
                      require-progress xs $ lilac-parser.util/require-list $ .unwrap (get result-map :rest)
                    lilac-parser.util/to-any-map $ {} (:ok? true)
                      :value $ let
                          v $ map acc $ fn (x)
                            fn-type $ Fn ParseResult $ -> Any
                            lilac-parser.util/require-key x :value
                        match transform
                          (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                          (:none) (lilac-parser.util/to-any v)
                      :rest xs
                      :parser-node :some
                      :results acc
                      :peek-result result
          :examples $ []
          :schema $ quote $ Fn (List Any) Rule (-> ParseResult) (:features :io :state) (:open :decode)
        'parse-unicode-range $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-unicode-range (xs rule)
            match (destruct-list xs)
              (:none)
                {}
                  :ok? $ lilac-parser.util/to-any false
                  :message $ lilac-parser.util/to-any "|unexpected EOF"
                  :parser-node $ lilac-parser.util/to-any :unicode-range
                  :rest $ lilac-parser.util/to-any xs
              (:some x0 xss)
                let
                    min-code $ match
                      try-decode-map-as
                        .unwrap $ lilac-parser.util/get-field rule :min-code
                        , 'Number
                      (:ok code) code
                      (:err _) (raise "|unicode-range expects numeric :min-code")
                    max-code $ match
                      try-decode-map-as
                        .unwrap $ lilac-parser.util/get-field rule :max-code
                        , 'Number
                      (:ok code) code
                      (:err _) (raise "|unicode-range expects numeric :max-code")
                    transform $ lilac-parser.util/get-field rule :transform
                    head-code $ match (try-decode-map-as x0 'String)
                      (:ok char) (get-char-code char)
                      (:err _) (raise "|unicode-range expects a character string")
                  if
                    and (>= head-code min-code) (<= head-code max-code)
                    {}
                      :ok? $ lilac-parser.util/to-any true
                      :value $ match transform
                        (:some present-transform) (lilac-parser.util/apply-transform present-transform x0)
                        (:none) x0
                      :rest $ lilac-parser.util/to-any xss
                      :parser-node $ lilac-parser.util/to-any :unicode-range
                    {}
                      :ok? $ lilac-parser.util/to-any false
                      :message $ lilac-parser.util/to-any $ str (to-lispy-string x0) "| of code " head-code "| is not in between [" min-code "|, " max-code |]
                      :parser-node $ lilac-parser.util/to-any :unicode-range
                      :rest $ lilac-parser.util/to-any xs
          :examples $ []
          :schema $ quote $ Fn (List Any) Rule (-> ParseResult) (:open :decode)
        'read-char-set $ %{} 'CodeEntry
          :doc "|Reads the :items of a one-of / other-than rule back as a CharSet."
          :code $ quote $ defn read-char-set (rule)
            decode-map-as
              .unwrap $ lilac-parser.util/get-field rule :items
              quote lilac-parser.core/CharSet
          :examples $ []
          :schema $ quote $ Fn Rule (-> CharSet)
        'register-custom-rule! $ %{} 'CodeEntry
          :doc "|Registers parser function f for rule kind kind. f receives the token list and the rule map; parse-lilac dispatches to it when :parser-node is kind and no built-in method matches."
          :code $ quote $ defn register-custom-rule! (kind f)
            assert (tag? kind) "|expects kind in tag"
            assert (fn? f) "|expects parser rule in function"
            println "|registering parser rule" kind
            swap! *custom-methods &map:assoc kind f
            , &unit
          :examples $ []
          :schema $ quote $ Fn Tag
            Fn (List Any) Rule $ -> Any
            -> Unit
            :features :io :state
            :open :reflect
        'replace-iter $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn replace-iter (acc attempts content rule replacer) (; echo "|replace iter...")
            match (destruct-list content)
              (:none)
                {} (:result acc) (:attempts attempts)
              (:some c0 cs)
                let
                    attempt $ lilac-parser.util/require-map $ parse-lilac content rule
                  if (lilac-parser.util/ok? attempt)
                    let
                        next-content $ require-progress content $ lilac-parser.util/require-list
                          .unwrap $ lilac-parser.util/get-field attempt :rest
                      recur
                        str acc $ replacer $ lilac-parser.util/require-key attempt :value
                        append attempts attempt
                        , next-content rule replacer
                    recur (str acc c0) (append attempts attempt) cs rule replacer
          :examples $ []
          :schema $ quote $ Fn String (List ParseResult) (List Any) Rule
            Fn Any (-> String) (:features :io :state)
            -> $ Map Tag ReplaceResultValue
            :features :io :state
        'replace-lilac $ %{} 'CodeEntry
          :doc "|Replaces every match of rule in content with (replacer value). Returns {:result String, :attempts (List ParseResult)}."
          :code $ quote $ defn replace-lilac (content rule replacer)
            replace-iter | ([]) (lilac-parser.util/input-list content) rule replacer
          :examples $ []
          :schema $ quote $ Fn Input Rule
            Fn Any (-> String) (:features :io :state)
            -> $ Map Tag ReplaceResultValue
            :generics Input
            :features :io :state
        'require-progress $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn require-progress (before after)
            if
              < (.len after) (.len before)
              , after $ raise "|Repeated parser succeeded without consuming input"
          :examples $ []
          :schema $ quote $ Fn (List T) (List T)
            -> $ List T
            :generics T
        'some+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn some+ (x transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :some
                :item $ lilac-parser.util/to-any x
                :transform transform
          :examples $ []
          :schema $ quote $ Fn Rule (Option Arg) (-> Rule) (:generics Arg) (:open :decode)
        'unicode-range+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn unicode-range+ (min-code max-code transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {}
                :parser-node $ lilac-parser.util/to-any :unicode-range
                :min-code $ lilac-parser.util/to-any min-code
                :max-code $ lilac-parser.util/to-any max-code
                :transform transform
          :examples $ []
          :schema $ quote $ Fn Number Number (Option Arg) (-> Rule) (:generics Arg) (:open :decode)
        'unknown-node $ %{} 'CodeEntry
          :doc "|Logs a rule whose :parser-node is missing, not a Tag, or not registered, and returns nil. parse-lilac keeps returning nil for such rules."
          :code $ quote $ defn unknown-node (rule) (echo "|Unknown node" rule) None
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Option ParseResult
            :generics T
            :features :io
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.core
          :require $ lilac-parser.util :refer $ seq-strip-beginning
    'lilac-parser.demo.json $ %{} 'FileEntry
      :defs $ {}
        'array-parser+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defparser array-parser+ ()
            fn (x)
              fn-type $ Fn Any $ -> Any
              let
                  values $ require-list $ &list:nth (require-list x) 1
                if (empty? values)
                  lilac-parser.util/to-any $ []
                  .unwrap $ first values
            combine+ $ [] (is+ |[)
              some+ $ interleave+ (value-parser+) comma-parser $ Some
                fn (xs)
                  fn-type $ Fn Any $ -> (List Any)
                  take-nth (require-list xs) 2
              is+ |]
          :examples $ []
          :schema $ quote $ Fn (-> lilac-parser.core/Rule) (:features :io)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-empty-array-result)
            :code $ quote $ let
                result $ lilac-parser.util/require-map $ lilac-parser.core/parse-lilac |[] (array-parser+)
              assert= true $ lilac-parser.util/ok? result
              assert= ([])
                lilac-parser.util/require-list $ .unwrap $ lilac-parser.util/get-field result :rest
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'boolean-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def boolean-parser
            label+ |boolean $ or+
              [] (is+ |true) (is+ |false)
              Some $ fn (x)
                fn-type $ Fn Any $ -> Bool
                if (&= x |true) true false
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'comma-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def comma-parser
            label+ |comma $ combine+
              [] space-parser (is+ |,) space-parser
              Some $ fn (x)
                fn-type $ Fn Any $ -> Unit
                , &unit
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'demo-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def demo-parser
            many+ $ other-than+ |abc
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'digits-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def digits-parser
            many+ (one-of+ |0123456789)
              Some $ fn (xs)
                fn-type $ Fn Any $ -> String
                join-string (require-list xs) |
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'nil-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def nil-parser
            label+ |nil $ or+
              [] (is+ |null) (is+ |undefined)
              Some $ fn (x)
                fn-type $ Fn Any $ -> (Option Any)
                , None
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'number-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def number-parser
            label+ |number $ combine+
              []
                optional+ $ is+ |-
                , digits-parser $ optional+ $ combine+
                  [] (is+ |.) digits-parser
                  Some $ fn (xs)
                    fn-type $ Fn Any $ -> String
                    join-string (lilac-parser.util/require-list xs) |
              Some $ fn (xs)
                fn-type $ Fn Any $ -> Number
                match
                  parse-float $ let[] (sign digits fraction) (lilac-parser.util/require-list xs)
                    let
                        sign-text $ match (lilac-parser.util/as-option sign)
                          (:some text) (str text)
                          (:none) |
                        fraction-text $ match (lilac-parser.util/as-option fraction)
                          (:some text) (str text)
                          (:none) |
                      str sign-text digits fraction-text
                  (:ok number) number
                  (:err source)
                    raise $ str "|Invalid parsed number: " source
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'object-parser+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defparser object-parser+ () identity
            combine+
              [] (is+ |{)
                optional+ $ interleave+
                  combine+
                    [] string-parser space-parser (is+ |:) space-parser $ value-parser+
                    Some $ fn (xs)
                      fn-type $ Fn Any $ -> (List Any)
                      let
                          xs $ require-list xs
                        [] (&list:nth xs 0) (&list:nth xs 4)
                  , comma-parser $ Some
                    fn (xs)
                      fn-type $ Fn Any $ -> (List Any)
                      take-nth (require-list xs) 2
                is+ |}
              Some $ fn (xs)
                fn-type $ Fn Any $ -> (Map Any Any)
                let
                    xs $ require-list xs
                    entries $ &list:nth xs 1
                    pairs $ match (lilac-parser.util/as-option entries)
                      (:some present-entries) (require-list present-entries)
                      (:none) ([])
                  foldl pairs ({})
                    fn (acc pair)
                      fn-type $ Fn (Map Any Any) Any $ -> (Map Any Any)
                      let
                          kv $ require-list pair
                        assoc acc (&list:nth kv 0) (&list:nth kv 1)
          :examples $ []
          :schema $ quote $ Fn (-> lilac-parser.core/Rule) (:features :io)
        'space-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def space-parser
            label+ |space $ some+ (is+ "| ")
              Some $ fn (x)
                fn-type $ Fn Any $ -> Unit
                , &unit
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'string-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def string-parser
            label+ |string $ combine+
              [] (is+ "|\"")
                some+ $ or+ $ [] (other-than+ "|\"\\") (is+ "|\\\"") (is+ |\\) (is+ |\n)
                is+ "|\""
              Some $ fn (xs)
                fn-type $ Fn Any $ -> String
                join-string
                  require-list $ &list:nth (require-list xs) 1
                  , |
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'take-nth $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn take-nth (xs n)
            take-nth-iter ([]) 0 xs n
          :examples $ []
          :schema $ quote $ Fn (List T) Number
            -> $ List T
            :generics T
        'take-nth-iter $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn take-nth-iter (acc i xs step)
            match (destruct-list xs)
              (:none) acc
              (:some x0 xss)
                cond
                    = i 0
                    recur (append acc x0) (inc i) xss step
                  (= i (dec step))
                    recur acc 0 xss step
                  true $ recur acc (inc i) xss step
          :examples $ []
          :schema $ quote $ Fn (List T) Number (List T) Number
            -> $ List T
            :generics T
        'value-parser+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defparser value-parser+ () identity
            or+ $ [] number-parser string-parser nil-parser boolean-parser (array-parser+) (object-parser+)
          :examples $ []
          :schema $ quote $ Fn (-> lilac-parser.core/Rule) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.demo.json
          :require
            lilac-parser.core :refer $ interleave+ is+ other-than+ many+ combine+ optional+ one-of+ some+ or+ defparser label+
            clojure.string :as string
            lilac-parser.util :refer $ require-list
    'lilac-parser.demo.s-expr $ %{} 'FileEntry
      :defs $ {}
        'number-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def number-parser
            many+ $ one-of+ |1234567890
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        's-expr-parser+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defparser s-expr-parser+ () identity
            combine+ $ [] (is+ "|(")
              some+ $ or+ $ [] number-parser word-parser space-parser (s-expr-parser+)
              is+ "|)"
          :examples $ []
          :schema $ quote $ Fn (-> lilac-parser.core/Rule) (:features :io)
        'space-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def space-parser (is+ "| ")
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'word-parser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def word-parser
            many+ $ one-of+ |qwertyuiopasdfghjklzxcvbnm
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.demo.s-expr
          :require $ lilac-parser.core :refer $ parse-lilac defparser is+ combine+ some+ many+ optional+ or+ one-of+
    'lilac-parser.main $ %{} 'FileEntry
      :defs $ {}
        '*persist-timer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *persist-timer None
          :examples $ []
          :schema $ quote $ Ref (Option Number)
        '*persistence-enabled? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *persistence-enabled? false
          :examples $ []
          :schema $ quote $ Ref Bool
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (lilac-parser.schema/Op action) (next-reel action)
            render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'dispatch-event! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-event! (event)
            match (schema/decode-op event)
              (:ok op) (dispatch! op)
              (:err message) (eprintln "|Invalid operation:" message)
            , &unit
          :examples $ []
          :schema $ quote $ Fn *dispatch-op (-> Unit) (:features :io :state)
        'enable-persistence! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn enable-persistence! () (reset! *persistence-enabled? true)
            js-ffi.browser/add-event-listener! |beforeunload $ fn (event)
              fn-type $ Fn js-ffi.browser/EventHost (-> Unit) (:features :js-ffi)
              persist-storage!
            restart-persistence!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            let
                restore-error $ match
                  js-ffi.browser/storage-get $ :storage-key config/site
                  (:none) None
                  (:some raw)
                    match (schema/decode-storage raw)
                      (:ok restored)
                        do
                          reset! *reel $ next-reel $ schema/Op :hydrate-storage restored
                          , None
                      (:err reason) (Some reason)
              render-app!
              listen-devtools! |k on-control!
              match restore-error
                (:none) (enable-persistence!)
                (:some reason)
                  do
                    js-ffi.shared/console-error! $ str "|Failed to restore saved storage; keeping original storage intact: " reason
                    (js-cast hud! (Fn String String (-> Unit)))
                      , |error $ str "|Storage restore failed: " reason
            println "|App started."
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            respo.ffi.browser/narrow-element $ .unwrap $ js-ffi.browser/query-selector |.app
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'next-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn next-reel (op)
            typed/record-op updater @*reel op (generate-id!) (js-ffi.shared/now-ms)
          :examples $ []
          :schema $ quote $ Fn schema/Op
            -> $ typed/State schema/Op schema/Store
            :features :js-ffi :state
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            js-ffi.browser/storage-set! (:storage-key config/site)
              schema/encode-storage $ :store @*reel
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ reloaded-reel
                render-app!
                when @*persistence-enabled? $ restart-persistence!
                (js-cast hud! (Fn String String (-> Unit)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit)))
                , |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reloaded-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reloaded-reel () (typed/refresh updater @*reel schema/store)
          :examples $ []
          :schema $ quote $ Fn
            -> $ typed/State schema/Op schema/Store
            :features :js-ffi :state
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            with-memo-frame $ fn () $ render! (mount-target)
              comp-container @*reel on-control! $ fn (op)
                fn-type $ Fn schema/Op $ -> Unit
                dispatch! op
              , dispatch-event!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'restart-persistence! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn restart-persistence! ()
            match @*persist-timer
              (:some id) (js-ffi.browser/clear-interval! id)
              (:none) &unit
            reset! *persist-timer $ Some $ js-ffi.browser/set-interval! persist-storage! 60000
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.main
          :require
            respo.core :refer $ render! clear-cache!
            lilac-parser.comp.container :refer $ comp-container
            lilac-parser.updater :refer $ updater
            lilac-parser.schema :as schema
            reel.util :refer $ listen-devtools!
            reel.typed :as typed
            lilac-parser.config :as config
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            respo.memo :refer $ with-memo-frame
    'lilac-parser.preset $ %{} 'FileEntry
      :defs $ {}
        'lilac-alphabet $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def lilac-alphabet
            label+ |alphabet $ one-of+ |ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'lilac-chinese-char $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def lilac-chinese-char
            label+ "|Chinese char" $ unicode-range+ 0x4e00 0x9fa5
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'lilac-comma-space $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def lilac-comma-space
            label+ "|comma with spaces" $ combine+
              [] (some+ lilac-space) (is+ |,) (some+ lilac-space)
              Some $ fn (x)
                fn-type $ Fn Any $ -> Unit
                , &unit
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'lilac-digit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def lilac-digit
            label+ |digit $ one-of+ |0123456789
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
        'lilac-space $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def lilac-space (is+ "| ")
          :examples $ []
          :schema $ quote lilac-parser.core/Rule
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.preset
          :require $ lilac-parser.core :refer $ parse-lilac defparser many+ is+ interleave+ some+ one-of+ combine+ optional+ other-than+ or+ unicode-range+ label+
    'lilac-parser.schema $ %{} 'FileEntry
      :defs $ {}
        'DispatchOp $ %{} 'CodeEntry
          :doc "|Respo event boundary accepts the anonymous states emitted by Alerts Prompt. The app normalizes those events before dispatch."
          :code $ quote $ defenum DispatchOp (:unhandled)
          :examples $ []
          :schema $ quote EnumDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.schema/StateValue
            :content String
            :hydrate-storage lilac-parser.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ResolvedOp lilac-parser.schema/Op reel.typed/Control
          :examples $ []
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store (:states respo.schema/States) (:content String)
          :examples $ []
          :schema $ quote StructDef
        'decode-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-op (raw)
            if (enum? raw)
              match raw
                (:states cursor value)
                  match
                    try-decode-map-as cursor $ List respo.schema/CoordKey
                    (:ok path)
                      Result :ok $ Op :states path $ respo.schema/state-value value
                    (:err message) (Result :err message)
                (:content content)
                  if (string? content)
                    Result :ok $ Op :content content
                    Result :err "|content operation expects a string"
                (:hydrate-storage value)
                  if (map? value)
                    let
                        content-res $ match (get value :content)
                          (:some c)
                            if (string? c) (Result :ok c) (Result :err "|content must be string")
                          (:none) (Result :ok |)
                        states-res $ match (get value :states)
                          (:some s)
                            if (map? s)
                              Result :ok $ foldl (to-pairs s)
                                assert-type ({}) respo.schema/States
                                fn (acc pair)
                                  assoc acc
                                    respo.schema/state-value $ &list:nth pair 0
                                    respo.schema/state-value $ &list:nth pair 1
                              Result :err "|states must be map"
                          (:none)
                            Result :ok $ assert-type ({}) respo.schema/States
                      match content-res
                        (:ok content)
                          match states-res
                            (:ok states)
                              Result :ok $ Op :hydrate-storage $ Store :states states :content content
                            (:err msg) (Result :err msg)
                        (:err msg) (Result :err msg)
                    Result :err "|hydrate-storage expects a map"
                _ $ Result :err "|unknown application operation"
              Result :err "|unknown application operation"
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result Op String
            :generics Input
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |rejects-non-enum)
            :code $ quote $ assert= (Result :err "|unknown application operation") (decode-op |content)
            :tags $ #{} :parser-dispatch
        'decode-storage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-storage (raw)
            match (edn:parse raw)
              (:err reason)
                Result :err $ str "|Failed to parse saved storage: " reason
              (:ok edn-val)
                match edn-val
                  (:map entries)
                    let
                        content-res $ match
                          get entries $ EdnValue :tag |content
                          (:none) (Result :ok |)
                          (:some v)
                            match v
                              (:string s) (Result :ok s)
                              _ $ Result :err "|Saved storage :content must be a String"
                        states-res $ match
                          get entries $ EdnValue :tag |states
                          (:none)
                            Result :ok $ assert-type ({}) respo.schema/States
                          (:some v)
                            match v
                              (:map state-entries)
                                let
                                    init $ assert-type ({}) respo.schema/States
                                  Result :ok $ foldl state-entries init $ fn (acc pair)
                                    assoc acc
                                      edn->state-value $ &list:nth pair 0
                                      edn->state-value $ &list:nth pair 1
                              _ $ Result :err "|Saved storage :states must be a Map"
                      match content-res
                        (:ok content)
                          match states-res
                            (:ok states)
                              Result :ok $ Store :states states :content content
                            (:err msg) (Result :err msg)
                        (:err msg) (Result :err msg)
                  _ $ Result :err "|Saved storage must be a Map"
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result Store String
          :tests $ [] $ %{} 'TestEntry (:name |accepts-empty-and-rejects-corrupt-storage)
            :code $ quote $ do
              match (decode-storage |{})
                (:ok restored)
                  do
                    assert= | $ :content restored
                    assert= true $ empty? $ :states restored
                (:err reason)
                  raise $ str "|expected empty map to decode, got: " reason
              assert= true $ match (decode-storage "|do 42")
                (:err _) true
                (:ok _) false
              assert= true $ match (decode-storage "|{} (:content 123)")
                (:err _) true
                (:ok _) false
              assert= true $ match (decode-storage "|{} (:states |bad)")
                (:err _) true
                (:ok _) false
              assert= true $ match (decode-storage "|%{} 'Store (:content |)")
                (:err _) true
                (:ok _) false
              assert= true $ match (decode-storage "|(")
                (:err _) true
                (:ok _) false
            :tags $ #{} :parser-dispatch
        'edn->state-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->state-value (v)
            match v
              (:nil) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:tag t) (to-tag t)
              (:symbol s) (to-symbol s)
              (:list xs) (map xs edn->state-value)
              (:set xs)
                let
                    init $ assert-type (#{}) (Set respo.schema/StateValue)
                  foldl (.to-list xs) init $ fn (acc item)
                    include acc $ edn->state-value item
              (:map m)
                let
                    init $ assert-type ({}) (Map respo.schema/StateValue respo.schema/StateValue)
                  foldl m init $ fn (acc pair)
                    assoc acc
                      edn->state-value $ &list:nth pair 0
                      edn->state-value $ &list:nth pair 1
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> respo.schema/StateValue)
        'encode-storage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-storage (store)
            let
                seed $ assert-type ({}) (Map EdnValue EdnValue)
                entries $ -> seed
                  assoc (EdnValue :tag |content)
                    EdnValue :string $ :content store
                  assoc (EdnValue :tag |states)
                    state-value->edn $ :states store
              edn:format $ EdnValue :map entries
          :examples $ []
          :schema $ quote $ Fn Store (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |roundtrip-persisted-store)
            :code $ quote $ let
                inner-result $ assert-type
                  {} (:ok? true) (:value |ok)
                  Map respo.schema/StateValue respo.schema/StateValue
                inner-data $ assert-type
                  {} (:code "|(persist migration)") (:gui? true)
                    :result $ Some inner-result
                  Map respo.schema/StateValue respo.schema/StateValue
                states $ assoc
                  assert-type ({}) respo.schema/States
                  , :data inner-data
                original $ Store :states states :content |demo
                encoded $ encode-storage original
              match (decode-storage encoded)
                (:ok restored)
                  do
                    assert= |demo $ :content restored
                    match
                      .unwrap $ get (:states restored) :data
                      (Map restored-data)
                        do
                          assert= "|(persist migration)" $ .unwrap $ get restored-data :code
                          assert= true $ .unwrap $ get restored-data :gui?
                          assert= inner-result $ .unwrap $ get restored-data :result
                      _ $ raise "|expected restored :data to be a Map"
                (:err reason)
                  raise $ str "|expected roundtrip restore to succeed, got: " reason
            :tags $ #{} :parser-dispatch
        'state-value->edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn state-value->edn (v)
            cond
                nil? v
                EdnValue :nil
              (bool? v) (EdnValue :bool v)
              (number? v) (EdnValue :number v)
              (string? v) (EdnValue :string v)
              (tag? v)
                EdnValue :tag $ to-string v
              (symbol? v)
                EdnValue :symbol $ to-string v
              (enum? v)
                match v
                  (:none) (EdnValue :nil)
                  (:some inner)
                    identity $ state-value->edn inner
                  _ $ EdnValue :nil
              true $ match (try-struct->map v)
                (:some m)
                  let
                      init $ assert-type ({}) (Map EdnValue EdnValue)
                    EdnValue :map $ foldl (to-pairs m) init $ fn (acc pair)
                      assoc acc
                        state-value->edn $ &list:nth pair 0
                        state-value->edn $ &list:nth pair 1
                (:none)
                  cond
                      map? v
                      let
                          init $ assert-type ({}) (Map EdnValue EdnValue)
                        EdnValue :map $ foldl (to-pairs v) init $ fn (acc pair)
                          assoc acc
                            state-value->edn $ &list:nth pair 0
                            state-value->edn $ &list:nth pair 1
                    (list? v)
                      EdnValue :list $ map v state-value->edn
                    (set? v)
                      let
                          init $ assert-type (#{}) (Set EdnValue)
                        EdnValue :set $ foldl (.to-list v) init $ fn (acc item)
                          include acc $ state-value->edn item
                    true $ EdnValue :nil
          :examples $ []
          :schema $ quote $ Fn Input (-> EdnValue) (:generics Input) (:open :decode)
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :states ({}) :content |
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.schema
    'lilac-parser.test $ %{} 'FileEntry
      :defs $ {}
        '*quit-on-failure? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *quit-on-failure? false
          :examples $ []
          :schema $ quote $ Ref Bool
        'deftest $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro deftest (name & body)
            quasiquote $ defn (~ name) ()
              fn-type $ Fn (-> Unit) (:features :js-ffi :io :state)
              do (~@ body) &unit
          :examples $ []
          :schema $ quote $ Macro SyntaxSymbol (& Syntax)
            -> $ Definition $ Fn (-> Unit) (:features :io :js-ffi :state)
        'exactly-ok? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn exactly-ok? (x)
            if (map? x)
              let
                  m $ lilac-parser.util/require-map x
                and (lilac-parser.util/ok? m)
                  empty? $ lilac-parser.util/require-list $ .unwrap (get m :rest)
              raise "|parser test expects a result map"
          :examples $ []
          :schema $ quote $ Fn Input (-> Bool) (:generics Input) (:open :decode)
        'is $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn is (x) (assert x "|assertion failed")
          :examples $ []
          :schema $ quote $ Fn Bool (-> Unit)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (reset! *quit-on-failure? true) (test-combine) (test-find) (test-interleave) (test-is) (test-many) (test-oneof) (test-optional) (test-or) (test-other-than) (test-preset) (test-replace) (test-some) (test-unicode-range)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'not-ok? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn not-ok? (x)
            if (map? x)
              not $ lilac-parser.util/ok? $ lilac-parser.util/require-map x
              raise "|parser test expects a result map"
          :examples $ []
          :schema $ quote $ Fn Input (-> Bool) (:generics Input) (:open :decode)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println |TODO)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'roughly-ok? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn roughly-ok? (x)
            if (map? x)
              let
                  m $ lilac-parser.util/require-map x
                and (lilac-parser.util/ok? m)
                  not $ empty? $ lilac-parser.util/require-list
                    .unwrap $ get m :rest
              raise "|parser test expects a result map"
          :examples $ []
          :schema $ quote $ Fn Input (-> Bool) (:generics Input) (:open :decode)
        'test-combine $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-combine
            testing "|is xy" $ is $ exactly-ok?
              parse-lilac |xy $ combine+ $ [] (is+ |x) (is+ |y)
            testing "|contains xy" $ is $ roughly-ok?
              parse-lilac |xyz $ combine+ $ [] (is+ |x) (is+ |y)
            testing "|wrong order Of xy" $ is $ not-ok?
              parse-lilac |xy $ combine+ $ [] (is+ |y) (is+ |x)
            testing "|JSON object optional entries" $ let
                empty-result $ lilac-parser.util/require-map $ parse-lilac |{} (object-parser+)
                nonempty-result $ lilac-parser.util/require-map $ parse-lilac "|{\"a\":1}" (object-parser+)
                nested-result $ lilac-parser.util/require-map $ parse-lilac "|{\"a\":{}}" (object-parser+)
              is $ exactly-ok? empty-result
              is $ =
                decode-map-as
                  .unwrap $ get empty-result :value
                  Map String Number
                {}
              is $ exactly-ok? nonempty-result
              is $ =
                decode-map-as
                  .unwrap $ get nonempty-result :value
                  Map String Number
                {} $ |a 1
              is $ exactly-ok? nested-result
              is $ =
                decode-map-as
                  .unwrap $ get nested-result :value
                  Map String $ Map String Number
                {} $ |a $ {}
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-find $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-find
            testing "|find matches"
              is $ &= 2 $ .len
                .unwrap $ get
                  find-lilac "|write cumulo and respo" $ or+ $ [] (is+ |cumulo) (is+ |respo)
                  , :result
              is $ &= 1 $ .len
                .unwrap $ get
                  find-lilac "|write cumulo and phlox" $ or+ $ [] (is+ |cumulo) (is+ |respo)
                  , :result
              is $ &= 0 $ .len
                .unwrap $ get
                  find-lilac "|write cumulo and phlox" $ or+ $ [] (is+ |cirru) (is+ |respo)
                  , :result
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-interleave $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-interleave
            testing "|repeat xy" $ is $ exactly-ok?
              parse-lilac |xy $ interleave+ (is+ |x) (is+ |y)
            testing "|repeat xy of 3" $ is $ exactly-ok?
              parse-lilac |xyx $ interleave+ (is+ |x) (is+ |y)
            testing "|repeat xy of 4" $ is $ exactly-ok?
              parse-lilac |xyxy $ interleave+ (is+ |x) (is+ |y)
            testing "|repeat xy wrong" $ is $ not-ok?
              parse-lilac |yxy $ interleave+ (is+ |x) (is+ |y)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-is $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-is
            testing "|is x" $ is $ exactly-ok?
              parse-lilac |x $ is+ |x
            testing "|is xyx" $ is $ exactly-ok?
              parse-lilac |xyz $ is+ |xyz
            testing "|has x" $ is $ roughly-ok?
              parse-lilac |xy $ is+ |x
            testing "|roughly ok is not same as exactly ok" $ is $ not
              exactly-ok? $ parse-lilac |xy $ is+ |x
            testing "|is not x" $ is $ not-ok?
              parse-lilac |y $ is+ |x
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-many $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-many
            testing "|an x" $ is $ exactly-ok?
              parse-lilac |x $ many+ $ is+ |x
            testing "|two xs" $ is $ exactly-ok?
              parse-lilac |xx $ many+ $ is+ |x
            testing "|many xs" $ is $ exactly-ok?
              parse-lilac |xxx $ many+ $ is+ |x
            testing "|contains many xs" $ is $ roughly-ok?
              parse-lilac |xxxy $ many+ $ is+ |x
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-oneof $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-oneof
            testing "|x/y/z is one of xyz"
              is $ exactly-ok? $ parse-lilac |x (one-of+ |xyz)
              is $ exactly-ok? $ parse-lilac |y (one-of+ |xyz)
              is $ exactly-ok? $ parse-lilac |z (one-of+ |xyz)
            testing "|w is not one of xyz" $ is $ not-ok?
              parse-lilac |w $ one-of+ |xyz
            testing "|xy has one of xyz" $ is $ roughly-ok?
              parse-lilac |xy $ one-of+ |xyz
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-optional $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-optional
            testing "|optional x" $ is $ exactly-ok?
              parse-lilac |x $ optional+ $ is+ |x
            testing "|optional nil x" $ is $ exactly-ok?
              parse-lilac | $ optional+ $ is+ |x
            testing "|x for optional y" $ is $ roughly-ok?
              parse-lilac |x $ optional+ $ is+ |y
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-or $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-or
            testing "|x or y" $ is $ exactly-ok?
              parse-lilac |x $ or+ $ [] (is+ |x) (is+ |y)
            testing "|x or y" $ is $ exactly-ok?
              parse-lilac |y $ or+ $ [] (is+ |x) (is+ |y)
            testing "|z is x or y" $ is $ not-ok?
              parse-lilac |z $ or+ $ [] (is+ |x) (is+ |y)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-other-than $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-other-than
            testing "|other than abc" $ is $ exactly-ok?
              parse-lilac |x $ other-than+ |abc
            testing "|contains text other than abc" $ is $ roughly-ok?
              parse-lilac |xy $ other-than+ |abc
            testing "|a is in abc" $ is $ not-ok?
              parse-lilac |a $ other-than+ |abc
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-preset $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-preset
            testing "|find alphabet"
              is $ exactly-ok? $ parse-lilac |a lilac-alphabet
              is $ exactly-ok? $ parse-lilac |A lilac-alphabet
              is $ not-ok? $ parse-lilac |. lilac-alphabet
            testing |digits
              is $ exactly-ok? $ parse-lilac |1 lilac-digit
              is $ not-ok? $ parse-lilac |a lilac-digit
            testing "|comma with spaces"
              is $ exactly-ok? $ parse-lilac |, lilac-comma-space
              is $ exactly-ok? $ parse-lilac "|, " lilac-comma-space
              is $ exactly-ok? $ parse-lilac "| ," lilac-comma-space
              is $ exactly-ok? $ parse-lilac "| , " lilac-comma-space
              is $ exactly-ok? $ parse-lilac "|  , " lilac-comma-space
              is $ not-ok? $ parse-lilac |. lilac-comma-space
            testing "|chinese character"
              is $ exactly-ok? $ parse-lilac "|汉" lilac-chinese-char
              is $ not-ok? $ parse-lilac |E lilac-chinese-char
              is $ not-ok? $ parse-lilac |, lilac-chinese-char
              is $ not-ok? $ parse-lilac "|，" lilac-chinese-char
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-replace $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-replace
            testing "|replaced content"
              let
                  report $ replace-lilac "|cumulo project"
                    or+ $ [] (is+ |cumulo) (is+ |respo)
                    fn (x) |my
                is $ match
                  .unwrap $ get report :result
                  (String text) (&= "|my project" text)
                  (List _) false
                is $ match
                  .unwrap $ get report :attempts
                  (String _) false
                  (List attempts)
                    and
                      = 9 $ .len attempts
                      lilac-parser.util/ok? $ .unwrap $ first attempts
              is $ match
                .unwrap $ get
                  replace-lilac "|respo project"
                    or+ $ [] (is+ |cumulo) (is+ |respo)
                    fn (x) |my
                  , :result
                (String text) (&= "|my project" text)
                (List _attempts) false
              is $ match
                .unwrap $ get
                  replace-lilac "|phlox project"
                    or+ $ [] (is+ |cumulo) (is+ |respo)
                    fn (x) |my
                  , :result
                (String text) (&= "|phlox project" text)
                (List _attempts) false
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-some $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-some
            testing "|no x" $ is $ exactly-ok?
              parse-lilac | $ some+ $ is+ |x
            testing "|an x" $ is $ exactly-ok?
              parse-lilac |x $ some+ $ is+ |x
            testing "|multiple x" $ is $ exactly-ok?
              parse-lilac |xx $ some+ $ is+ |x
            testing "|contains multiple x" $ is $ roughly-ok?
              parse-lilac |xxy $ some+ $ is+ |x
            testing "|no x in y" $ is $ roughly-ok?
              parse-lilac |y $ some+ $ is+ |x
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-unicode-range $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftest test-unicode-range
            testing "|parse by unicode"
              is $ exactly-ok? $ parse-lilac |a (unicode-range+ 97 122)
              is $ exactly-ok? $ parse-lilac |z (unicode-range+ 97 122)
              is $ not-ok? $ parse-lilac |A (unicode-range+ 97 122)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'testing $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro testing (title & checks)
            quasiquote $ do (~@ checks) &unit
          :examples $ []
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr Unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.test
          :require
            lilac-parser.core :refer $ parse-lilac defparser many+ is+ interleave+ some+ one-of+ combine+ optional+ other-than+ or+ unicode-range+ replace-lilac find-lilac
            lilac-parser.preset :refer $ lilac-digit lilac-alphabet lilac-comma-space lilac-chinese-char
            lilac-parser.demo.json :refer $ object-parser+
    'lilac-parser.updater $ %{} 'FileEntry
      :defs $ {}
        'checked-state-tree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn checked-state-tree (raw)
            if (map? raw)
              foldl (to-pairs raw)
                assert-type ({}) respo.schema/States
                fn (acc pair)
                  assoc acc
                    respo.schema/state-value $ &list:nth pair 0
                    respo.schema/state-value $ &list:nth pair 1
              raise "|expected map for state tree"
          :examples $ []
          :schema $ quote $ Fn Input (-> respo.schema/States) (:generics Input) (:open :decode)
        'updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                struct-with store $ :states $ checked-state-tree
                  respo.cursor/update-state-tree (:states store) cursor s
              (:content c)
                struct-with store $ :content c
              (:hydrate-storage d) d
              _ store
          :examples $ []
          :schema $ quote $ Fn lilac-parser.schema/Store lilac-parser.schema/Op String Number (-> lilac-parser.schema/Store) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.updater
          :require $ respo.cursor :refer $ update-states
    'lilac-parser.util $ %{} 'FileEntry
      :defs $ {}
        'all-tag-keys? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn all-tag-keys? (m)
            if (map? m)
              loop
                  ks $ require-list $ .to-list (keys m)
                match (destruct-list ks)
                  (:none) true
                  (:some k rest-ks)
                    if (tag? k) (recur rest-ks) false
              , false
          :examples $ []
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:open :decode)
        'apply-transform $ %{} 'CodeEntry
          :doc "|Applies a rule's :transform to a matched value: nil keeps the value, a function is called with it, anything else raises."
          :code $ quote $ defn apply-transform (f value)
            if (nil? f) (to-any value)
              if (fn? f) (call-fn-1 f value)
                raise $ str "|lilac rule :transform expects a function, got " f
          :examples $ []
          :schema $ quote $ Fn Transform Value (-> Any) (:generics Transform Value) (:open :decode)
        'as-option $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn as-option (v)
            if (enum? v)
              unsafe-coerce v $ Option Any
              , None
          :examples $ []
          :schema $ quote $ Fn Any
            -> $ Option Any
            :features :erased-cache
            :open :decode
        'as-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn as-tag (v)
            match (try-decode-map-as v 'Tag)
              (:ok t) (Some t)
              (:err _) None
          :examples $ []
          :schema $ quote $ Fn Any
            -> $ Option Tag
            :open :decode
        'call-fn-0 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn call-fn-0 (f)
            let
                g $ unsafe-coerce f $ Fn (-> Any)
              g
          :examples $ []
          :schema $ quote $ Fn T (-> Any) (:generics T) (:features :erased-cache) (:open :decode)
        'call-fn-1 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn call-fn-1 (f a)
            let
                g $ unsafe-coerce f $ Fn Any (-> Any)
              g $ to-any a
          :examples $ []
          :schema $ quote $ Fn T U (-> Any) (:generics T U) (:features :erased-cache) (:open :decode)
        'call-fn-2 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn call-fn-2 (f a b)
            let
                g $ unsafe-coerce f $ Fn Any Any (-> Any)
              g a b
          :examples $ []
          :schema $ quote $ Fn T Any Any (-> Any) (:generics T) (:features :erased-cache) (:open :decode)
        'call-fn-3 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn call-fn-3 (f a b c)
            let
                g $ unsafe-coerce f $ Fn Any Any Any (-> Any)
              g a b c
          :examples $ []
          :schema $ quote $ Fn T Any Any Any (-> Any) (:generics T) (:features :erased-cache) (:open :decode)
        'call-fn-4 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn call-fn-4 (f a b c d)
            let
                g $ unsafe-coerce f $ Fn Any Any Any Any (-> Any)
              g a b c d
          :examples $ []
          :schema $ quote $ Fn T Any Any Any Any (-> Any) (:generics T) (:features :erased-cache) (:open :decode)
        'get-field $ %{} 'CodeEntry
          :doc "|Looks up an optional field without conflating a missing key with a stored nil."
          :code $ quote $ defn get-field (data key) (get data key)
          :examples $ []
          :schema $ quote $ Fn (Map K V) K
            -> $ Option V
            :generics K V
        'get-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-str (node k default)
            match (get-field node k)
              (:some v) (str v)
              (:none) default
          :examples $ []
          :schema $ quote $ Fn (Map Tag Any) Tag String (-> String)
        'input-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn input-list (content)
            if (string? content)
              map (split content |) to-any
              if (list? content) (map content to-any) (raise "|expects content in list or string")
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ List Any
            :generics Input
            :open :decode
        'is-fn? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn is-fn? (v) (fn? v)
          :examples $ []
          :schema $ quote $ Fn Any (-> Bool) (:open :decode)
        'legacy-truthy? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn legacy-truthy? (value)
            if (bool? value) value $ if (nil? value) false $ not (&= value &unit)
          :examples $ []
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:open :reflect)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-values)
            :code $ quote $ do
              assert= false $ legacy-truthy? &unit
              assert= false $ legacy-truthy? false
              assert= true $ legacy-truthy? true
              assert= true $ legacy-truthy? 0
              assert= true $ legacy-truthy? |
              , &unit
        'ok? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn ok? (node)
            match (get-field node :ok?)
              (:some v) (legacy-truthy? v)
              (:none) false
          :examples $ []
          :schema $ quote $ Fn (Map Tag Any) (-> Bool) (:open :reflect)
        'require-key $ %{} 'CodeEntry
          :doc "|Value stored under key, which may itself be nil; raises with the key when the key is missing."
          :code $ quote $ defn require-key (data key)
            match (get data key)
              (:some value) value
              (:none)
                raise $ str "|[lilac-parser] missing key " key
          :examples $ []
          :schema $ quote $ Fn (Map K V) K (-> V) (:generics K V)
        'require-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn require-list (value)
            if (list? value) (map value to-any) (raise "|parser expects a list")
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ List Any
            :generics Input
            :open :decode
        'require-map $ %{} 'CodeEntry
          :doc "|Checks that value is a Tag-keyed map and returns it; raises \"parser expects a map\" otherwise."
          :code $ quote $ defn require-map (value)
            if (map? value)
              foldl (to-pairs value)
                assert-type ({}) (Map Tag Any)
                fn (acc pair)
                  let
                      k $ &list:nth pair 0
                      v $ &list:nth pair 1
                    match
                      as-tag $ to-any k
                      (:some tag-k)
                        assoc acc tag-k $ to-any v
                      (:none) (raise "|parser expects a map")
              raise "|parser expects a map"
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map Tag Any
            :generics Input
            :open :decode
        'seq-strip-beginning $ %{} 'CodeEntry
          :doc "|Returns (Option :some rest) when xs starts with ys, otherwise (Option :none)."
          :code $ quote $ defn seq-strip-beginning (xs ys)
            cond
                empty? ys
                Some xs
              (empty? xs) None
              (&= (.unwrap (first xs)) (.unwrap (first ys)))
                recur (&list:rest xs) (&list:rest ys)
              true None
          :examples $ []
          :schema $ quote $ Fn (List T) (List U)
            -> $ Option $ List T
            :generics T U
        'to-any $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn to-any (x) (unsafe-coerce x Any)
          :examples $ []
          :schema $ quote $ Fn T (-> Any) (:generics T) (:features :erased-cache) (:open :decode)
        'to-any-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn to-any-map (m)
            unsafe-coerce m $ Map Tag Any
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ Map Tag Any
            :generics V
            :features :erased-cache
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns lilac-parser.util
