;; extends

((call_expression
   function: (identifier) @_name
   arguments: (template_string) @injection.content)
 (#eq? @_name "css")
 (#set! injection.language "css")
 (#set! injection.include-children))
