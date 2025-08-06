#lang racket

(require racket/file
         racket/path
         json
         "alias-registry.rkt")

(provide
  create-locale
  register-aliases-for
  export-aliases-to-json
  import-aliases-from-json)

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
