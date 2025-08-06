#lang racket

(require rackunit
         "../racket-localised.rkt"
         "../alias-registry.rkt"
         "../racket-localised-match.rkt")

(module+ test
  (test-case "Localized syntax macros work correctly"
    ;; Test define-loc
    (define-loc test-var 42)
    (check-equal? test-var 42)
    
    ;; Test define-loc with function
    (define-loc (test-func x) (* x 2))
    (check-equal? (test-func 5) 10)
    
    ;; Test define-values-loc
    (define-values-loc (a b) (values 1 2))
    (check-equal? a 1)
    (check-equal? b 2)
    
    ;; Test lambda-loc
    (define square (lambda-loc (x) (* x x)))
    (check-equal? (square 4) 16)
    
    ;; Test error-loc
    (check-exn exn:fail? (λ () (error-loc "test error"))))

  (test-case "Struct localization works"
    ;; Register aliases first
    (register-struct-alias 'person 'he-IL 'אדם)
    (register-field-alias 'person 'name 'he-IL 'שם)
    (register-field-alias 'person 'age 'he-IL 'גיל)
    (register-canonical-aliases 'person '(name age) 'en-US)
    
    ;; Define English struct
    (define-struct-loc (person name age) #:locale en-US)
    (define john (person "John" 30))
    
    (check-true (person? john))
    (check-equal? (person-name john) "John")
    (check-equal? (person-age john) 30)
    
    ;; Define Hebrew struct
    (define-struct-loc (אדם שם גיל) #:locale he-IL)
    (define יוחנן (אדם "יוחנן" 30))
    
    (check-true (אדם? יוחנן))
    (check-equal? (אדם-שם יוחנן) "יוחנן")
    (check-equal? (אדם-גיל יוחנן) 30))

  (test-case "Pattern matching works"
    ;; Setup
    (register-canonical-aliases 'book '(title author) 'en-US)
    (define-struct-loc (book title author) #:locale en-US)
    (define my-book (book "1984" "Orwell"))
    
    ;; Test basic match-loc
    (define result1
      (match-loc my-book
        [(book title author) (format "~a by ~a" title author)]))
    (check-equal? result1 "1984 by Orwell")
    
    ;; Test localised-match
    (define result2
      (localised-match 'en-US my-book
        [(book title author) (format "Book: ~a" title)]))
    (check-equal? result2 "Book: 1984"))

  (test-case "Alias registry functions work"
    ;; Test struct alias registration and retrieval
    (register-struct-alias 'car 'fr-FR 'voiture)
    (check-equal? (struct-name-for-locale 'car 'fr-FR) 'voiture)
    
    ;; Test field alias registration and retrieval
    (register-field-alias 'car 'color 'fr-FR 'couleur)
    (check-equal? (field-name-for-locale 'car 'color 'fr-FR) 'couleur)
    
    ;; Test canonical aliases
    (register-canonical-aliases 'vehicle '(make model) 'en-US)
    (check-equal? (struct-name-for-locale 'vehicle 'en-US) 'vehicle)
    (check-equal? (field-name-for-locale 'vehicle 'make 'en-US) 'make)
    
    ;; Test locales listing
    (define locales (locales-for-struct 'vehicle))
    (check-true (member 'en-US locales)))

  (test-case "Error handling works correctly"
    ;; Test invalid struct definition
    (check-exn exn:fail:syntax?
               (λ () (eval '(define-struct-loc invalid-syntax))))
    
    ;; Test invalid match
    (check-exn exn:fail:syntax?
               (λ () (eval '(localised-match invalid-syntax))))))
