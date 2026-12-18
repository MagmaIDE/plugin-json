# Pure-Janet JetBrains-style language intelligence for json.

(def- json-keywords ["true" "false" "null"])
(def- json-stdlib ["\"name\"" "\"version\"" "\"description\"" "\"scripts\"" "\"dependencies\""])
(def- json-symbol-rules [["\"" "variable"]])
(def- json-import-prefixes [])

(def- json-valid-inspection
  {:id "json.valid"
   :severity "error"
   :check (fn [buf _ _]
            (def text (buffer/slice buf 0 (buffer/len buf)))
            (if (= (length (string/trim text)) 0)
              @[]
              (try
                (do (json/decode text) @[])
                ([err] [[1 0 1 1 (string err)]]))))})
(lang-intel/define "json"
  {:keywords json-keywords
    :completions (janet-intel/context-completions "json" json-stdlib)
    :formatter (fn [text &] (janet-format/json text {:indent 2}))
    :analyze (fn [buf path text]
               (janet-intel/analyze-text "json" buf path text json-symbol-rules json-import-prefixes))
    :hover (janet-intel/hover-with-ast "json")
    :inspections [(janet-intel/todo-inspection "json")
                  (janet-intel/trailing-ws-inspection "json") json-valid-inspection]
    :intentions [(janet-intel/flip-eq-intention "json")
                 (janet-intel/doc-comment-intention "json" "//")]})
