; See runtime/queries/ecma/README.md for more info.

; inherits: ecma,_typescript

; Names introduced by declarations, not references to them.
(class_declaration name: (type_identifier) @declaration)
(abstract_class_declaration name: (type_identifier) @declaration)
(interface_declaration name: (type_identifier) @declaration)
(type_alias_declaration name: (type_identifier) @declaration)
(enum_declaration name: (identifier) @declaration)
(function_declaration name: (identifier) @declaration)
(generator_function_declaration name: (identifier) @declaration)
(function_signature name: (identifier) @declaration)
(method_definition name: [(property_identifier) (private_property_identifier)] @declaration)
(method_signature name: (property_identifier) @declaration)
(abstract_method_signature name: (property_identifier) @declaration)
(variable_declarator name: (identifier) @declaration value: [(function) (arrow_function)])

; Highlight decorator names without changing their arguments.
(decorator "@" @attribute)
(decorator (identifier) @attribute)
(decorator (member_expression) @attribute)
(decorator (call_expression function: [(identifier) (member_expression)] @attribute))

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
