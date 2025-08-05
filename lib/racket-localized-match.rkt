#lang racket
(require racket/match
         racket-localized-registry
         racket/syntax)

;; Localized match: supports pattern aliases across locales
;; Syntax: (localized-match locale expr [pattern body] ...)

(define-syntax (localized-match stx)
  (syntax-parse stx
    [(_ locale:id expr:expr [pattern:expr body:expr] ...)
     #:with loc (syntax-e #'locale)
     ;; Transform patterns: map localized struct names and field names back to canonical for matching
     (define (transform-pattern p)
       (syntax-case p ()
         [(_ . _) ; list or struct pattern
          (with-syntax ([(head rest ...) (syntax->list #'p)])
            (define head-id (syntax-e #'head))
            ;; Try to map localized struct names to canonical
            (define canonical-struct
              (for/first ([cn (in-hash-keys struct-name-registry)]
                          #:when (equal? (struct-name-for-locale cn loc) head-id))
                cn))
            (if canonical-struct
                ;; Rebuild pattern with canonical struct name and field names
                (let* ([fields (syntax->list #'rest)]
                       [canonical-fields
                        (map (λ (f)
                               (syntax-case f ()
                                 [(field:id)
                                  (define fname (syntax-e #'field))
                                  (datum->syntax f (field-name-for-locale canonical-struct fname loc))]
                                 [else f]))
                             fields)])
                  (datum->syntax p (cons canonical-struct canonical-fields)))
                p))]
         [else p]))
     ;; Transform each pattern accordingly
     (define transformed-clauses
       (for/list ([clause (syntax->list (syntax #'((pattern body) ...)))])
         (syntax-case clause ()
           [(pat bod)
            #`[(transform-pattern #'pat) bod]])))
     #'(match expr
         transformed-clauses ...)]
    [_ (raise-syntax-error #f "Invalid localized-match syntax" stx)]))

(provide localized-match)
