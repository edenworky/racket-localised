#lang racket
(require "alias-registry.rkt")

;; Simplified macro to define localized structs
;; This version focuses on registering the struct in the alias registry
;; and defining it normally. Cross-locale aliasing would require a more
;; sophisticated approach involving compile-time code generation.

(define-syntax (define-struct-loc stx)
  (syntax-case stx ()
    [(_ (struct-name fields ...) #:locale locale)
     #'(begin
         ;; Define the struct normally
         (define-struct struct-name (fields ...))
         
         ;; Register this struct and fields in the alias registry
         (register-struct-with-fields 'struct-name '(fields ...) 'locale))]
    
    [(_ struct-name (fields ...) #:locale locale)
     #'(define-struct-loc (struct-name fields ...) #:locale locale)]
    
    [_
     (raise-syntax-error #f "Invalid define-struct-loc usage. Expected: (define-struct-loc (name field ...) #:locale locale) or (define-struct-loc name (field ...) #:locale locale)" stx)]))

;; Alias for shorter syntax
(define-syntax (struct-loc stx)
  (syntax-case stx ()
    [(_ args ...)
     #'(define-struct-loc args ...)]))

(provide define-struct-loc struct-loc)
