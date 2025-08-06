#lang racket
(require racket/match
         "alias-registry.rkt"
         (for-syntax racket/base
                     "alias-registry.rkt"))

;; Localized match: supports pattern aliases across locales
;; Syntax: (localised-match locale expr [pattern body] ...)
(define-syntax (localised-match stx)
  (syntax-case stx ()
    [(_ locale expr [pattern body] ...)
     (let ([loc (syntax-e #'locale)])
       
       ;; Transform patterns: map localized struct names and field names back to canonical for matching
       (define (transform-pattern p)
         (syntax-case p ()
           [(struct-name field-patterns ...)
            (identifier? #'struct-name)
            (let ([struct-id (syntax-e #'struct-name)])
              ;; Try to find canonical struct name for this localized name
              (define canonical-struct
                (for/first ([canonical (in-hash-keys struct-name-registry)]
                            #:when (equal? (struct-name-for-locale canonical loc) struct-id))
                  canonical))
              (if canonical-struct
                  ;; Transform to canonical struct name and field names
                  (let ([canonical-struct-id (datum->syntax #'struct-name canonical-struct)]
                        [transformed-fields
                         (for/list ([field-pat (syntax->list #'(field-patterns ...))])
                           (syntax-case field-pat ()
                             [field-id
                              (identifier? #'field-id)
                              (let ([field-name (syntax-e #'field-id)])
                                ;; Find canonical field name
                                (define canonical-field
                                  (for/first ([cf (hash-keys (hash-ref struct-field-registry canonical-struct #hash()))]
                                              #:when (equal? (field-name-for-locale canonical-struct cf loc) field-name))
                                    cf))
                                (if canonical-field
                                    (datum->syntax #'field-id canonical-field)
                                    #'field-id))]
                             [other #'other]))])
                    #`(#,canonical-struct-id #,@transformed-fields))
                  p))]
           [other p]))
       
       ;; Transform each pattern
       (define transformed-clauses
         (for/list ([pattern (syntax->list #'(pattern ...))]
                    [body (syntax->list #'(body ...))])
           #`[#,(transform-pattern pattern) #,body]))
       
       #`(match #,#'expr #,@transformed-clauses))]
    
    [_
     (raise-syntax-error #f "Invalid localised-match syntax. Expected: (localised-match locale expr [pattern body] ...)" stx)]))

(provide localised-match)
