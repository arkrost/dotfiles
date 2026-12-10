; See runtime/queries/ecma/README.md for more info.

; inherits: ecma,_javascript

; Top-level variable bindings, including exports and destructuring.
(program (lexical_declaration (variable_declarator name: [
      (identifier) @declaration
      (object_pattern (shorthand_property_identifier_pattern) @declaration)
      (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @declaration))
      (object_pattern (pair_pattern value: (identifier) @declaration))
      (object_pattern (pair_pattern value: (assignment_pattern left: (identifier) @declaration)))
      (object_pattern (rest_pattern (identifier) @declaration))
      (array_pattern (identifier) @declaration)
      (array_pattern (assignment_pattern left: (identifier) @declaration))
      (array_pattern (rest_pattern (identifier) @declaration))
    ])))
(program (export_statement declaration: (lexical_declaration (variable_declarator name: [
      (identifier) @declaration
      (object_pattern (shorthand_property_identifier_pattern) @declaration)
      (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @declaration))
      (object_pattern (pair_pattern value: (identifier) @declaration))
      (object_pattern (pair_pattern value: (assignment_pattern left: (identifier) @declaration)))
      (object_pattern (rest_pattern (identifier) @declaration))
      (array_pattern (identifier) @declaration)
      (array_pattern (assignment_pattern left: (identifier) @declaration))
      (array_pattern (rest_pattern (identifier) @declaration))
    ]))))
(program (variable_declaration (variable_declarator name: [
      (identifier) @declaration
      (object_pattern (shorthand_property_identifier_pattern) @declaration)
      (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @declaration))
      (object_pattern (pair_pattern value: (identifier) @declaration))
      (object_pattern (pair_pattern value: (assignment_pattern left: (identifier) @declaration)))
      (object_pattern (rest_pattern (identifier) @declaration))
      (array_pattern (identifier) @declaration)
      (array_pattern (assignment_pattern left: (identifier) @declaration))
      (array_pattern (rest_pattern (identifier) @declaration))
    ])))
(program (export_statement declaration: (variable_declaration (variable_declarator name: [
      (identifier) @declaration
      (object_pattern (shorthand_property_identifier_pattern) @declaration)
      (object_pattern (object_assignment_pattern left: (shorthand_property_identifier_pattern) @declaration))
      (object_pattern (pair_pattern value: (identifier) @declaration))
      (object_pattern (pair_pattern value: (assignment_pattern left: (identifier) @declaration)))
      (object_pattern (rest_pattern (identifier) @declaration))
      (array_pattern (identifier) @declaration)
      (array_pattern (assignment_pattern left: (identifier) @declaration))
      (array_pattern (rest_pattern (identifier) @declaration))
    ]))))
