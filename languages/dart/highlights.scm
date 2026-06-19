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

; Types
(type_identifier) @type

; Functions and methods
(function_signature name: (identifier) @function)
(method_signature name: (identifier) @function.method)
(constructor_signature name: (identifier) @constructor)

; Function/method calls
(invocation_expression
  function: (identifier) @function.call)
(invocation_expression
  function: (selector
    (identifier) @function.method.call))

; Annotations (@override, @required, @deprecated, etc.)
(annotation "@" @attribute (identifier) @attribute)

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
