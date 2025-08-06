#lang racket

(require racket/file
         racket/path
         json
         "alias-registry.rkt")

(provide
  create-locale
  register-aliases-for
  export-aliases-to-json
  import-aliases-from-json
  generate-extension-package)

;; ----------------------------
;; Register aliases for a canonical symbol
;; ----------------------------

(define (register-aliases-for canonical-symbol lang-tag aliases)
  ;; aliases: a list of alternative names in that locale
  (for-each
   (λ (alias)
     (register-struct-alias canonical-symbol lang-tag alias))
   aliases))

;; ----------------------------
;; Create a new locale directory with core.rkt
;; ----------------------------

(define (create-locale lang-tag define-name define-values-name)
  (define base-dir (build-path (current-directory) "locales"))
  (define locale-dir (build-path base-dir lang-tag))
  (unless (directory-exists? locale-dir)
    (make-directory* locale-dir))
  (define core-file (build-path locale-dir "core.rkt"))
  (when (file-exists? core-file)
    (printf "Warning: core.rkt for locale '~a' already exists.\n" lang-tag))
  (unless (file-exists? core-file)
    (call-with-output-file core-file
      (lambda (out)
        (fprintf out "#lang racket\n(require \"../../lib/racket-localised.rkt\")\n\n")
        (fprintf out "(provide ~a ~a)\n\n" define-name define-values-name)
        (fprintf out "(define ~a define-loc)\n" define-name)
        (fprintf out "(define ~a define-values-loc)\n" define-values-name)))
    (printf "Created locale '~a' with core.rkt\n" lang-tag)))

;; ----------------------------
;; Export aliases to JSON
;; ----------------------------

