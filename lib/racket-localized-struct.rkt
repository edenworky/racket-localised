#lang racket
(require racket/syntax
         racket-localized-registry)

;; Macro to define localized structs with aliasing predicates/accessors across locales

(define-syntax (define-struct-loc stx)
  (syntax-parse stx
    [(_ (struct-name:id fields:id ...) #:locale locale:id)
     #:with canonical-name (syntax-e #'struct-name)
     #:with locale-name (syntax-e #'locale)
     ;; Register canonical struct & fields
     (begin-for-syntax
       (register-struct-alias canonical-name locale-name canonical-name)
       (for ([field (syntax->list #'(fields ...))])
         (register-field-alias canonical-name (syntax-e field) locale-name (syntax-e field))))
     ;; Expand to define-struct with canonical names
     ;; Then generate aliases for other locales from registry
     (with-syntax ([(aliases ...)
                    (for/list ([other-locale (in-list (locales-for-struct canonical-name))]
                               #:when (not (equal? other-locale locale-name)))
                      (define other-struct-name (struct-name-for-locale canonical-name other-locale))
                      (define alias-pred-name (datum->syntax stx (string->symbol (format "~a?" other-struct-name))))
                      (define orig-pred-name (datum->syntax stx (string->symbol (format "~a?" canonical-name))))
                      (define alias-accessors
                        (for/list ([field (syntax->list #'(fields ...))])
                          (define orig-acc (datum->syntax stx (string->symbol (format "~a-~a" canonical-name (syntax-e field)))))
                          (define alias-field-name (field-name-for-locale canonical-name (syntax-e field) other-locale))
                          (define alias-acc (datum->syntax stx (string->symbol (format "~a-~a" other-struct-name alias-field-name))))
                          #`(define alias-acc orig-acc)))
                      #`(begin
                          (define alias-pred-name orig-pred-name)
                          alias-accessors)))]
       #'(begin
           (define-struct struct-name (fields ...))
           aliases ...))]
    [_ (raise-syntax-error #f "Invalid define-struct-loc usage" stx)]))

(provide define-struct-loc)
