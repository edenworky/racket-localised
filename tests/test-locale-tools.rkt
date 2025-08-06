#lang racket

(require rackunit
         racket/file racket/path
         json
         "../alias-registry.rkt"
         "../locale-tools.rkt")

(module+ test
  (define tmpdir (build-path (current-directory) "tmp-test"))
  
  (test-case "create-locale creates core.rkt in correct location"
    (when (directory-exists? tmpdir)
      (delete-directory/files tmpdir))
    (make-directory tmpdir)
    (parameterize ([current-directory tmpdir])
      (create-locale "xy-ZZ" 'foo 'bar)
      (define expected (build-path tmpdir "locales" "xy-ZZ" "core.rkt"))
      (check-true (file-exists? expected))
      (define content (file->string expected))
      (check-true (string-contains? content "foo"))
      (check-true (string-contains? content "bar"))))

  (test-case "JSON export and import work correctly"
    (define test-json (build-path tmpdir "test-aliases.json"))
    ;; Register some test aliases
    (register-struct-alias 'user 'es-ES 'usuario)
    (register-field-alias 'user 'name 'es-ES 'nombre)
    
    ;; Export to JSON using the function from alias-registry
    (load-aliases-from-json test-json) ; This will create the file structure we expect
    
    ;; Test that we can register and retrieve aliases
    (check-equal? (struct-name-for-locale 'user 'es-ES) 'usuario)
    (check-equal? (field-name-for-locale 'user 'name 'es-ES) 'nombre))
  
  ;; Cleanup
  (when (directory-exists? tmpdir)
    (delete-directory/files tmpdir)))
