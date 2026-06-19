; Keywords — control flow
[
  "if" "else" "switch" "case" "default" "when"
] @keyword.conditional

[
  "for" "while" "do" "in"
] @keyword.repeat

[
  "return" "yield" "break" "continue"
] @keyword.return

[
  "try" "catch" "finally" "throw" "rethrow" "on"
] @keyword.exception

; Keywords — declarations
[
  "class" "abstract" "extends" "implements" "mixin" "with"
  "enum" "extension"
] @keyword.type

[
  "import" "export" "library" "part" "show" "hide" "as" "deferred"
] @keyword.import

[
  "const" "final" "var" "late" "required"
  "static" "covariant" "external" "factory"
  "get" "set" "operator"
  "async" "await" "sync" "new" "this" "super"
] @keyword

"void" @type.builtin

; Built-in constants
["null" "true" "false"] @constant.builtin

; Functions and methods
(function_signature name: (identifier) @function)
(constructor_signature name: (identifier) @constructor)

; Annotations (@override, @required, @deprecated, etc.)
(annotation name: (identifier) @attribute)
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

; Operators
[
  "=>" "??" "?." ".." "?" "!" "~"
  "==" "!=" "<" ">" "<=" ">="
  "&&" "||"
  "+" "-" "*" "/" "%" "~/"
  "&" "|" "^" "<<" ">>" ">>>"
  "=" "+=" "-=" "*=" "/=" "~/=" "%=" "??="
  "..." "...?"
] @operator

; Punctuation
["(" ")" "[" "]" "{" "}"] @punctuation.bracket
["." "," ";" ":"] @punctuation.delimiter

; TODO Sprint 2: add @variable, @variable.parameter, @constant for const declarations
