#lang racket

(require "../racket-localised.rkt")

;; Example: Basic Localized Syntax
;; This demonstrates the core localized syntax macros

(printf "=== Basic Localized Syntax Examples ===\n\n")

;; 1. Localized define
(printf "1. Localized define:\n")
(define-loc greeting "שלום עולם")  ; Hebrew: "Hello World"
(printf "   greeting = ~a\n" greeting)

(define-loc (square x) (* x x))
(printf "   square(5) = ~a\n" (square 5))

;; 2. Localized define-values
(printf "\n2. Localized define-values:\n")
(define-values-loc (x y z) (values 1 2 3))
(printf "   x=~a, y=~a, z=~a\n" x y z)

;; 3. Localized lambda
(printf "\n3. Localized lambda:\n")
(define double (lambda-loc (n) (* n 2)))
(printf "   double(7) = ~a\n" (double 7))

;; 4. Localized match
(printf "\n4. Localized match:\n")
(define test-list '(1 2 3))
(match-loc test-list
  [(list a b c) (printf "   Matched list: first=~a, second=~a, third=~a\n" a b c)]
  [_ (printf "   No match\n")])

;; 5. Error handling with localized errors
(printf "\n5. Localized error handling:\n")
(with-handlers ([exn:fail? (λ (e) (printf "   Caught error: ~a\n" (exn-message e)))])
  (error-loc "זוהי שגיאה לדוגמה"))  ; Hebrew: "This is an example error"

(printf "\n=== Basic syntax examples completed ===\n")
