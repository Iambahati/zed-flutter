; Keywords — control flow
[
  "if" "else" "switch" "case" "default" "when"
] @keyword.conditional

[
  "for" "while" "do" "in"
] @keyword.repeat

[
  "return" "yield" (break_builtin) "continue"
] @keyword.return

[
  "try" "catch" "finally" "throw" (rethrow_builtin) "on"
] @keyword.exception

; Keywords — declarations
[
  "class" "abstract" "extends" "implements" "mixin" "with"
  "enum" "extension" "sealed" "base" "interface"
] @keyword.type

[
  "import" "export" "library" "part" "show" "hide" "as" "deferred"
] @keyword.import

[
  (const_builtin) "final" "var" "late" "required"
  "static" "covariant" "external" "factory"
  "get" "set" "operator"
  "async" "await" "sync*" "new" "is" "super"
] @keyword

; Built-in types and constants
(void_type) @type.builtin
(null_literal) @constant.builtin
(true) @boolean
(false) @boolean

; Types
(type_identifier) @type
(class_definition name: (identifier) @type)

; Functions and methods
(function_signature name: (identifier) @function)
(constructor_signature name: (identifier) @constructor)

; Annotations (@override, @required, @deprecated, etc.)
(annotation
  "@" @attribute
  name: (identifier) @attribute)
(annotation name: (scoped_identifier) @attribute)

; String literals
(string_literal) @string

; Number literals
(decimal_integer_literal) @number
(hex_integer_literal) @number
(decimal_floating_point_literal) @number.float

; Comments
(comment) @comment
(documentation_comment) @comment.documentation

; Operators — use same patterns as grammar's own highlights.scm
[
  "@"
  "=>"
  ".."
  "??"
  "=="
  "?"
  ":"
  "&&"
  "%"
  "<"
  ">"
  "="
  ">="
  "<="
  "||"
  "~/"
  (increment_operator)
  (is_operator)
  (prefix_operator)
  (equality_operator)
  (additive_operator)
] @operator

; Punctuation
["(" ")" "[" "]" "{" "}"] @punctuation.bracket
["." "," ";" ":"] @punctuation.delimiter
