
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |lilac-parser
  :entries $ {}
    :default $ {} (:init-fn 'lilac-parser.test/main!) (:reload-fn 'lilac-parser.test/reload!) (:target :native)
      :modules $ []
    :demo $ {} (:init-fn 'lilac-parser.main/main!) (:reload-fn 'lilac-parser.main/reload!) (:target :browser)
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |alerts.calcit/ |respo-feather.calcit/
      :type-slots $ {} $ :dispatch-op 'lilac-parser.schema/Op
    :test $ {} (:init-fn 'lilac-parser.test/main!) (:reload-fn 'lilac-parser.test/reload!) (:target :native)
      :modules $ []
  :files $ {}
    'lilac-parser.comp.container $ %{} 'FileEntry
      :defs $ {}
        'ContainerState $ %{} 'CodeEntry
          :code $ quote $ defstruct ContainerState (:code String)
            :result $ Option lilac-parser.util/LilacVal
            :gui? Bool
          :schema $ quote StructDef
        'ContainerStateInput $ %{} 'CodeEntry
          :code $ quote $ defunion ContainerStateInput ContainerState respo.schema/StateValue
          :schema $ quote UnionDef
        'NodeState $ %{} 'CodeEntry
          :code $ quote $ defstruct NodeState (:folded? Bool)
          :schema $ quote StructDef
        'child-view $ %{} 'CodeEntry
          :doc "|The nested view of a :result or :peek-result node, or an empty span when there is none."
          :code $ quote $ defn child-view (states node field)
            let
                child-option $ lilac-parser.util/get-field node field
              match child-option
                (:some child-val)
                  match child-val
                    (Map _)
                      div
                        {} $ :style $ {} (:padding-left 16) (:margin-top 8)
                        comp-node
                          >> (lilac-parser.updater/checked-state-tree states) field
                          read-node child-val
                    _ $ span $ {}
                (:none)
                  span $ {}
          :schema $ quote $ Fn respo.schema/States lilac-parser.core/ParseResult Tag (-> respo.schema/Element) (:features :io :js-ffi :state)
        'comp-container $ %{} 'CodeEntry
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
                              fn-type $ Fn lilac-parser.util/LilacVal (-> String) (:features :io)
                              println |replacing r
                              str |<<< (to-lispy-string r) |>>>
                          find-result $ find-lilac
                            split (:code state) |
                            s-expr-parser+
                        println $ lilac-parser.util/require-key result :result
                        let
                            attempts-val $ match (lilac-parser.util/require-key result :attempts)
                              (String text) (lilac-parser.util/to-any text)
                              (List attempts) (lilac-parser.util/to-any attempts)
                          d! $ lilac-parser.schema/Op :states cursor $ respo.schema/state-value
                            struct-with state $ :result $ Some attempts-val
                        println "|Find results:" $ to-lispy-string $ lilac-parser.util/require-key find-result :result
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
          :schema $ quote $ Fn (reel.typed/State lilac-parser.schema/Op lilac-parser.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            Fn lilac-parser.schema/Op $ -> Unit
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-node $ %{} 'CodeEntry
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
                    (:some present-child)
                      match present-child
                        (Map _) true
                        _ false
                    (:none) false
                  match (lilac-parser.util/get-field node :peek-result)
                    (:some present-child)
                      match present-child
                        (Map _) true
                        _ false
                    (:none) false
                  not $ empty? children
              div
                {} $ :class-name css-node
                div
                  {} $ :class-name css/row-middle
                  if has-children?
                    comp-icon
                      if (:folded? state) :play :chevron-down
                      {} (:size 14)
                        :color $ if (:folded? state) (hsl 200 80 40) (hsl 200 80 80)
                        :style $ {} (:margin 8) (:cursor :pointer)
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn lilac-parser.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ lilac-parser.schema/Op :states
                          match cursor-option
                            (:some c)
                              decode-map-as c $ List respo.schema/CoordKey
                            (:none) ([])
                          respo.schema/state-value $ struct-with state $ :folded?
                            not $ :folded? state
                    comp-icon :minus
                      {} (:size 14)
                        :color $ hsl 200 80 90
                        :style $ {} (:margin 8) (:cursor :pointer)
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
                        (:some kind)
                          match kind
                            (Tag t) (= :label t)
                            _ false
                        (:none) false
                      match (lilac-parser.util/get-field node :parser-node)
                        (:some kind)
                          match kind
                            (Tag t) (= :component t)
                            _ false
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
                        (:some kind)
                          match kind
                            (Tag t) (= :is t)
                            _ false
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
                        require-list $ lilac-parser.util/require-key node :rest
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
          :schema $ quote $ Fn respo.schema/States lilac-parser.core/ParseResult (-> respo.schema/Component) (:features :io :js-ffi :state)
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
        'css-gui-toggler $ %{} 'CodeEntry
          :code $ quote $ defstyle css-gui-toggler
            {} $ |& $ {} (:font-family ui/font-fancy) (:font-weight 300) (:font-size 20) (:cursor :pointer) (:line-height |24px)
          :schema $ quote String
        'css-label $ %{} 'CodeEntry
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
          :schema $ quote String
        'css-node $ %{} 'CodeEntry
          :code $ quote $ defstyle css-node
            {} $ |& $ .merge ui/expand
              {} (:padding |4px)
                :border-left $ str "|1px solid " $ hsl 0 0 90
                :border-top $ str "|1px solid " $ hsl 0 0 90
          :schema $ quote String
        'display-lispy $ %{} 'CodeEntry
          :doc "|A node's :value as Lisp-style text; a node without one shows nil, like an explicit nil value."
          :code $ quote $ defn display-lispy (value-option)
            match value-option
              (:some value) (to-lispy-string value)
              (:none) |nil
          :schema $ quote $ Fn (Option T) (-> String) (:generics T)
          :tests $ [] $ %{} 'TestEntry (:name |optional-value-display)
            :code $ quote $ do
              assert= |nil $ display-lispy $ get
                {} $ :x 0
                , :absent
              assert= |0 $ display-lispy $ get
                {} $ :x 0
                , :x
        'input-text $ %{} 'CodeEntry
          :code $ quote $ defn input-text (event)
            match (try-struct->map event)
              (:some m)
                match (get m :value)
                  (:some value)
                    match (try-decode-map-as value 'String)
                      (:ok text) text
                      (:err message) (raise message)
                  (:none)
                    raise "|decode-map-as failed at $: expected string, got nil"
              (:none)
                match
                  try-decode-map-as event $ Map Tag String
                  (:ok m)
                    match (get m :value)
                      (:some text) text
                      (:none)
                        raise "|decode-map-as failed at $: expected string, got nil"
                  (:err message) (raise message)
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
        'read-container-state $ %{} 'CodeEntry
          :code $ quote $ defn read-container-state (value-option)
            match value-option
              (:none) (ContainerState :code "|(def a (add 1 2))" :result None :gui? false)
              (:some value)
                match value
                  (ContainerState cs) cs
                  (Option opt)
                    match opt
                      (:none) (ContainerState :code "|(def a (add 1 2))" :result None :gui? false)
                      (:some inner)
                        read-container-state $ Some inner
                  (Map m)
                    let
                        code-val $ match (get m :code)
                          (:some c)
                            match c
                              (String s) s
                              _ "|(def a (add 1 2))"
                          (:none) "|(def a (add 1 2))"
                        result-val $ match (get m :result)
                          (:some r)
                            match r
                              (Option opt)
                                match opt
                                  (:none) None
                                  (:some inner)
                                    Some $ state-value->lilac inner
                              _ $ Some $ state-value->lilac r
                          (:none) None
                        gui-val $ match (get m :gui?)
                          (:some g)
                            match g
                              (Bool b) b
                              _ false
                          (:none) false
                      ContainerState :code code-val :result result-val :gui? gui-val
                  (respo.schema/OpaqueValue ov)
                    match (try-struct->map ov)
                      (:some m)
                        let
                            code-val $ match (get m :code)
                              (:some c)
                                match (try-decode-map-as c 'String)
                                  (:ok s) s
                                  (:err _) "|(def a (add 1 2))"
                              (:none) "|(def a (add 1 2))"
                            result-val $ match (get m :result)
                              (:some r)
                                Some $ state-value->lilac $ respo.schema/state-value r
                              (:none) None
                            gui-val $ match (get m :gui?)
                              (:some g)
                                match (try-decode-map-as g 'Bool)
                                  (:ok b) b
                                  (:err _) false
                              (:none) false
                          ContainerState :code code-val :result result-val :gui? gui-val
                      (:none) (raise "|Expected ContainerState")
                  _ $ raise "|Expected ContainerState"
          :schema $ quote $ Fn (Option ContainerStateInput) (-> ContainerState) (:open :decode)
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
        'read-node $ %{} 'CodeEntry
          :code $ quote $ defn read-node (value) (lilac-parser.util/require-map value)
          :schema $ quote $ Fn lilac-parser.util/LilacVal (-> lilac-parser.core/ParseResult)
        'read-node-state $ %{} 'CodeEntry
          :code $ quote $ defn read-node-state (value-option)
            match value-option
              (:none) (NodeState :folded? false)
              (:some value)
                match (try-struct->map value)
                  (:some m)
                    match (try-decode-map-as m 'lilac-parser.comp.container/NodeState)
                      (:ok state) state
                      (:err message) (raise message)
                  (:none)
                    match (try-decode-map-as value 'lilac-parser.comp.container/NodeState)
                      (:ok state) state
                      (:err _) (raise "|Expected NodeState")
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
        'result-kind $ %{} 'CodeEntry
          :code $ quote $ defn result-kind (value)
            match value
              (List _) :list
              (Option opt)
                match opt
                  (:none) :nil
                  (:some inner)
                    match inner
                      (List _) :list
                      _ :node
              _ :node
          :schema $ quote $ Fn lilac-parser.util/LilacVal (-> Tag)
          :tests $ [] $ %{} 'TestEntry (:name |classification)
            :code $ quote $ do
              assert= :nil $ result-kind None
              assert= :list $ result-kind $ []
              assert= :node $ result-kind false
              assert= :node $ result-kind $ {}
              , &unit
            :tags $ #{} :parser-gui
        'state-value->lilac $ %{} 'CodeEntry
          :doc "|Converts a Respo StateValue into a LilacVal for GUI inspection."
          :code $ quote $ defn state-value->lilac (v)
            match v
              (Bool b) b
              (Number n) n
              (String s) s
              (Tag t) t
              (Symbol sym) sym
              (Option opt)
                match opt
                  (:none) None
                  (:some inner)
                    Some $ state-value->lilac inner
              (List xs) (map xs state-value->lilac)
              (Map m)
                foldl (to-pairs m)
                  assert-type ({}) (Map lilac-parser.util/LilacKey lilac-parser.util/LilacVal)
                  fn (acc pair)
                    let[] (k val) pair $ match k
                      (Tag kt)
                        assoc acc kt $ state-value->lilac val
                      (String ks)
                        assoc acc ks $ state-value->lilac val
                      _ acc
              _ None
          :schema $ quote $ Fn respo.schema/StateValue (-> lilac-parser.util/LilacVal)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.comp.container $ :require (respo-ui.core :as ui)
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
        'Site $ %{} 'CodeEntry
          :code $ quote $ defstruct Site (:storage-key String)
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site (Site :storage-key |lilac-parser)
          :schema $ quote Site
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.config
    'lilac-parser.core $ %{} 'FileEntry
      :defs $ {}
        '*custom-methods $ %{} 'CodeEntry
          :code $ quote $ defref *custom-methods ({})
          :schema $ quote $ Ref
            Map Tag $ Fn (List lilac-parser.util/LilacVal) Rule (-> lilac-parser.util/LilacVal) (:features :io :state)
        'CharSet $ %{} 'CodeEntry
          :doc "|Candidates of `one-of+` / `other-than+`: a String (each character is a candidate) or a Set of String tokens."
          :code $ quote $ defunion CharSet String (Set String)
          :schema $ quote UnionDef
        'LabeledParser $ %{} 'CodeEntry
          :doc "|Nominal parser wrapper that attaches a display label around any polymorphic LilacParser."
          :code $ quote $ defstruct LabeledParser (:label String)
            :inner $ Dyn LilacParser
            :impls LilacParser
          :schema $ quote StructDef
        'LilacParser $ %{} 'CodeEntry
          :doc "|Polymorphic parser protocol. Types implementing LilacParser can convert to a Rule via .to-rule and execute against input via .parse, supporting both static :where specialization and heterogeneous (Dyn LilacParser) composition."
          :code $ quote $ deftrait LilacParser
            .to-rule $ Fn Self $ -> (Map Tag lilac-parser.util/LilacVal)
            .parse $ Fn Self lilac-parser.util/LilacVal (-> lilac-parser.util/LilacVal) (:features :io :state)
          :schema $ quote Trait
        'LiteralParser $ %{} 'CodeEntry
          :doc "|Nominal parser matching an exact literal string, implementing LilacParser."
          :code $ quote $ defstruct LiteralParser (:text String) (:impls LilacParser)
          :schema $ quote StructDef
        'OneOfParser $ %{} 'CodeEntry
          :doc "|Nominal parser matching any single token in a CharSet, implementing LilacParser."
          :code $ quote $ defstruct OneOfParser (:chars CharSet) (:impls LilacParser)
          :schema $ quote StructDef
        'ParseResult $ %{} 'CodeEntry
          :doc "|Schema alias for what a built-in rule returns: a Tag-keyed map with :ok?, :parser-node, :rest (remaining tokens) and, depending on the kind, :value, :message, :label, :result, :results, :peek-result or :previous-results; see docs/types.md."
          :code $ quote $ deftype ParseResult (Map Tag lilac-parser.util/LilacVal)
        'ReplaceResultValue $ %{} 'CodeEntry
          :doc "|Value of :result (replacement text) or :attempts (parser results) in the legacy replacement Map."
          :code $ quote $ defunion ReplaceResultValue String (List lilac-parser.core/ParseResult)
          :schema $ quote UnionDef
        'Rule $ %{} 'CodeEntry
          :doc "|Schema alias for a parser rule: a Tag-keyed map whose :parser-node names the rule kind (:is, :one-of, :other-than, :optional, :many, :some, :or, :combine, :interleave, :label, :unicode-range, :component, or a tag registered with register-custom-rule!). Other fields depend on the kind; see docs/types.md."
          :code $ quote $ deftype Rule (Map Tag lilac-parser.util/LilacVal)
        'RuleParser $ %{} 'CodeEntry
          :doc "|Nominal wrapper lifting any Rule map into the polymorphic LilacParser trait."
          :code $ quote $ defstruct RuleParser (:rule Rule) (:impls LilacParser)
          :schema $ quote StructDef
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
          :schema $ quote $ Fn CharSet (-> String)
        'combine+ $ %{} 'CodeEntry
          :code $ quote $ defn combine+ (xs transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :combine) (:items xs) (:transform transform)
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) (Option lilac-parser.util/LilacVal) (-> Rule)
        'core-methods $ %{} 'CodeEntry
          :code $ quote $ def core-methods
            {} (:is parse-is) (:or parse-or) (:many parse-many) (:some parse-some) (:optional parse-optional) (:component parse-component) (:combine parse-combine) (:one-of parse-one-of) (:interleave parse-interleave) (:other-than parse-other-than) (:label parse-label) (:unicode-range parse-unicode-range)
          :schema $ quote $ Map Tag
            Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'default-transform $ %{} 'CodeEntry
          :code $ quote $ defn default-transform (arg)
            match arg
              (Option opt)
                match opt
                  (:none) identity
                  (:some _) arg
              _ arg
          :schema $ quote $ Fn lilac-parser.util/LilacVal (-> lilac-parser.util/LilacVal)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-nil-default)
            :code $ quote $ do
              assert= (lilac-parser.util/to-any false) (default-transform false)
              assert= (lilac-parser.util/to-any |value)
                lilac-parser.util/call-fn-1 (default-transform identity) |value
              , &unit
        'defparser $ %{} 'CodeEntry
          :code $ quote $ defmacro defparser (comp-name args value-fn body)
            quasiquote $ defn (~ comp-name) (~ args)
              assert "|a function for parser" $ lilac-parser.util/is-fn? $ ~ value-fn
              {} (:parser-node :component)
                :name $ to-tag $ str
                  quote $ ~ comp-name
                :blackbox? false
                :value-fn $ ~ value-fn
                :args $ [] $ ~@ args
                :fn $ fn (_lilac-args)
                  fn-type $ Fn lilac-parser.util/LilacVal (-> lilac-parser.util/LilacVal) (:features :io :state)
                  ~ body
          :schema $ quote $ Macro Syntax SyntaxList Syntax Syntax
            -> $ Definition T
            :generics T
        'defparser- $ %{} 'CodeEntry
          :code $ quote $ defmacro defparser- (comp-name args value-fn body)
            quasiquote $ defn (~ comp-name) (~ args)
              assert "|a function for parser" $ lilac-parser.util/is-fn? $ ~ value-fn
              {} (:parser-node :component)
                :name $ to-tag $ str
                  quote $ ~ comp-name
                :blackbox? true
                :value-fn $ ~ value-fn
                :args $ [] $ ~@ args
                :fn $ fn (_lilac-args)
                  fn-type $ Fn lilac-parser.util/LilacVal (-> lilac-parser.util/LilacVal) (:features :io :state)
                  ~ body
          :schema $ quote $ Macro Syntax SyntaxList Syntax Syntax
            -> $ Definition T
            :generics T
        'dev-check $ %{} 'CodeEntry
          :code $ quote $ defmacro dev-check (& xs) |TODO
          :schema $ quote $ Macro (& Syntax)
            -> $ Expr String
        'find-lilac $ %{} 'CodeEntry
          :doc "|Scans content for every non-overlapping match of rule. Returns {:result (List {:content String, :value v}), :attempts (List ParseResult)}."
          :code $ quote $ defn find-lilac (content rule)
            find-lilac-iter ([]) ([]) (lilac-parser.util/input-list content) rule
          :schema $ quote $ Fn lilac-parser.util/LilacVal Rule
            -> $ Map Tag $ List (Map Tag lilac-parser.util/LilacVal)
            :features :io :state
        'find-lilac-iter $ %{} 'CodeEntry
          :code $ quote $ defn find-lilac-iter (acc attempts content rule)
            if (empty? content)
              {} (:result acc) (:attempts attempts)
              let
                  attempt $ lilac-parser.util/require-map $ parse-lilac content rule
                if (lilac-parser.util/ok? attempt)
                  let
                      rest-xs $ lilac-parser.util/require-list $ lilac-parser.util/require-key attempt :rest
                    recur
                      &list:append acc $ lilac-parser.util/to-any-map $ {}
                        :content $ join-string
                          &list:slice content 0 $ - (.len content) (.len rest-xs)
                          , |
                        :value $ lilac-parser.util/require-key attempt :value
                      &list:append attempts attempt
                      require-progress content rest-xs
                      , rule
                  recur acc (&list:append attempts attempt) (&list:rest content) rule
          :schema $ quote $ Fn
            List $ Map Tag lilac-parser.util/LilacVal
            List ParseResult
            List lilac-parser.util/LilacVal
            , Rule
              -> $ Map Tag $ List (Map Tag lilac-parser.util/LilacVal)
              :features :io :state
        'impl-labeled-parser $ %{} 'CodeEntry
          :code $ quote $ defimpl LabeledParser LilacParser
            .to-rule $ fn (self)
              label+ (:label self)
                .to-rule $ :inner self
            .parse $ fn (self input)
              parse-lilac input $ label+ (:label self)
                .to-rule $ :inner self
          :schema $ quote Impl
        'impl-literal-parser $ %{} 'CodeEntry
          :code $ quote $ defimpl LiteralParser LilacParser
            .to-rule $ fn (self)
              is+ (:text self) None
            .parse $ fn (self input)
              parse-lilac input $ is+ (:text self) None
          :schema $ quote Impl
        'impl-one-of-parser $ %{} 'CodeEntry
          :code $ quote $ defimpl OneOfParser LilacParser
            .to-rule $ fn (self)
              one-of+ (:chars self) None
            .parse $ fn (self input)
              parse-lilac input $ one-of+ (:chars self) None
          :schema $ quote Impl
        'impl-rule-parser $ %{} 'CodeEntry
          :code $ quote $ defimpl RuleParser LilacParser
            .to-rule $ fn (self) (:rule self)
            .parse $ fn (self input)
              parse-lilac input $ :rule self
          :schema $ quote Impl
        'interleave+ $ %{} 'CodeEntry
          :code $ quote $ defn interleave+ (x y transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :interleave) (:x x) (:y y) (:transform transform)
          :schema $ quote $ Fn Rule Rule (Option lilac-parser.util/LilacVal) (-> Rule)
        'is+ $ %{} 'CodeEntry
          :code $ quote $ defn is+ (x transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :is) (:item x) (:transform transform)
          :schema $ quote $ Fn String (Option lilac-parser.util/LilacVal) (-> Rule)
        'label+ $ %{} 'CodeEntry
          :code $ quote $ defn label+ (label item)
            {} (:parser-node :label) (:label label) (:item item)
          :schema $ quote $ Fn lilac-parser.util/LilacVal Rule (-> Rule)
        'many+ $ %{} 'CodeEntry
          :code $ quote $ defn many+ (item transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :many) (:item item) (:transform transform)
          :schema $ quote $ Fn Rule (Option lilac-parser.util/LilacVal) (-> Rule)
        'one-of+ $ %{} 'CodeEntry
          :code $ quote $ defn one-of+ (xs transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :one-of) (:items xs) (:transform transform)
          :schema $ quote $ Fn CharSet (Option lilac-parser.util/LilacVal) (-> Rule)
        'optional+ $ %{} 'CodeEntry
          :code $ quote $ defn optional+ (x transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :optional) (:item x) (:transform transform)
          :schema $ quote $ Fn Rule (Option lilac-parser.util/LilacVal) (-> Rule)
        'or+ $ %{} 'CodeEntry
          :code $ quote $ defn or+ (xs transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :or) (:items xs) (:transform transform)
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) (Option lilac-parser.util/LilacVal) (-> Rule) (:features :io)
        'other-than+ $ %{} 'CodeEntry
          :code $ quote $ defn other-than+ (items transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :other-than) (:items items) (:transform transform)
          :schema $ quote $ Fn CharSet (Option lilac-parser.util/LilacVal) (-> Rule)
        'parse-combine $ %{} 'CodeEntry
          :code $ quote $ defn parse-combine (xs0 rule)
            let
                items $ lilac-parser.util/require-list $ lilac-parser.util/require-key rule :items
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  acc $ assert-type ([]) (List ParseResult)
                  xs xs0
                  ys items
                match (destruct-list ys)
                  (:none)
                    lilac-parser.util/to-any-map $ {} (:ok? true)
                      :value $ let
                          v $ map acc $ fn (x) (lilac-parser.util/require-key x :value)
                        match transform
                          (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                          (:none) v
                      :rest xs
                      :parser-node :combine
                      :results acc
                  (:some y0 yss)
                    let
                        result $ lilac-parser.util/require-map $ parse-lilac xs y0
                      if (lilac-parser.util/ok? result)
                        recur (&list:append acc result)
                          lilac-parser.util/require-list $ lilac-parser.util/require-key result :rest
                          , yss
                        lilac-parser.util/to-any-map $ {} (:ok? false) (:parser-node :combine) (:message "|failed to combine") (:result result) (:previous-results acc) (:rest xs)
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-empty-and-invalid-rule-lists)
            :code $ quote $ let
                combined $ lilac-parser.util/require-map $ parse-lilac |x
                  combine+ $ []
                alternated $ lilac-parser.util/require-map $ parse-lilac |x
                  or+ $ []
              assert= true $ lilac-parser.util/ok? combined
              assert= ([] |x)
                lilac-parser.util/require-list $ lilac-parser.util/require-key combined :rest
              assert= false $ lilac-parser.util/ok? alternated
              assert= ([] |x)
                lilac-parser.util/require-list $ lilac-parser.util/require-key alternated :rest
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'parse-component $ %{} 'CodeEntry
          :code $ quote $ defn parse-component (xs rule)
            let
                item $ match (lilac-parser.util/get-field rule :fn)
                  (:some maker-val)
                    match maker-val
                      (Fn maker)
                        match (lilac-parser.util/get-field rule :args)
                          (:some raw-args)
                            match raw-args
                              (List args) (maker args)
                              _ $ raise "|decode-map-as failed at $: expected list"
                          (:none)
                            raise "|decode-map-as failed at $: expected list, got nil"
                      _ $ raise "|component rule expects a parser function"
                  (:none) (raise "|component rule expects a parser function")
                result $ lilac-parser.util/require-map $ parse-lilac xs item
                value-fn $ lilac-parser.util/require-key rule :value-fn
                blackbox? $ match (lilac-parser.util/get-field rule :blackbox?)
                  (:some flag)
                    if (lilac-parser.util/legacy-truthy? flag) true false
                  (:none) false
                rule-name $ lilac-parser.util/require-key rule :name
                node $ if (lilac-parser.util/ok? result)
                  lilac-parser.util/to-any-map $ {} (:ok? true)
                    :value $ let
                        v $ lilac-parser.util/require-key result :value
                      match value-fn
                        (Fn g) (g v)
                        _ $ raise "|component rule expects :value-fn to be a function"
                    :rest $ lilac-parser.util/require-key result :rest
                    :parser-node :component
                    :label rule-name
                  lilac-parser.util/to-any-map $ {} (:ok? false) (:message "|failed branch") (:parser-node :component) (:label rule-name) (:rest xs)
              if blackbox? (assoc node :result None) (assoc node :result result)
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
          :tests $ []
            %{} 'TestEntry (:name |preserves-maker-validation-order)
              :code $ quote $ let
                  calls $ ref 0
                  maker $ fn (_args)
                    fn-type $ Fn lilac-parser.util/LilacVal (-> Rule) (:features :state)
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
                  maker $ fn (_args)
                    fn-type $ Fn lilac-parser.util/LilacVal $ -> Rule
                    is+ |x
                  rule $ lilac-parser.util/to-any-map $ {} (:parser-node :component) (:name :probe) (:fn maker) (:value-fn identity)
                    :args $ []
                  result $ lilac-parser.util/require-map $ parse-lilac |x rule
                  child $ lilac-parser.util/get-field result :result
                  none-val $ lilac-parser.util/to-any None
                assert= child $ get
                  lilac-parser.util/require-map $ parse-lilac |x $ assoc rule :blackbox? false
                  , :result
                assert= (Some none-val)
                  get
                    lilac-parser.util/require-map $ parse-lilac |x $ assoc rule :blackbox? true
                    , :result
                , &unit
              :tags $ #{} :parser-dispatch :unit
        'parse-interleave $ %{} 'CodeEntry
          :code $ quote $ defn parse-interleave (xs0 rule)
            let
                x0 $ lilac-parser.util/require-key rule :x
                y0 $ lilac-parser.util/require-key rule :y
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
                        next-xs $ lilac-parser.util/require-list $ lilac-parser.util/require-key result :rest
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
                            v $ map acc $ fn (item) (lilac-parser.util/require-key item :value)
                          match transform
                            (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                            (:none) v
                        :rest xs
                        :parser-node :interleave
                        :results acc
                        :peek-result result
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-is $ %{} 'CodeEntry
          :code $ quote $ defn parse-is (xs rule)
            if (empty? xs)
              {} (:ok? false)
                :message $ str "|expects "
                  to-lispy-string $ lilac-parser.util/require-key rule :item
                  , "| but got EOF"
                :parser-node :is
                :rest xs
              let
                  item $ match (lilac-parser.util/require-key rule :item)
                    (String text) text
                    _ $ raise "|is rule expects a string"
                  transform $ lilac-parser.util/get-field rule :transform
                match
                  seq-strip-beginning xs $ split item |
                  (:some rest-xs)
                    {} (:ok? true)
                      :value $ match transform
                        (:some present-transform) (lilac-parser.util/apply-transform present-transform item)
                        (:none) item
                      :rest rest-xs
                      :parser-node :is
                  (:none)
                    {} (:ok? false)
                      :message $ str "|expects " (to-lispy-string item) "| but got " $ to-lispy-string
                        join-string
                          &list:slice xs 0 $ &min (.len item) (.len xs)
                          , |
                      :parser-node :is
                      :rest xs
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-label $ %{} 'CodeEntry
          :code $ quote $ defn parse-label (xs rule)
            let
                result $ lilac-parser.util/require-map $ parse-lilac xs (lilac-parser.util/require-key rule :item)
              if (lilac-parser.util/ok? result)
                {} (:ok? true) (:parser-node :label)
                  :label $ lilac-parser.util/require-key rule :label
                  :value $ lilac-parser.util/require-key result :value
                  :rest $ lilac-parser.util/require-key result :rest
                  :result result
                {} (:ok? false) (:message None) (:parser-node :label)
                  :label $ lilac-parser.util/require-key rule :label
                  :result result
                  :rest $ lilac-parser.util/require-key result :rest
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-lilac $ %{} 'CodeEntry
          :doc "|Runs rule on x (a String, split into characters, or a List of tokens). Returns the rule's result map, None for an unknown node, or whatever a registered custom method returns; raises when rule is not a map."
          :code $ quote $ defn parse-lilac (x rule)
            let
                xs $ lilac-parser.util/input-list x
              match rule
                (Map _)
                  if (lilac-parser.util/all-tag-keys? rule)
                    let
                        checked-rule $ lilac-parser.util/require-map rule
                      match (get checked-rule :parser-node)
                        (:some node)
                          match (lilac-parser.util/as-tag node)
                            (:some tag-node)
                              match (get core-methods tag-node)
                                (:some method) (method xs checked-rule)
                                (:none)
                                  match
                                    get (deref *custom-methods) tag-node
                                    (:some user-method) (user-method xs checked-rule)
                                    (:none) (unknown-node rule)
                            (:none) (unknown-node rule)
                        (:none) (unknown-node rule)
                    unknown-node rule
                _ $ raise "|parser expects a rule map"
          :schema $ quote $ Fn lilac-parser.util/LilacVal lilac-parser.util/LilacVal (-> lilac-parser.util/LilacVal) (:features :io :state)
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
                    fn-type $ Fn (List lilac-parser.util/LilacVal) Rule $ -> lilac-parser.util/LilacVal
                    assert= (lilac-parser.util/input-list |x) xs
                    assert= custom-rule rule
                    , |custom-result
                  shadow $ fn (xs rule)
                    fn-type $ Fn (List lilac-parser.util/LilacVal) Rule $ -> lilac-parser.util/LilacVal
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
                    fn-type $ Fn (List lilac-parser.util/LilacVal) Rule $ -> lilac-parser.util/LilacVal
                    {} (:ok? true)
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
                    fn-type $ Fn lilac-parser.util/LilacVal (-> Bool) (:features :state)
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
                  rule $ {} $ :parser-node :option-test-payload
                  variants $ [] (lilac-parser.util/to-any false) (lilac-parser.util/to-any 0) (lilac-parser.util/to-any |)
                loop
                    remaining variants
                  match (destruct-list remaining)
                    (:none) &unit
                    (:some v tail)
                      do
                        reset! *custom-methods $ .assoc original :option-test-payload $ fn (xs r)
                          fn-type $ Fn (List lilac-parser.util/LilacVal) Rule $ -> lilac-parser.util/LilacVal
                          {} (:ok? true) (:value v)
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
                  rule $ {} $ :parser-node :option-test-missing-rest
                reset! *custom-methods $ .assoc original :option-test-missing-rest $ fn (xs r)
                  fn-type $ Fn (List lilac-parser.util/LilacVal) Rule $ -> lilac-parser.util/LilacVal
                  {} (:ok? true) (:value |x)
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
        'parse-many $ %{} 'CodeEntry
          :code $ quote $ defn parse-many (xs0 rule)
            let
                item $ lilac-parser.util/require-key rule :item
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  acc $ assert-type ([]) (List ParseResult)
                  xs xs0
                let
                    result $ parse-lilac xs item
                  match result
                    (Map _)
                      let
                          result-map $ lilac-parser.util/require-map result
                        if (lilac-parser.util/ok? result-map)
                          recur (&list:append acc result-map)
                            require-progress xs $ lilac-parser.util/require-list $ lilac-parser.util/require-key result-map :rest
                          if (empty? acc)
                            lilac-parser.util/to-any-map $ {} (:ok? false) (:message "|no match") (:parser-node :many) (:peek-result result-map) (:rest xs)
                            lilac-parser.util/to-any-map $ {} (:ok? true)
                              :value $ let
                                  v $ map acc $ fn (x) (lilac-parser.util/require-key x :value)
                                match transform
                                  (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                                  (:none) v
                              :rest xs
                              :parser-node :many
                              :results acc
                              :peek-result result-map
                    _ $ raise "|parser result expects a map"
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-one-of $ %{} 'CodeEntry
          :code $ quote $ defn parse-one-of (xs rule)
            match (destruct-list xs)
              (:none)
                {} (:ok? false) (:message "|unexpected EOF") (:parser-node :one-of) (:rest xs)
              (:some x0 xss)
                let
                    items $ read-char-set rule
                    transform $ lilac-parser.util/get-field rule :transform
                  if (char-set-includes? items x0)
                    {} (:ok? true)
                      :value $ match transform
                        (:some present-transform) (lilac-parser.util/apply-transform present-transform x0)
                        (:none) x0
                      :rest xss
                      :parser-node :one-of
                    {} (:ok? false)
                      :message $ str (to-lispy-string x0) "| is not in " $ to-lispy-string (char-set-text items)
                      :parser-node :one-of
                      :rest xs
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-optional $ %{} 'CodeEntry
          :code $ quote $ defn parse-optional (xs rule)
            let
                item $ lilac-parser.util/require-key rule :item
                transform $ lilac-parser.util/get-field rule :transform
                result $ lilac-parser.util/require-map $ parse-lilac xs item
              if (lilac-parser.util/ok? result)
                {} (:ok? true)
                  :value $ Some $ let
                      v $ lilac-parser.util/require-key result :value
                    match transform
                      (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                      (:none) v
                  :rest $ lilac-parser.util/require-key result :rest
                  :parser-node :optional
                  :result result
                {} (:ok? true) (:value None) (:result result) (:parser-node :optional) (:rest xs)
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-or $ %{} 'CodeEntry
          :code $ quote $ defn parse-or (xs rule)
            let
                items $ lilac-parser.util/require-list $ lilac-parser.util/require-key rule :items
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  rules items
                  failures $ assert-type ([]) (List ParseResult)
                match (destruct-list rules)
                  (:none)
                    lilac-parser.util/to-any-map $ {} (:ok? false)
                      :message $ str "|all " (.len items) "| rules missed"
                      :parser-node :or
                      :results failures
                      :rest xs
                  (:some r0 tail)
                    let
                        result $ parse-lilac xs r0
                      match result
                        (Map _)
                          let
                              result-map $ lilac-parser.util/require-map result
                            if (lilac-parser.util/ok? result-map)
                              lilac-parser.util/to-any-map $ {} (:ok? true)
                                :value $ let
                                    v $ lilac-parser.util/require-key result-map :value
                                  match transform
                                    (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                                    (:none) v
                                :rest $ lilac-parser.util/require-list $ lilac-parser.util/require-key result-map :rest
                                :parser-node :or
                                :results failures
                                :result result-map
                              recur tail $ &list:append failures result-map
                        _ $ raise "|parser result expects a map"
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-other-than $ %{} 'CodeEntry
          :code $ quote $ defn parse-other-than (xs rule)
            match (destruct-list xs)
              (:none)
                {} (:ok? false) (:message "|Unexpected EOF") (:parser-node :other-than) (:rest xs)
              (:some x0 xss)
                let
                    items $ read-char-set rule
                    transform $ lilac-parser.util/get-field rule :transform
                  if (char-set-includes? items x0)
                    {} (:ok? false)
                      :message $ str (to-lispy-string x0) "| among "
                        to-lispy-string $ char-set-text items
                        , "| is invalid"
                      :parser-node :other-than
                      :rest xs
                    {} (:ok? true)
                      :value $ match transform
                        (:some present-transform) (lilac-parser.util/apply-transform present-transform x0)
                        (:none) x0
                      :rest xss
                      :parser-node :other-than
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-some $ %{} 'CodeEntry
          :code $ quote $ defn parse-some (xs0 rule)
            let
                item $ lilac-parser.util/require-key rule :item
                transform $ lilac-parser.util/get-field rule :transform
              loop
                  acc $ assert-type ([]) (List ParseResult)
                  xs xs0
                let
                    result $ parse-lilac xs item
                    result-map $ match result
                      (Map _) (lilac-parser.util/require-map result)
                      _ $ assert-type ({}) ParseResult
                  if (lilac-parser.util/ok? result-map)
                    recur (&list:append acc result-map)
                      require-progress xs $ lilac-parser.util/require-list $ lilac-parser.util/require-key result-map :rest
                    lilac-parser.util/to-any-map $ {} (:ok? true)
                      :value $ let
                          v $ map acc $ fn (x) (lilac-parser.util/require-key x :value)
                        match transform
                          (:some present-transform) (lilac-parser.util/apply-transform present-transform v)
                          (:none) v
                      :rest xs
                      :parser-node :some
                      :results acc
                      :peek-result result
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parse-unicode-range $ %{} 'CodeEntry
          :code $ quote $ defn parse-unicode-range (xs rule)
            match (destruct-list xs)
              (:none)
                {} (:ok? false) (:message "|unexpected EOF") (:parser-node :unicode-range) (:rest xs)
              (:some x0 xss)
                let
                    min-code $ match (lilac-parser.util/require-key rule :min-code)
                      (Number code) code
                      _ $ raise "|unicode-range expects numeric :min-code"
                    max-code $ match (lilac-parser.util/require-key rule :max-code)
                      (Number code) code
                      _ $ raise "|unicode-range expects numeric :max-code"
                    transform $ lilac-parser.util/get-field rule :transform
                    head-code $ match x0
                      (String ch) (get-char-code ch)
                      _ $ raise "|unicode-range expects a character string"
                  if
                    and (>= head-code min-code) (<= head-code max-code)
                    {} (:ok? true)
                      :value $ match transform
                        (:some present-transform) (lilac-parser.util/apply-transform present-transform x0)
                        (:none) x0
                      :rest xss
                      :parser-node :unicode-range
                    {} (:ok? false)
                      :message $ str (to-lispy-string x0) "| of code " head-code "| is not in between [" min-code "|, " max-code |]
                      :parser-node :unicode-range
                      :rest xs
          :schema $ quote $ Fn (List lilac-parser.util/LilacVal) Rule (-> ParseResult) (:features :io :state)
        'parser-choice $ %{} 'CodeEntry
          :doc "|Composes a heterogeneous list of (Dyn LilacParser) values into an alternation Rule."
          :code $ quote $ defn parser-choice (parsers)
            or+
              map parsers $ fn (p)
                fn-type $ Fn (Dyn LilacParser) (-> lilac-parser.util/LilacVal)
                .to-rule p
              , None
          :schema $ quote $ Fn
            List $ Dyn LilacParser
            -> Rule
            :features :io
          :tests $ [] $ %{} 'TestEntry (:name |polymorphic-choice)
            :code $ quote $ let
                parsers $ assert-type
                  []
                    dyn:box (LiteralParser :text |ab) LilacParser
                    dyn:box (OneOfParser :chars |xy) LilacParser
                  List $ Dyn LilacParser
                rule $ parser-choice parsers
                r1 $ lilac-parser.util/require-map $ parse-lilac |ab rule
                r2 $ lilac-parser.util/require-map $ parse-lilac |y rule
                r3 $ lilac-parser.util/require-map $ parse-lilac |z rule
              assert= true $ lilac-parser.util/ok? r1
              assert= |ab $ lilac-parser.util/get-str r1 :value |
              assert= true $ lilac-parser.util/ok? r2
              assert= |y $ lilac-parser.util/get-str r2 :value |
              assert= false $ lilac-parser.util/ok? r3
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'parser-sequence $ %{} 'CodeEntry
          :doc "|Composes a heterogeneous list of (Dyn LilacParser) values into a sequential combine Rule."
          :code $ quote $ defn parser-sequence (parsers)
            combine+
              map parsers $ fn (p)
                fn-type $ Fn (Dyn LilacParser) (-> lilac-parser.util/LilacVal)
                .to-rule p
              , None
          :schema $ quote $ Fn
            List $ Dyn LilacParser
            -> Rule
          :tests $ [] $ %{} 'TestEntry (:name |polymorphic-sequence)
            :code $ quote $ let
                parsers $ assert-type
                  []
                    dyn:box (LiteralParser :text |a) LilacParser
                    dyn:box (OneOfParser :chars |12) LilacParser
                    dyn:box
                      LabeledParser :label |tail :inner $ dyn:box
                        RuleParser :rule $ is+ |! None
                        , LilacParser
                      , LilacParser
                  List $ Dyn LilacParser
                rule $ parser-sequence parsers
                ok-res $ lilac-parser.util/require-map $ parse-lilac |a2! rule
                bad-res $ lilac-parser.util/require-map $ parse-lilac |a9! rule
              assert= true $ lilac-parser.util/ok? ok-res
              assert= ([] |a |2 |!)
                lilac-parser.util/require-list $ lilac-parser.util/require-key ok-res :value
              assert= false $ lilac-parser.util/ok? bad-res
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'read-char-set $ %{} 'CodeEntry
          :doc "|Reads the :items of a one-of / other-than rule back as a CharSet."
          :code $ quote $ defn read-char-set (rule)
            match (lilac-parser.util/require-key rule :items)
              (String text) text
              (Set xs) xs
              _ $ raise "|one-of / other-than rule expects a CharSet"
          :schema $ quote $ Fn Rule (-> CharSet)
        'register-custom-rule! $ %{} 'CodeEntry
          :doc "|Registers parser function f for rule kind kind. f receives the token list and the rule map; parse-lilac dispatches to it when :parser-node is kind and no built-in method matches."
          :code $ quote $ defn register-custom-rule! (kind f) (println "|registering parser rule" kind) (swap! *custom-methods &map:assoc kind f) &unit
          :schema $ quote $ Fn Tag
            Fn (List lilac-parser.util/LilacVal) Rule (-> lilac-parser.util/LilacVal) (:features :io :state)
            -> Unit
            :features :io :state
        'replace-iter $ %{} 'CodeEntry
          :code $ quote $ defn replace-iter (acc attempts content rule replacer) (; echo "|replace iter...")
            match (destruct-list content)
              (:none)
                {} (:result acc) (:attempts attempts)
              (:some c0 cs)
                let
                    attempt $ lilac-parser.util/require-map $ parse-lilac content rule
                  if (lilac-parser.util/ok? attempt)
                    let
                        next-content $ require-progress content $ lilac-parser.util/require-list (lilac-parser.util/require-key attempt :rest)
                      recur
                        str acc $ replacer $ lilac-parser.util/require-key attempt :value
                        append attempts attempt
                        , next-content rule replacer
                    recur
                      str acc $ lilac-parser.util/val->str c0
                      append attempts attempt
                      , cs rule replacer
          :schema $ quote $ Fn String (List ParseResult) (List lilac-parser.util/LilacVal) Rule
            Fn lilac-parser.util/LilacVal (-> String) (:features :io :state)
            -> $ Map Tag ReplaceResultValue
            :features :io :state
        'replace-lilac $ %{} 'CodeEntry
          :doc "|Replaces every match of rule in content with (replacer value). Returns {:result String, :attempts (List ParseResult)}."
          :code $ quote $ defn replace-lilac (content rule replacer)
            replace-iter | ([]) (lilac-parser.util/input-list content) rule replacer
          :schema $ quote $ Fn lilac-parser.util/LilacVal Rule
            Fn lilac-parser.util/LilacVal (-> String) (:features :io :state)
            -> $ Map Tag ReplaceResultValue
            :features :io :state
        'require-progress $ %{} 'CodeEntry
          :code $ quote $ defn require-progress (before after)
            if
              < (.len after) (.len before)
              , after $ raise "|Repeated parser succeeded without consuming input"
          :schema $ quote $ Fn (List T) (List T)
            -> $ List T
            :generics T
        'run-parser $ %{} 'CodeEntry
          :doc "|Runs any parser implementing LilacParser on input via static trait specialization."
          :code $ quote $ defn run-parser (input parser) (.parse parser input)
          :schema $ quote $ Fn lilac-parser.util/LilacVal P (-> lilac-parser.util/LilacVal) (:generics P)
            :where $ P LilacParser
            :features :io :state
          :tests $ [] $ %{} 'TestEntry (:name |static-trait-dispatch)
            :code $ quote $ let
                lit $ LiteralParser :text |hi
                one $ OneOfParser :chars $ #{} |a |b
                wrapped $ RuleParser :rule $ combine+
                  [] (is+ |h) (is+ |i)
                  , None
                labeled $ LabeledParser :label |greet :inner $ dyn:box lit LilacParser
                r1 $ lilac-parser.util/require-map $ run-parser |hi lit
                r2 $ lilac-parser.util/require-map $ run-parser |b one
                r3 $ lilac-parser.util/require-map $ run-parser |hi wrapped
                r4 $ lilac-parser.util/require-map $ run-parser |hi labeled
              assert= true $ lilac-parser.util/ok? r1
              assert= |hi $ lilac-parser.util/get-str r1 :value |
              assert= true $ lilac-parser.util/ok? r2
              assert= |b $ lilac-parser.util/get-str r2 :value |
              assert= true $ lilac-parser.util/ok? r3
              assert= true $ lilac-parser.util/ok? r4
              assert= |greet $ lilac-parser.util/get-str r4 :label |
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'some+ $ %{} 'CodeEntry
          :code $ quote $ defn some+ (x transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :some) (:item x) (:transform transform)
          :schema $ quote $ Fn Rule (Option lilac-parser.util/LilacVal) (-> Rule)
        'unicode-range+ $ %{} 'CodeEntry
          :code $ quote $ defn unicode-range+ (min-code max-code transform-opt)
            let
                transform $ match transform-opt
                  (:some arg) (default-transform arg)
                  (:none) (lilac-parser.util/to-any identity)
              {} (:parser-node :unicode-range) (:min-code min-code) (:max-code max-code) (:transform transform)
          :schema $ quote $ Fn Number Number (Option lilac-parser.util/LilacVal) (-> Rule)
        'unknown-node $ %{} 'CodeEntry
          :doc "|Logs a rule whose :parser-node is missing, not a Tag, or not registered, and returns None."
          :code $ quote $ defn unknown-node (rule) (echo "|Unknown node" rule) None
          :schema $ quote $ Fn T
            -> $ Option ParseResult
            :generics T
            :features :io
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.core $ :require
          lilac-parser.util :refer $ seq-strip-beginning
    'lilac-parser.demo.json $ %{} 'FileEntry
      :defs $ {}
        'array-parser+ $ %{} 'CodeEntry
          :code $ quote $ defparser array-parser+ ()
            fn (x)
              fn-type $ Fn lilac-parser.util/LilacVal $ -> lilac-parser.util/LilacVal
              let
                  values $ require-list $ &list:nth (require-list x) 1
                match (destruct-list values)
                  (:none) ([])
                  (:some first-val _) first-val
            combine+ $ [] (is+ |[)
              some+ $ interleave+ (value-parser+) comma-parser $ Some
                fn (xs)
                  fn-type $ Fn lilac-parser.util/LilacVal $ -> (List lilac-parser.util/LilacVal)
                  take-nth (require-list xs) 2
              is+ |]
          :schema $ quote $ Fn (-> lilac-parser.core/Rule) (:features :io)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-empty-array-result)
            :code $ quote $ let
                result $ lilac-parser.util/require-map $ lilac-parser.core/parse-lilac |[] (array-parser+)
              assert= true $ lilac-parser.util/ok? result
              assert= ([])
                lilac-parser.util/require-list $ lilac-parser.util/require-key result :rest
              , &unit
            :tags $ #{} :parser-dispatch :unit
        'boolean-parser $ %{} 'CodeEntry
          :code $ quote $ def boolean-parser
            label+ |boolean $ or+
              [] (is+ |true) (is+ |false)
              Some $ fn (x)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> Bool
                match x
                  (String s) (= s |true)
                  _ false
          :schema $ quote lilac-parser.core/Rule
        'comma-parser $ %{} 'CodeEntry
          :code $ quote $ def comma-parser
            label+ |comma $ combine+
              [] space-parser (is+ |,) space-parser
              Some $ fn (_x)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> (Option lilac-parser.util/LilacVal)
                , None
          :schema $ quote lilac-parser.core/Rule
        'demo-parser $ %{} 'CodeEntry
          :code $ quote $ def demo-parser
            many+ $ other-than+ |abc
          :schema $ quote lilac-parser.core/Rule
        'digits-parser $ %{} 'CodeEntry
          :code $ quote $ def digits-parser
            many+ (one-of+ |0123456789)
              Some $ fn (xs)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> String
                join-string (require-list xs) |
          :schema $ quote lilac-parser.core/Rule
        'nil-parser $ %{} 'CodeEntry
          :code $ quote $ def nil-parser
            label+ |nil $ or+
              [] (is+ |null) (is+ |undefined)
              Some $ fn (_x)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> (Option lilac-parser.util/LilacVal)
                , None
          :schema $ quote lilac-parser.core/Rule
        'number-parser $ %{} 'CodeEntry
          :code $ quote $ def number-parser
            label+ |number $ combine+
              []
                optional+ $ is+ |-
                , digits-parser $ optional+ $ combine+
                  [] (is+ |.) digits-parser
                  Some $ fn (xs)
                    fn-type $ Fn lilac-parser.util/LilacVal $ -> String
                    join-string (lilac-parser.util/require-list xs) |
              Some $ fn (xs)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> Number
                match
                  parse-float $ let[] (sign digits fraction) (lilac-parser.util/require-list xs)
                    let
                        sign-text $ match (lilac-parser.util/as-option sign)
                          (:some text) (lilac-parser.util/val->str text)
                          (:none) |
                        fraction-text $ match (lilac-parser.util/as-option fraction)
                          (:some text) (lilac-parser.util/val->str text)
                          (:none) |
                      str sign-text (lilac-parser.util/val->str digits) fraction-text
                  (:ok number) number
                  (:err source)
                    raise $ str "|Invalid parsed number: " source
          :schema $ quote lilac-parser.core/Rule
        'object-parser+ $ %{} 'CodeEntry
          :code $ quote $ defparser object-parser+ () identity
            combine+
              [] (is+ |{)
                optional+ $ interleave+
                  combine+
                    [] string-parser space-parser (is+ |:) space-parser $ value-parser+
                    Some $ fn (xs)
                      fn-type $ Fn lilac-parser.util/LilacVal $ -> (List lilac-parser.util/LilacVal)
                      let
                          xs $ require-list xs
                        [] (&list:nth xs 0) (&list:nth xs 4)
                  , comma-parser $ Some
                    fn (xs)
                      fn-type $ Fn lilac-parser.util/LilacVal $ -> (List lilac-parser.util/LilacVal)
                      take-nth (require-list xs) 2
                is+ |}
              Some $ fn (xs)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> (Map lilac-parser.util/LilacKey lilac-parser.util/LilacVal)
                let
                    xs $ require-list xs
                    entries $ &list:nth xs 1
                    pairs $ match (lilac-parser.util/as-option entries)
                      (:some present-entries) (require-list present-entries)
                      (:none) ([])
                  foldl pairs
                    assert-type ({}) (Map lilac-parser.util/LilacKey lilac-parser.util/LilacVal)
                    fn (acc pair)
                      let
                          kv $ require-list pair
                          raw-key $ &list:nth kv 0
                          val $ &list:nth kv 1
                        match raw-key
                          (String ks) (assoc acc ks val)
                          (Tag kt) (assoc acc kt val)
                          _ $ raise "|JSON object key expects a string"
          :schema $ quote $ Fn (-> lilac-parser.core/Rule) (:features :io)
        'space-parser $ %{} 'CodeEntry
          :code $ quote $ def space-parser
            label+ |space $ some+ (is+ "| ")
              Some $ fn (_x)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> (Option lilac-parser.util/LilacVal)
                , None
          :schema $ quote lilac-parser.core/Rule
        'string-parser $ %{} 'CodeEntry
          :code $ quote $ def string-parser
            label+ |string $ combine+
              [] (is+ "|\"")
                some+ $ or+ $ [] (other-than+ "|\"\\") (is+ "|\\\"") (is+ |\\) (is+ |\n)
                is+ "|\""
              Some $ fn (xs)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> String
                join-string
                  require-list $ &list:nth (require-list xs) 1
                  , |
          :schema $ quote lilac-parser.core/Rule
        'take-nth $ %{} 'CodeEntry
          :code $ quote $ defn take-nth (xs n)
            take-nth-iter ([]) 0 xs n
          :schema $ quote $ Fn (List T) Number
            -> $ List T
            :generics T
        'take-nth-iter $ %{} 'CodeEntry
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
          :schema $ quote $ Fn (List T) Number (List T) Number
            -> $ List T
            :generics T
        'value-parser+ $ %{} 'CodeEntry
          :code $ quote $ defparser value-parser+ () identity
            or+ $ [] number-parser string-parser nil-parser boolean-parser (array-parser+) (object-parser+)
          :schema $ quote $ Fn (-> lilac-parser.core/Rule) (:features :io)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.demo.json $ :require
          lilac-parser.core :refer $ interleave+ is+ other-than+ many+ combine+ optional+ one-of+ some+ or+ defparser label+
          clojure.string :as string
          lilac-parser.util :refer $ require-list
    'lilac-parser.demo.s-expr $ %{} 'FileEntry
      :defs $ {}
        'number-parser $ %{} 'CodeEntry
          :code $ quote $ def number-parser
            many+ $ one-of+ |1234567890
          :schema $ quote lilac-parser.core/Rule
        's-expr-parser+ $ %{} 'CodeEntry
          :code $ quote $ defparser s-expr-parser+ () identity
            combine+ $ [] (is+ "|(")
              some+ $ or+ $ [] number-parser word-parser space-parser (s-expr-parser+)
              is+ "|)"
          :schema $ quote $ Fn (-> lilac-parser.core/Rule) (:features :io)
        'space-parser $ %{} 'CodeEntry
          :code $ quote $ def space-parser (is+ "| ")
          :schema $ quote lilac-parser.core/Rule
        'word-parser $ %{} 'CodeEntry
          :code $ quote $ def word-parser
            many+ $ one-of+ |qwertyuiopasdfghjklzxcvbnm
          :schema $ quote lilac-parser.core/Rule
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.demo.s-expr $ :require
          lilac-parser.core :refer $ parse-lilac defparser is+ combine+ some+ many+ optional+ or+ one-of+
    'lilac-parser.main $ %{} 'FileEntry
      :defs $ {}
        '*persist-timer $ %{} 'CodeEntry
          :code $ quote $ defref *persist-timer None
          :schema $ quote $ Ref (Option Number)
        '*persistence-enabled? $ %{} 'CodeEntry
          :code $ quote $ defref *persistence-enabled? false
          :schema $ quote $ Ref Bool
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (lilac-parser.schema/Op action) (next-reel action)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'dispatch-event! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch-event! (event)
            match (schema/decode-op event)
              (:ok op) (dispatch! op)
              (:err message) (eprintln "|Invalid operation:" message)
            , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :state)
        'enable-persistence! $ %{} 'CodeEntry
          :code $ quote $ defn enable-persistence! () (reset! *persistence-enabled? true)
            js-ffi.browser/add-event-listener! |beforeunload $ fn (event)
              fn-type $ Fn js-ffi.browser/EventHost (-> Unit) (:features :js-ffi :state)
              persist-storage!
            restart-persistence!
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'main! $ %{} 'CodeEntry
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
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            match (js-ffi.browser/query-selector |.app)
              (:some el) (respo.ffi.browser/narrow-element el)
              (:none) (raise "|Missing .app mount target")
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'next-reel $ %{} 'CodeEntry
          :code $ quote $ defn next-reel (op)
            typed/record-op updater @*reel op (generate-id!) (js-ffi.shared/now-ms)
          :schema $ quote $ Fn schema/Op
            -> $ typed/State schema/Op schema/Store
            :features :js-ffi :state
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            js-ffi.browser/storage-set! (:storage-key config/site)
              schema/encode-storage $ :store @*reel
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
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
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reloaded-reel $ %{} 'CodeEntry
          :code $ quote $ defn reloaded-reel () (typed/refresh updater @*reel schema/store)
          :schema $ quote $ Fn
            -> $ typed/State schema/Op schema/Store
            :features :io :js-ffi :state
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            with-memo-frame $ fn () $ render! (mount-target)
              comp-container @*reel on-control! $ fn (op) (dispatch! op)
              , dispatch-event!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'restart-persistence! $ %{} 'CodeEntry
          :code $ quote $ defn restart-persistence! ()
            match @*persist-timer
              (:some id) (js-ffi.browser/clear-interval! id)
              (:none) &unit
            reset! *persist-timer $ Some $ js-ffi.browser/set-interval! persist-storage! 60000
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.main $ :require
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
        'lilac-alphabet $ %{} 'CodeEntry
          :code $ quote $ def lilac-alphabet
            label+ |alphabet $ one-of+ |ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz
          :schema $ quote lilac-parser.core/Rule
        'lilac-chinese-char $ %{} 'CodeEntry
          :code $ quote $ def lilac-chinese-char
            label+ "|Chinese char" $ unicode-range+ 0x4e00 0x9fa5
          :schema $ quote lilac-parser.core/Rule
        'lilac-comma-space $ %{} 'CodeEntry
          :code $ quote $ def lilac-comma-space
            label+ "|comma with spaces" $ combine+
              [] (some+ lilac-space) (is+ |,) (some+ lilac-space)
              Some $ fn (_x)
                fn-type $ Fn lilac-parser.util/LilacVal $ -> (Option lilac-parser.util/LilacVal)
                , None
          :schema $ quote lilac-parser.core/Rule
        'lilac-digit $ %{} 'CodeEntry
          :code $ quote $ def lilac-digit
            label+ |digit $ one-of+ |0123456789
          :schema $ quote lilac-parser.core/Rule
        'lilac-space $ %{} 'CodeEntry
          :code $ quote $ def lilac-space (is+ "| ")
          :schema $ quote lilac-parser.core/Rule
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.preset $ :require
          lilac-parser.core :refer $ parse-lilac defparser many+ is+ interleave+ some+ one-of+ combine+ optional+ other-than+ or+ unicode-range+ label+
    'lilac-parser.schema $ %{} 'FileEntry
      :defs $ {}
        'DispatchOp $ %{} 'CodeEntry
          :doc "|Respo event boundary accepts the anonymous states emitted by Alerts Prompt. The app normalizes those events before dispatch."
          :code $ quote $ defenum DispatchOp (:unhandled)
          :schema $ quote EnumDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.schema/StateValue
            :content String
            :hydrate-storage lilac-parser.schema/Store
          :schema $ quote EnumDef
        'RawOpInput $ %{} 'CodeEntry
          :doc "|Closed boundary union accepted by decode-op: either a typed Op or a LilacVal (for boundary validation tests)."
          :code $ quote $ defunion RawOpInput lilac-parser.schema/Op lilac-parser.util/LilacVal
          :schema $ quote UnionDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp lilac-parser.schema/Op reel.typed/Control
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store (:states respo.schema/States) (:content String)
          :schema $ quote StructDef
        'decode-op $ %{} 'CodeEntry
          :code $ quote $ defn decode-op (raw)
            match raw
              (Op op) (Result :ok op)
              _ $ Result :err "|unknown application operation"
          :schema $ quote $ Fn RawOpInput
            -> $ Result Op String
          :tests $ [] $ %{} 'TestEntry (:name |rejects-non-enum)
            :code $ quote $ assert= (Result :err "|unknown application operation") (decode-op |content)
            :tags $ #{} :parser-dispatch
        'decode-storage $ %{} 'CodeEntry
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
        'edn->state-value $ %{} 'CodeEntry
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
          :schema $ quote $ Fn EdnValue (-> respo.schema/StateValue)
        'encode-storage $ %{} 'CodeEntry
          :code $ quote $ defn encode-storage (store)
            let
                seed $ assert-type ({}) (Map EdnValue EdnValue)
                entries $ -> seed
                  assoc (EdnValue :tag |content)
                    EdnValue :string $ :content store
                  assoc (EdnValue :tag |states)
                    state-value->edn $ :states store
              edn:format $ EdnValue :map entries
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
        'state-value->edn $ %{} 'CodeEntry
          :code $ quote $ defn state-value->edn (v)
            match v
              (Bool b) (EdnValue :bool b)
              (Number n) (EdnValue :number n)
              (String s) (EdnValue :string s)
              (Tag t)
                EdnValue :tag $ to-string t
              (Symbol sym)
                EdnValue :symbol $ to-string sym
              (Option opt)
                match opt
                  (:none) (EdnValue :nil)
                  (:some inner) (state-value->edn inner)
              (Map m)
                let
                    init $ assert-type ({}) (Map EdnValue EdnValue)
                  EdnValue :map $ foldl (to-pairs m) init $ fn (acc pair)
                    assoc acc
                      state-value->edn $ &list:nth pair 0
                      state-value->edn $ &list:nth pair 1
              (List xs)
                EdnValue :list $ map xs state-value->edn
              (Set xs)
                let
                    init $ assert-type (#{}) (Set EdnValue)
                  EdnValue :set $ foldl (.to-list xs) init $ fn (acc item)
                    include acc $ state-value->edn item
              (respo.schema/OpaqueValue ov)
                match (try-struct->map ov)
                  (:some m)
                    let
                        init $ assert-type ({}) (Map EdnValue EdnValue)
                      EdnValue :map $ foldl (to-pairs m) init $ fn (acc pair)
                        assoc acc
                          state-value->edn $ respo.schema/state-value $ &list:nth pair 0
                          state-value->edn $ respo.schema/state-value $ &list:nth pair 1
                  (:none) (EdnValue :nil)
              _ $ EdnValue :nil
          :schema $ quote $ Fn respo.schema/StateValue (-> EdnValue) (:open :decode)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states ({}) :content |
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.schema
    'lilac-parser.test $ %{} 'FileEntry
      :defs $ {}
        '*quit-on-failure? $ %{} 'CodeEntry
          :code $ quote $ defref *quit-on-failure? false
          :schema $ quote $ Ref Bool
        'deftest $ %{} 'CodeEntry
          :code $ quote $ defmacro deftest (name & body)
            quasiquote $ defn (~ name) ()
              fn-type $ Fn (-> Unit) (:features :js-ffi :io :state)
              do (~@ body) &unit
          :schema $ quote $ Macro SyntaxSymbol (& Syntax)
            -> $ Definition $ Fn (-> Unit) (:features :io :js-ffi :state)
        'exactly-ok? $ %{} 'CodeEntry
          :code $ quote $ defn exactly-ok? (x)
            match x
              (Map _)
                let
                    m $ lilac-parser.util/require-map x
                  and (lilac-parser.util/ok? m)
                    empty? $ lilac-parser.util/require-list $ lilac-parser.util/require-key m :rest
              _ $ raise "|parser test expects a result map"
          :schema $ quote $ Fn lilac-parser.util/LilacVal (-> Bool)
        'is $ %{} 'CodeEntry
          :code $ quote $ defn is (x) (assert x "|assertion failed")
          :schema $ quote $ Fn Bool (-> Unit)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! () (reset! *quit-on-failure? true) (test-combine) (test-find) (test-interleave) (test-is) (test-many) (test-oneof) (test-optional) (test-or) (test-other-than) (test-preset) (test-replace) (test-some) (test-unicode-range)
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'not-ok? $ %{} 'CodeEntry
          :code $ quote $ defn not-ok? (x)
            match x
              (Map _)
                not $ lilac-parser.util/ok? $ lilac-parser.util/require-map x
              _ $ raise "|parser test expects a result map"
          :schema $ quote $ Fn lilac-parser.util/LilacVal (-> Bool)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (println |TODO)
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'roughly-ok? $ %{} 'CodeEntry
          :code $ quote $ defn roughly-ok? (x)
            match x
              (Map _)
                let
                    m $ lilac-parser.util/require-map x
                  and (lilac-parser.util/ok? m)
                    not $ empty? $ lilac-parser.util/require-list (lilac-parser.util/require-key m :rest)
              _ $ raise "|parser test expects a result map"
          :schema $ quote $ Fn lilac-parser.util/LilacVal (-> Bool)
        'test-combine $ %{} 'CodeEntry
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
                decode-map-as (lilac-parser.util/require-key empty-result :value) (Map String Number)
                {}
              is $ exactly-ok? nonempty-result
              is $ =
                decode-map-as (lilac-parser.util/require-key nonempty-result :value) (Map String Number)
                {} $ |a 1
              is $ exactly-ok? nested-result
              is $ =
                decode-map-as (lilac-parser.util/require-key nested-result :value)
                  Map String $ Map String Number
                {} $ |a $ {}
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-find $ %{} 'CodeEntry
          :code $ quote $ deftest test-find
            testing "|find matches"
              is $ &= 2 $ .len
                lilac-parser.util/require-key
                  find-lilac "|write cumulo and respo" $ or+ $ [] (is+ |cumulo) (is+ |respo)
                  , :result
              is $ &= 1 $ .len
                lilac-parser.util/require-key
                  find-lilac "|write cumulo and phlox" $ or+ $ [] (is+ |cumulo) (is+ |respo)
                  , :result
              is $ &= 0 $ .len
                lilac-parser.util/require-key
                  find-lilac "|write cumulo and phlox" $ or+ $ [] (is+ |cirru) (is+ |respo)
                  , :result
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-interleave $ %{} 'CodeEntry
          :code $ quote $ deftest test-interleave
            testing "|repeat xy" $ is $ exactly-ok?
              parse-lilac |xy $ interleave+ (is+ |x) (is+ |y)
            testing "|repeat xy of 3" $ is $ exactly-ok?
              parse-lilac |xyx $ interleave+ (is+ |x) (is+ |y)
            testing "|repeat xy of 4" $ is $ exactly-ok?
              parse-lilac |xyxy $ interleave+ (is+ |x) (is+ |y)
            testing "|repeat xy wrong" $ is $ not-ok?
              parse-lilac |yxy $ interleave+ (is+ |x) (is+ |y)
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-is $ %{} 'CodeEntry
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
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-many $ %{} 'CodeEntry
          :code $ quote $ deftest test-many
            testing "|an x" $ is $ exactly-ok?
              parse-lilac |x $ many+ $ is+ |x
            testing "|two xs" $ is $ exactly-ok?
              parse-lilac |xx $ many+ $ is+ |x
            testing "|many xs" $ is $ exactly-ok?
              parse-lilac |xxx $ many+ $ is+ |x
            testing "|contains many xs" $ is $ roughly-ok?
              parse-lilac |xxxy $ many+ $ is+ |x
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-oneof $ %{} 'CodeEntry
          :code $ quote $ deftest test-oneof
            testing "|x/y/z is one of xyz"
              is $ exactly-ok? $ parse-lilac |x (one-of+ |xyz)
              is $ exactly-ok? $ parse-lilac |y (one-of+ |xyz)
              is $ exactly-ok? $ parse-lilac |z (one-of+ |xyz)
            testing "|w is not one of xyz" $ is $ not-ok?
              parse-lilac |w $ one-of+ |xyz
            testing "|xy has one of xyz" $ is $ roughly-ok?
              parse-lilac |xy $ one-of+ |xyz
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-optional $ %{} 'CodeEntry
          :code $ quote $ deftest test-optional
            testing "|optional x" $ is $ exactly-ok?
              parse-lilac |x $ optional+ $ is+ |x
            testing "|optional nil x" $ is $ exactly-ok?
              parse-lilac | $ optional+ $ is+ |x
            testing "|x for optional y" $ is $ roughly-ok?
              parse-lilac |x $ optional+ $ is+ |y
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-or $ %{} 'CodeEntry
          :code $ quote $ deftest test-or
            testing "|x or y" $ is $ exactly-ok?
              parse-lilac |x $ or+ $ [] (is+ |x) (is+ |y)
            testing "|x or y" $ is $ exactly-ok?
              parse-lilac |y $ or+ $ [] (is+ |x) (is+ |y)
            testing "|z is x or y" $ is $ not-ok?
              parse-lilac |z $ or+ $ [] (is+ |x) (is+ |y)
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-other-than $ %{} 'CodeEntry
          :code $ quote $ deftest test-other-than
            testing "|other than abc" $ is $ exactly-ok?
              parse-lilac |x $ other-than+ |abc
            testing "|contains text other than abc" $ is $ roughly-ok?
              parse-lilac |xy $ other-than+ |abc
            testing "|a is in abc" $ is $ not-ok?
              parse-lilac |a $ other-than+ |abc
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-preset $ %{} 'CodeEntry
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
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-replace $ %{} 'CodeEntry
          :code $ quote $ deftest test-replace
            testing "|replaced content"
              let
                  report $ replace-lilac "|cumulo project"
                    or+ $ [] (is+ |cumulo) (is+ |respo)
                    fn (x) |my
                is $ match (lilac-parser.util/require-key report :result)
                  (String text) (&= "|my project" text)
                  (List _) false
                is $ match (lilac-parser.util/require-key report :attempts)
                  (String _) false
                  (List attempts)
                    and
                      = 9 $ .len attempts
                      match (destruct-list attempts)
                        (:none) false
                        (:some head _) (lilac-parser.util/ok? head)
              is $ match
                lilac-parser.util/require-key
                  replace-lilac "|respo project"
                    or+ $ [] (is+ |cumulo) (is+ |respo)
                    fn (x) |my
                  , :result
                (String text) (&= "|my project" text)
                (List _attempts) false
              is $ match
                lilac-parser.util/require-key
                  replace-lilac "|phlox project"
                    or+ $ [] (is+ |cumulo) (is+ |respo)
                    fn (x) |my
                  , :result
                (String text) (&= "|phlox project" text)
                (List _attempts) false
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-some $ %{} 'CodeEntry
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
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'test-unicode-range $ %{} 'CodeEntry
          :code $ quote $ deftest test-unicode-range
            testing "|parse by unicode"
              is $ exactly-ok? $ parse-lilac |a (unicode-range+ 97 122)
              is $ exactly-ok? $ parse-lilac |z (unicode-range+ 97 122)
              is $ not-ok? $ parse-lilac |A (unicode-range+ 97 122)
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'testing $ %{} 'CodeEntry
          :code $ quote $ defmacro testing (title & checks)
            quasiquote $ do (~@ checks) &unit
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr Unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.test $ :require
          lilac-parser.core :refer $ parse-lilac defparser many+ is+ interleave+ some+ one-of+ combine+ optional+ other-than+ or+ unicode-range+ replace-lilac find-lilac
          lilac-parser.preset :refer $ lilac-digit lilac-alphabet lilac-comma-space lilac-chinese-char
          lilac-parser.demo.json :refer $ object-parser+
    'lilac-parser.updater $ %{} 'FileEntry
      :defs $ {}
        'checked-state-tree $ %{} 'CodeEntry
          :code $ quote $ defn checked-state-tree (raw)
            match raw
              (Map m) m
              _ $ raise "|expected map for state tree"
          :schema $ quote $ Fn respo.schema/StateValue (-> respo.schema/States)
        'updater $ %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                struct-with store $ :states $ checked-state-tree
                  respo.cursor/update-state-tree (:states store) cursor s
              (:content c)
                struct-with store $ :content c
              (:hydrate-storage d) d
              _ store
          :schema $ quote $ Fn lilac-parser.schema/Store lilac-parser.schema/Op String Number (-> lilac-parser.schema/Store) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.updater $ :require
          respo.cursor :refer $ update-states
    'lilac-parser.util $ %{} 'FileEntry
      :defs $ {}
        'LilacKey $ %{} 'CodeEntry
          :doc "|Closed key union for maps inside Lilac parser rules, results, and parsed data (Tag keys for rules/results, String keys for parsed maps such as JSON objects)."
          :code $ quote $ defunion LilacKey Tag String
          :schema $ quote UnionDef
        'LilacVal $ %{} 'CodeEntry
          :doc "|Closed value union for Lilac parser rules, parse results, tokens, and transform functions. Zero runtime wrapper; preserves plain Calcit values and Cirru EDN compatibility."
          :code $ quote $ defunion LilacVal Bool Number String Tag Symbol (Set String) (List LilacVal) (Map LilacKey LilacVal) (Option LilacVal) EdnValue
            Fn LilacVal (-> LilacVal) (:features :io :state)
          :schema $ quote UnionDef
        'all-tag-keys? $ %{} 'CodeEntry
          :code $ quote $ defn all-tag-keys? (m)
            match m
              (Map raw)
                loop
                    ks $ .to-list $ keys raw
                  match (destruct-list ks)
                    (:none) true
                    (:some k rest-ks)
                      match k
                        (Tag _) (recur rest-ks)
                        (String _) false
              _ false
          :schema $ quote $ Fn LilacVal (-> Bool)
        'apply-transform $ %{} 'CodeEntry
          :doc "|Applies a rule's :transform to a matched value: None keeps the value, a function is called with it, anything else raises."
          :code $ quote $ defn apply-transform (f value)
            match f
              (Fn g) (g value)
              (Option opt)
                match opt
                  (:none) value
                  (:some _)
                    raise $ str "|lilac rule :transform expects a function, got " $ to-lispy-string f
              _ $ raise $ str "|lilac rule :transform expects a function, got " (val->str f)
          :schema $ quote $ Fn LilacVal LilacVal (-> LilacVal) (:features :io :state)
        'as-option $ %{} 'CodeEntry
          :code $ quote $ defn as-option (v)
            match v
              (Option opt) opt
              _ None
          :schema $ quote $ Fn LilacVal
            -> $ Option LilacVal
        'as-tag $ %{} 'CodeEntry
          :code $ quote $ defn as-tag (v)
            match v
              (Tag t) (Some t)
              _ None
          :schema $ quote $ Fn LilacVal
            -> $ Option Tag
        'call-fn-0 $ %{} 'CodeEntry
          :code $ quote $ defn call-fn-0 (f)
            match f
              (Fn g)
                g $ []
              _ $ raise "|expected a function"
          :schema $ quote $ Fn LilacVal (-> LilacVal) (:features :io :state)
        'call-fn-1 $ %{} 'CodeEntry
          :code $ quote $ defn call-fn-1 (f a)
            match f
              (Fn g) (g a)
              _ $ raise "|expected a function"
          :schema $ quote $ Fn LilacVal LilacVal (-> LilacVal) (:features :io :state)
        'call-fn-2 $ %{} 'CodeEntry
          :code $ quote $ defn call-fn-2 (f a b)
            match f
              (Fn g)
                g $ [] a b
              _ $ raise "|expected a function"
          :schema $ quote $ Fn LilacVal LilacVal LilacVal (-> LilacVal) (:features :io :state)
        'call-fn-3 $ %{} 'CodeEntry
          :code $ quote $ defn call-fn-3 (f a b c)
            match f
              (Fn g)
                g $ [] a b c
              _ $ raise "|expected a function"
          :schema $ quote $ Fn LilacVal LilacVal LilacVal LilacVal (-> LilacVal) (:features :io :state)
        'call-fn-4 $ %{} 'CodeEntry
          :code $ quote $ defn call-fn-4 (f a b c d)
            match f
              (Fn g)
                g $ [] a b c d
              _ $ raise "|expected a function"
          :schema $ quote $ Fn LilacVal LilacVal LilacVal LilacVal LilacVal (-> LilacVal) (:features :io :state)
        'get-field $ %{} 'CodeEntry
          :doc "|Looks up an optional field without conflating a missing key with a stored nil."
          :code $ quote $ defn get-field (data key) (get data key)
          :schema $ quote $ Fn (Map K V) K
            -> $ Option V
            :generics K V
        'get-str $ %{} 'CodeEntry
          :code $ quote $ defn get-str (node k default)
            match (get-field node k)
              (:some v) (val->str v)
              (:none) default
          :schema $ quote $ Fn (Map Tag LilacVal) Tag String (-> String)
        'input-list $ %{} 'CodeEntry
          :code $ quote $ defn input-list (content)
            match content
              (String s) (split s |)
              (List xs) xs
              _ $ raise "|expects content in list or string"
          :schema $ quote $ Fn LilacVal
            -> $ List LilacVal
        'is-fn? $ %{} 'CodeEntry
          :code $ quote $ defn is-fn? (v)
            match v
              (Fn _) true
              _ false
          :schema $ quote $ Fn LilacVal (-> Bool)
        'legacy-truthy? $ %{} 'CodeEntry
          :code $ quote $ defn legacy-truthy? (value)
            if (&= value false) false $ not $ &= value &unit
          :schema $ quote $ Fn T (-> Bool) (:generics T)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-values)
            :code $ quote $ do
              assert= false $ legacy-truthy? &unit
              assert= false $ legacy-truthy? false
              assert= true $ legacy-truthy? true
              assert= true $ legacy-truthy? 0
              assert= true $ legacy-truthy? |
              , &unit
        'ok? $ %{} 'CodeEntry
          :code $ quote $ defn ok? (node)
            match (get-field node :ok?)
              (:some v)
                match v
                  (Bool b) b
                  _ true
              (:none) false
          :schema $ quote $ Fn (Map Tag LilacVal) (-> Bool)
        'require-key $ %{} 'CodeEntry
          :doc "|Value stored under key, which may itself be nil; raises with the key when the key is missing."
          :code $ quote $ defn require-key (data key)
            match (get data key)
              (:some value) value
              (:none)
                raise $ str "|[lilac-parser] missing key " key
          :schema $ quote $ Fn (Map K V) K (-> V) (:generics K V)
        'require-list $ %{} 'CodeEntry
          :code $ quote $ defn require-list (value)
            match value
              (List xs) xs
              _ $ raise "|parser expects a list"
          :schema $ quote $ Fn LilacVal
            -> $ List LilacVal
        'require-map $ %{} 'CodeEntry
          :doc "|Checks that value is a Tag-keyed map and returns it; raises \"parser expects a map\" otherwise."
          :code $ quote $ defn require-map (value)
            match value
              (Map raw)
                foldl (to-pairs raw)
                  assert-type ({}) (Map Tag LilacVal)
                  fn (acc pair)
                    let[] (k v) pair $ match k
                      (Tag tag-k) (assoc acc tag-k v)
                      (String _) (raise "|parser expects a map")
              _ $ raise "|parser expects a map"
          :schema $ quote $ Fn LilacVal
            -> $ Map Tag LilacVal
        'seq-strip-beginning $ %{} 'CodeEntry
          :doc "|Returns (Option :some rest) when xs starts with ys, otherwise (Option :none)."
          :code $ quote $ defn seq-strip-beginning (xs ys)
            match (destruct-list ys)
              (:none) (Some xs)
              (:some y0 yss)
                match (destruct-list xs)
                  (:none) None
                  (:some x0 xss)
                    if (&= x0 y0) (recur xss yss) None
          :schema $ quote $ Fn (List T) (List U)
            -> $ Option $ List T
            :generics T U
        'to-any $ %{} 'CodeEntry
          :doc "|Identity helper retained for backward compatibility; accepts any LilacVal directly without unsafe coercion."
          :code $ quote $ defn to-any (x) x
          :schema $ quote $ Fn LilacVal (-> LilacVal)
        'to-any-map $ %{} 'CodeEntry
          :doc "|Identity helper retained for backward compatibility; accepts a Tag-keyed LilacVal map without unsafe coercion."
          :code $ quote $ defn to-any-map (m) m
          :schema $ quote $ Fn (Map Tag LilacVal)
            -> $ Map Tag LilacVal
        'val->str $ %{} 'CodeEntry
          :doc "|Formats a LilacVal scalar or compound value as a String."
          :code $ quote $ defn val->str (v)
            match v
              (String s) s
              (Tag t) (str t)
              (Bool b) (str b)
              (Number n) (str n)
              (Symbol sym) (str sym)
              _ $ to-lispy-string v
          :schema $ quote $ Fn LilacVal (-> String)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns lilac-parser.util