(define (export-aliases-to-json output-path)
  (define struct-data
    (for/hash ([canonical (in-hash-keys struct-name-registry)])
      (values (symbol->string canonical)
              (for/hash ([locale (in-hash-keys (hash-ref struct-name-registry canonical))])
                (values (symbol->string locale)
                        (symbol->string (hash-ref (hash-ref struct-name-registry canonical) locale)))))))
  
  (define field-data
    (for/hash ([canonical (in-hash-keys struct-field-registry)])
      (values (symbol->string canonical)
              (for/hash ([field (in-hash-keys (hash-ref struct-field-registry canonical))])
                (values (symbol->string field)
                        (for/hash ([locale (in-hash-keys (hash-ref (hash-ref struct-field-registry canonical) field))])
                          (values (symbol->string locale)
                                  (symbol->string (hash-ref (hash-ref (hash-ref struct-field-registry canonical) field) locale)))))))))
  
  (define data (hash "structs" struct-data "fields" field-data))
  (call-with-output-file output-path
    (λ (out) (write-json data out))
    #:exists 'replace)
  (printf "Aliases exported to ~a\n" output-path))

;; ----------------------------
;; Import aliases from JSON
;; ----------------------------

(define (import-aliases-from-json input-path)
  (load-aliases-from-json input-path)
  (printf "Aliases imported from ~a\n" input-path))

;; ----------------------------
;; Generate extension package for existing library
;; ----------------------------

(define (generate-extension-package original-package locale)
  (define package-name (format "~a-~a" original-package locale))
  (printf "Generating extension package: ~a\n" package-name)
  
  ;; Create directory structure
  (make-directory* package-name)
  (make-directory* (build-path package-name "examples"))
  (make-directory* (build-path package-name "tests"))
  (make-directory* (build-path package-name "docs"))
  
  ;; Generate info.rkt
  (call-with-output-file (build-path package-name "info.rkt")
    (λ (out)
      (fprintf out "#lang info\n\n")
      (fprintf out "(define collection \"~a\")\n" package-name)
      (fprintf out "(define deps '(\"base\" \"~a\" \"racket-localised\"))\n" original-package)
      (fprintf out "(define build-deps '(\"scribble-lib\" \"racket-doc\"))\n")
      (fprintf out "(define pkg-desc \"~a localization for ~a\")\n" locale original-package)
      (fprintf out "(define version \"1.0\")\n")
      (fprintf out "(define pkg-authors '(\"Your Name\"))\n\n")
      (fprintf out ";; Extension metadata\n")
      (fprintf out "(define extends-package \"~a\")\n" original-package)
      (fprintf out "(define target-locale \"~a\")\n" locale)
      (fprintf out "(define localization-framework \"racket-localised\")\n"))
    #:exists 'replace)
  
  ;; Generate main.rkt template
  (call-with-output-file (build-path package-name "main.rkt")
    (λ (out)
      (fprintf out "#lang racket\n\n")
      (fprintf out ";; ~a localization for ~a\n" locale original-package)
      (fprintf out "(require racket-localised/locales/~a/core\n" locale)
      (fprintf out "         racket-localised/alias-registry\n")
      (fprintf out "         ~a)\n\n" original-package)
      (fprintf out ";; TODO: Register function aliases\n")
      (fprintf out ";; Example:\n")
      (fprintf out ";; (register-function-alias 'original-function '~a 'localized-function)\n\n" locale)
      (fprintf out ";; TODO: Provide localized aliases\n")
      (fprintf out ";; (provide localized-function\n")
      (fprintf out ";;          ;; Re-export originals for compatibility\n")
      (fprintf out ";;          (all-from-out ~a))\n\n" original-package)
      (fprintf out ";; TODO: Define localized function aliases\n")
      (fprintf out ";; (define localized-function original-function)\n"))
    #:exists 'replace)
  
  ;; Generate example
  (call-with-output-file (build-path package-name "examples" "basic-usage.rkt")
    (λ (out)
      (fprintf out "#lang racket\n\n")
      (fprintf out ";; Example usage of ~a in ~a\n" original-package locale)
      (fprintf out "(require \"../main.rkt\")\n\n")
      (fprintf out ";; TODO: Add examples using localized functions\n")
      (fprintf out "(printf \"~a extension for ~a loaded successfully!\\n\")\n" locale original-package))
    #:exists 'replace)
  
  ;; Generate test
  (call-with-output-file (build-path package-name "tests" (format "test-~a.rkt" locale))
    (λ (out)
      (fprintf out "#lang racket\n\n")
      (fprintf out "(require rackunit\n")
      (fprintf out "         \"../main.rkt\")\n\n")
      (fprintf out "(printf \"=== Testing ~a localization ===\\n\")\n\n" locale)
      (fprintf out ";; TODO: Add tests for localized functions\n")
      (fprintf out "(test-case \"Basic functionality\"\n")
      (fprintf out "  ;; Add your tests here\n")
      (fprintf out "  (check-true #t \"Placeholder test\"))\n\n")
      (fprintf out "(printf \"All tests passed!\\n\")\n"))
    #:exists 'replace)
  
  ;; Generate README
  (call-with-output-file (build-path package-name "docs" "README.md")
    (λ (out)
      (fprintf out "# ~a\n\n" package-name)
      (fprintf out "~a localization for Racket's `~a` package.\n\n" locale original-package)
      (fprintf out "## Installation\n\n")
      (fprintf out "```bash\n")
      (fprintf out "raco pkg install ~a\n" package-name)
      (fprintf out "```\n\n")
      (fprintf out "## Usage\n\n")
      (fprintf out "```racket\n")
      (fprintf out "#lang racket\n")
      (fprintf out "(require ~a)\n\n" package-name)
      (fprintf out ";; TODO: Add usage examples\n")
      (fprintf out "```\n\n")
      (fprintf out "## Function Reference\n\n")
      (fprintf out "| English | ~a | Description |\n" locale)
      (fprintf out "|---------|~a|-------------|\n" (make-string (string-length locale) #\-))
      (fprintf out "| `original-function` | `localized-function` | TODO: Add description |\n\n")
      (fprintf out "## Contributing\n\n")
      (fprintf out "Contributions are welcome! Please see the main racket-localised project for guidelines.\n"))
    #:exists 'replace)
  
  (printf "Extension package ~a generated successfully!\n" package-name)
  (printf "\nNext steps:\n")
  (printf "1. cd ~a\n" package-name)
  (printf "2. Edit main.rkt to add your function aliases\n")
  (printf "3. Add examples in examples/basic-usage.rkt\n")
  (printf "4. Add tests in tests/test-~a.rkt\n" locale)
  (printf "5. Update docs/README.md with your function reference\n")
  (printf "6. Test with: racket tests/test-~a.rkt\n" locale)
  (printf "7. Publish with: raco pkg install\n"))
